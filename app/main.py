import os
from fastapi import FastAPI
import psycopg2

app = FastAPI(title="FastAPI ECS Example")

# Read environment variables
DB_HOST = os.environ.get("DB_HOST", "localhost")
DB_USER = os.environ.get("DB_USER", "user")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "pass")
DB_NAME = os.environ.get("DB_NAME", "fastapidb")


# Example DB connection (optional)
def get_db_connection():
    return psycopg2.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASSWORD, dbname=DB_NAME
    )


@app.get("/")
def read_root():
    return {"message": "Hello from FastAPI on ECS TESTER2"}


@app.get("/items/{item_id}")
def read_item(item_id: int):
    return {"item_id": item_id, "name": f"Item {item_id}"}
