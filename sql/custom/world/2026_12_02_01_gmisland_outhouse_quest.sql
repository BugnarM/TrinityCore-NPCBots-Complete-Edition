-- GM Island Amberpine Outhouse + Repeatable "Doing Your Duty" Quest (Horde & Alliance, any level)
START TRANSACTION;

DELETE FROM `creature_queststarter` WHERE `id` = 500200 OR `quest` = 99001;
DELETE FROM `creature_questender` WHERE `id` = 500200 OR `quest` = 99001;
DELETE FROM `quest_template_addon` WHERE `ID` = 99001;
DELETE FROM `quest_offer_reward` WHERE `ID` = 99001;
DELETE FROM `quest_request_items` WHERE `ID` = 99001;
DELETE FROM `quest_template` WHERE `ID` = 99001;
DELETE FROM `creature` WHERE `guid` IN (4001250, 4001251);
DELETE FROM `creature_template` WHERE `entry` = 500200;
DELETE FROM `gameobject` WHERE `guid` = 2134600;

-- Friendly clone of Master Woodsman Anderhol (neutral faction 35, questgiver)
INSERT INTO `creature_template` (`entry`, `modelid1`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `scale`, `unit_class`, `unit_flags`, `unit_flags2`, `type`, `HoverHeight`, `HealthModifier`, `ManaModifier`, `ArmorModifier`, `DamageModifier`, `ExperienceModifier`, `RegenHealth`, `flags_extra`, `VerifiedBuild`)
VALUES (500200, 24492, 'Master Woodsman Anderhol', '', 9630, 71, 71, 35, 3, 1, 1.14286, 1, 1, 512, 2048, 7, 1, 2, 1, 1, 1, 1, 1, 64, 12340);

-- GM Island Quest 99001: Doing Your Duty (All races, MinLevel 1, Repeatable)
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`, `RewardXPDifficulty`, `RewardMoney`, `RewardBonusMoney`, `StartItem`, `Flags`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId2`, `RequiredItemCount2`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `VerifiedBuild`)
SELECT 99001, `QuestType`, 73, 1, 394, `QuestInfoID`, `SuggestedGroupNum`, `RewardXPDifficulty`, `RewardMoney`, `RewardBonusMoney`, 37247, `Flags`, 0,
       'Doing Your Duty',
       'Anderhol wants you to take Anderhol''s Slider Cider and use the nearby Amberpine Outhouse to retrieve the Partially Processed Amberseeds.',
       'Alright, $r. Here''s the juice.$b$bIt works immediately, so don''t use it until you''re safely inside the outhouse.$b$bNow go get me those seeds!',
       'Return to Master Woodsman Anderhol on GM Island.',
       37250, 1,
       `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, 12340
FROM `quest_template` WHERE `ID` = 12227;

INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`, `BreadcrumbForQuestId`, `RewardMailTemplateID`, `RewardMailDelay`, `RequiredSkillID`, `RequiredSkillPoints`, `RequiredMinRepFaction`, `RequiredMaxRepFaction`, `RequiredMinRepValue`, `RequiredMaxRepValue`, `ProvidedItemCount`, `SpecialFlags`)
VALUES (99001, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1);

INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`)
VALUES (99001, 6, 0, 0, 0, 0, 0, 0, 0, 'Well, $n? Everything come out okay?$b$bHmm, looks like we caught ''em just in time....', 12340);

INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`, `CompletionText`, `VerifiedBuild`)
VALUES (99001, 0, 0, 0, 0, 'Got those seeds for me yet, $r?', 12340);

INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (500200, 99001);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (500200, 99001);

-- Amberpine Outhouse + Outhouse Bunny + Anderhol on GM Island (near Heroic Training Dummies)
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `VerifiedBuild`)
VALUES (2134600, 188666, 1, 0, 0, 1, 1, 16208.4, 16268.4, 13.50, 5.55, 0, 0, 0.36045, -0.93278, 300, 100, 1, 12340);

INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `VerifiedBuild`)
VALUES
(4001250, 27326, 1, 0, 0, 1, 1, 16208.4, 16268.4, 13.80, 5.55, 300, 0, 0, 1, 0, 0, 12340),
(4001251, 500200, 1, 0, 0, 1, 1, 16211.5, 16266.2, 13.50, 2.40, 300, 0, 0, 10000, 0, 0, 12340);

COMMIT;
