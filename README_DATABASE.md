# Database Setup Guide - Sales Transaction System

## Overview
This directory contains SQL scripts to create and populate a PostgreSQL database for a sales transaction system based on the sample data provided in README.md.

## Files Description

### 1. `create_tables.sql`
Creates the complete database schema with the following tables:
- **master_produk**: Product master data
- **master_pelanggan**: Customer master data  
- **master_harga_jual**: Price list for different customer levels
- **transaksi_penjualan**: Sales transaction headers (includes status_penjualan column)
- **detail_transaksi_penjualan**: Sales transaction details

### 2. `insert_sample_data.sql`
Inserts all sample data from README.md tables plus additional test data:
- 10 products (smartphones and laptops)
- 10 customers (VIP and Regular levels)
- Price lists for all products (VIP and Regular pricing)
- 25 sales transactions with details
- Additional transactions for better query testing

### 3. `query_examples.sql`
Contains example queries for the requested tasks:
- **Query 1**: Find customers who didn't shop in a specific date range
- **Query 2**: Sales quantity summary by brand
- **Query 3**: Update random transactions to CANCEL status
- **Additional queries**: Top products, customer analysis, monthly sales, price comparisons

### 4. `run_all.sql`
Master script that runs all setup scripts in sequence and provides validation.

## How to Use

### Prerequisites
- PostgreSQL installed and running
- Database created (e.g., `sales_db`)
- Proper user permissions

### Option 1: Run Individual Scripts
```sql
-- Connect to your PostgreSQL database
\c sales_db

-- Run scripts in order
\i create_tables.sql
\i insert_sample_data.sql
\i query_examples.sql
```

### Option 2: Run Complete Setup
```sql
-- Connect to your PostgreSQL database
\c sales_db

-- Run complete setup
\i run_all.sql
```

### Option 3: Command Line
```bash
# Create tables
psql -d sales_db -f create_tables.sql

# Insert data
psql -d sales_db -f insert_sample_data.sql

# Run example queries
psql -d sales_db -f query_examples.sql
```

## Database Schema

### Table Relationships
```
master_produk (1) ←→ (N) master_harga_jual
master_produk (1) ←→ (N) detail_transaksi_penjualan
master_pelanggan (1) ←→ (N) transaksi_penjualan
transaksi_penjualan (1) ←→ (N) detail_transaksi_penjualan
```

### Key Features
- **Foreign key constraints** ensure data integrity
- **Check constraints** validate status and level values
- **Indexes** for better query performance
- **Serial IDs** for detail tables
- **status_penjualan** column added as requested (DONE/CANCEL)

## Sample Queries

### 1. Customers Not Shopping in Date Range
```sql
SELECT mp.kode, mp.nama, mp.level_pelanggan, mp.asal_kota
FROM master_pelanggan mp
WHERE mp.kode NOT IN (
    SELECT DISTINCT tp.customer
    FROM transaksi_penjualan tp
    WHERE tp.tanggal BETWEEN '2024-01-20' AND '2024-01-25'
      AND tp.status_penjualan = 'DONE'
);
```

### 2. Sales Summary by Brand
```sql
SELECT 
    prod.brand,
    SUM(det.qty) as total_quantity,
    COUNT(DISTINCT det.nomor_penjualan) as total_transactions,
    SUM(det.total_nilai) as total_revenue
FROM detail_transaksi_penjualan det
JOIN master_produk prod ON det.kode_produk = prod.kode
JOIN transaksi_penjualan trx ON det.nomor_penjualan = trx.nomor_penjualan
WHERE trx.status_penjualan = 'DONE'
GROUP BY prod.brand
ORDER BY total_quantity DESC;
```

### 3. Update Transaction Status
```sql
-- Update random transactions to CANCEL
UPDATE transaksi_penjualan 
SET status_penjualan = 'CANCEL'
WHERE nomor_penjualan IN (
    SELECT nomor_penjualan 
    FROM transaksi_penjualan 
    WHERE status_penjualan = 'DONE'
    ORDER BY RANDOM() 
    LIMIT 5
);
```

## Data Summary
After running the setup scripts, you will have:
- **10 products** across Apple, Samsung, Dell, ASUS, etc.
- **10 customers** with VIP and Regular levels
- **20 price entries** (VIP and Regular pricing for each product)
- **25 transactions** with varying dates and customers
- **32 transaction details** with products, quantities, and pricing

## Validation
The setup includes validation queries to ensure:
- All products have pricing information
- All transactions have detail records
- Referential integrity is maintained
- Data counts match expectations

## Next Steps
1. Run the setup scripts in your PostgreSQL environment
2. Test the example queries
3. Modify queries as needed for your specific requirements
4. Add additional sample data if needed for more comprehensive testing

## Troubleshooting
- Ensure PostgreSQL is running and accessible
- Check database permissions
- Verify file paths when using `\i` commands
- Review error messages for constraint violations
