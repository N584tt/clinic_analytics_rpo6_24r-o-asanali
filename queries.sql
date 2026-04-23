-- Простые SELECT с WHERE (1–10)

-- 1. Вывести всех пациентов
SELECT * FROM patients;

-- 2. Вывести названия всех специальностей
SELECT name FROM specialties;

-- 3. Найти самого опытного врача
SELECT full_name, experience_years FROM doctors
ORDER BY experience_years DESC LIMIT 1;

-- 4. Найти самого молодого пациента
SELECT full_name, birth_date FROM patients
ORDER BY birth_date DESC LIMIT 1;

-- 5. Вывести приёмы стоимостью дороже 15 000
SELECT appointment_date, patient_id, doctor_id, cost FROM appointments
WHERE cost > 15000 ORDER BY appointment_date DESC;

-- 6. Вывести первые 10 приёмов (по дате)
SELECT appointment_date, patient_id, doctor_id, cost FROM appointments
ORDER BY appointment_date ASC LIMIT 10;

-- 7. Вывести приёмы длительностью больше 40 минут
SELECT appointment_date, patient_id, doctor_id, duration_minutes FROM appointments
WHERE duration_minutes > 40;

-- 8. Найти все приёмы на сумму свыше 20 000
SELECT appointment_id, appointment_date, patient_id, doctor_id, cost FROM appointments
WHERE cost > 20000 ORDER BY appointment_date DESC;

-- 9. Вывести пациентов, рождённых после 2000 года
SELECT * FROM patients
WHERE birth_date > '2000-01-01';

-- 10. Вывести приёмы за определённую дату (например, '2025-05-15')
SELECT * FROM appointments
WHERE DATE(appointment_date) = '2025-05-15';



-- Агрегаты (SUM, AVG, COUNT, MIN, MAX) (11–17)


-- 11. Посчитать количество специальностей
SELECT COUNT(*) FROM specialties;

-- 12. Посчитать количество врачей
SELECT COUNT(*) FROM doctors;

-- 13. Найти среднюю стоимость приёма
SELECT AVG(cost) FROM appointments;

-- 14. Посчитать общую сумму выручки за всё время
SELECT SUM(cost) FROM appointments;

-- 15. Найти максимальную стоимость одного приёма
SELECT MAX(cost) FROM appointments;

-- 16. Найти минимальную стоимость одного приёма
SELECT MIN(cost) FROM appointments;

-- 17. Посчитать общее количество приёмов
SELECT COUNT(*) FROM appointments;


-- GROUP BY / HAVING (18–22)


-- 18. Количество приёмов по каждому врачу
SELECT doctor_id, COUNT(*) AS total_appointments
FROM appointments
GROUP BY doctor_id;

-- 19. Общая сумма выручки по каждому врачу
SELECT doctor_id, SUM(cost) AS total_revenue
FROM appointments
GROUP BY doctor_id;

-- 20. Врачи, у которых выручка превысила 3 000 000
SELECT doctor_id, SUM(cost) AS total_revenue
FROM appointments
GROUP BY doctor_id
HAVING SUM(cost) > 3000000;

-- 21. Количество приёмов по дням
SELECT DATE(appointment_date) AS day, COUNT(*) AS total_appointments
FROM appointments
GROUP BY DATE(appointment_date);

-- 22. День с максимальной выручкой
SELECT DATE(appointment_date) AS day, SUM(cost) AS total_revenue
FROM appointments
GROUP BY DATE(appointment_date)
ORDER BY total_revenue DESC LIMIT 1;


-- JOIN (23–28)


-- 23. Вывести врачей и их специальности
SELECT doctors.full_name, specialties.name AS specialty
FROM doctors
JOIN specialties ON doctors.specialty_id = specialties.specialty_id;

-- 24. Вывести список приёмов с именем пациента и врача
SELECT a.appointment_id, a.appointment_date, p.full_name AS patient, d.full_name AS doctor, a.cost
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;

-- 25. Вывести специальности и общую сумму выручки по каждой
SELECT s.name AS specialty, SUM(a.cost) AS total_revenue
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN specialties s ON d.specialty_id = s.specialty_id
GROUP BY s.name;

-- 26. Найти специальность с самым дорогим средним приёмом
SELECT s.name AS specialty
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN specialties s ON d.specialty_id = s.specialty_id
GROUP BY s.name
ORDER BY AVG(a.cost) DESC LIMIT 1;

-- 27. Вывести информацию о приёмах (Дата, Пациент, Врач, Специальность, Стоимость)
SELECT a.appointment_date, p.full_name AS patient, d.full_name AS doctor, s.name AS specialty, a.cost
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN specialties s ON d.specialty_id = s.specialty_id;

-- 28. Найти врачей, у которых нет приёмов
SELECT d.full_name
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
WHERE a.appointment_id IS NULL;


-- Подзапросы и CTE (29–30)


-- 29. Вывести пациентов что заплатили больше среднего
SELECT p.full_name, SUM(a.cost) AS total_spent FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.full_name
HAVING SUM(a.cost) > (
    SELECT AVG(total_spent)
    FROM (
        SELECT SUM(cost) AS total_spent
        FROM appointments
        GROUP BY patient_id
    ) t
)
ORDER BY total_spent DESC
LIMIT 10;


-- 30. Найти топ-3 самых загруженных врача по количеству приёмов
WITH doctor_load AS (
    SELECT doctor_id, COUNT(*) AS total_appointments
    FROM appointments
    GROUP BY doctor_id
)
SELECT d.full_name, s.name AS specialty, dl.total_appointments
FROM doctor_load dl
JOIN doctors d ON dl.doctor_id = d.doctor_id
JOIN specialties s ON d.specialty_id = s.specialty_id
ORDER BY dl.total_appointments DESC
LIMIT 3;



