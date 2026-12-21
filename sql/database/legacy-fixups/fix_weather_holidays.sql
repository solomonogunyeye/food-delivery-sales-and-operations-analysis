-- Fix weather and holidays tables - drop unique constraints for staging
ALTER TABLE staging.weather DROP CONSTRAINT IF EXISTS idx_stg_weather_date;
ALTER TABLE staging.holidays DROP CONSTRAINT IF EXISTS idx_stg_holidays_date;

-- Recreate as regular indexes
CREATE INDEX IF NOT EXISTS idx_stg_weather_date ON staging.weather (date);
CREATE INDEX IF NOT EXISTS idx_stg_holidays_date ON staging.holidays (date);