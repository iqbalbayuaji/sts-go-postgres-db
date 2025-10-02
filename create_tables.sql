-- Create Database Schema for Sales Transaction System
-- PostgreSQL Database

-- Drop tables if they exist (in reverse order due to foreign key constraints)
DROP TABLE IF EXISTS detail_transaksi_penjualan;
DROP TABLE IF EXISTS transaksi_penjualan;
DROP TABLE IF EXISTS master_harga_jual;
DROP TABLE IF EXISTS master_pelanggan;
DROP TABLE IF EXISTS master_produk;

-- 1. Master Produk Table
CREATE TABLE master_produk (
    kode VARCHAR(10) PRIMARY KEY,
    nama_produk VARCHAR(100) NOT NULL,
    kategori VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL
);

-- 2. Master Pelanggan Table
CREATE TABLE master_pelanggan (
    kode VARCHAR(10) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    level_pelanggan VARCHAR(20) NOT NULL CHECK (level_pelanggan IN ('VIP', 'Reguler')),
    asal_kota VARCHAR(50) NOT NULL
);

-- 3. Master Harga Jual Table
CREATE TABLE master_harga_jual (
    id SERIAL PRIMARY KEY,
    kode_produk VARCHAR(10) NOT NULL,
    harga DECIMAL(15,2) NOT NULL,
    level_pelanggan VARCHAR(20) NOT NULL CHECK (level_pelanggan IN ('VIP', 'Reguler')),
    periode_awal DATE NOT NULL,
    periode_akhir DATE NOT NULL,
    FOREIGN KEY (kode_produk) REFERENCES master_produk(kode)
);

-- 4. Transaksi Penjualan Table
CREATE TABLE transaksi_penjualan (
    nomor_penjualan VARCHAR(10) PRIMARY KEY,
    tanggal DATE NOT NULL,
    customer VARCHAR(10) NOT NULL,
    nama_kasir VARCHAR(50) NOT NULL,
    status_penjualan VARCHAR(10) DEFAULT 'DONE' CHECK (status_penjualan IN ('DONE', 'CANCEL')),
    FOREIGN KEY (customer) REFERENCES master_pelanggan(kode)
);

-- 5. Detail Transaksi Penjualan Table
CREATE TABLE detail_transaksi_penjualan (
    id SERIAL PRIMARY KEY,
    nomor_penjualan VARCHAR(10) NOT NULL,
    urut_item INTEGER NOT NULL,
    kode_produk VARCHAR(10) NOT NULL,
    qty INTEGER NOT NULL,
    harga DECIMAL(15,2) NOT NULL,
    diskon DECIMAL(15,2) DEFAULT 0,
    total_nilai DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (nomor_penjualan) REFERENCES transaksi_penjualan(nomor_penjualan),
    FOREIGN KEY (kode_produk) REFERENCES master_produk(kode),
    UNIQUE(nomor_penjualan, urut_item)
);

-- Create indexes for better performance
CREATE INDEX idx_master_harga_jual_produk ON master_harga_jual(kode_produk);
CREATE INDEX idx_master_harga_jual_level ON master_harga_jual(level_pelanggan);
CREATE INDEX idx_transaksi_penjualan_tanggal ON transaksi_penjualan(tanggal);
CREATE INDEX idx_transaksi_penjualan_customer ON transaksi_penjualan(customer);
CREATE INDEX idx_detail_transaksi_nomor ON detail_transaksi_penjualan(nomor_penjualan);
CREATE INDEX idx_detail_transaksi_produk ON detail_transaksi_penjualan(kode_produk);
