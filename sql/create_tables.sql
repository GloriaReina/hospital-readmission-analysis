CREATE DATABASE IF NOT EXISTS hospital_readmissions;
USE hospital_readmissions;

-- Drop child tables: respects foreign key dependencies
DROP TABLE IF EXISTS ENCOUNTER_DIAGNOSES;
DROP TABLE IF EXISTS ENCOUNTER_MEDS_LABS;
DROP TABLE IF EXISTS ENCOUNTERS;
DROP TABLE IF EXISTS DISCHARGE_DISPOSITIONS;
DROP TABLE IF EXISTS ADMISSION_TYPES;
DROP TABLE IF EXISTS ADMISSION_SOURCES;
DROP TABLE IF EXISTS PATIENTS;

CREATE TABLE PATIENTS (
    patient_nbr   INT NOT NULL, 
    gender        VARCHAR(20) NOT NULL,
    race          VARCHAR(50) NOT NULL,
    created_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_PATIENTS PRIMARY KEY (patient_nbr)
);

CREATE TABLE ADMISSION_SOURCES (
    admission_source_id INT NOT NULL,
    description         VARCHAR(150) NOT NULL,
    created_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_ADMISSION_SOURCES PRIMARY KEY (admission_source_id)
);

CREATE TABLE ADMISSION_TYPES (
    admission_type_id INT NOT NULL,
    description       VARCHAR(100) NOT NULL,
    created_date      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_ADMISSION_TYPES PRIMARY KEY (admission_type_id)
);

CREATE TABLE DISCHARGE_DISPOSITIONS (
    discharge_disposition_id INT NOT NULL,
    description              VARCHAR(200) NOT NULL,
    created_date             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_DISCHARGE_DISPOSITIONS PRIMARY KEY (discharge_disposition_id)
);

CREATE TABLE ENCOUNTERS (
    encounter_id             INT NOT NULL,
    patient_nbr              INT NOT NULL,
    admission_source_id      INT NOT NULL,
    admission_type_id        INT NOT NULL,
    discharge_disposition_id INT NOT NULL,
    age_group                VARCHAR(15) NOT NULL,
    number_diagnoses         INT NOT NULL,
    num_medications          INT NOT NULL,
    number_emergency         INT NOT NULL,
    number_inpatient         INT NOT NULL,
    number_outpatient        INT NOT NULL,
    num_procedures           INT NOT NULL,
    num_lab_procedures       INT NOT NULL,
    time_in_hospital         INT NOT NULL,
    readmitted_status        VARCHAR(10) NOT NULL,
    readmitted_30d_flag      TINYINT(1) NOT NULL,
    created_date             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_ENCOUNTERS PRIMARY KEY (encounter_id)
);

CREATE TABLE ENCOUNTER_MEDS_LABS (
    encounter_id            INT NOT NULL,
    a1c_result              VARCHAR(15) NOT NULL,
    max_glu_serum           VARCHAR(15) NOT NULL,
    insulin_regimen         VARCHAR(15) NOT NULL,
    diabetes_med_prescribed TINYINT(1) NOT NULL,
    med_changed             TINYINT(1) NOT NULL,
    created_date            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_ENCOUNTER_MEDS_LABS PRIMARY KEY (encounter_id)
);

CREATE TABLE ENCOUNTER_DIAGNOSES (
    encounter_id       INT NOT NULL,
    diagnosis_rank     TINYINT NOT NULL,
    icd9_code          VARCHAR(15) NOT NULL,
    diagnosis_category VARCHAR(50) NOT NULL,
    created_date       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_date      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT PK_ENCOUNTER_DIAGNOSES PRIMARY KEY (encounter_id, diagnosis_rank)
);

 -- ENCOUNTERS Foreign Keys (4 relationships to parent lookup/patient tables)
ALTER TABLE ENCOUNTERS
    ADD CONSTRAINT FK_ENCOUNTERS_PATIENT
        FOREIGN KEY (patient_nbr) REFERENCES PATIENTS (patient_nbr),
    ADD CONSTRAINT FK_ENCOUNTERS_ADMISSION_SOURCE
        FOREIGN KEY (admission_source_id) REFERENCES ADMISSION_SOURCES (admission_source_id),
    ADD CONSTRAINT FK_ENCOUNTERS_ADMISSION_TYPE
        FOREIGN KEY (admission_type_id) REFERENCES ADMISSION_TYPES (admission_type_id),
    ADD CONSTRAINT FK_ENCOUNTERS_DISCHARGE_DISPOSITION
        FOREIGN KEY (discharge_disposition_id) REFERENCES DISCHARGE_DISPOSITIONS (discharge_disposition_id);

-- ENCOUNTER_MEDS_LABS Foreign Key (1:1 mandatory child of ENCOUNTERS)
ALTER TABLE ENCOUNTER_MEDS_LABS
    ADD CONSTRAINT FK_MEDS_LABS_ENCOUNTER
        FOREIGN KEY (encounter_id) REFERENCES ENCOUNTERS (encounter_id)
        ON DELETE CASCADE;

-- ENCOUNTER_DIAGNOSES Foreign Key (1:M mandatory child of ENCOUNTERS)
ALTER TABLE ENCOUNTER_DIAGNOSES
    ADD CONSTRAINT FK_DIAGNOSES_ENCOUNTER
        FOREIGN KEY (encounter_id) REFERENCES ENCOUNTERS (encounter_id)
        ON DELETE CASCADE;   
        
-- Enforce only valid binary flags (0 or 1)
ALTER TABLE ENCOUNTERS
    ADD CONSTRAINT CHK_READMITTED_30D_FLAG
        CHECK (readmitted_30d_flag IN (0, 1));

ALTER TABLE ENCOUNTER_MEDS_LABS
    ADD CONSTRAINT CHK_DIABETES_MED_PRESCRIBED
        CHECK (diabetes_med_prescribed IN (0, 1)),
    ADD CONSTRAINT CHK_MED_CHANGED
        CHECK (med_changed IN (0, 1));

-- Enforce only valid diagnosis ranks (1 = Primary, 2 = Secondary, 3 = Additional)
ALTER TABLE ENCOUNTER_DIAGNOSES
    ADD CONSTRAINT CHK_DIAGNOSIS_RANK
        CHECK (diagnosis_rank IN (1, 2, 3)); 

-- Index the columns readmitted_30d_flag and diagnosis_category as will be used heavily for filtering data in analysis; Avoids full table scan row by row
CREATE INDEX IDX_ENCOUNTERS_READMIT_FLAG ON ENCOUNTERS (readmitted_30d_flag);
CREATE INDEX IDX_DIAGNOSES_CATEGORY ON ENCOUNTER_DIAGNOSES (diagnosis_category);


