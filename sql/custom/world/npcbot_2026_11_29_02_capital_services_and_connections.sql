-- Pedestrian connections between districts and short stops beside existing service NPCs.
-- Flags: 0x400000 connector; 0x800000 service stop; neither type is a spawn point.
START TRANSACTION;

DELETE FROM `creature_template_npcbot_wander_nodes`
WHERE `id` BETWEEN 260300 AND 260599 AND (`flags` & 0x200000) <> 0
  AND (`name` LIKE 'Capital connector:%' OR `name` LIKE 'Capital service:%');

INSERT INTO `creature_template_npcbot_wander_nodes`
    (`id`, `mapid`, `zoneid`, `areaid`, `name`, `x`, `y`, `z`, `o`, `minlevel`, `maxlevel`,
     `flags`, `minwaittime`, `maxwaittime`, `links`) VALUES
    (260300, 0, 1519, 1519, 'Capital connector: Cathedral Square - Western canal promenade', -8656.1069, 837.4772, 97.8306, 2.2101, 8, 80, 6815746, 0, 750, '260004:0 260301:0'),
    (260301, 0, 1519, 1519, 'Capital connector: Cathedral Square - Western canal promenade', -8680.6334, 870.4662, 97.5065, 3.1888, 8, 80, 6815746, 0, 750, '260300:0 260302:0'),
    (260302, 0, 1519, 1519, 'Capital connector: Cathedral Square - Western canal promenade', -8717.1481, 868.7396, 100.3594, 2.5672, 8, 80, 6815746, 0, 750, '260024:0 260301:0'),
    (260303, 0, 1519, 1519, 'Capital connector: The Park - Western canal promenade', -8746.0216, 1014.6040, 96.1524, 4.4224, 8, 80, 6815746, 0, 750, '260017:0 260304:0'),
    (260304, 0, 1519, 1519, 'Capital connector: The Park - Western canal promenade', -8758.5145, 972.7429, 99.8333, 3.7961, 8, 80, 6815746, 0, 750, '260303:0 260305:0'),
    (260305, 0, 1519, 1519, 'Capital connector: The Park - Western canal promenade', -8796.5947, 943.5235, 101.6782, 5.2233, 8, 80, 6815746, 0, 750, '260026:0 260304:0'),
    (260306, 0, 1519, 1519, 'Capital connector: Mage Quarter - Western canal promenade', -8932.2697, 860.9281, 100.9810, 0.3171, 8, 80, 6815746, 0, 750, '260012:0 260307:0'),
    (260307, 0, 1519, 1519, 'Capital connector: Mage Quarter - Western canal promenade', -8897.3114, 872.3997, 99.1501, 1.2698, 8, 80, 6815746, 0, 750, '260306:0 260308:0'),
    (260308, 0, 1519, 1519, 'Capital connector: Mage Quarter - Western canal promenade', -8884.7426, 912.8852, 110.1037, 0.4749, 8, 80, 6815746, 0, 750, '260307:0 260309:0'),
    (260309, 0, 1519, 1519, 'Capital connector: Mage Quarter - Western canal promenade', -8843.9506, 933.8585, 104.0707, 0.1458, 8, 80, 6815746, 0, 750, '260308:0 260310:0'),
    (260310, 0, 1519, 1519, 'Capital connector: Mage Quarter - Western canal promenade', -8806.9095, 939.2969, 101.2607, 5.4617, 8, 80, 6815746, 0, 750, '260026:0 260309:0'),
    (260311, 0, 1519, 1519, 'Capital connector: Trade District - Cathedral Square', -8800.7672, 654.7422, 95.8376, 0.6459, 8, 80, 6815746, 0, 750, '260000:0 260312:0'),
    (260312, 0, 1519, 1519, 'Capital connector: Trade District - Cathedral Square', -8768.1599, 679.3197, 102.7285, 0.8370, 8, 80, 6815746, 0, 750, '260311:0 260313:0'),
    (260313, 0, 1519, 1519, 'Capital connector: Trade District - Cathedral Square', -8736.7678, 714.1316, 100.1483, 0.1625, 8, 80, 6815746, 0, 750, '260312:0 260314:0'),
    (260314, 0, 1519, 1519, 'Capital connector: Trade District - Cathedral Square', -8696.8616, 720.6747, 97.5818, 0.4908, 8, 80, 6815746, 0, 750, '260313:0 260315:0'),
    (260315, 0, 1519, 1519, 'Capital connector: Trade District - Cathedral Square', -8653.3458, 743.9290, 97.9130, 0.8540, 8, 80, 6815746, 0, 750, '260003:0 260314:0'),
    (260316, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8483.5166, 561.0456, 97.2814, 3.9384, 8, 80, 6815746, 0, 750, '260006:0 260317:0'),
    (260317, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8515.9803, 527.8344, 98.4315, 3.5470, 8, 80, 6815746, 0, 750, '260316:0 260318:0'),
    (260318, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8553.8498, 511.5812, 99.1609, 2.5457, 8, 80, 6815746, 0, 750, '260317:0 260319:0'),
    (260319, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8586.2493, 533.5518, 103.5825, 3.8772, 8, 80, 6815746, 0, 750, '260318:0 260320:0'),
    (260320, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8620.6640, 502.4014, 103.6652, 3.4621, 8, 80, 6815746, 0, 750, '260319:0 260321:0'),
    (260321, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8659.1181, 489.6354, 101.5824, 3.6496, 8, 80, 6815746, 0, 750, '260320:0 260322:0'),
    (260322, 0, 1519, 1519, 'Capital connector: Dwarven District - Old Town', -8695.0185, 469.6490, 97.3134, 4.0732, 8, 80, 6815746, 0, 750, '260010:0 260321:0'),
    (260323, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8657.6439, 845.9553, 97.2690, 1.8521, 8, 80, 6815746, 0, 750, '260004:0 260324:0'),
    (260324, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8669.4426, 886.7907, 97.7110, 0.8012, 8, 80, 6815746, 0, 750, '260323:0 260325:0'),
    (260325, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8635.1110, 922.2217, 98.9956, 0.7854, 8, 80, 6815746, 0, 750, '260324:0 260326:0'),
    (260326, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8600.2071, 957.1258, 99.7151, 0.3202, 8, 80, 6815746, 0, 750, '260325:0 260327:0'),
    (260327, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8556.0406, 971.7729, 97.7390, 6.0888, 8, 80, 6815746, 0, 750, '260326:0 260328:0'),
    (260328, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8507.8642, 962.2908, 96.2829, 0.6074, 8, 80, 6815746, 0, 750, '260327:0 260329:0'),
    (260329, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8473.6123, 986.0988, 78.9375, 2.0845, 8, 80, 6815746, 0, 750, '260328:0 260330:0'),
    (260330, 0, 1519, 1519, 'Capital connector: Cathedral Square - Stormwind Harbor', -8492.1741, 1019.0000, 60.5210, 0.6109, 8, 80, 6815746, 0, 750, '260329:0 260331:0'),
    (260331, 0, 1519, 4411, 'Capital connector: Cathedral Square - Stormwind Harbor', -8453.5118, 1046.0734, 55.6303, 0.6910, 8, 80, 6815746, 0, 750, '260330:0 260332:0'),
    (260332, 0, 1519, 4411, 'Capital connector: Cathedral Square - Stormwind Harbor', -8418.4685, 1075.0549, 36.4022, 1.2658, 8, 80, 6815746, 0, 750, '260331:0 260333:0'),
    (260333, 0, 1519, 4411, 'Capital connector: Cathedral Square - Stormwind Harbor', -8405.3330, 1116.7737, 19.1608, 1.6570, 8, 80, 6815746, 0, 750, '260332:0 260334:0'),
    (260334, 0, 1519, 4411, 'Capital connector: Cathedral Square - Stormwind Harbor', -8409.5353, 1165.4025, 16.6900, 1.7776, 8, 80, 6815746, 0, 750, '260018:0 260333:0'),
    (260335, 1, 1637, 1637, 'Capital connector: The Drag - Cleft of Shadow', 1883.7570, -4423.2691, 13.0720, 2.5372, 8, 80, 6815748, 0, 750, '260082:0 260336:0'),
    (260336, 1, 1637, 1637, 'Capital connector: The Drag - Cleft of Shadow', 1844.4511, -4396.1268, 3.9651, 1.8543, 8, 80, 6815748, 0, 750, '260087:0 260335:0'),
    (260337, 1, 1637, 1637, 'Capital connector: Valley of Wisdom - The Drag', 1934.7575, -4355.5420, 23.5088, 4.6787, 8, 80, 6815748, 0, 750, '260080:0 260338:0'),
    (260338, 1, 1637, 1637, 'Capital connector: Valley of Wisdom - The Drag', 1933.2049, -4401.5939, 24.4775, 4.5612, 8, 80, 6815748, 0, 750, '260337:0 260339:0'),
    (260339, 1, 1637, 1637, 'Capital connector: Valley of Wisdom - The Drag', 1926.4399, -4446.0044, 24.9625, 3.7731, 8, 80, 6815748, 0, 750, '260082:0 260338:0'),
    (260340, 1, 1637, 1637, 'Capital connector: The Drag - Valley of Honor', 1907.1183, -4546.2323, 30.5622, 4.8053, 8, 80, 6815748, 0, 750, '260083:0 260341:0'),
    (260341, 1, 1637, 1637, 'Capital connector: The Drag - Valley of Honor', 1911.2696, -4590.8072, 34.5625, 4.7571, 8, 80, 6815748, 0, 750, '260340:0 260342:0'),
    (260342, 1, 1637, 1637, 'Capital connector: The Drag - Valley of Honor', 1913.0944, -4631.5931, 31.9376, 5.2191, 8, 80, 6815748, 0, 750, '260084:0 260341:0'),
    (260343, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1669.3225, -4336.9711, 33.7732, 0.5916, 8, 80, 6815748, 0, 750, '260073:0 260344:0'),
    (260344, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1674.1281, -4333.7423, 55.2154, 1.6759, 8, 80, 6815748, 0, 750, '260343:0 260345:0'),
    (260345, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1671.0807, -4304.8492, 58.2449, 1.5569, 8, 80, 6815748, 0, 750, '260344:0 260346:0'),
    (260346, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1671.7047, -4259.9284, 52.9457, 3.0852, 8, 80, 6815748, 0, 750, '260345:0 260347:0'),
    (260347, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1631.2686, -4257.6466, 50.4961, 2.5842, 8, 80, 6815748, 0, 750, '260346:0 260348:0'),
    (260348, 1, 1637, 1637, 'Capital connector: Bank approach - Valley of Spirits', 1593.0795, -4233.8430, 47.6498, 2.5902, 8, 80, 6815748, 0, 750, '260077:0 260347:0'),
    (260349, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1704.1302, -4395.8172, 33.5054, 5.4455, 8, 80, 6815748, 0, 750, '260074:0 260350:0'),
    (260350, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1733.6624, -4428.6128, 38.4264, 4.7573, 8, 80, 6815748, 0, 750, '260349:0 260351:0'),
    (260351, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1735.7248, -4474.5090, 33.4333, 5.3891, 8, 80, 6815748, 0, 750, '260350:0 260352:0'),
    (260352, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1764.6156, -4510.4789, 28.4517, 6.1201, 8, 80, 6815748, 0, 750, '260351:0 260353:0'),
    (260353, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1806.3773, -4517.3519, 24.7836, 0.0847, 8, 80, 6815748, 0, 750, '260352:0 260354:0'),
    (260354, 1, 1637, 1637, 'Capital connector: Bank approach - The Drag', 1852.7296, -4513.4183, 25.1749, 0.3161, 8, 80, 6815748, 0, 750, '260083:0 260353:0'),
    (260355, 0, 1519, 1519, 'Capital service: Inn - Innkeeper Allison', -8862.2998, 663.5904, 98.1151, 2.0694, 8, 80, 11010050, 7500, 13500, '260000:0'),
    (260356, 0, 1519, 1519, 'Capital service: Bank - Newton Burnside', -8924.9336, 618.1763, 100.5452, 3.5954, 8, 80, 11010050, 7500, 13500, '260002:0'),
    (260357, 0, 1519, 1519, 'Capital service: Trainer - Theridran', -8735.1270, 1086.1901, 93.0730, 2.2114, 8, 80, 11010050, 7500, 13500, '260016:0'),
    (260358, 0, 1537, 1537, 'Capital service: Inn - Innkeeper Firebrew', -4847.4297, -866.3977, 502.1852, 0.9425, 8, 80, 11010050, 7500, 13500, '260027:0'),
    (260359, 0, 1537, 1537, 'Capital service: Trainer - Dink', -4625.9780, -928.5627, 503.1575, 0.0175, 8, 80, 11010050, 7500, 13500, '260042:0'),
    (260360, 0, 1497, 1497, 'Capital service: Inn - Innkeeper Norman', 1630.0010, 233.4849, -42.5124, 5.2011, 8, 80, 11010052, 7500, 13500, '260047:0'),
    (260361, 0, 1497, 1497, 'Capital service: Bank - William Montague', 1585.6614, 235.6081, -51.7334, 0.6807, 8, 80, 11010052, 7500, 13500, '260045:0'),
    (260362, 0, 1497, 1497, 'Capital service: Trainer - Carolyn Ward', 1425.3191, 76.2374, -61.9095, 3.8572, 8, 80, 11010052, 7500, 13500, '260053:0'),
    (260363, 1, 1637, 1637, 'Capital service: Inn - Innkeeper Gryshka', 1627.0361, -4436.5605, 14.6152, 5.8992, 8, 80, 11010052, 7500, 13500, '260074:0'),
    (260364, 1, 1637, 1637, 'Capital service: Bank - Karus', 1616.3225, -4379.4321, 12.9626, 0.2967, 8, 80, 11010052, 7500, 13500, '260074:0'),
    (260365, 1, 1637, 1637, 'Capital service: Trainer - Mirket', 1830.9100, -4356.0249, -13.7702, 5.2360, 8, 80, 11010052, 7500, 13500, '260087:0'),
    (260366, 1, 1638, 1638, 'Capital service: Inn - Innkeeper Pala', -1290.5273, 44.5799, 129.6703, 3.7001, 8, 80, 11010052, 7500, 13500, '260093:0'),
    (260367, 1, 1638, 1638, 'Capital service: Bank - Chesmu', -1261.2306, 32.5868, 128.8290, 5.5327, 8, 80, 11010052, 7500, 13500, '260093:0'),
    (260368, 1, 1657, 1659, 'Capital service: Inn - Innkeeper Saelienne', 10123.3867, 2230.7798, 1328.7526, 5.3581, 8, 80, 11010050, 7500, 13500, '260114:0'),
    (260369, 1, 1657, 1657, 'Capital service: Trainer - Jandria', 9654.4297, 2525.8201, 1331.7730, 1.5708, 8, 80, 11010050, 7500, 13500, '260121:0'),
    (260370, 530, 3487, 3487, 'Capital service: Inn - Innkeeper Velandra', 9690.1943, -7373.3525, 12.2621, 2.1293, 8, 80, 11010052, 7500, 13500, '260139:0'),
    (260371, 530, 3487, 3487, 'Capital service: Trainer - Lotheolan', 9948.8525, -7072.1143, 47.9955, 3.0941, 8, 80, 11010052, 7500, 13500, '260146:0'),
    (260372, 530, 3557, 3557, 'Capital service: Bank - Jaela', -3920.3794, -11556.1104, -149.8610, 1.4462, 8, 80, 11010050, 7500, 13500, '260158:0'),
    (260373, 530, 3557, 3557, 'Capital service: Trainer - Sulaa', -3783.4839, -11417.2529, -137.6305, 1.0638, 8, 80, 11010050, 7500, 13500, '260160:0'),
    (260374, 530, 3703, 3703, 'Capital service: Inn - Innkeeper Haelthol', -2173.7039, 5404.6611, 51.5579, 3.5954, 60, 80, 11010048, 7500, 13500, '260185:0'),
    (260375, 530, 3703, 3703, 'Capital service: Bank - Gromden', -1734.8752, 5496.4419, -9.5124, 1.0647, 60, 80, 11010048, 7500, 13500, '260178:0'),
    (260376, 530, 3703, 3703, 'Capital service: Trainer - Iorioa', -1881.1663, 5378.7671, -12.1009, 4.3982, 60, 80, 11010048, 7500, 13500, '260165:0'),
    (260377, 571, 4395, 4560, 'Capital service: Inn - Ajay Green', 5767.9893, 708.7459, 618.8636, 2.4434, 68, 80, 11010048, 7500, 13500, '260199:0'),
    (260378, 571, 4395, 4395, 'Capital service: Trainer - Warcaster Fanoraithe', 5799.7222, 589.0270, 653.5137, 1.1170, 68, 80, 11010048, 7500, 13500, '260186:0');

UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260311:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260311:0'), IF(FIND_IN_SET('260355:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260355:0'))
WHERE `id` = 260000 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260356:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260356:0'))
WHERE `id` = 260002 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260315:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260315:0'))
WHERE `id` = 260003 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260300:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260300:0'), IF(FIND_IN_SET('260323:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260323:0'))
WHERE `id` = 260004 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260316:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260316:0'))
WHERE `id` = 260006 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260322:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260322:0'))
WHERE `id` = 260010 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260306:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260306:0'))
WHERE `id` = 260012 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260357:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260357:0'))
WHERE `id` = 260016 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260303:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260303:0'))
WHERE `id` = 260017 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260334:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260334:0'))
WHERE `id` = 260018 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260302:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260302:0'))
WHERE `id` = 260024 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260305:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260305:0'), IF(FIND_IN_SET('260310:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260310:0'))
WHERE `id` = 260026 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260358:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260358:0'))
WHERE `id` = 260027 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260359:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260359:0'))
WHERE `id` = 260042 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260361:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260361:0'))
WHERE `id` = 260045 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260360:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260360:0'))
WHERE `id` = 260047 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260362:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260362:0'))
WHERE `id` = 260053 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260343:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260343:0'))
WHERE `id` = 260073 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260349:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260349:0'), IF(FIND_IN_SET('260363:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260363:0'), IF(FIND_IN_SET('260364:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260364:0'))
WHERE `id` = 260074 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260348:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260348:0'))
WHERE `id` = 260077 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260337:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260337:0'))
WHERE `id` = 260080 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260335:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260335:0'), IF(FIND_IN_SET('260339:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260339:0'))
WHERE `id` = 260082 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260340:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260340:0'), IF(FIND_IN_SET('260354:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260354:0'))
WHERE `id` = 260083 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260342:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260342:0'))
WHERE `id` = 260084 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260336:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260336:0'), IF(FIND_IN_SET('260365:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260365:0'))
WHERE `id` = 260087 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260366:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260366:0'), IF(FIND_IN_SET('260367:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260367:0'))
WHERE `id` = 260093 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260368:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260368:0'))
WHERE `id` = 260114 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260369:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260369:0'))
WHERE `id` = 260121 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260370:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260370:0'))
WHERE `id` = 260139 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260371:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260371:0'))
WHERE `id` = 260146 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260372:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260372:0'))
WHERE `id` = 260158 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260373:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260373:0'))
WHERE `id` = 260160 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260376:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260376:0'))
WHERE `id` = 260165 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260375:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260375:0'))
WHERE `id` = 260178 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260374:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260374:0'))
WHERE `id` = 260185 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260378:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260378:0'))
WHERE `id` = 260186 AND (`flags` & 0x200000) <> 0;
UPDATE `creature_template_npcbot_wander_nodes`
SET `links` = CONCAT_WS(' ', NULLIF(TRIM(`links`), ''), IF(FIND_IN_SET('260377:0', REPLACE(COALESCE(`links`, ''), ' ', ',')), NULL, '260377:0'))
WHERE `id` = 260199 AND (`flags` & 0x200000) <> 0;

COMMIT;
