import mysql.connector
from mysql.connector import Error
import os
from dotenv import load_dotenv

load_dotenv()
# koneksi database
def get_db_connection():
    try:
        connection = mysql.connector.connect(
            host=os.getenv('DB_HOST'),
            database=os.getenv('DB_NAME'),
            user=os.getenv('DB_USER'),
            password=os.getenv('DB_PASSWORD')
        )
        if connection.is_connected():
            return connection
    except Error as e:
        print(f"Error saat menyambungkan ke MySQL: {e}")
        return None