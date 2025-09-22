import psycopg2

conn = psycopg2.connect(
    dbname="splitwise_clone",
    user="manasvi",
    password="manasvi!",
    host="localhost",
    port="5432"
)

print("✅ Connected to database")
conn.close()
