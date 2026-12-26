-- ============================================================================
-- File:        01_create_database.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Creates the business_sales_db database with UTF-8 support
--              and selects it as the active schema for subsequent scripts.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

DROP DATABASE IF EXISTS business_sales_db;

CREATE DATABASE business_sales_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE business_sales_db;
