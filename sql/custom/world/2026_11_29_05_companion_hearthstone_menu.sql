-- Keep the item menu available while the separate recruitment cooldown runs.
UPDATE `item_template`
SET `spellcooldown_1` = 0,
    `spellcategorycooldown_1` = 0,
    `description` = 'Right-click to open the companion menu. Fill your party randomly or dismiss all companions.'
WHERE `entry` = 70901;
