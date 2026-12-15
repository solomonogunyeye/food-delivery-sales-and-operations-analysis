-- =============================================================================
-- Database Creation Script
-- =============================================================================
-- This script creates the food_delivery_analytics database and schemas.
-- Run as postgres superuser.
-- =============================================================================

-- Create database (run separately if not exists)
-- CREATE DATABASE food_delivery_analytics
--     WITH OWNER = postgres
--     ENCODING = 'UTF8'
--     LOCALE_PROVIDER = 'libc'
--     LOCALE = 'English_United States.1252'
--     TABLESPACE = pg_default
--     CONNECTION LIMIT = -1;

-- Connect to the database
\c food_delivery_analytics;

-- Create schemas
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS audit;

-- Grant usage on schemas
GRANT USAGE ON SCHEMA staging TO postgres;
GRANT USAGE ON SCHEMA core TO postgres;
GRANT USAGE ON SCHEMA analytics TO postgres;
GRANT USAGE ON SCHEMA audit TO postgres;

-- Set default search path
ALTER DATABASE food_delivery_analytics SET search_path = core, staging, analytics, audit, public;

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Verify
SELECT schema_name FROM information_schema.schemata 
WHERE schema_name IN ('staging', 'core', 'analytics', 'audit')
ORDER BY schema_name;