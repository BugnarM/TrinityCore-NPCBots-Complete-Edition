#include "botdynamiczone.h"
#include "botdynamiczonepolicy.h"
#include "botdatamgr.h"
#include "botconfig.h"
#include "botplayeraid.h"
#include "botwanderful.h"
#include "bot_ai.h"
#include "World.h"
#include "WorldSession.h"
#include "Player.h"
#include "Map.h"
#include "MapManager.h"
#include "TemporarySummon.h"
#include "DBCStores.h"
#include "Containers.h"
#include "Config.h"

#include <array>
#include <limits>
#include <unordered_set>

namespace NPCBots::DynamicZone
{
std::vector<uint8> GetSpawnRouteLevels(WanderNode const& node, uint32 spawnFaction, uint32 movementFaction)
{
    auto const [min, max] = node.GetLevels();
    auto const range = SpawnLevels(min, max, 1);
    bool const capital = node.HasFlag(BotWPFlags::BOTWP_FLAG_CAPITAL_PATROL);
    if (!range || node.HasFlag(BotWPFlags::BOTWP_FLAG_NOT_A_START_POINT) ||
        !bot_ai::IsWanderNodeAvailableForBotFaction(&node, spawnFaction, false, true))
        return {};

    std::array<bool, DEFAULT_MAX_LEVEL + 1> reachable{};
    for (auto const& link : node.GetLinks())
    {
        if (!InScope(link.wp->GetMapId(), link.wp->GetZoneId(), node.GetMapId(), node.GetZoneId()) ||
            (capital && !link.wp->HasFlag(BotWPFlags::BOTWP_FLAG_CAPITAL_PATROL)) ||
            !bot_ai::IsWanderNodeAvailableForBotFaction(link.wp, movementFaction, false))
            continue;

        auto const [nextMin, nextMax] = link.wp->GetLevels();
        if (auto const overlap = TravelLevelOverlap(*range, nextMin, nextMax))
            std::fill(reachable.begin() + overlap->min, reachable.begin() + overlap->max + 1, true);
    }

    std::vector<uint8> levels;
    for (unsigned level = range->min; level <= range->max; ++level)
        if (reachable[level])
            levels.push_back(uint8(level));
    return levels;
}

DynamicZoneMgr* DynamicZoneMgr::Instance()
{
    static DynamicZoneMgr instance;
    return &instance;
}

void DynamicZoneMgr::Update(uint32 diff)
{
    if (!BotCfg::IsDynamicZoneWanderersEnabled())
    {
        if (!_populatedZones.empty()) Reset();
        return;
    }
    uint32 const interval = BotCfg::GetDynamicZoneUpdateInterval() * 1000;
    auto const scanElapsed = ScanElapsed(_scanTimer, diff, interval);
    if (!scanElapsed)
        return;
    uint32 const elapsed = *scanElapsed;

    struct Observer
    {
        Player const* player;
        WorldObject const* location;
    };
    std::map<uint64, std::vector<Observer>> active;
    bool const trackCorpses = BotCfg::GetHealingSettings().playerAid &&
        sConfigMgr->GetBoolDefault("NpcBot.Wanderer.PlayerAid.RescueEnable", true);
    for (auto const& [_, session] : sWorld->GetAllSessions())
    {
        Player* player = session ? session->GetPlayer() : nullptr;
        if (!player || !player->IsInWorld() || player->IsBeingTeleported() || player->IsInFlight() ||
            !player->FindMap() || !player->GetMap()->GetEntry()->IsContinent() || !player->GetZoneId())
            continue;
        // A released ghost can be far from the rescuers' destination.
        WorldObject const* location = player;
        uint32 zone = player->GetZoneId();
        if (GetCapitalFaction(player->GetMapId(), zone) != CapitalFaction::None)
            active[ZoneKey(player->GetMapId(), zone)].push_back({player, player});
        if (trackCorpses && !player->IsResurrectRequested())
            if (WorldObject const* body = GetWandererRescueTarget(*player); body && body->IsCorpse())
            {
                if (uint32 const corpseZone = body->GetMap()->GetZoneId(body->GetPhaseMask(),
                    body->GetPositionX(), body->GetPositionY(), body->GetPositionZ()))
                {
                    location = body;
                    zone = corpseZone;
                }
            }

        if (location->GetMapId() == 571 && zone == 4197 &&
            sConfigMgr->GetBoolDefault("Wintergrasp.BotWar.Enable", false)) continue;
        if (GetCapitalFaction(location->GetMapId(), zone) != CapitalFaction::None)
            continue;
        active[ZoneKey(location->GetMapId(), zone)].push_back({player, location});
    }

    float const proximityRadius = NPCBots::Healing::FiniteClamp(sConfigMgr->GetFloatDefault("NpcBot.WanderingBots.DynamicZone.ProximityRadius", 400.0f), 400.f, 0.f, 5000.f);
    float const despawnRadius = NPCBots::Healing::FiniteClamp(sConfigMgr->GetFloatDefault("NpcBot.WanderingBots.DynamicZone.DespawnRadius", proximityRadius * 2.5f), proximityRadius * 2.5f, proximityRadius, 15000.f);

    float const spawnSeparation = NPCBots::Healing::FiniteClamp(
        sConfigMgr->GetFloatDefault("NpcBot.WanderingBots.DynamicZone.SpawnSpacingRadius", 50.f), 50.f, 0.f, 250.f);
    unsigned const nearbyLimit = Normalize(sConfigMgr->GetIntDefault(
        "NpcBot.WanderingBots.DynamicZone.MaxNearbyBots", 8), 0, 100);
    unsigned const capitalLimit = Normalize(sConfigMgr->GetIntDefault(
        "NpcBot.WanderingBots.DynamicZone.CapitalBotsPerCity", 12), 0, 40);
    unsigned const maxTownRaidPerTeam = Normalize(sConfigMgr->GetIntDefault(
        "NpcBot.WanderingBots.DynamicZone.MaxTownRaidBotsPerTeam", 3), 0, 20);
    uint32 const townRaidCooldownMs = uint32(std::max(0, sConfigMgr->GetIntDefault(
        "NpcBot.WanderingBots.DynamicZone.TownRaidWaveCooldown", 90))) * 1000;

    // Queue removals through BotDataMgr: never delete map-owned creatures here.
    for (auto it = _populatedZones.begin(); it != _populatedZones.end();)
    {
        auto& pop = it->second;
        auto const itActive = active.find(it->first);
        bool const occupied = (itActive != active.end());
        bool const capital = GetCapitalFaction(pop.mapId, pop.zoneId) != CapitalFaction::None;
        pop.target = 0; // Also retire bots if this zone loses its usable nodes.

        Map* map = sMapMgr->FindBaseNonInstanceMap(pop.mapId);
        if (pop.darkKnightRespawnTimer > elapsed)
            pop.darkKnightRespawnTimer -= elapsed;
        else
            pop.darkKnightRespawnTimer = 0;
        for (std::size_t t = 0; t < 2; ++t)
        {
            if (!pop.townRaidWaveActive[t])
                pop.townRaidWaveCooldownMs[t] = pop.townRaidWaveCooldownMs[t] > elapsed ? pop.townRaidWaveCooldownMs[t] - elapsed : 0;
        }

        uint32 const dkRespawnSecs = sConfigMgr->GetIntDefault("NpcBot.DarkKnight.RespawnTime", 300);
        std::erase_if(pop.darkKnights, [&](ObjectGuid guid) {
            if (!map) return true;
            Creature* dk = map->GetCreature(guid);
            if (!dk || !dk->IsInWorld() || !dk->IsAlive() || !occupied || capital)
            {
                if (dk)
                {
                    if (!dk->IsAlive())
                        pop.darkKnightRespawnTimer = dkRespawnSecs * 1000;
                    dk->DespawnOrUnsummon();
                }
                return true;
            }
            return false;
        });

        uint32 const maxDk = sConfigMgr->GetIntDefault("NpcBot.DarkKnight.CountPerZone", 1);
        while (pop.darkKnights.size() > maxDk)
        {
            if (map)
            {
                if (Creature* dk = map->GetCreature(pop.darkKnights.back()))
                    dk->DespawnOrUnsummon();
            }
            pop.darkKnights.pop_back();
        }

        std::erase_if(pop.activeBots, [&](uint32 id) {
            Creature const* bot = BotDataMgr::FindBot(id);
            if (!bot) return true;
            // Retain entries while a teleport temporarily removes the creature.
            if (!occupied || (bot->IsInWorld() &&
                (bot->GetMapId() != pop.mapId || bot->GetZoneId() != pop.zoneId)))
            {
                BotDataMgr::DespawnWandererBot(id);
                return true;
            }
            if (!capital && despawnRadius > 0.0f && bot->IsInWorld())
            {
                bool nearAnyPlayer = false;
                for (Observer const& observer : itActive->second)
                {
                    if (observer.location->IsInDist2d(bot, despawnRadius))
                    {
                        nearAnyPlayer = true;
                        break;
                    }
                }
                if (!nearAnyPlayer)
                {
                    BotDataMgr::DespawnWandererBot(id);
                    return true;
                }
            }
            return false;
        });

        std::array<unsigned, 2> aliveTownRaid{};
        for (uint32 id : pop.activeBots)
        {
            if (Creature const* bot = BotDataMgr::FindBot(id); bot && bot->IsAlive() &&
                bot->GetBotAI() && bot->GetBotAI()->IsTownRaidBot())
            {
                uint32 const team = BotDataMgr::GetTeamForFaction(bot->GetFaction());
                if (team == ALLIANCE)
                    ++aliveTownRaid[0];
                else if (team == HORDE)
                    ++aliveTownRaid[1];
            }
        }
        for (std::size_t t = 0; t < 2; ++t)
        {
            if (pop.townRaidWaveActive[t] && aliveTownRaid[t] == 0)
            {
                uint32 const targetTeam = t == 0 ? ALLIANCE : HORDE;
                std::erase_if(pop.activeBots, [&](uint32 id) {
                    Creature const* bot = BotDataMgr::FindBot(id);
                    if (!bot || bot->IsAlive() || !bot->GetBotAI() || !bot->GetBotAI()->IsTownRaidBot())
                        return false;
                    if (BotDataMgr::GetTeamForFaction(bot->GetFaction()) != targetTeam)
                        return false;
                    BotDataMgr::DespawnWandererBot(id);
                    return true;
                });
                pop.townRaidWaveActive[t] = false;
                pop.townRaidWaveAnchorId[t] = 0;
                pop.townRaidWaveCooldownMs[t] = townRaidCooldownMs;
            }
        }

        if (!occupied) it = _populatedZones.erase(it);
        else ++it;
    }

    struct SpawnCandidate
    {
        WanderNode const* node;
        float playerDistance;
        std::array<bool, 2> teamAllowed;
        LevelRange levels;
        unsigned nearbyBots = 0;
    };
    struct ZoneNodes
    {
        uint64 key;
        CapitalFaction faction;
        std::vector<SpawnCandidate> nodes;
    };
    std::vector<ZoneNodes> candidates;
    for (auto const& [key, playersList] : active)
    {
        uint32 const map = uint32(key >> 32), zone = uint32(key);
        CapitalFaction const faction = GetCapitalFaction(map, zone);
        bool const capital = faction != CapitalFaction::None;
        if (capital && !capitalLimit)
            continue;

        ZoneNodes entry{key, faction, {}};
        std::vector<SpawnCandidate> fallback;
        WanderNode::DoForAllZoneWPs(zone, [&](WanderNode const* wp) {
            if (wp->GetMapId() != map || wp->HasFlag(BotWPFlags::BOTWP_FLAG_NOT_A_START_POINT))
                return;
            if (capital && (!wp->HasFlag(BotWPFlags::BOTWP_FLAG_CAPITAL_PATROL) || !wp->HasFlag(BotWPFlags::BOTWP_FLAG_SPAWN) ||
                wp->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID)))
                return;

            float distance = std::numeric_limits<float>::max();
            for (Observer const& observer : playersList)
                distance = std::min(distance, observer.location->GetExactDist2d(wp));
            if (!capital && proximityRadius > 0.f && distance > despawnRadius)
                return;

            auto routeLevels = [&](uint32 teamFaction, bool horde) -> std::vector<uint8> {
                if (!CapitalAllowsTeam(faction, horde))
                    return {};
                uint32 const spawnFaction = !capital && sWorld->IsFFAPvPRealm() ? uint32(FACTION_TEMPLATE_NEUTRAL_HOSTILE) : teamFaction;
                return GetSpawnRouteLevels(*wp, spawnFaction, teamFaction);
            };
            auto const alliance = routeLevels(FACTION_TEMPLATE_ALLIANCE_DEFAULT, false);
            auto const horde = routeLevels(FACTION_TEMPLATE_HORDE_DEFAULT, true);
            if (alliance.empty() && horde.empty())
                return;
            LevelRange const levels{
                std::min(alliance.empty() ? uint8(DEFAULT_MAX_LEVEL) : alliance.front(), horde.empty() ? uint8(DEFAULT_MAX_LEVEL) : horde.front()),
                std::max(alliance.empty() ? uint8(0) : alliance.back(), horde.empty() ? uint8(0) : horde.back())};
            SpawnCandidate candidate{wp, distance, {!alliance.empty(), !horde.empty()}, levels};
            if (capital || proximityRadius == 0.f || distance <= proximityRadius)
                entry.nodes.push_back(candidate);
            else
                fallback.push_back(candidate);
        });
        if (entry.nodes.empty())
            entry.nodes = std::move(fallback);
        if (entry.nodes.empty())
            continue;

        auto& pop = _populatedZones[key];
        pop.mapId = map;
        pop.zoneId = zone;
        pop.players = uint32(playersList.size());
        pop.minLevel = 80;
        pop.maxLevel = 1;
        for (auto const& candidate : entry.nodes)
        {
            pop.minLevel = std::min(pop.minLevel, candidate.levels.min);
            pop.maxLevel = std::max(pop.maxLevel, candidate.levels.max);
        }
        if (pop.zoneName.empty())
        {
            auto const* area = sAreaTableStore.LookupEntry(zone);
            pop.zoneName = area && area->AreaName[0] ? area->AreaName[0] : "Zone " + std::to_string(zone);
        }
        candidates.push_back(std::move(entry));
    }

