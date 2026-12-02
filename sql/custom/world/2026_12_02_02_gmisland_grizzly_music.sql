-- GM Island Background Music Controller (Grizzly Hills Day, SoundEntry 12816)
START TRANSACTION;

DELETE FROM `gameobject` WHERE `guid` = 2134601;
DELETE FROM `gameobject_template` WHERE `entry` = 500201;

INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `size`, `ScriptName`, `VerifiedBuild`)
VALUES (500201, 5, 3972, 'GM Island Music Controller', 1, 'go_gmisland_music', 12340);

INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `VerifiedBuild`)
VALUES (2134601, 500201, 1, 0, 0, 1, 1, 16220.0, 16265.0, 13.50, 0.0, 0, 0, 0, 1, 300, 100, 1, 12340);

COMMIT;
