-- Query Examples for Sales Transaction System
-- PostgreSQL Database

-- ========================================
-- 1. Query: Daftar customer yang tidak berbelanja pada rentang tanggal tertentu
-- ========================================

-- Contoh: Customer yang tidak berbelanja antara 2024-01-20 sampai 2024-01-25
SELECT 
    mp.kode,
    mp.nama,
    mp.level_pelanggan,
    mp.asal_kota
FROM master_pelanggan mp
WHERE mp.kode NOT IN (
    SELECT DISTINCT tp.customer
    FROM transaksi_penjualan tp
    WHERE tp.tanggal BETWEEN '2024-01-20' AND '2024-01-25'
      AND tp.status_penjualan = 'DONE'
)
ORDER BY mp.kode;

-- Alternatif query menggunakan LEFT JOIN
SELECT 
    mp.kode,
    mp.nama,
    mp.level_pelanggan,
    mp.asal_kota
FROM master_pelanggan mp
LEFT JOIN transaksi_penjualan tp ON mp.kode = tp.customer 
    AND tp.tanggal BETWEEN '2024-01-20' AND '2024-01-25'
    AND tp.status_penjualan = 'DONE'
WHERE tp.customer IS NULL
ORDER BY mp.kode;

-- ========================================
-- 2. Query: Summary quantity penjualan untuk tiap Brand
-- ========================================

SELECT 
    prod.brand,
    SUM(det.qty) as total_quantity,
    COUNT(DISTINCT det.nomor_penjualan) as total_transactions,
    SUM(det.total_nilai) as total_revenue,
    AVG(det.total_nilai) as avg_transaction_value
FROM detail_transaksi_penjualan det
JOIN master_produk prod ON det.kode_produk = prod.kode
JOIN transaksi_penjualan trx ON det.nomor_penjualan = trx.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY prod.brand
ORDER BY total_quantity DESC;

-- Summary per brand dan kategori
SELECT 
    prod.brand,
    prod.kategori,
    SUM(det.qty) as total_quantity,
    COUNT(DISTINCT det.nomor_penjualan) as total_transactions,
    SUM(det.total_nilai) as total_revenue
FROM detail_transaksi_penjualan det
JOIN master_produk prod ON det.kode_produk = prod.kode
JOIN transaksi_penjualan trx ON det.nomor_penjualan = trx.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY prod.brand, prod.kategori
ORDER BY prod.brand, total_quantity DESC;

-- ========================================
-- 3. Update status_penjualan random ke CANCEL atau DONE
-- ========================================

-- Update beberapa transaksi menjadi CANCEL (random selection)
UPDATE transaksi_penjualan 
SET status_penjualan = 'CANCEL'
WHERE nomor_penjualan IN (
    SELECT nomor_penjualan 
    FROM transaksi_penjualan 
    WHERE status_penjualan = 'DONE'
    ORDER BY RANDOM() 
    LIMIT 5
);

-- Verifikasi update
SELECT 
    status_penjualan,
    COUNT(*) as jumlah_transaksi
FROM transaksi_penjualan
GROUP BY status_penjualan;

-- ========================================
-- Additional Useful Queries
-- ========================================

-- 4. Top 5 produk terlaris berdasarkan quantity
SELECT 
    prod.kode,
    prod.nama_produk,
    prod.brand,
    SUM(det.qty) as total_qty_sold,
    SUM(det.total_nilai) as total_revenue
FROM detail_transaksi_penjualan det
JOIN master_produk prod ON det.kode_produk = prod.kode
JOIN transaksi_penjualan trx ON det.nomor_penjualan = trx.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY prod.kode, prod.nama_produk, prod.brand
ORDER BY total_qty_sold DESC
LIMIT 5;

-- 5. Customer dengan total pembelian terbesar
SELECT 
    cust.kode,
    cust.nama,
    cust.level_pelanggan,
    COUNT(DISTINCT trx.nomor_penjualan) as total_transactions,
    SUM(det.total_nilai) as total_spending
FROM master_pelanggan cust
JOIN transaksi_penjualan trx ON cust.kode = trx.customer
JOIN detail_transaksi_penjualan det ON trx.nomor_penjualan = det.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY cust.kode, cust.nama, cust.level_pelanggan
ORDER BY total_spending DESC;

-- 6. Analisis penjualan per bulan
SELECT 
    EXTRACT(YEAR FROM trx.tanggal) as tahun,
    EXTRACT(MONTH FROM trx.tanggal) as bulan,
    COUNT(DISTINCT trx.nomor_penjualan) as total_transactions,
    SUM(det.qty) as total_items_sold,
    SUM(det.total_nilai) as total_revenue
FROM transaksi_penjualan trx
JOIN detail_transaksi_penjualan det ON trx.nomor_penjualan = det.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY EXTRACT(YEAR FROM trx.tanggal), EXTRACT(MONTH FROM trx.tanggal)
ORDER BY tahun, bulan;

-- 7. Perbandingan harga VIP vs Reguler
SELECT 
    prod.kode,
    prod.nama_produk,
    prod.brand,
    MAX(CASE WHEN harga.level_pelanggan = 'VIP' THEN harga.harga END) as harga_vip,
    MAX(CASE WHEN harga.level_pelanggan = 'Reguler' THEN harga.harga END) as harga_reguler,
    MAX(CASE WHEN harga.level_pelanggan = 'Reguler' THEN harga.harga END) - 
    MAX(CASE WHEN harga.level_pelanggan = 'VIP' THEN harga.harga END) as selisih_harga
FROM master_produk prod
JOIN master_harga_jual harga ON prod.kode = harga.kode_produk
GROUP BY prod.kode, prod.nama_produk, prod.brand
ORDER BY selisih_harga DESC;