    // Apply reductions before additions, including configuration reloads to zero.
    unsigned const perZone = BotCfg::GetDynamicZoneBotsPerZone();
    std::vector<unsigned> limits;
    limits.reserve(candidates.size());
    for (auto const& entry : candidates)
        limits.push_back(entry.faction == CapitalFaction::None ? perZone : std::min(perZone, capitalLimit));
    auto const targets = ZoneTargets(limits, BotCfg::GetDynamicZoneMaxBots());
    for (std::size_t i = 0; i < candidates.size(); ++i)
        _populatedZones.at(candidates[i].key).target = targets[i];
    for (auto& [_, pop] : _populatedZones)
    {
        while (pop.activeBots.size() > pop.target)
        {
            BotDataMgr::DespawnWandererBot(pop.activeBots.back());
            pop.activeBots.pop_back();
        }
    }

    // Bound grid loads and equipment generation per scan; rotate between zones.
    uint32 budget = BotCfg::GetDynamicZoneSpawnBudget();
    auto start = std::upper_bound(candidates.begin(), candidates.end(), _lastSpawnZone,
        [](uint64 key, ZoneNodes const& zone) { return key < zone.key; });
    std::rotate(candidates.begin(), start, candidates.end());

    // Track global Alliance and Horde population across all populated zones
    uint32 globalAllianceCount = 0;
    uint32 globalHordeCount = 0;
    for (auto const& [_, pop] : _populatedZones)
    {
        if (GetCapitalFaction(pop.mapId, pop.zoneId) != CapitalFaction::None)
            continue;
        for (uint32 id : pop.activeBots)
        {
            if (Creature const* bot = BotDataMgr::FindBot(id))
            {
                uint32 team = BotDataMgr::GetTeamForFaction(bot->GetFaction());
                if (team == ALLIANCE)
                    ++globalAllianceCount;
                else if (team == HORDE)
                    ++globalHordeCount;
            }
        }
    }

