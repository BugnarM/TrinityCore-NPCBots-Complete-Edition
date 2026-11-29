-- Remove the relocated world bosses and Winter Veil decorations from outdoor Hyjal.
START TRANSACTION;

DELETE `addon`
FROM `creature_addon` AS `addon`
INNER JOIN `creature` AS `spawn` ON `spawn`.`guid` = `addon`.`guid`
WHERE `spawn`.`map` = 1 AND (`spawn`.`zoneId` = 616 OR `spawn`.`areaId` = 616)
  AND `spawn`.`id` IN (14887, 14888, 14889, 14890);

DELETE FROM `creature`
WHERE `map` = 1 AND (`zoneId` = 616 OR `areaId` = 616)
  AND `id` IN (14887, 14888, 14889, 14890);

DELETE FROM `gameobject`
WHERE `map` = 1 AND (`zoneId` = 616 OR `areaId` = 616)
  AND `StringId` = 'Hyjal_Winter_Event';

COMMIT;
