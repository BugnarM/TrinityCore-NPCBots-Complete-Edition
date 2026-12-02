#ifndef NPCBOT_DYNAMIC_ZONE_MGR_H
#define NPCBOT_DYNAMIC_ZONE_MGR_H

#include "Define.h"
#include <array>
#include <map>
#include <string>
#include <vector>

namespace NPCBots::DynamicZone
{
struct PatrolDistrict
{
    std::string name;
    unsigned bots = 0;
    unsigned stalled = 0;
    unsigned peakNearby = 0;
};

struct PatrolIssue
{
    uint32 botEntry, from, to;
    bool avoiding;
};

struct ZonePopulation
{
    uint32 mapId = 0;
    uint32 zoneId = 0;
    std::string zoneName;
    uint8 minLevel = 1;
    uint8 maxLevel = 80;
    uint32 players = 0;
    uint32 target = 0;
    uint32 darkKnightRespawnTimer = 0;
    std::array<uint32, 2> townRaidWaveCooldownMs{};
    std::array<bool, 2> townRaidWaveActive{};
    std::array<uint32, 2> townRaidWaveAnchorId{};
    std::vector<uint32> activeBots;
    std::vector<ObjectGuid> darkKnights;
    std::vector<PatrolDistrict> patrolDistricts;
    std::vector<PatrolIssue> patrolIssues;
    unsigned patrolPairs = 0;
};

class DynamicZoneMgr
{
public:
    static DynamicZoneMgr* Instance();
    void Update(uint32 diff);
    std::vector<ZonePopulation> GetActiveZonesStatus() const;
    void Reset();

private:
    struct PatrolSample
    {
        std::array<float, 3> position;
        uint32 stationaryMs = 0;
    };

    DynamicZoneMgr() = default;
    void SampleCapitalPatrols(uint32 elapsed);
    std::map<uint64, ZonePopulation> _populatedZones;
    std::map<uint32, PatrolSample> _patrolSamples;
    uint32 _scanTimer = 0;
    uint64 _lastSpawnZone = 0;
};
}
#endif
