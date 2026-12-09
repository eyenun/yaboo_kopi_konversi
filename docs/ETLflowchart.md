**Proyek:** Yaboo Kopi AI Cashflow & Inventory  
**Peran:** Team Lead & Next-Gen AI / Backend Engineer  

## 1. Diagram Alur ETL & Model Serving Data POS

```mermaid
flowchart LR
    subgraph E [1. EXTRACT]
        A[(Data Transaksi POS<br/>Santai Scale .xlsx / .csv<br/>132 Baris Historis)]
    end

    subgraph T [2. TRANSFORM]
        B[Data Quality Control<br/>Validasi Kelengkapan & Anomali]
        C[Feature Engineering & Agregasi<br/>build_advanced_timeseries_dataset<br/>& analytics_aggregator.py]
    end

    subgraph L [3. LOAD & MODEL SERVING]
        D[Model Prediktif Terpilih<br/>Ridge Regression - 7 Hari]
        E1[FastAPI Endpoint<br/>POST /api/v1/analyze-pos]
        F[[Output KPI Bisnis JSON<br/>1. Proyeksi 5 Bahan Baku 7 Hari<br/>2. Tren Penjualan Harian<br/>3. Status Risiko Stockout]]
    end

    A --> B --> C --> D --> E1 --> F
```