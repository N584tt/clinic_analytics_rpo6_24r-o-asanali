-- 1. Специальности врачей
CREATE TABLE specialties (
    specialty_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    avg_consultation_time INTEGER
);

-- 2. Врачи
CREATE TABLE doctors (
    doctor_id SERIAL PRIMARY KEY,
    specialty_id INTEGER REFERENCES specialties(specialty_id),
    full_name VARCHAR(255) NOT NULL,
    experience_years INTEGER,
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE
);

-- 3. Пациенты
CREATE TABLE patients (
    patient_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    birth_date DATE,
    gender CHAR(1),
    phone VARCHAR(20),
    insurance_provider VARCHAR(100)
);

-- 4. Приемы
CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id INTEGER REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id INTEGER REFERENCES doctors(doctor_id),
    appointment_date TIMESTAMP NOT NULL,
    is_followup BOOLEAN DEFAULT FALSE,
    cost NUMERIC(10,2) NOT NULL,
    appointment_type VARCHAR(50),
    duration_minutes INTEGER,
    status VARCHAR(50),
    notes TEXT
);

-- 📌 2. Заполнение справочников
INSERT INTO specialties (name, description, avg_consultation_time) VALUES
('Терапевт', 'Общие заболевания, первичный приём', 25),
('Кардиолог', 'Диагностика и лечение сердечно-сосудистых заболеваний', 30),
('Невролог', 'Заболевания нервной системы', 40),
('Дерматолог', 'Кожные заболевания и консультации', 20);

INSERT INTO doctors (specialty_id, full_name, experience_years, email, is_active) VALUES
(1, 'Иванов И.И.', 12, 'ivanov@clinic.kz', TRUE),
(1, 'Петров П.П.', 8, 'petrov@clinic.kz', TRUE),
(2, 'Сидоров С.С.', 15, 'sidorov@clinic.kz', TRUE),
(3, 'Кузнецов К.К.', 10, 'kuznetsov@clinic.kz', TRUE),
(4, 'Смирнова А.А.', 7, 'smirnova@clinic.kz', TRUE),
(2, 'Новиков Н.Н.', 20, 'novikov@clinic.kz', TRUE); -- новый доктор

-- 📌 Генерация 100 пациентов
INSERT INTO patients (full_name, birth_date, gender, phone, insurance_provider)
SELECT 
    'Пациент ' || i,
    date '1960-01-01' + (random() * 18000)::int, -- диапазон дат рождения
    CASE WHEN random() < 0.5 THEN 'M' ELSE 'F' END,
    '+7701' || (1000000 + (random()*8999999)::int),
    CASE WHEN random() < 0.5 THEN 'Kaspi Insurance' ELSE 'Eurasia Health' END
FROM generate_series(1, 100) AS s(i);

-- 1000 приёмов
INSERT INTO appointments (patient_id, doctor_id, appointment_date, is_followup, cost, appointment_type, duration_minutes, status, notes)
SELECT
    (random() * 80)::int + 1,   -- пациент от 1 до 80
    (random() * 5)::int + 1,    -- доктор от 1 до 6 (исправлено!)
    timestamp '2025-01-01' + (random() * 500)::int * interval '1 day'
        + (random() * 8)::int * interval '1 hour',
    (random() < 0.3), -- 30% повторные приёмы
    (10000 + random() * 10000)::numeric(10,2),
    CASE 
        WHEN random() < 0.6 THEN 'Первичный'
        WHEN random() < 0.9 THEN 'Повторный'
        ELSE 'Консультация'
    END,
    (20 + (random() * 30)::int),
    CASE 
        WHEN random() < 0.7 THEN 'Завершён'
        WHEN random() < 0.9 THEN 'Запланирован'
        ELSE 'Отменён'
    END,
    'Автоматически сгенерирован приём'
FROM generate_series(1, 1000);
FROM generate_series(1, 1000);