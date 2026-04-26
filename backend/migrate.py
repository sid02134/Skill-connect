import psycopg

conn = psycopg.connect("postgresql://postgres:Siddhant%40123@localhost:5432/skillconnect")
cur = conn.cursor()

# Add missing columns
statements = [
    "ALTER TABLE bookings ADD COLUMN completion_code VARCHAR(20)",
    "ALTER TABLE bookings ADD COLUMN is_viewed_by_customer BOOLEAN NOT NULL DEFAULT FALSE",
    "ALTER TABLE bookings ADD COLUMN is_viewed_by_worker BOOLEAN NOT NULL DEFAULT FALSE",
]

for sql in statements:
    try:
        cur.execute(sql)
        print(f"OK: {sql}")
    except Exception as e:
        conn.rollback()
        print(f"SKIP (already exists?): {e}")

conn.commit()

# Verify
cur.execute("SELECT column_name FROM information_schema.columns WHERE table_name = 'bookings' ORDER BY ordinal_position")
print("\nFinal columns:", [r[0] for r in cur.fetchall()])
conn.close()
