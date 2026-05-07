from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List, Any, cast
from db import get_db_connection

router = APIRouter(prefix="/transaksi", tags=["Transaksi"])

# Struktur Data yang diharapkan dari Flutter
class ItemKeranjang(BaseModel):
    id_produk: int
    jumlah: int
    harga_satuan: int

class CheckoutRequest(BaseModel):
    total_bayar: int
    uang_diterima: int
    kembalian: int
    items: List[ItemKeranjang]

@router.post("/checkout")
def proses_checkout(req: CheckoutRequest):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
    
    cursor = conn.cursor()
    try:
        # 1. Simpan ke tabel transaksi
        sql_trx = "INSERT INTO transaksi (total_bayar, uang_diterima, kembalian) VALUES (%s, %s, %s)"
        cursor.execute(sql_trx, (req.total_bayar, req.uang_diterima, req.kembalian))
        id_transaksi = cursor.lastrowid 
        
        # 2. Simpan ke tabel detail_transaksi
        sql_detail = "INSERT INTO detail_transaksi (id_transaksi, id_produk, jumlah_qty, subtotal) VALUES (%s, %s, %s, %s)"
        for item in req.items:
            subtotal_item = item.jumlah * item.harga_satuan
            cursor.execute(sql_detail, (id_transaksi, item.id_produk, item.jumlah, subtotal_item))
            
        conn.commit() 
        return {"success": True, "message": "Transaksi Berhasil", "id_transaksi": id_transaksi}
        
    except Exception as e:
        conn.rollback() 
        print(f"Error Checkout: {e}")
        raise HTTPException(status_code=500, detail="Gagal menyimpan transaksi")
    finally:
        cursor.close()
        conn.close()
        
@router.get("/riwayat")
def get_riwayat_transaksi():
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # Mengambil data transaksi, diurutkan dari yang terbaru (DESC)
        cursor.execute("SELECT id_transaksi, tanggal_waktu, total_bayar, uang_diterima, kembalian FROM transaksi ORDER BY tanggal_waktu DESC")
        riwayat = cursor.fetchall()
        
        # Konversi format tanggal menjadi string agar aman dikirim sebagai JSON
        hasil_format = []
        for row in riwayat:
            row_dict: dict[str, Any] = cast(dict[str, Any], row)
            if row_dict.get('tanggal_waktu'):
                row_dict['tanggal_waktu'] = row_dict['tanggal_waktu'].strftime("%d-%m-%Y %H:%M")
            hasil_format.append(row_dict)
                
        return {"status": "success", "data": hasil_format}
    except Exception as e:
        print(f"Error ambil riwayat: {e}")
        raise HTTPException(status_code=500, detail="Gagal mengambil data riwayat")
    finally:
        cursor.close()
        conn.close()
        
@router.get("/riwayat/{id_transaksi}")
def get_detail_transaksi(id_transaksi: int):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
    
    cursor = conn.cursor(dictionary=True)
    try:
        sql = """
            SELECT p.nama_es_teh AS nama_produk, d.jumlah_qty, d.subtotal 
            FROM detail_transaksi d
            JOIN produk p ON d.id_produk = p.id_produk
            WHERE d.id_transaksi = %s
        """
        cursor.execute(sql, (id_transaksi,))
        detail = cursor.fetchall()
        
        hasil_format: list[dict[str, Any]] = [cast(dict[str, Any], row) for row in detail]
            
        return {"status": "success", "data": hasil_format}
    except Exception as e:
        print(f"Error ambil detail: {e}")
        raise HTTPException(status_code=500, detail="Gagal mengambil detail transaksi")
    finally:
        cursor.close()
        conn.close()