-- Schema for Hospital Management System

CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'PATIENT'
);

CREATE TABLE IF NOT EXISTS patients (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    dob VARCHAR(50),
    marital_status VARCHAR(50),
    state VARCHAR(100),
    district VARCHAR(100),
    pincode VARCHAR(10),
    gender VARCHAR(20),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS appointments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(255),
    email VARCHAR(255),
    phone_number VARCHAR(20),
    doctor VARCHAR(255),
    date VARCHAR(50),
    time VARCHAR(50),
    description TEXT,
    patient_id BIGINT,
    FOREIGN KEY (patient_id) REFERENCES patients(id)
);
