#ifndef TRINITYCORE_COMPANION_PARTY_POLICY_H
#define TRINITYCORE_COMPANION_PARTY_POLICY_H

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <vector>

namespace NPCBots::Companions
{
inline constexpr unsigned MaxCompanions = 4;

enum class Role { Healer, Tank, Damage };

constexpr bool CanCompleteParty(std::size_t count, unsigned healers, unsigned tanks, unsigned damage)
{
    return healers <= 1 && tanks <= 1 && damage <= 2 && count == healers + tanks + damage;
}

using CompanionPools = std::array<std::vector<std::uint32_t>, MaxCompanions>;

inline std::optional<std::array<std::uint32_t, MaxCompanions>> PickDistinctCompanions(CompanionPools const& pools, std::size_t size)
{
    if (size > MaxCompanions)
        return std::nullopt;
    std::array<std::size_t, MaxCompanions> order{0, 1, 2, 3};
    std::ranges::stable_sort(order.begin(), order.begin() + size, {}, [&](std::size_t i) { return pools[i].size(); });
    std::array<std::uint32_t, MaxCompanions> chosen{};
    auto match = [&](auto&& match, std::size_t index) -> bool {
        if (index >= size)
            return true;
        std::size_t const slot = order.at(index);
        for (auto entry : pools[slot])
            if (entry && std::ranges::find(chosen, entry) == chosen.end())
            {
                chosen[slot] = entry;
                if (match(match, index + 1))
                    return true;
                chosen[slot] = 0;
            }
        return false;
    };
    if (!match(match, 0))
        return std::nullopt;
    return chosen;
}

constexpr Role NextRole(unsigned healers, unsigned tanks)
{
    if (!healers)
        return Role::Healer;
    if (!tanks)
        return Role::Tank;
    return Role::Damage;
}

constexpr bool CanFill(Role role, bool canHeal, bool canTank)
{
    switch (role)
    {
        case Role::Healer: return canHeal;
        case Role::Tank: return canTank;
        case Role::Damage: return true;
    }
    return false;
}

constexpr std::uint32_t CooldownRemaining(std::uint64_t now, std::uint64_t started, std::uint32_t duration)
{
    if (!started)
        return 0;
    std::uint64_t const elapsed = now > started ? now - started : 0;
    return elapsed >= duration ? 0 : duration - std::uint32_t(elapsed);
}
}

#endif
