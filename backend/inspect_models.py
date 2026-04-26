import sys
import os

# Add backend to path
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))

from app.database import Base
from app import models

for table_name, table in Base.metadata.tables.items():
    print(f"Table: {table_name}")
    for column in table.columns:
        print(f"  {column.name}: {column.type} (nullable={column.nullable})")
