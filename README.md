# Xəstəxana İdarəetmə Sistemi (HMS) — Məlumat Bazasının Layihələndirilməsi

Oracle SQL platformasında işlənib hazırlanmış, konseptual, loqik və fiziki məlumat modellərini əhatə edən tam xəstəxana idarəetmə sistemi məlumat bazası layihəsi.

---

## 📁 Fayl Strukturu

```text
hospital-management-system/
│
├── docs/
│   └── hospital_management_scenario.pdf   # Layihə tapşırığı və biznes qaydaları
├── sql/
│   └── hospital_management.sql            # DDL, məhdudiyyətlər, test məlumatları və indekslər
├── diagram/
│   └── hospital_management.pdd            # Məlumat bazası dizayn faylı
└── screenshots/
    ├── erd.png                            # Əsas ERD diaqramı
    └── erd_2.png                          # Əlavə / Ətraflı ERD görüntüsü

```

---

## 🎯 Biznes Qaydaları və Ssenari

1. **Xəstələr (Patients):** Hər bir xəstə şəxsiyyət vəsiqəsinin nömrəsi (`national_id`), ad, soyad, doğum tarixi, cins, telefon, yaşayış ünvanı, qan qrupu və təcili əlaqə nömrəsi məlumatlarına malikdir.
2. **Şöbələr (Departments):** Hər bir şöbə unikal kod (`dep_code`), ad, yerləşdiyi mərtəbə nömrəsi və daxili telefon nömrəsinə sahibdir. Bir şöbədə çoxlu həkim çalışa bilər.
3. **Həkimlər (Doctors):** Hər bir həkim lisenziya nömrəsi, ad, soyad, ixtisas, əlaqə nömrəsi, e-poçt ünvanı və iş saatları ilə qeydiyyata alınır. Hər bir həkim yalnız **bir** şöbədə çalışır.
4. **Qəbullar (Appointments):** Həkim və xəstə arasında müəyyən olunmuş tarix və vaxtda baş tutur. Qəbulun statusu (`Scheduled`, `Completed`, `Cancelled`) və xəstənin ilkin şikayət qeydi saxlanılır.
5. **Müayinələr (Examinations):** Qəbul tamamlandıqdan sonra müayinə qeydi ($1:1$ əlaqə) yaradılır. Müayinə diaqnoz, müalicə planı, tarix və ödəniş məbləğini əhatə edir.
6. **Reseptlər və Dərmanlar (Prescriptions & Medications):** Hər dərman barkod nömrəsi, ad, doza və istifadə təlimatına malikdir. Müayinə nəticəsində resept yazılır. Bir reseptə çoxlu dərman daxil edilə bilər və bir dərman bir neçə reseptdə yer ala bilər (**`pres_med` keçid cədvəli vasitəsilə $N:M$ əlaqəsi**).

---

## 📐 Konseptual Model (ERD)

### Əlaqələr və Kardinalıqlar

* **Departments ➔ Doctors:** $1 : N$ (Bir şöbədə çoxlu həkim çalışır)
* **Patients ➔ Appointments:** $1 : N$ (Bir xəstənin çoxlu qəbulu ola bilər)
* **Doctors ➔ Appointments:** $1 : N$ (Bir həkim çoxlu xəstə qəbul edə bilər)
* **Appointments ➔ Examinations:** $1 : 1$ (Hər qəbula unikal bir müayinə qeydi uyğun gəlir)
* **Examinations ➔ Prescriptions:** $1 : 1$ (Hər müayinəyə unikal bir resept yazılır)
* **Prescriptions 🔁 Medications:** $N : M$ (`pres_med` cədvəli vasitəsilə idarə olunur)

---

## 🗄️ Loqik Məlumat Modeli və Sxem

