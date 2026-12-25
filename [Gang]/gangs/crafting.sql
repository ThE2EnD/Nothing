-- Back up the database first. Run once on the existing gang schema.
ALTER TABLE `gangs_data`
  ADD COLUMN `craft` TEXT NULL DEFAULT NULL,
  ADD COLUMN `craft_access` INT NOT NULL DEFAULT 2;