    uint32 const maxGlobalBots = BotCfg::GetDynamicZoneMaxBots();
    uint32 const maxGlobalAlliance = (maxGlobalBots + 1) / 2;
    uint32 const maxGlobalHorde = (maxGlobalBots + 1) / 2;

    for (auto& entry : candidates)
    {
        if (!budget) break;
        auto& pop = _populatedZones.at(entry.key);
        if (pop.activeBots.size() >= pop.target) continue;
        bool const capital = entry.faction != CapitalFaction::None;
        float const spacing = capital ? CapitalSpacing : spawnSeparation;
        unsigned const localLimit = capital ? CapitalNearbyLimit : nearbyLimit;
        auto withinSpacing = [capital, spacing](Position const& a, Position const& b) {
            return (capital ? a.GetExactDist(&b) : a.GetExactDist2d(&b)) <= spacing;
        };
        _lastSpawnZone = entry.key;
        Bcore::Containers::RandomShuffle(entry.nodes);
        std::array<std::unordered_set<WanderNode const*>, 2> failed;

        uint32 allianceCount = 0;
        uint32 hordeCount = 0;
        std::array<unsigned, 2> townRaidCount{};
        for (uint32 id : pop.activeBots)
        {
            if (Creature const* bot = BotDataMgr::FindBot(id))
            {
                if (bot->IsInWorld() && bot->GetMapId() == pop.mapId)
                    for (auto& candidate : entry.nodes)
                        candidate.nearbyBots += capital ? withinSpacing(*bot, *candidate.node) : bot->IsInDist2d(candidate.node, spacing);
                uint32 team = BotDataMgr::GetTeamForFaction(bot->GetFaction());
                bool const townRaid = bot->GetBotAI() && bot->GetBotAI()->IsTownRaidBot();
                if (team == ALLIANCE)
                {
                    ++allianceCount;
                    if (townRaid) ++townRaidCount[0];
                }
                else if (team == HORDE)
                {
                    ++hordeCount;
                    if (townRaid) ++townRaidCount[1];
                }
            }
        }

        uint32 const teamLimit = ZoneTeamTarget(entry.faction, pop.target);

        auto pick = [&](std::size_t team) -> SpawnCandidate* {
            bool const raidForming = !pop.townRaidWaveActive[team] &&
                pop.townRaidWaveCooldownMs[team] == 0 && townRaidCount[team] < maxTownRaidPerTeam;
            uint32 const anchorId = raidForming ? pop.townRaidWaveAnchorId[team] : 0;
            bool const anchorPresent = anchorId && std::ranges::any_of(entry.nodes, [&](SpawnCandidate const& c) {
                return c.node->GetWPId() == anchorId && c.teamAllowed[team] && !failed[team].contains(c.node);
            });

            SpawnCandidate* best = nullptr;
            auto priority = [raidForming](SpawnCandidate const& candidate) {
                bool const isRaid = candidate.node->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID);
                return std::tuple{
                    raidForming ? !isRaid : true,
                    isRaid ? 0u : candidate.nearbyBots,
                    !candidate.node->HasFlag(BotWPFlags::BOTWP_FLAG_SPAWN),
                    candidate.playerDistance
                };
            };
            for (auto& candidate : entry.nodes)
            {
                bool const isRaid = candidate.node->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID);
                if (!candidate.teamAllowed[team] || failed[team].contains(candidate.node))
                    continue;
                if (isRaid)
                {
                    if (!raidForming)
                        continue;
                    if (anchorPresent && candidate.node->GetWPId() != anchorId)
                        continue;
                }
                else if (spacing && localLimit && candidate.nearbyBots >= localLimit)
                    continue;
                if (!best || priority(candidate) < priority(*best))
                    best = &candidate;
            }
            return best;
        };

        while (budget && pop.activeBots.size() < pop.target)
        {
            SpawnCandidate* alliance = (capital || globalAllianceCount < maxGlobalAlliance) && allianceCount < teamLimit ? pick(0) : nullptr;
            SpawnCandidate* horde = (capital || globalHordeCount < maxGlobalHorde) && hordeCount < teamLimit ? pick(1) : nullptr;
            if (!alliance && !horde)
                break;

            bool const allyRaid = alliance && alliance->node->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID);
            bool const hordeRaid = horde && horde->node->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID);
            int32 preferredTeam = -1;
            if (alliance && !horde)
                preferredTeam = ALLIANCE;
            else if (!alliance && horde)
                preferredTeam = HORDE;
            else if (allyRaid && !hordeRaid)
                preferredTeam = ALLIANCE;
            else if (hordeRaid && !allyRaid)
                preferredTeam = HORDE;
            else if (allianceCount < hordeCount)
                preferredTeam = ALLIANCE;
            else if (hordeCount < allianceCount)
                preferredTeam = HORDE;
            else if (globalAllianceCount < globalHordeCount)
                preferredTeam = ALLIANCE;
            else if (globalHordeCount < globalAllianceCount)
                preferredTeam = HORDE;
            else
                preferredTeam = urand(0, 1) ? ALLIANCE : HORDE;

            WanderNode const* wp = (preferredTeam == ALLIANCE ? alliance : horde)->node;
            --budget;
            if (uint32 id = BotDataMgr::SpawnDynamicZoneBot(0, wp, preferredTeam))
            {
                pop.activeBots.push_back(id);
                if (wp->HasFlag(BotWPFlags::BOTWP_FLAG_TOWN_RAID))
                {
                    std::size_t const rteam = preferredTeam == ALLIANCE ? 0 : 1;
                    if (!pop.townRaidWaveAnchorId[rteam])
                        pop.townRaidWaveAnchorId[rteam] = wp->GetWPId();
                    ++townRaidCount[rteam];
                    if (townRaidCount[rteam] >= maxTownRaidPerTeam)
                        pop.townRaidWaveActive[rteam] = true;
                }
                if (Creature const* newBot = BotDataMgr::FindBot(id))
                {
                    uint32 team = BotDataMgr::GetTeamForFaction(newBot->GetFaction());
                    if (team == ALLIANCE)
                    {
                        ++allianceCount;
                        globalAllianceCount += !capital;
                    }
                    else if (team == HORDE)
                    {
                        ++hordeCount;
                        globalHordeCount += !capital;
                    }
                }
                for (auto& candidate : entry.nodes)
                    candidate.nearbyBots += withinSpacing(*wp, *candidate.node);
            }
            else
                failed[preferredTeam == ALLIANCE ? 0 : 1].insert(wp);
        }
    }

    SampleCapitalPatrols(elapsed);

    // Spawn Dark Knight Nemesis bosses
    bool const enableDarkKnights = sConfigMgr->GetBoolDefault("NpcBot.DarkKnight.Enable", false);
    uint32 const darkKnightsPerZone = enableDarkKnights ? sConfigMgr->GetIntDefault("NpcBot.DarkKnight.CountPerZone", 1) : 0;

    if (!enableDarkKnights || darkKnightsPerZone == 0)
    {
        for (auto& [key, pop] : _populatedZones)
        {
            if (!pop.darkKnights.empty())
            {
                Map* map = sMapMgr->FindBaseNonInstanceMap(pop.mapId);
                for (ObjectGuid guid : pop.darkKnights)
                {
                    if (map)
                        if (Creature* dk = map->GetCreature(guid))
                            dk->DespawnOrUnsummon();
                }
                pop.darkKnights.clear();
            }
        }
    }
    else
    {
        for (auto const& [key, playersList] : active)
        {
            auto itPop = _populatedZones.find(key);
            if (itPop == _populatedZones.end()) continue;
            auto& pop = itPop->second;

            if (pop.darkKnightRespawnTimer > 0)
                continue;

            uint32 const mapId = pop.mapId;
            uint32 const zoneId = pop.zoneId;
            if (GetCapitalFaction(mapId, zoneId) != CapitalFaction::None)
                continue;
            Map* map = sMapMgr->FindBaseNonInstanceMap(mapId);
            if (!map) continue;

            while (pop.darkKnights.size() < darkKnightsPerZone)
            {
                std::vector<WanderNode const*> zoneWps;
                WanderNode::DoForAllZoneWPs(zoneId, [&](WanderNode const* wp) {
                    if (wp->GetMapId() == mapId && !wp->GetLinks().empty())
                        zoneWps.push_back(wp);
                });
                if (zoneWps.empty())
                    break;

                // Prefer waypoints near player if available, else random zone waypoint
                WanderNode const* spawnLoc = nullptr;
                auto itCand = std::find_if(candidates.begin(), candidates.end(), [key](auto const& zn) { return zn.key == key; });
                if (itCand != candidates.end() && !itCand->nodes.empty())
                    spawnLoc = Trinity::Containers::SelectRandomContainerElement(itCand->nodes).node;
                else
                    spawnLoc = Trinity::Containers::SelectRandomContainerElement(zoneWps);

                if (!spawnLoc)
                    break;

                Position spawnPos = spawnLoc->GetPosition();
                map->LoadGrid(spawnPos.GetPositionX(), spawnPos.GetPositionY());
                TempSummon* dk = map->SummonCreature(70900, spawnPos, nullptr, 0, nullptr, 0, 0, ObjectGuid::Empty);
                if (dk)
                {
                    dk->setActive(true);
                    uint8 maxPlayerLvl = 1;
                    for (Observer const& observer : playersList)
                        maxPlayerLvl = std::max(maxPlayerLvl, observer.player->GetLevel());
                    uint8 targetLvl = std::min<uint8>(pop.maxLevel + 2, maxPlayerLvl + 3);
                    uint8 dkLevel = std::min<uint8>(80, std::max<uint8>(pop.minLevel, targetLvl));
                    dk->SetLevel(dkLevel);
                    dk->UpdateLevelDependantStats();
                    dk->SetHealth(dk->GetMaxHealth());
                    pop.darkKnights.push_back(dk->GetGUID());
                }
                else
                    break;
            }
        }
    }
}

