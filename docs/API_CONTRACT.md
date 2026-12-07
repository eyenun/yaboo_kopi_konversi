# Kontrak API Backend - Yaboo Kopi (Tim A26-CS216)

Base URL Lokal:
- Web / Desktop: `http://127.0.0.1:8000/api/v1`
- Emulator Android: `http://10.0.2.2:8000/api/v1`

---

## 1. Analisis Transaksi POS & Prediksi Stok
- **Endpoint:** `POST /api/v1/analyze-pos`
- **Content-Type:** `multipart/form-data`
- **Body Parameter:** `file` (berkas `.csv`, `.xlsx`, atau `.xls` ekspor POS Santai Scale)

### Response Sukses (`200 OK`)
```json
{
  "status": "success",
  "nama_file_diproses": "rekap_per_transaksi_2026-11-23.xlsx",
  "total_omset_periode": 43009000.0,
  "total_laba_bersih": 18450000.0,
  "rata_rata_harian": 318585.19,
  "skor_kualitas_data": 100.0,
  "catatan_audit_pii": "Audit Privasi: 2 kolom PII (pelanggan, kasir) otomatis disanitasi.",
  "tren_penjualan": [
    {
      "tanggal": "2026-07-01",
      "total_omset": 180000.0,
      "jumlah_transaksi": 6
    }
  ],
  "top_menu": [
    {
      "nama_produk": "Kopi Susu Gula Aren",
      "total_cup": 420,
      "jumlah_transaksi": 310,
      "total_omset_idr": 7560000,
      "kontribusi_cup_pct": 35.4
    }
  ],
  "metode_pembayaran": [
    {
      "metode_bayar": "QRIS",
      "jumlah_transaksi": 650,
      "total_nominal_idr": 24500000,
      "persentase_trx": 54.2
    }
  ],
  "prediksi_kebutuhan_bahan": [
    {
      "nama_bahan": "Biji Kopi Arabika House Blend",
      "satuan": "kg",
      "stok_prediksi_7_hari": 2.18,
      "estimasi_biaya_satuan": 185000.0,
      "status_prioritas": "Tinggi"
    }
  ],
  "rekomendasi_ai": {
    "mode_sumber": "gemini_live",
    "ringkasan_kondisi": "...",
    "jadwal_belanja_disarankan": ["..."],
    "total_anggaran_estimasi": 758125.0,
    "potensi_hemat_grosir": 60650.0,
    "catatan_strategis": "..."
  }
}
```

### Response Gagal Validasi (`400 Bad Request`)
```json
{
  "detail": "Quality Gate GAGAL! Skor kualitas data 72.5% berada di bawah batas minimum 85.0%."
}
```

---

## 2. Konsultasi Interaktif AI Advisor
- **Endpoint:** `POST /api/v1/chat-advisor`
- **Content-Type:** `application/json`

### Request Body
```json
{
  "pertanyaan": "Kalau modal belanja minggu ini cuma Rp500.000, bahan baku mana yang wajib saya dahulukan?",
  "konteks_analisis": {
    "total_anggaran_estimasi": 758125,
    "prediksi_kebutuhan_bahan": []
  }
}
```

### Response Sukses (`200 OK`)
```json
{
  "status": "success",
  "mode_sumber": "gemini_live",
  "jawaban": "..."
}
```