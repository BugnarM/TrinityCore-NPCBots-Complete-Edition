#ifndef TRINITYCORE_ITEM_GOSSIP_SCRIPT_H
#define TRINITYCORE_ITEM_GOSSIP_SCRIPT_H

#include "ScriptMgr.h"

class TC_GAME_API ItemGossipScript : public ItemScript
{
protected:
    using ItemScript::ItemScript;

public:
    ~ItemGossipScript() override;
    virtual bool OnGossipSelect(Player* player, Item* item, uint32 gossipListId) = 0;

    static bool DispatchSelection(Player* player, Item* item, uint32 gossipListId);
};

#endif
