-- =====================================================================
-- Movie Recommendation Database System
-- File: 01_create_database.sql
-- Purpose: Create and select the working database
-- Engine: MySQL 8.0+
-- =====================================================================

DROP DATABASE IF EXISTS movie_recommendation_db;

CREATE DATABASE movie_recommendation_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE movie_recommendation_db;

-- Recommended session settings for consistent behaviour during setup
SET NAMES utf8mb4;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_DATE,NO_ZERO_IN_DATE,ERROR_FOR_DIVISION_BY_ZERO';
SET FOREIGN_KEY_CHECKS = 1;
