-- •	Create a schema named healthcare, set it as the default schema, and create tables using diabetic_data.csv 
CREATE DATABASE diabetic_data;
USE diabetic_data;

-- Use Table Wizard or the following:

CREATE TABLE diabetic_data_clean (
    encounter_id VARCHAR(50) PRIMARY KEY,
    patient_nbr VARCHAR(50),
    race VARCHAR(50),
    gender VARCHAR(20),
    age VARCHAR(20),
    weight VARCHAR(20),
    admission_type_id VARCHAR(50),
    discharge_disposition_id VARCHAR(50),
    admission_source_id VARCHAR(50),
    time_in_hospital INT,
    payer_code VARCHAR(20),
    medical_specialty VARCHAR(100),
    num_lab_procedures INT,
    num_procedures INT,
    num_medications INT,
    number_outpatient INT,
    number_emergency INT,
    number_inpatient INT,
    diag_1 VARCHAR(20),
    diag_2 VARCHAR(20),
    diag_3 VARCHAR(20),
    number_diagnoses INT,
    max_glu_serum VARCHAR(20),
    A1Cresult VARCHAR(20),
    insulin VARCHAR(20),
    `change` VARCHAR(10),
    diabetesMed VARCHAR(10),
    readmitted VARCHAR(10)
);

LOAD DATA INFILE 'diabetic_data_clean.csv' INTO TABLE diabetic_data_clean
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

-- •	Calculate the total number of patient encounters in the healthcare dataset
SELECT COUNT(*)
FROM diabetic_data_clean;
-- 101766

-- •	Identify the top 10 most frequent diagnoses in the dataset

SELECT diagnoses, COUNT(*) AS frequency
FROM (
    SELECT diag_1 AS diagnoses FROM diabetic_data_clean
    UNION ALL
    SELECT diag_2 FROM diabetic_data_clean
    UNION ALL
    SELECT diag_3 FROM diabetic_data_clean
) AS combined
GROUP BY diagnoses
ORDER BY frequency DESC
LIMIT 10;
	-- o	428 – Heart Failure
	-- o	250 - Diabetes
	-- o	276 - Hyperosmolality and/or hypernatremia
	-- o	414 - Other forms of chronic ischemic heart disease
	-- o	401 - Hypertensive disease
	-- o	427 - Cardiac dysrhythmias
	-- o	599 - Other disorders of urethra and urinary tract
	-- o	496 - Chronic airway obstruction 
	-- o	403 - Hypertensive renal disease
	-- o	486 - Pneumonia


-- •	Calculate the average length of hospital stay for each admission type
SELECT `admission_type_id`,
	AVG(`time_in_hospital`) AS avg_length_of_stay
FROM diabetic_data_clean
GROUP BY `admission_type_id`
ORDER BY avg_length_of_stay DESC;

-- •	Determine the number of readmitted patients and the percentage of total encounters that they represent

SELECT 
    COUNT(CASE WHEN readmitted IN ('<30', '>30') THEN 1 END) AS total_readmitted,
    COUNT(*) AS total_encounters,
    ROUND(
        100.0 * COUNT(CASE WHEN readmitted IN ('<30', '>30') THEN 1 END) / COUNT(*),
        2
    ) AS percentage_readmitted
FROM diabetic_data_clean;

-- •	Identify the age distribution of patients
SELECT age,
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS percentage
FROM diabetic_data_clean
GROUP BY age
ORDER BY age;

-- •	Identify the most common procedures performed during patient encounters
-- There is no data that indicates what procedures were performed during admissions, so I am using specialty instead
SELECT medical_specialty, COUNT(*) AS specialty_count
FROM diabetic_data_clean
WHERE medical_specialty IS NOT NULL
  AND medical_specialty != 'N/A'
GROUP BY medical_specialty
ORDER BY specialty_count DESC
LIMIT 1;

-- •	Calculate the average number of medications prescribed for patients in each age group
SELECT age,
    AVG(num_medications) AS avg_medications
FROM diabetic_data_clean
GROUP BY age;

-- •	Identify the distribution of readmission rates across different payer codes
SELECT
    payer_code,
    readmitted,
    COUNT(*) AS patient_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY payer_code),
        2
    ) AS pct_within_payer
FROM diabetic_data_clean
GROUP BY payer_code, readmitted
ORDER BY payer_code, readmitted;


