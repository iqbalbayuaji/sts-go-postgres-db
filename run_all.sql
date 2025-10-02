-- Complete Setup Script for Sales Transaction System
-- PostgreSQL Database
-- Run this file to create tables and insert all sample data

-- Step 1: Create all tables
\i create_tables.sql

-- Step 2: Insert all sample data
\i insert_sample_data.sql

-- Step 3: Show table information
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables 
WHERE schemaname = 'public' 
    AND tablename IN ('master_produk', 'master_pelanggan', 'master_harga_jual', 'transaksi_penjualan', 'detail_transaksi_penjualan')
ORDER BY tablename;

-- Step 4: Show sample data from each table
SELECT '=== MASTER PRODUK ===' as info;
SELECT * FROM master_produk ORDER BY kode LIMIT 5;

SELECT '=== MASTER PELANGGAN ===' as info;
SELECT * FROM master_pelanggan ORDER BY kode LIMIT 5;

SELECT '=== MASTER HARGA JUAL ===' as info;
SELECT * FROM master_harga_jual ORDER BY kode_produk, level_pelanggan LIMIT 10;

SELECT '=== TRANSAKSI PENJUALAN ===' as info;
SELECT * FROM transaksi_penjualan ORDER BY tanggal LIMIT 10;

SELECT '=== DETAIL TRANSAKSI PENJUALAN ===' as info;
SELECT * FROM detail_transaksi_penjualan ORDER BY nomor_penjualan, urut_item LIMIT 10;

-- Step 5: Basic validation queries
SELECT '=== DATA VALIDATION ===' as info;

-- Check referential integrity
SELECT 'Products without prices:' as check_type, COUNT(*) as count
FROM master_produk p
LEFT JOIN master_harga_jual h ON p.kode = h.kode_produk
WHERE h.kode_produk IS NULL

UNION ALL

SELECT 'Transactions without details:', COUNT(*)
FROM transaksi_penjualan t
LEFT JOIN detail_transaksi_penjualan d ON t.nomor_penjualan = d.nomor_penjualan
WHERE d.nomor_penjualan IS NULL

UNION ALL

SELECT 'Details without transactions:', COUNT(*)
FROM detail_transaksi_penjualan d
LEFT JOIN transaksi_penjualan t ON d.nomor_penjualan = t.nomor_penjualan
WHERE t.nomor_penjualan IS NULL;

SELECT '=== SETUP COMPLETED SUCCESSFULLY ===' as status;
