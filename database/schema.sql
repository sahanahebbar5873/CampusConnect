-- =========================================
-- CAMPUSCONNECT - DATABASE (safe to re-run)
-- =========================================

-- Uncomment ONLY if you want to wipe everything and start over:
-- DROP DATABASE IF EXISTS campus_events;

CREATE DATABASE IF NOT EXISTS campus_events;
USE campus_events;


-- 1. STUDENTS
CREATE TABLE IF NOT EXISTS students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    department VARCHAR(100),
    year_of_study TINYINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- 2. FACULTY / ORGANIZERS
CREATE TABLE IF NOT EXISTS organizers (
    organizer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    department VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- 3. ADMINISTRATORS
CREATE TABLE IF NOT EXISTS admins (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- 4. VENUES
CREATE TABLE IF NOT EXISTS venues (
    venue_id INT AUTO_INCREMENT PRIMARY KEY,
    venue_name VARCHAR(180) NOT NULL UNIQUE,
    location VARCHAR(255),
    capacity INT DEFAULT 100,
    map_url VARCHAR(500),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- 5. EVENTS
CREATE TABLE IF NOT EXISTS events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(80) NOT NULL,
    event_date DATE NOT NULL,
    event_time TIME NOT NULL,
    venue VARCHAR(180) NOT NULL,
    capacity INT NOT NULL DEFAULT 100,
    fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    registration_deadline DATETIME NULL,
    rules TEXT NULL,
    latitude DECIMAL(10,7) NULL,
    longitude DECIMAL(10,7) NULL,

    status ENUM('pending', 'approved', 'rejected', 'completed')
        NOT NULL DEFAULT 'pending',

    organizer_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_events_status_date (status, event_date),

    CONSTRAINT fk_event_organizer
        FOREIGN KEY (organizer_id)
        REFERENCES organizers(organizer_id)
        ON DELETE CASCADE
);


-- 6. EVENT REGISTRATIONS
CREATE TABLE IF NOT EXISTS registrations (
    registration_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    event_id INT NOT NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    status ENUM('registered', 'cancelled', 'attended')
        NOT NULL DEFAULT 'registered',

    UNIQUE KEY uq_student_event (student_id, event_id),

    CONSTRAINT fk_reg_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_reg_event
        FOREIGN KEY (event_id)
        REFERENCES events(event_id)
        ON DELETE CASCADE
);


-- 7. FEEDBACK
-- (CHECK is enforced on MySQL 8.0.16+; older versions ignore it)
CREATE TABLE IF NOT EXISTS feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    event_id INT NOT NULL,
    rating TINYINT NOT NULL,
    comments TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_feedback_student_event (student_id, event_id),

    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT fk_feedback_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_feedback_event
        FOREIGN KEY (event_id)
        REFERENCES events(event_id)
        ON DELETE CASCADE
);


-- 8. PAYMENTS (demo payments for events that have a fee)
CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL DEFAULT 'Demo',
    payment_status ENUM('pending','paid','failed','refunded')
        NOT NULL DEFAULT 'paid',
    transaction_ref VARCHAR(100),
    paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_payments_registration (registration_id),
    CONSTRAINT fk_payment_registration
        FOREIGN KEY (registration_id)
        REFERENCES registrations(registration_id)
        ON DELETE CASCADE
);


-- 9. SUBJECTS (for internal results)
-- Students are matched to a subject by department + year_of_study.
CREATE TABLE IF NOT EXISTS subjects (
    subject_id INT AUTO_INCREMENT PRIMARY KEY,
    subject_code VARCHAR(20) NOT NULL UNIQUE,
    subject_name VARCHAR(150) NOT NULL,
    department VARCHAR(100) NOT NULL,
    year_of_study TINYINT NOT NULL,
    ia_max TINYINT NOT NULL DEFAULT 20,
    assignment_max TINYINT NOT NULL DEFAULT 10,
    faculty_id INT NULL,
    results_published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_subject_faculty
        FOREIGN KEY (faculty_id)
        REFERENCES organizers(organizer_id)
        ON DELETE SET NULL
);


-- 10. INTERNAL MARKS (IA 1, IA 2 and assignment per student per subject)
CREATE TABLE IF NOT EXISTS internal_marks (
    mark_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    ia1 DECIMAL(5,2) NULL,
    ia2 DECIMAL(5,2) NULL,
    assignment DECIMAL(5,2) NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_student_subject (student_id, subject_id),
    CONSTRAINT fk_marks_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_marks_subject
        FOREIGN KEY (subject_id)
        REFERENCES subjects(subject_id)
        ON DELETE CASCADE
);


-- =========================================
-- SAMPLE VENUES (INSERT IGNORE skips duplicates on re-run)
-- =========================================
INSERT IGNORE INTO venues (venue_name, location, capacity, is_active) VALUES
('Main Auditorium',  'Block A',        800,  1),
('Seminar Hall',     'Block B',        200,  1),
('Open Air Theatre', 'Campus Centre',  500,  1),
('Computer Lab 1',   'Block C',        100,  1),
('Sports Ground',    'North Campus',  1000,  1);


-- =========================================
-- ADMIN ACCOUNT (replace the hash first, then uncomment)
-- Generate the hash in your backend folder:
-- node -e "console.log(require('bcryptjs').hashSync('YourStrongPassword', 10))"
-- =========================================
-- INSERT INTO admins (name, email, password_hash)
-- VALUES ('Admin', 'admin@college.edu', 'PASTE_HASH_HERE');


-- =========================================
-- VERIFY
-- =========================================
SHOW TABLES;
SELECT venue_id, venue_name, location, capacity, is_active FROM venues;
