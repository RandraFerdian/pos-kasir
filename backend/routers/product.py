from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from db import get_db_connection

router = APIRouter(prefix="/product", tags=["Product"])

# Schema untuk menerima data dari Flutter
class ProdukRequest(BaseModel):
    nama_es_teh: str
    harga: int
    kategori: str

# 1. READ (Ambil semua produk)
@router.get("")
def get_all_products():
    conn = get_db_connection()
    if not conn: 
        raise HTTPException(status_code=500, detail="Database terputus")
        
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT * FROM produk")
        produk = cursor.fetchall()
        return {"status": "success", "data": produk}
    except Exception as e:
        raise HTTPException(status_code=500, detail="Gagal mengambil data produk")
    finally:
        cursor.close()
        conn.close()

# 2. CREATE (Tambah produk baru)
@router.post("/")
def tambah_produk(req: ProdukRequest):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
        
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO produk (nama_es_teh, harga, kategori) VALUES (%s, %s, %s)",
            (req.nama_es_teh, req.harga, req.kategori)
        )
        conn.commit()
        return {"success": True, "message": "Menu berhasil ditambahkan"}
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        cursor.close()
        conn.close()

# 3. UPDATE (Edit produk)
@router.put("/{id_produk}")
def update_produk(id_produk: int, req: ProdukRequest):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
        
    cursor = conn.cursor()
    try:
        cursor.execute(
            "UPDATE produk SET nama_es_teh=%s, harga=%s, kategori=%s WHERE id_produk=%s",
            (req.nama_es_teh, req.harga, req.kategori, id_produk)
        )
        conn.commit()
        return {"success": True, "message": "Menu berhasil diubah"}
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        cursor.close()
        conn.close()

# 4. DELETE (Hapus produk)
@router.delete("/{id_produk}")
def hapus_produk(id_produk: int):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
        
    cursor = conn.cursor()
    try:
        cursor.execute("DELETE FROM produk WHERE id_produk=%s", (id_produk,))
        conn.commit()
        return {"success": True, "message": "Menu berhasil dihapus"}
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        cursor.close()
        conn.close()