-- Protect the stone from player destruction and give it unlimited uses.
UPDATE `item_template`
SET `Flags` = `Flags` | 0x20,
    `SellPrice` = 0,
    `spellcharges_1` = 0,
    `description` = 'Right-click to fill your party with random companions: 1 Tank, 1 Healer and 2 DPS.'
WHERE `entry` = 70901;
