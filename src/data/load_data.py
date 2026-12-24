"""Load Bank Customer Churn data into PostgreSQL.

This module handles:
1. Reading database credentials from environment variables (.env).
2. Creating the `customers` and `predictions` tables if they do not exist.
3. Importing `Churn_Modelling.csv` safely without creating duplicate rows.
"""

import os
from pathlib import Path

import pandas as pd
import psycopg2
from dotenv import load_dotenv
from psycopg2.extras import execute_values

# Load variables from the project root .env file into os.environ
PROJECT_ROOT = Path(__file__).resolve().parents[2]
load_dotenv(PROJECT_ROOT / ".env")

RAW_CSV_PATH = PROJECT_ROOT / "data" / "raw" / "Churn_Modelling.csv"


def get_connection():
    """Open and return a PostgreSQL connection using environment variables."""
    db_password = os.getenv("DB_PASSWORD")
    if not db_password:
        raise ValueError(
            "DB_PASSWORD is missing. Copy .env.example to .env and set your PostgreSQL password."
        )

    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME", "churn_intelligence"),
        user=os.getenv("DB_USER", "postgres"),
        password=db_password,
    )


def create_tables(conn):
    """Create the customers and predictions tables if they do not already exist."""
    create_customers_sql = """
    CREATE TABLE IF NOT EXISTS customers (
        customer_id INTEGER PRIMARY KEY,
        credit_score INTEGER NOT NULL,
        geography VARCHAR(50) NOT NULL,
        gender VARCHAR(20) NOT NULL,
        age INTEGER NOT NULL,
        tenure INTEGER NOT NULL,
        balance NUMERIC(12, 2) NOT NULL,
        num_of_products INTEGER NOT NULL,
        has_cr_card INTEGER NOT NULL,
        is_active_member INTEGER NOT NULL,
        estimated_salary NUMERIC(12, 2) NOT NULL,
        exited INTEGER NOT NULL
    );
    """

    # customer_id is nullable so predictions for new/manual inputs can also be logged
    create_predictions_sql = """
    CREATE TABLE IF NOT EXISTS predictions (
        prediction_id SERIAL PRIMARY KEY,
        customer_id INTEGER REFERENCES customers(customer_id) ON DELETE SET NULL,
        credit_score INTEGER NOT NULL,
        geography VARCHAR(50) NOT NULL,
        gender VARCHAR(20) NOT NULL,
        age INTEGER NOT NULL,
        tenure INTEGER NOT NULL,
        balance NUMERIC(12, 2) NOT NULL,
        num_of_products INTEGER NOT NULL,
        has_cr_card INTEGER NOT NULL,
        is_active_member INTEGER NOT NULL,
        estimated_salary NUMERIC(12, 2) NOT NULL,
        churn_probability NUMERIC(6, 4) NOT NULL,
        predicted_churn INTEGER NOT NULL,
        risk_category VARCHAR(20) NOT NULL,
        model_version VARCHAR(50) DEFAULT 'v1',
        predicted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
    """

    with conn.cursor() as cur:
        cur.execute(create_customers_sql)
        cur.execute(create_predictions_sql)
    conn.commit()


def load_csv_data(csv_path=RAW_CSV_PATH):
    """Read the raw CSV file as a pandas DataFrame."""
    return pd.read_csv(csv_path)


def insert_customers(conn, df):
    """Insert customer rows into PostgreSQL, skipping duplicate customer_id values."""
    # Rename columns to match SQL snake_case naming and drop RowNumber / Surname
    column_map = {
        "CustomerId": "customer_id",
        "CreditScore": "credit_score",
        "Geography": "geography",
        "Gender": "gender",
        "Age": "age",
        "Tenure": "tenure",
        "Balance": "balance",
        "NumOfProducts": "num_of_products",
        "HasCrCard": "has_cr_card",
        "IsActiveMember": "is_active_member",
        "EstimatedSalary": "estimated_salary",
        "Exited": "exited",
    }

    clean_df = df[list(column_map.keys())].rename(columns=column_map)
    rows = list(clean_df.itertuples(index=False, name=None))

    insert_sql = """
    INSERT INTO customers (
        customer_id, credit_score, geography, gender, age, tenure,
        balance, num_of_products, has_cr_card, is_active_member,
        estimated_salary, exited
    )
    VALUES %s
    ON CONFLICT (customer_id) DO NOTHING;
    """

    with conn.cursor() as cur:
        execute_values(cur, insert_sql, rows, page_size=1000)
        cur.execute("SELECT COUNT(*) FROM customers;")
        total_customers = cur.fetchone()[0]
    conn.commit()

    return total_customers


def main():
    """Run the full schema creation and CSV import workflow."""
    print(f"Reading dataset from: {RAW_CSV_PATH}")
    df = load_csv_data(RAW_CSV_PATH)
    print(f"Rows found in CSV: {len(df)}")

    conn = get_connection()
    try:
        create_tables(conn)
        total_customers = insert_customers(conn, df)
        print("Tables verified/created: customers, predictions")
        print(f"Total rows now in `customers` table: {total_customers}")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
