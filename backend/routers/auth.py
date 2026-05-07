from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from db import get_db_connection

# Inisialisasi router khusus untuk Auth
router = APIRouter(
    prefix="/auth", 
    tags=["Authentication"] 
)

# Skema Request
class LoginRequest(BaseModel):
    username: str
    password: str

@router.post("/login")
def login(req: LoginRequest):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database connection failed")
    
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT id_user, nama, username, role FROM users WHERE username = %s AND password = %s", (req.username, req.password))
        user = cursor.fetchone()
        
        if user:
            return {"status": "success", "message": "Login berhasil", "data": user}
        else:
            raise HTTPException(status_code=401, detail="Username atau password salah")
            
    except Exception as e:
        print(f"System Error (Login): {e}")
        raise HTTPException(status_code=500, detail="Terjadi kesalahan pada server saat proses login.")
    finally:
        cursor.close()
        conn.close()

class UbahPasswordRequest(BaseModel):
    id_user: int
    password_lama: str
    password_baru: str

@router.put("/ubah-password")
def ubah_password(req: UbahPasswordRequest):
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # Cek apakah password lama benar
        cursor.execute("SELECT password FROM users WHERE id_user = %s", (req.id_user,))
        user = cursor.fetchone()
        
        if not user or user['password'] != req.password_lama:
            raise HTTPException(status_code=400, detail="Password lama salah")
        
        # Jika benar, update ke password baru
        cursor.execute("UPDATE users SET password = %s WHERE id_user = %s", (req.password_baru, req.id_user))
        conn.commit()
        
        return {"success": True, "message": "Password berhasil diubah"}
    except Exception as e:
        conn.rollback()
        print(f"Error Ubah Password: {e}")
        raise HTTPException(status_code=500, detail="Gagal mengubah password")
    finally:
        cursor.close()
        conn.close()