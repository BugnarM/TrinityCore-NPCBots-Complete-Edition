CREATE TABLE IF NOT EXISTS `npcbot_city_raid_diagnostics` (
    `run_id` BIGINT UNSIGNED NOT NULL,
    `supporting_players` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`run_id`),
    CONSTRAINT `fk_city_raid_diagnostics_run` FOREIGN KEY (`run_id`)
        REFERENCES `npcbot_city_raid_history` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `npcbot_city_raid_stage_history` (
    `run_id` BIGINT UNSIGNED NOT NULL,
    `waypoint` TINYINT UNSIGNED NOT NULL,
    `first_arrival_ms` INT UNSIGNED NULL,
    `attacker_deaths` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`run_id`, `waypoint`),
    CONSTRAINT `fk_city_raid_stage_diagnostics` FOREIGN KEY (`run_id`)
        REFERENCES `npcbot_city_raid_diagnostics` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
