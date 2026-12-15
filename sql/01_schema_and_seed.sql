PRAGMA foreign_keys = ON;

CREATE TABLE Departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    specialty TEXT NOT NULL,
    region TEXT NOT NULL
);

CREATE TABLE Providers (
    provider_id INTEGER PRIMARY KEY,
    provider_name TEXT NOT NULL,
    credentials TEXT NOT NULL,
    dept_id INTEGER NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

CREATE TABLE Patients (
    patient_id INTEGER PRIMARY KEY,
    mrn TEXT UNIQUE NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    dob DATE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('ACTIVE', 'INACTIVE', 'DECEASED', 'TEST_PATIENT')),
    pcp_id INTEGER,
    phone_preferred TEXT,
    FOREIGN KEY (pcp_id) REFERENCES Providers(provider_id)
);

CREATE TABLE Diagnoses (
    diagnosis_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    icd10_code TEXT NOT NULL,
    description TEXT NOT NULL,
    onset_date DATE NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Appointments (
    appt_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    provider_id INTEGER NOT NULL,
    dept_id INTEGER NOT NULL,
    appt_date DATE NOT NULL,
    visit_type TEXT NOT NULL,
    appt_status TEXT NOT NULL CHECK (appt_status IN ('COMPLETED', 'SCHEDULED', 'NO_SHOW', 'CANCELED')),
    cancel_lead_hours INTEGER,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (provider_id) REFERENCES Providers(provider_id),
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

CREATE TABLE Clinical_Metrics (
    metric_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    metric_type TEXT NOT NULL CHECK (metric_type IN ('HBA1C', 'BP_SYSTOLIC', 'BP_DIASTOLIC')),
    metric_value REAL NOT NULL,
    recorded_date DATE NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Departments VALUES
(101, 'Aurora North Family Medicine', 'Primary Care', 'Metro East'),
(102, 'Lakewood Internal Medicine', 'Primary Care', 'Metro West');

INSERT INTO Providers VALUES
(201, 'Patel, Anita', 'MD', 101),
(202, 'Gomez, Carlos', 'DO', 101),
(203, 'Chen, Evelyn', 'NP', 102);

INSERT INTO Patients VALUES
(1, 'MRN100451', 'Marcus', 'Vance', '1968-04-12', 'ACTIVE', 201, '303-555-0142'),
(2, 'MRN100452', 'Elena', 'Rostova', '1975-09-23', 'ACTIVE', 201, '303-555-0188'),
(3, 'MRN100453', 'David', 'Kowalski', '1959-11-02', 'ACTIVE', 202, '720-555-0191'),
(4, 'MRN100454', 'Sarah', 'Jenkins', '1982-02-17', 'ACTIVE', 203, '303-555-0119'),
(5, 'MRN999999', 'Test', 'Patient', '1990-01-01', 'TEST_PATIENT', 201, '000-000-0000');

INSERT INTO Diagnoses VALUES
(1, 1, 'E11.9', 'Type 2 diabetes mellitus without complications', '2021-03-10', 1),
(2, 1, 'I10', 'Essential (primary) hypertension', '2020-06-15', 1),
(3, 2, 'I10', 'Essential (primary) hypertension', '2022-08-01', 1),
(4, 3, 'E11.9', 'Type 2 diabetes mellitus without complications', '2019-11-20', 1),
(5, 4, 'I10', 'Essential (primary) hypertension', '2023-01-12', 1),
(6, 5, 'E11.9', 'Type 2 diabetes mellitus without complications', '2025-01-01', 1);

INSERT INTO Appointments VALUES
(1001, 1, 201, 101, '2026-10-14', 'OFFICE_VISIT', 'NO_SHOW', NULL),
(1002, 1, 201, 101, '2026-11-20', 'OFFICE_VISIT', 'NO_SHOW', NULL),
(1003, 2, 201, 101, '2026-11-05', 'OFFICE_VISIT', 'COMPLETED', NULL),
(1004, 2, 201, 101, '2027-01-10', 'FOLLOW_UP', 'SCHEDULED', NULL),
(1005, 3, 202, 101, '2026-12-01', 'OFFICE_VISIT', 'CANCELED', 48),
(1006, 4, 203, 102, '2026-11-12', 'OFFICE_VISIT', 'NO_SHOW', NULL);

INSERT INTO Clinical_Metrics VALUES
(501, 1, 'HBA1C', 9.2, '2026-05-10'),
(502, 1, 'BP_SYSTOLIC', 148, '2026-09-01'),
(503, 2, 'BP_SYSTOLIC', 146, '2026-11-05'),
(504, 3, 'HBA1C', 6.8, '2026-10-15'),
(505, 4, 'BP_SYSTOLIC', 152, '2026-10-20');