| Cədvəl Adı | Sütun (Attribute) | Məlumat Tipi | Məhdudiyyətlər (Constraints) | Təsvir |
| --- | --- | --- | --- | --- |
| **`departments`** | `dep_code` | `NUMBER` | **PK** | Şöbə Kodu |
|  | `name` | `VARCHAR2(50)` | `NOT NULL` | Şöbə Adı |
|  | `floor_number` | `NUMBER` | `NOT NULL` | Mərtəbə Nömrəsi |
|  | `phone` | `VARCHAR2(20)` | `NOT NULL` | Əlaqə Nömrəsi |
| **`doctors`** | `license_number` | `NUMBER` | **PK** | Lisenziya Nömrəsi |
|  | `name`, `surname` | `VARCHAR2(50)` | `NOT NULL` | Ad, Soyad |
|  | `specialty` | `VARCHAR2(50)` | `NOT NULL` | İxtisas |
|  | `doc_number` | `VARCHAR2(20)` | `UNIQUE`, `NOT NULL` | Mobil Nömrə |
|  | `email` | `VARCHAR2(50)` | `UNIQUE` | E-poçt Ünvanı |
|  | `working_hours` | `VARCHAR2(20)` | — | İş Saatları |
|  | `dep_code` | `NUMBER` | **FK** (`departments`) | Əlaqəli Şöbə Kodu |
| **`patients`** | `national_id` | `NUMBER` | **PK** | FİN / Ş.V. Nömrəsi |
|  | `name`, `surname` | `VARCHAR2(50)` | `NOT NULL` | Ad, Soyad |
|  | `birth_date` | `DATE` | `NOT NULL` | Doğum Tarixi |
|  | `gender` | `VARCHAR2(50)` | `CHECK ('Male', 'Female')` | Cins |
|  | `phone` | `VARCHAR2(20)` | `UNIQUE`, `NOT NULL` | Mobil Nömrə |
|  | `adress` | `VARCHAR2(50)` | — | Yaşayış Ünvanı |
|  | `blood_type` | `VARCHAR2(50)` | `CHECK ('A+', 'A-', ...)` | Qan Qrupu |
|  | `emergency_contact` | `VARCHAR2(20)` | `UNIQUE`, `NOT NULL` | Təcili Əlaqə Nömrəsi |
| **`appointments`** | `appointment_id` | `NUMBER` | **PK** | Qəbul İD |
|  | `national_id` | `NUMBER` | **FK** (`patients`) | Xəstə İD |
|  | `license_number` | `NUMBER` | **FK** (`doctors`) | Həkim Lisenziyası |
|  | `appointment_date` | `DATE` | `NOT NULL` | Qəbul Tarixi |
|  | `appointment_status` | `VARCHAR2(20)` | `CHECK ('Scheduled', 'Cancelled', 'Completed')` | Qəbul Statusu |
|  | `complaint_note` | `VARCHAR2(50)` | — | Şikayət Qeydi |
| **`examinations`** | `examination_record_id` | `NUMBER` | **PK** | Müayinə İD |
|  | `examination_diagnosis` | `VARCHAR2(50)` | — | Diaqnoz |
|  | `treatment_plan` | `VARCHAR2(50)` | — | Müalicə Planı |
|  | `examination_date` | `DATE` | — | Müayinə Tarixi |
|  | `examination_fee` | `NUMBER` | — | Ödəniş Məbləği |
|  | `appointment_id` | `NUMBER` | **FK**, **UNIQUE** (`appointments`) | Əlaqəli Qəbul İD |
| **`medications`** | `medication_barcode` | `NUMBER` | **PK** | Dərman Barkodu |
|  | `name` | `VARCHAR2(50)` | `NOT NULL` | Dərmanın Adı |
|  | `dosage` | `NUMBER` | — | Doza (mq) |
|  | `instructions` | `VARCHAR2(50)` | — | İstifadə Təlimatı |
| **`prescriptions`** | `prescription_id` | `NUMBER` | **PK** | Resept İD |
|  | `examination_record_id` | `NUMBER` | **FK**, **UNIQUE** (`examinations`) | Əlaqəli Müayinə İD |
| **`pres_med`** | `prescription_id` | `NUMBER` | **FK** (`prescriptions`) | Resept İD |
|  | `medication_barcode` | `NUMBER` | **FK** (`medications`) | Dərman Barkodu |

---

## 💻 Fiziki Məlumat Modeli (SQL DDL)

