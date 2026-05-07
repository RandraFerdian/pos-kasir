from fastapi import APIRouter, HTTPException
from db import get_db_connection

router = APIRouter(prefix="/owner", tags=["Owner Dashboard"])

@router.get("/summary")
def get_owner_summary():
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Database terputus")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # 1. Pendapatan & Transaksi HARI INI
        cursor.execute("""
            SELECT SUM(total_bayar) as pendapatan, COUNT(*) as total_trx 
            FROM transaksi WHERE DATE(tanggal_waktu) = CURDATE()
        """)
        hari_ini = cursor.fetchone()
        pendapatan_hari_ini = hari_ini['pendapatan'] if hari_ini['pendapatan'] else 0
        trx_hari_ini = hari_ini['total_trx'] if hari_ini['total_trx'] else 0

        # 2. Pendapatan KEMARIN (Untuk menghitung persentase naik/turun)
        cursor.execute("""
            SELECT SUM(total_bayar) as pendapatan 
            FROM transaksi WHERE DATE(tanggal_waktu) = CURDATE() - INTERVAL 1 DAY
        """)
        kemarin = cursor.fetchone()
        pendapatan_kemarin = kemarin['pendapatan'] if kemarin['pendapatan'] else 0

        # 3. Top 3 Produk Terlaris Bulan Ini
        cursor.execute("""
            SELECT p.nama_es_teh as nama, SUM(d.jumlah_qty) as terjual
            FROM detail_transaksi d
            JOIN transaksi t ON d.id_transaksi = t.id_transaksi
            JOIN produk p ON d.id_produk = p.id_produk
            WHERE MONTH(t.tanggal_waktu) = MONTH(CURDATE()) AND YEAR(t.tanggal_waktu) = YEAR(CURDATE())
            GROUP BY d.id_produk ORDER BY terjual DESC LIMIT 3
        """)
        top_produk = cursor.fetchall()

        # 4. 5 Transaksi Terbaru Hari Ini
        cursor.execute("""
            SELECT id_transaksi, total_bayar, DATE_FORMAT(tanggal_waktu, '%H:%i') as jam 
            FROM transaksi 
            WHERE DATE(tanggal_waktu) = CURDATE()
            ORDER BY tanggal_waktu DESC LIMIT 5
        """)
        transaksi_terbaru = cursor.fetchall()
        
        # 5. Data Grafik Penjualan (7 Hari Terakhir)
        cursor.execute("""
            SELECT DATE_FORMAT(tanggal_waktu, '%e %b') as hari, SUM(total_bayar) as total 
            FROM transaksi 
            WHERE tanggal_waktu >= CURDATE() - INTERVAL 6 DAY
            GROUP BY DATE(tanggal_waktu)
            ORDER BY DATE(tanggal_waktu) ASC
        """)
        grafik = cursor.fetchall()
        
        # 6. Distribusi Kategori (Bulan Ini)
        cursor.execute("""
            SELECT p.kategori, SUM(d.subtotal) as total 
            FROM detail_transaksi d
            JOIN produk p ON d.id_produk = p.id_produk
            JOIN transaksi t ON d.id_transaksi = t.id_transaksi
            WHERE MONTH(t.tanggal_waktu) = MONTH(CURDATE()) AND YEAR(t.tanggal_waktu) = YEAR(CURDATE())
            GROUP BY p.kategori
        """)
        kategori_dist = cursor.fetchall()

        # 7. Jam Sibuk (Heatmap/Bar jam berapa transaksi paling banyak dalam 7 hari)
        cursor.execute("""
            SELECT HOUR(tanggal_waktu) as jam, COUNT(*) as total_trx 
            FROM transaksi 
            WHERE tanggal_waktu >= CURDATE() - INTERVAL 6 DAY
            GROUP BY HOUR(tanggal_waktu)
            ORDER BY jam ASC
        """)
        jam_sibuk = cursor.fetchall()

        # Tambahkan ke dalam return
        return {
            "pendapatan_hari_ini": pendapatan_hari_ini,
            "trx_hari_ini": trx_hari_ini,
            "pendapatan_kemarin": pendapatan_kemarin,
            "top_produk": top_produk,
            "transaksi_terbaru": transaksi_terbaru,
            "grafik": grafik,
            "kategori_dist": kategori_dist, 
            "jam_sibuk": jam_sibuk          
        }
        
    except Exception as e:
        print(f"Error Summary: {e}")
        raise HTTPException(status_code=500, detail="Gagal mengambil data")
    finally:
        cursor.close()
        conn.close()