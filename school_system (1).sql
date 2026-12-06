-- School Enrollment and Grading System
-- MySQL / MariaDB schema and demo data (Laravel-compatible)
-- Import with phpMyAdmin, or: mysql -u root < school_system.sql
--
-- TEST ACCOUNTS (passwords are stored as bcrypt hashes, never plain text)
--   Admin   : admin@school.ph    / Admin@123
--   Teacher : teacher@school.ph  / Teacher@123

CREATE DATABASE IF NOT EXISTS school_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE school_system;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS password_reset_tokens;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------
-- Authentication tables (same layout Laravel uses)
-- ---------------------------------------------------------------
CREATE TABLE users (
  id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name              VARCHAR(255) NOT NULL,
  email             VARCHAR(255) NOT NULL,
  email_verified_at TIMESTAMP NULL DEFAULT NULL,
  password          VARCHAR(255) NOT NULL,
  role              VARCHAR(255) NOT NULL DEFAULT 'teacher',   -- 'admin' or 'teacher'
  remember_token    VARCHAR(100) NULL DEFAULT NULL,
  created_at        TIMESTAMP NULL DEFAULT NULL,
  updated_at        TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY users_email_unique (email)
) ENGINE=InnoDB;

CREATE TABLE password_reset_tokens (
  email      VARCHAR(255) NOT NULL,
  token      VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (email)
) ENGINE=InnoDB;

CREATE TABLE sessions (
  id            VARCHAR(255) NOT NULL,
  user_id       BIGINT UNSIGNED NULL DEFAULT NULL,
  ip_address    VARCHAR(45) NULL DEFAULT NULL,
  user_agent    TEXT NULL,
  payload       LONGTEXT NOT NULL,
  last_activity INT NOT NULL,
  PRIMARY KEY (id),
  KEY sessions_user_id_index (user_id),
  KEY sessions_last_activity_index (last_activity)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------
-- System tables
-- ---------------------------------------------------------------
CREATE TABLE students (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(120) NOT NULL,
  level      VARCHAR(5)   NOT NULL,
  email      VARCHAR(150) NOT NULL,
  created_at TIMESTAMP NULL DEFAULT NULL,
  updated_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY students_email_unique (email)
) ENGINE=InnoDB;

CREATE TABLE subjects (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code       VARCHAR(20)  NOT NULL,
  name       VARCHAR(120) NOT NULL,
  teacher    VARCHAR(120) NOT NULL,
  created_at TIMESTAMP NULL DEFAULT NULL,
  updated_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY subjects_code_unique (code)
) ENGINE=InnoDB;

CREATE TABLE enrollments (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id BIGINT UNSIGNED NOT NULL,
  subject_id BIGINT UNSIGNED NOT NULL,
  section    VARCHAR(50)  NOT NULL,
  status     ENUM('Pending','Enrolled','Dropped') NOT NULL DEFAULT 'Pending',
  q1 DECIMAL(5,1) NULL,
  q2 DECIMAL(5,1) NULL,
  q3 DECIMAL(5,1) NULL,
  q4 DECIMAL(5,1) NULL,
  created_at TIMESTAMP NULL DEFAULT NULL,
  updated_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY enrollments_student_id_subject_id_unique (student_id, subject_id),
  CONSTRAINT enrollments_student_id_foreign FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  CONSTRAINT enrollments_subject_id_foreign FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------
-- Demo data
-- ---------------------------------------------------------------
INSERT INTO users (name, email, password, role, created_at, updated_at) VALUES
  ('Administrator',  'admin@school.ph',   '$2y$10$gN243.5D2ZbtiSiL0mW/9u5dU6rjTofbcECLX.wE6/0LnT7iWTCM2', 'admin',   NOW(), NOW()),
  ('Teacher Account','teacher@school.ph', '$2y$10$OtiGRbqM61GYrbYN/JpUoeTm4TRaWjx6koN/efq8ehbed5Mq2MeDW', 'teacher', NOW(), NOW());

INSERT INTO students (name, level, email, created_at, updated_at) VALUES
  ('Maria Santos',   '10', 'maria@school.ph', NOW(), NOW()),
  ('Juan dela Cruz', '10', 'juan@school.ph',  NOW(), NOW()),
  ('Ana Reyes',      '9',  'ana@school.ph',   NOW(), NOW());

INSERT INTO subjects (code, name, teacher, created_at, updated_at) VALUES
  ('MATH10', 'Mathematics 10', 'Mr. Garcia', NOW(), NOW()),
  ('SCI10',  'Science 10',     'Ms. Lopez',   NOW(), NOW()),
  ('ENG10',  'English 10',     'Mrs. Tan',    NOW(), NOW());

INSERT INTO enrollments (student_id, subject_id, section, status, q1, q2, q3, q4, created_at, updated_at) VALUES
  (1, 1, '10-Rizal',    'Enrolled', 92, 90, 94,   91,   NOW(), NOW()),
  (1, 2, '10-Rizal',    'Enrolled', 88, 85, 90,   87,   NOW(), NOW()),
  (2, 1, '10-Rizal',    'Enrolled', 72, 70, 74,   73,   NOW(), NOW()),
  (2, 3, '10-Rizal',    'Enrolled', 80, 78, NULL, NULL, NOW(), NOW()),
  (3, 3, '9-Bonifacio', 'Pending',  NULL, NULL, NULL, NULL, NOW(), NOW());