```sql
CREATE TABLE departments (
    dep_code NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    floor_number NUMBER NOT NULL,
    phone VARCHAR2(20) NOT NULL
);

CREATE TABLE doctors (
    license_number NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    specialty VARCHAR2(50) NOT NULL,
    doc_number VARCHAR2(20) UNIQUE NOT NULL,
    email VARCHAR2(50) UNIQUE,
    working_hours VARCHAR2(20),
    dep_code NUMBER NOT NULL REFERENCES departments(dep_code)
);

CREATE TABLE patients (
    national_id NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    birth_date DATE NOT NULL,
    gender VARCHAR2(50) CHECK (gender = 'Male' OR gender = 'Female'),
    phone VARCHAR2(20) UNIQUE NOT NULL,
    adress VARCHAR2(50),
    blood_type VARCHAR2(50) CHECK (blood_type IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')) NOT NULL,
    emergency_contact VARCHAR2(20) UNIQUE NOT NULL
);

CREATE TABLE appointments (
    appointment_id NUMBER PRIMARY KEY,
    national_id NUMBER NOT NULL REFERENCES patients(national_id),
    license_number NUMBER NOT NULL REFERENCES doctors(license_number),
    appointment_date DATE NOT NULL,
    appointment_status VARCHAR2(20) NOT NULL CHECK (appointment_status IN ('Scheduled', 'Cancelled', 'Completed')),
    complaint_note VARCHAR2(50)
);

CREATE TABLE examinations (
    examination_record_id NUMBER PRIMARY KEY,
    examination_diagnosis VARCHAR2(50),
    treatment_plan VARCHAR2(50),
    examination_date DATE,
    examination_fee NUMBER,
    appointment_id NUMBER NOT NULL UNIQUE REFERENCES appointments(appointment_id)
);

CREATE TABLE medications (
    medication_barcode NUMBER PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    dosage NUMBER,
    instructions VARCHAR2(50)
);

CREATE TABLE prescriptions (
    prescription_id NUMBER PRIMARY KEY,
    examination_record_id NUMBER NOT NULL UNIQUE REFERENCES examinations(examination_record_id)
);

CREATE TABLE pres_med (
    prescription_id NUMBER NOT NULL REFERENCES prescriptions(prescription_id),
    medication_barcode NUMBER NOT NULL REFERENCES medications(medication_barcode)
);

```

---

## ⚡ İndekslər (Performance Tuning)

Axtarış sorğularının icra sürətini optimallaşdırmaq məqsədilə tez-tez müraciət olunan sahələr üzrə 3 indeks yaradılmışdır:

```sql
CREATE INDEX doc_name ON doctors(name);
CREATE INDEX pat_surname ON patients(surname);
CREATE INDEX dep_name ON departments(name);

```

---

## 📝 Test Məlumatları (`INSERT` Əmrləri)