void DynamicZoneMgr::SampleCapitalPatrols(uint32 elapsed)
{
    std::map<uint32, PatrolSample> samples;
    for (auto& [_, pop] : _populatedZones)
    {
        if (GetCapitalFaction(pop.mapId, pop.zoneId) == CapitalFaction::None)
            continue;

        std::vector<WanderNode const*> anchors;
        WanderNode::DoForAllZoneWPs(pop.zoneId, [&](WanderNode const* node) {
            if (node->GetMapId() == pop.mapId && node->HasFlag(BotWPFlags::BOTWP_FLAG_CAPITAL_PATROL) && node->HasFlag(BotWPFlags::BOTWP_FLAG_SPAWN))
                anchors.push_back(node);
        });
        pop.patrolDistricts.clear();
        pop.patrolIssues.clear();
        pop.patrolPairs = 0;
        if (anchors.empty())
            continue;
        std::ranges::sort(anchors, {}, &WanderNode::GetWPId);
        for (auto const* anchor : anchors)
        {
            std::string_view name = anchor->GetName();
            constexpr std::string_view prefix = "Capital patrol: ";
            if (name.starts_with(prefix))
                name.remove_prefix(prefix.size());
            pop.patrolDistricts.push_back({std::string(name)});
        }

        std::vector<Creature const*> bots;
        for (uint32 id : pop.activeBots)
            if (Creature const* bot = BotDataMgr::FindBot(id); bot && bot->IsInWorld() && bot->IsAlive() &&
                bot->GetMapId() == pop.mapId && bot->GetZoneId() == pop.zoneId)
                bots.push_back(bot);

        for (Creature const* bot : bots)
        {
            bot_ai const* ai = bot->GetBotAI();
            auto const route = ai ? ai->GetCapitalPatrolStatus() : bot_ai::CapitalPatrolStatus{};
            if (route.partner && bot->GetEntry() < route.partner)
                ++pop.patrolPairs;
            if (route.blockedTo)
                pop.patrolIssues.push_back({bot->GetEntry(), route.blockedFrom, route.blockedTo, true});

            auto nearest = std::ranges::min_element(anchors, {}, [bot](WanderNode const* node) { return bot->GetExactDistSq(node); });
            auto& district = pop.patrolDistricts[nearest - anchors.begin()];
            ++district.bots;
            unsigned const nearby = std::ranges::count_if(bots, [bot](Creature const* other) { return bot->GetExactDistSq(other) <= CapitalSpacing * CapitalSpacing; });
            district.peakNearby = std::max(district.peakNearby, nearby);

            if (bot->IsInCombat() || bot->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CONTROLLED))
                continue;
            PatrolSample sample{{bot->GetPositionX(), bot->GetPositionY(), bot->GetPositionZ()}};
            if (auto const it = _patrolSamples.find(bot->GetEntry()); it != _patrolSamples.end())
            {
                auto const& previous = it->second;
                if (bot->GetExactDistSq(previous.position[0], previous.position[1], previous.position[2]) < 9.f)
                    sample = {previous.position, uint32(std::min<uint64>(uint64(previous.stationaryMs) + elapsed, CapitalStallMs))};
            }
            district.stalled += sample.stationaryMs >= CapitalStallMs;
            if (sample.stationaryMs >= CapitalStallMs && route.to && (route.from != route.blockedFrom || route.to != route.blockedTo))
                pop.patrolIssues.push_back({bot->GetEntry(), route.from, route.to, false});
            samples.emplace(bot->GetEntry(), sample);
        }

        // One pair per city, formed when two friendly patrols meet on the same route leg.
        if (pop.patrolPairs || bots.size() < 3)
            continue;
        for (std::size_t i = 0; i < bots.size() && !pop.patrolPairs; ++i)
        {
            Creature const* first = bots[i];
            bot_ai* firstAI = first->GetBotAI();
            if (!firstAI || first->IsInCombat() || first->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CONTROLLED))
                continue;
            auto const from = firstAI->GetCapitalPatrolStatus();
            if (!from.to || from.partner || from.blockedTo)
                continue;
            for (std::size_t j = i + 1; j < bots.size(); ++j)
            {
                Creature const* second = bots[j];
                bot_ai* secondAI = second->GetBotAI();
                if (!secondAI || second->IsInCombat() || second->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CONTROLLED) ||
                    first->GetExactDistSq(second) > 12.f * 12.f ||
                    BotDataMgr::GetTeamForFaction(first->GetFaction()) != BotDataMgr::GetTeamForFaction(second->GetFaction()) ||
                    UsesCapitalConnectors(first->GetEntry()) != UsesCapitalConnectors(second->GetEntry()))
                    continue;
                auto const to = secondAI->GetCapitalPatrolStatus();
                if (to.partner || to.blockedTo || to.from != from.from || to.to != from.to)
                    continue;
                firstAI->SetCapitalPartner(second->GetEntry());
                secondAI->SetCapitalPartner(first->GetEntry());
                ++pop.patrolPairs;
                break;
            }
        }
    }
    _patrolSamples = std::move(samples);
}

std::vector<ZonePopulation> DynamicZoneMgr::GetActiveZonesStatus() const
{
    std::vector<ZonePopulation> result;
    for (auto const& [_, pop] : _populatedZones) result.push_back(pop);
    return result;
}

void DynamicZoneMgr::Reset()
{
    for (auto const& [_, pop] : _populatedZones)
    {
        for (uint32 id : pop.activeBots)
            if (BotDataMgr::FindBot(id)) BotDataMgr::DespawnWandererBot(id);

        Map* map = sMapMgr->FindBaseNonInstanceMap(pop.mapId);
        for (ObjectGuid guid : pop.darkKnights)
            if (map)
                if (Creature* dk = map->GetCreature(guid))
                    dk->DespawnOrUnsummon();
    }
    _populatedZones.clear();
    _patrolSamples.clear();
    _scanTimer = 0;
    _lastSpawnZone = 0;
}
}
