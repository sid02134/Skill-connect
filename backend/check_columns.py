import psycopg

conn = psycopg.connect("postgresql://postgres:Siddhant%40123@localhost:5432/skillconnect")
cur = conn.cursor()

tables = ['users', 'workers', 'services', 'bookings', 'job_posts', 'job_applications', 'worker_services', 'reviews', 'conversations', 'messages']
for t in tables:
    cur.execute(f"SELECT column_name FROM information_schema.columns WHERE table_name = '{t}' ORDER BY ordinal_position")
    cols = [r[0] for r in cur.fetchall()]
    if cols:
        print(f"{t}: {cols}")
    else:
        print(f"{t}: TABLE NOT FOUND")

conn.close()
