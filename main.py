import pandas as pd
from sqlalchemy import create_engine
import matplotlib.pyplot as plt

# Database connection URL
db_url = 'postgresql+psycopg2://postgres:N584@localhost:5432/clinic_analytics_db'

# создание движка подключения к базе данных
engine = create_engine(db_url)

# дата и сумма приёмов для динамики
query = """
    SELECT appointment_date, cost, doctor_id, patient_id, status
    FROM appointments
    ORDER BY appointment_date ASC;
"""

# pd.read_sql(query, engine) выполняет запрос и возвращает датафрейм
df = pd.read_sql(query, engine)

# проверка колонки с датой на правильность датафрейм
df['appointment_date'] = pd.to_datetime(df['appointment_date'])

# для динамики в pandas правильность индекса
df.set_index('appointment_date', inplace=True)

# --- ДИНАМИКА 1 Ежедневная выручка
daily_revenue = df['cost'].resample('D').sum().fillna(0)

print("--- 1. Ежедневная выручка (последние 5 дней) ---")
print(daily_revenue.tail(5))
print("\n")

# --- ДИНАМИКА 2 Накопительная выручка (cumulative sum)
cumulative_revenue = daily_revenue.cumsum()

print("--- 2. Накопительная выручка (последние 5 дней) ---")
print(cumulative_revenue.tail(5))
print("\n")

# --- ДИНАМИКА 3 Скользящая средняя за 7 дней
rolling_avg = daily_revenue.rolling(window=7).mean().fillna(0)

print("--- 3. Скользящая средняя за 7 дней (последние 5 дней) ---")
print(rolling_avg.tail(5))
print("\n")

# --- ДИНАМИКА 4 Сводные таблицы по месяцам и неделям
pivot_month = df['cost'].resample('ME').sum()
pivot_week = df['cost'].resample('W-SUN').sum()

print("--- 4. Сводная по месяцам ---")
print(pivot_month.tail(3))
print("\n")

print("--- 4. Сводная по неделям ---")
print(pivot_week.tail(3))
print("\n")

# --- ДИНАМИКА 5 Процентное изменение к предыдущему периоду
monthly_change = pivot_month.pct_change().round(3)
weekly_change = pivot_week.pct_change().round(3)

print("--- 5. Изменение по месяцам (%) ---")
print(monthly_change.tail(3))
print("\n")

print("--- 5. Изменение по неделям (%) ---")
print(weekly_change.tail(3))
print("\n")

# --- Итоговый DataFrame для экспорта
analytics_df = pd.DataFrame({
    'Дневная выручка': daily_revenue,
    'Накопительный итог': cumulative_revenue,
    'Тренд (7 дней)': rolling_avg
}).round(2)

print("--- Итоговая таблица Динамики (фрагмент) ---")
print(analytics_df.tail(10))



# --- 1. Line Chart: динамика по месяцам
monthly_revenue = df['cost'].resample('ME').sum()
plt.figure(figsize=(8,5))
plt.plot(monthly_revenue.index, monthly_revenue.values, marker='o', color='blue')
plt.title('Динамика выручки по месяцам')
plt.xlabel('Месяц')
plt.ylabel('Сумма')
plt.grid(True)
plt.show()

# --- 2. Bar Chart: топ-5 врачей по выручке
top_doctors = df.groupby('doctor_id')['cost'].sum().nlargest(5)
plt.figure(figsize=(8,5))
top_doctors.plot(kind='bar', color='skyblue')
plt.title('Топ-5 врачей по выручке')
plt.xlabel('ID врача')
plt.ylabel('Сумма')
plt.show()

# --- 3. Pie Chart: распределение статусов приёмов
status_counts = df['status'].value_counts()
plt.figure(figsize=(6,6))
plt.pie(status_counts, labels=status_counts.index, autopct='%1.1f%%', startangle=90)
plt.title('Соотношение статусов приёмов')
plt.show()

# --- 4. Scatter Plot: зависимость стоимости от длительности
query2 = """
    SELECT duration_minutes, cost
    FROM appointments
"""
df2 = pd.read_sql(query2, engine)
plt.figure(figsize=(8,5))
plt.scatter(df2['duration_minutes'], df2['cost'], alpha=0.6, color='purple')
plt.title('Корреляция: длительность vs стоимость')
plt.xlabel('Длительность (мин)')
plt.ylabel('Стоимость')
plt.show()

# --- 5. Histogram: распределение стоимости приёмов
plt.figure(figsize=(8,5))
plt.hist(df['cost'], bins=20, color='green', alpha=0.7)
plt.title('Распределение стоимости приёмов')
plt.xlabel('Стоимость')
plt.ylabel('Частота')
plt.show()