```sql
-- Departments
INSERT INTO departments VALUES (1, 'Cardiology', 2, '0125551001');
INSERT INTO departments VALUES (2, 'Neurology', 3, '0125551002');
INSERT INTO departments VALUES (3, 'Pediatrics', 1, '0125551003');
INSERT INTO departments VALUES (4, 'Orthopedics', 4, '0125551004');
INSERT INTO departments VALUES (5, 'Dermatology', 5, '0125551005');

-- Doctors
INSERT INTO doctors VALUES (101, 'Ali', 'Hasanov', 'Cardiologist', '0501111111', 'ali@hospital.com', '09:00-17:00', 1);
INSERT INTO doctors VALUES (102, 'Leyla', 'Aliyeva', 'Neurologist', '0502222222', 'leyla@hospital.com', '08:00-16:00', 2);
INSERT INTO doctors VALUES (103, 'Kamran', 'Mammadov', 'Pediatrician', '0503333333', 'kamran@hospital.com', '10:00-18:00', 3);
INSERT INTO doctors VALUES (104, 'Nigar', 'Quliyeva', 'Orthopedic', '0504444444', 'nigar@hospital.com', '09:00-17:00', 4);
INSERT INTO doctors VALUES (105, 'Rauf', 'Ismayilov', 'Dermatologist', '0505555555', 'rauf@hospital.com', '08:30-16:30', 5);

-- Patients
INSERT INTO patients VALUES (1001, 'Murad', 'Neciyev', DATE '2006-03-15', 'Male', '0551111111', 'Baku', 'A+', '0701111111');
INSERT INTO patients VALUES (1002, 'Aysel', 'Aliyeva', DATE '1999-08-21', 'Female', '0552222222', 'Sumqayit', 'O+', '0702222222');
INSERT INTO patients VALUES (1003, 'Elvin', 'Hasanov', DATE '2001-11-10', 'Male', '0553333333', 'Ganja', 'B+', '0703333333');
INSERT INTO patients VALUES (1004, 'Nermin', 'Mammadova', DATE '1998-01-05', 'Female', '0554444444', 'Shaki', 'AB-', '0704444444');
INSERT INTO patients VALUES (1005, 'Tural', 'Qasimov', DATE '2003-06-18', 'Male', '0555555555', 'Lankaran', 'O-', '0705555555');

-- Appointments
INSERT INTO appointments VALUES (1, 1001, 101, DATE '2026-07-25', 'Scheduled', 'Chest pain');
INSERT INTO appointments VALUES (2, 1002, 102, DATE '2026-07-26', 'Completed', 'Headache');
INSERT INTO appointments VALUES (3, 1003, 103, DATE '2026-07-27', 'Scheduled', 'Fever');
INSERT INTO appointments VALUES (4, 1004, 104, DATE '2026-07-28', 'Cancelled', 'Leg pain');
INSERT INTO appointments VALUES (5, 1005, 105, DATE '2026-07-29', 'Completed', 'Skin rash');

-- Examinations
INSERT INTO examinations VALUES (201, 'Hypertension', 'Medication', DATE '2026-07-25', 80, 1);
INSERT INTO examinations VALUES (202, 'Migraine', 'Painkillers', DATE '2026-07-26', 60, 2);
INSERT INTO examinations VALUES (203, 'Flu', 'Rest', DATE '2026-07-27', 40, 3);
INSERT INTO examinations VALUES (204, 'Fracture', 'Cast', DATE '2026-07-28', 120, 4);
INSERT INTO examinations VALUES (205, 'Allergy', 'Antihistamines', DATE '2026-07-29', 70, 5);

-- Medications
INSERT INTO medications VALUES (5001, 'Paracetamol', 500, 'Twice daily');
INSERT INTO medications VALUES (5002, 'Ibuprofen', 400, 'After meals');
INSERT INTO medications VALUES (5003, 'Amoxicillin', 250, 'Three times daily');
INSERT INTO medications VALUES (5004, 'Cetirizine', 10, 'Once daily');
INSERT INTO medications VALUES (5005, 'Vitamin C', 1000, 'Once daily');

-- Prescriptions
INSERT INTO prescriptions VALUES (301, 201);
INSERT INTO prescriptions VALUES (302, 202);
INSERT INTO prescriptions VALUES (303, 203);
INSERT INTO prescriptions VALUES (304, 204);
INSERT INTO prescriptions VALUES (305, 205);

-- Pres_Med (Junction)
INSERT INTO pres_med VALUES (301, 5001);
INSERT INTO pres_med VALUES (302, 5002);
INSERT INTO pres_med VALUES (303, 5003);
INSERT INTO pres_med VALUES (304, 5004);
INSERT INTO pres_med VALUES (305, 5005);

```

---

## 🚀 Layihənin İcra Olunması

1. Repozitoriyanı yerli mühitə klonlayın:
```bash
git clone https://github.com/your-username/hospital-management-system.git

```


2. Seçdiyiniz Oracle SQL müştəri proqramını açın (Oracle SQL Developer, DBeaver və ya PL/SQL Developer).
3. Məlumat bazası serverinizə qoşulun.
4. `sql/hospital_management.sql` faylını işə salaraq cədvəlləri, məhdudiyyətləri, indeksləri və test məlumatlarını bazaya əlavə edin.