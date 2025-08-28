create database project;
use project;


CREATE TABLE Departments (
    department_id INT PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    floor INT CHECK(floor > 0)
);

insert into Departments values(2 , 'dr' , 2);

CREATE TABLE Doctors (
    doctor_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2),
    hire_date DATE DEFAULT (CURRENT_DATE),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

truncate doctors;
select * from Doctors;

#They’re identifiers, not numbers (no math on them)./ Leading zeros must be preserved. / may include +, -, spaces (e.g., +91-9876543210). / Different lengths across countries.
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    first_name VARCHAR(50) ,
    last_name VARCHAR(50) ,
    dob DATE ,
    gender VARCHAR(10),
    contact VARCHAR(15),
    city VARCHAR(50),
    admission_date DATE,
    discharge_date DATE,
    department_id INT NOT NULL,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE ,
    status VARCHAR(20),
    diagnosis VARCHAR(100),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);

drop table appointments;

CREATE TABLE Treatments (
    treatment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    treatment_date DATE ,
    description VARCHAR(100) NOT NULL,
    cost DECIMAL(10,2) CHECK (cost >= 0),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);


CREATE TABLE Billing (
    bill_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    treatment_id INT NOT NULL,
    total_amount DECIMAL(10,2),
    discount DECIMAL(10,2) DEFAULT 0,
    payment_method VARCHAR(20),
    payment_date DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (treatment_id) REFERENCES Treatments(treatment_id)
);


CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(50) ,
    category VARCHAR(50),
    stock_qty INT DEFAULT 0 ,
    price DECIMAL(10,2) ,
    supplier VARCHAR(50)
);

CREATE TABLE Prescriptions (
    prescription_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    medicine_id INT NOT NULL,
    dosage VARCHAR(50) ,
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);
