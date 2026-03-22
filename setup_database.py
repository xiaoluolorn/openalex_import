#!/usr/bin/env python
"""Setup database - create all tables from schema.sql"""

import re
import sys
import os

try:
    import psycopg2
    from psycopg2.extensions import ISOLATION_LEVEL_AUTOCOMMIT
except ImportError:
    print("Error: psycopg2 not installed. Run: pip install psycopg2-binary")
    sys.exit(1)

# Database configuration
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "openalex",
    "user": "postgres",
    "password": "xiaoluo0204",
}

def clean_schema(content):
    """Clean the schema.sql file by removing corrupted comment prefixes."""
    lines = content.split('\n')
    clean_lines = []
    for line in lines:
        # Remove the strange prefix like #PS|, #VW|, etc.
        line = re.sub(r'^#[A-Z]{2}\|', '', line)
        # Remove lines that are purely comments
        line = line.strip()
        if line.startswith('--'):
            continue
        if line == '':
            continue
        clean_lines.append(line)
    return '\n'.join(clean_lines)

def get_table_names(conn):
    """Get list of all table names in the database."""
    with conn.cursor() as cur:
        cur.execute("""
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
            ORDER BY table_name
        """)
        return [row[0] for row in cur.fetchall()]

def create_database():
    """Create the database if it doesn't exist."""
    temp_config = DB_CONFIG.copy()
    target_db = temp_config.pop("database")
    temp_config["database"] = "postgres"
    
    try:
        conn = psycopg2.connect(**temp_config)
        conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
        with conn.cursor() as cur:
            cur.execute(
                "SELECT 1 FROM pg_database WHERE datname = %s", (target_db,)
            )
            if not cur.fetchone():
                cur.execute(f"CREATE DATABASE {target_db}")
                print(f"Database '{target_db}' created successfully")
            else:
                print(f"Database '{target_db}' already exists")
        conn.close()
    except Exception as e:
        print(f"Failed to create database: {e}")
        raise

def execute_schema(conn, schema_path):
    """Execute the cleaned schema SQL file."""
    with open(schema_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Clean the schema
    clean_sql = clean_schema(content)
    
    # Execute the SQL
    with conn.cursor() as cur:
        cur.execute(clean_sql)
    conn.commit()
    print("Schema executed successfully!")

def main():
    print("=" * 60)
    print("Setting up OpenAlex PostgreSQL Database")
    print("=" * 60)
    
    schema_path = os.path.join(os.path.dirname(__file__), "schema_clean.sql")
    if not os.path.exists(schema_path):
        schema_path = os.path.join(os.path.dirname(__file__), "schema.sql")
        if not os.path.exists(schema_path):
            print(f"Error: schema.sql not found at {schema_path}")
            sys.exit(1)
    
    print(f"\nUsing schema: {schema_path}")
    
    # Create database
    print("\n[1/3] Creating database...")
    create_database()
    
    # Connect to the database
    print("\n[2/3] Connecting to database...")
    conn = psycopg2.connect(**DB_CONFIG)
    
    try:
        # Execute schema
        print("\n[3/3] Creating tables...")
        execute_schema(conn, schema_path)
        
        # Get table count
        tables = get_table_names(conn)
        
        print("\n" + "=" * 60)
        print("DATABASE SETUP COMPLETE")
        print("=" * 60)
        print(f"\nTotal tables created: {len(tables)}")
        print("\nTable names:")
        for i, table in enumerate(tables, 1):
            print(f"  {i:2d}. {table}")
        
    finally:
        conn.close()
    
    return len(tables), tables

if __name__ == "__main__":
    main()
