from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from routers import auth, product, transaksi, owner
from db import get_db_connection


app = FastAPI(title="API Es Teh POS")

# 1. Menambahkan Middleware CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], 
    allow_credentials=True,
    allow_methods=["*"], 
    allow_headers=["*"],
)

#daftar router
app.include_router(auth.router)
app.include_router(product.router)
app.include_router(transaksi.router)
app.include_router(owner.router)

# Endpoint 1: Test Koneksi Server
@app.get("/")
def read_root():
    return {"message": "Server API Es Teh POS Berjalan Lancar!"}
