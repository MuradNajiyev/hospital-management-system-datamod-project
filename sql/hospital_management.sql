CREATE TABLE departments (
    dep_code NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    floor_number NUMBER NOT NULL,
    phone varchar(20) NOT NULL
);

CREATE TABLE doctors (
    license_number NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    specialty VARCHAR2(50) NOT NULL,
    doc_number varchar(20) UNIQUE NOT NULL,
    email VARCHAR2(50) UNIQUE,
    working_hours varchar(20),
    dep_code NUMBER NOT NULL REFERENCES departments(dep_code)
);

create table patients(
    national_ID number PRIMARY KEY,
    name varchar2(50) NOT NULL,
    surname varchar2(50) NOT NULL,
    birth_date date NOT NULL,
    gender varchar2(50) CHECK (gender = 'Male' or gender = 'Female'),
    phone varchar(20) UNIQUE NOT NULL,
    adress varchar2(50) ,
    blood_type varchar2(50) CHECK (blood_type in('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'))  NOT NULL,
    emergency_contact varchar(20) UNIQUE NOT NULL
);

create table appointments(
    appointment_id number PRIMARY KEY,
    national_id number NOT NULL references patients(national_id),
    license_number number NOT NULL references doctors(license_number),
    appointment_date date NOT NULL,
    appointment_status varchar2(20) NOT NULL CHECK(appointment_status in('Scheduled','Cancelled','Completed')),
    complaint_note varchar2(50)
);



CREATE TABLE examinations (
    examination_record_id NUMBER PRIMARY KEY,
    examination_diagnosis VARCHAR2(50),
    treatment_plan VARCHAR2(50),
    examination_date DATE,
    examination_fee NUMBER,
    appointment_id NUMBER NOT NULL UNIQUE REFERENCES appointments(appointment_id)
);

CREATE TABLE Medications (
    medication_barcode NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    dosage NUMBER,
    instructions VARCHAR2(50)
);


CREATE TABLE Prescriptions (
    prescription_id NUMBER PRIMARY KEY,
    examination_record_id NUMBER NOT NULL UNIQUE REFERENCES examinations(examination_record_id)
);


CREATE TABLE Pres_Med (
    prescription_id NUMBER NOT NULL REFERENCES Prescriptions(prescription_id),
    medication_barcode NUMBER NOT NULL REFERENCES Medications(medication_barcode)
);



INSERT INTO departments VALUES (1, 'Cardiology', 2, '0125551001');
INSERT INTO departments VALUES (2, 'Neurology', 3, '0125551002');
INSERT INTO departments VALUES (3, 'Pediatrics', 1, '0125551003');
INSERT INTO departments VALUES (4, 'Orthopedics', 4, '0125551004');
INSERT INTO departments VALUES (5, 'Dermatology', 5, '0125551005');


INSERT INTO doctors VALUES (101, 'Ali', 'Hasanov', 'Cardiologist', '0501111111', 'ali@hospital.com', '09:00-17:00', 1);
INSERT INTO doctors VALUES (102, 'Leyla', 'Aliyeva', 'Neurologist', '0502222222', 'leyla@hospital.com', '08:00-16:00', 2);
INSERT INTO doctors VALUES (103, 'Kamran', 'Mammadov', 'Pediatrician', '0503333333', 'kamran@hospital.com', '10:00-18:00', 3);
INSERT INTO doctors VALUES (104, 'Nigar', 'Quliyeva', 'Orthopedic', '0504444444', 'nigar@hospital.com', '09:00-17:00', 4);
INSERT INTO doctors VALUES (105, 'Rauf', 'Ismayilov', 'Dermatologist', '0505555555', 'rauf@hospital.com', '08:30-16:30', 5);


INSERT INTO patients VALUES (1001, 'Murad', 'Neciyev', DATE '2006-03-15', 'Male', '0551111111', 'Baku', 'A+', '0701111111');
INSERT INTO patients VALUES (1002, 'Aysel', 'Aliyeva', DATE '1999-08-21', 'Female', '0552222222', 'Sumqayit', 'O+', '0702222222');
INSERT INTO patients VALUES (1003, 'Elvin', 'Hasanov', DATE '2001-11-10', 'Male', '0553333333', 'Ganja', 'B+', '0703333333');
INSERT INTO patients VALUES (1004, 'Nermin', 'Mammadova', DATE '1998-01-05', 'Female', '0554444444', 'Shaki', 'AB-', '0704444444');
INSERT INTO patients VALUES (1005, 'Tural', 'Qasimov', DATE '2003-06-18', 'Male', '0555555555', 'Lankaran', 'O-', '0705555555');


INSERT INTO appointments VALUES (1, 1001, 101, DATE '2026-07-25', 'Scheduled', 'Chest pain');
INSERT INTO appointments VALUES (2, 1002, 102, DATE '2026-07-26', 'Completed', 'Headache');
INSERT INTO appointments VALUES (3, 1003, 103, DATE '2026-07-27', 'Scheduled', 'Fever');
INSERT INTO appointments VALUES (4, 1004, 104, DATE '2026-07-28', 'Cancelled', 'Leg pain');
INSERT INTO appointments VALUES (5, 1005, 105, DATE '2026-07-29', 'Completed', 'Skin rash');


INSERT INTO examinations VALUES (201, 'Hypertension', 'Medication', DATE '2026-07-25', 80, 1);
INSERT INTO examinations VALUES (202, 'Migraine', 'Painkillers', DATE '2026-07-26', 60, 2);
INSERT INTO examinations VALUES (203, 'Flu', 'Rest', DATE '2026-07-27', 40, 3);
INSERT INTO examinations VALUES (204, 'Fracture', 'Cast', DATE '2026-07-28', 120, 4);
INSERT INTO examinations VALUES (205, 'Allergy', 'Antihistamines', DATE '2026-07-29', 70, 5);


INSERT INTO medications VALUES (5001, 'Paracetamol', 500, 'Twice daily');
INSERT INTO medications VALUES (5002, 'Ibuprofen', 400, 'After meals');
INSERT INTO medications VALUES (5003, 'Amoxicillin', 250, 'Three times daily');
INSERT INTO medications VALUES (5004, 'Cetirizine', 10, 'Once daily');
INSERT INTO medications VALUES (5005, 'Vitamin C', 1000, 'Once daily');


INSERT INTO prescriptions VALUES (301, 201);
INSERT INTO prescriptions VALUES (302, 202);
INSERT INTO prescriptions VALUES (303, 203);
INSERT INTO prescriptions VALUES (304, 204);
INSERT INTO prescriptions VALUES (305, 205);


INSERT INTO pres_med VALUES (301, 5001);
INSERT INTO pres_med VALUES (302, 5002);
INSERT INTO pres_med VALUES (303, 5003);
INSERT INTO pres_med VALUES (304, 5004);
INSERT INTO pres_med VALUES (305, 5005);

create index doc_name 
on doctors(name);

create index pat_surname 
on patients(surname);

create index dep_name 
on departments(name);


