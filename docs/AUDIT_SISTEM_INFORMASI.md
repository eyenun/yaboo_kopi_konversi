# KERTAS KERJA AUDIT SISTEM INFORMASI (AUDIT WORKING PAPER)
**Proyek:** Yaboo Kopi AI Cashflow & Inventory  
**Mitra Objek Audit:** UMKM Yaboo Kopi Palu  
**Kerangka Kerja & Standar:** COBIT 2019 & ISO/IEC 27001  
**Auditor:** Gaida Muthmainnah — NIM F52124023 (*Data Science Specialist 1 / ETL & Data Quality Lead* – Tim A26-CS216)  
**Tanggal Pelaksanaan Audit:** 28 Oktober – 09 Desember 2026  

---

## 1. Tujuan & Ruang Lingkup Audit
Audit sistem informasi ini dilaksanakan untuk mengevaluasi tata kelola data transaksi *Point of Sale* (POS), pengendalian privasi dan kerahasiaan data mitra, integritas kalkulasi kecerdasan buatan (*Machine Learning* & *Generative AI*), serta keandalan layanan pada sistem pendukung keputusan pengadaan bahan baku UMKM Yaboo Kopi.

**Objek Teknis yang Diaudit:**
1. Modul Prapemrosesan & Sanitasi Data (`backend/app/services/csv_parser.py`)
2. Modul Kontrak Skema & Validasi Endpoint API (`backend/app/schemas/payload.py`, `backend/app/schemas/ds_schema.py`, & `backend/app/api/endpoints.py`)
3. Modul Rekayasa Fitur & Peramalan Stok (`backend/app/services/ml_pipeline.py` & `build_timeseries_features.py`)
4. Modul Layanan Gemini AI & Mekanisme Cadangan (`backend/app/services/gemini_service.py` & `fallback_service.py`)
5. Konfigurasi Keamanan Repositori & Data Uji (`.gitignore`, `.env`, & `generate_synthetic_pos.py`)
6. Dataset Operasional Mitra (`rekap_per_transaksi_2026-11-23.xlsx` / `01_yaboo_real_transaksi_clean.csv` — 4.748 transaksi selama 139 hari operasional)

---

## 2. Kriteria Audit (COBIT 2019 & ISO/IEC 27001)
1. **COBIT 2019 – APO14 (*Managed Data*) & ISO/IEC 27001 (*Integrity*):** Memastikan kualitas, keutuhan, dan akurasi perhitungan data transaksi sebelum digunakan untuk pengambilan keputusan pengadaan.
2. **COBIT 2019 – DSS05 (*Managed Security Services*) & ISO/IEC 27001 (*Confidentiality*):** Melindungi informasi identitas pribadi sensitif (*Personally Identifiable Information* / PII) pelanggan/kasir serta kredensial akses API dari kebocoran.
3. **COBIT 2019 – DSS04 (*Managed Continuity*) & ISO/IEC 27001 (*Availability*):** Menjamin kelangsungan fungsi rekomendasi belanja saat layanan eksternal (Google Gemini API atau koneksi internet) tidak tersedia.
4. **COBIT 2019 – BAI07 (*Managed IT Change Acceptance & Transitioning*):** Memastikan seluruh perubahan dan integrasi layanan API teruji secara terstruktur melalui pengujian *black-box* (Swagger UI) dan *edge-case testing*.

---

## 3. Matriks Pengujian Kontrol (Audit Control Matrix)

| ID Kontrol | Referensi Standar | Objek Kode / Konfigurasi | Prosedur Pengujian Audit | Hasil Aktual & Bukti | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **AUD-01** | COBIT **DSS05** / ISO 27001 **Confidentiality** | `csv_parser.py` (`YabooPOSPreprocessor`) | Mengaudit eksekusi prapemrosesan 4.748 transaksi riil dan memeriksa muatan respons JSON pada `POST /api/v1/analyze-pos`. | Sistem otomatis menghapus 4 atribut PII (`pelanggan`, `no._hp`, `alamat`, `kasir`) dan mencatat status `"Audit Privasi: Aman (tidak ditemukan atribut PII pelanggan)."`. *(Bukti: `02_audit_pii_quality_dan_fallback.png`)* | **PASS** |
| **AUD-02** | COBIT **DSS05** / ISO 27001 **Confidentiality** | `.gitignore`, `.env`, & `generate_synthetic_pos.py` | Memeriksa pelacakan Git (`git status` & `.gitignore`) untuk memastikan `GEMINI_API_KEY` tidak terekspos serta memverifikasi ketersediaan data sintetis untuk pengujian lintas tim. | Berkas `.env` diblokir oleh `.gitignore` sehingga terisolasi di lingkungan lokal, dan 1.200 transaksi sintetis tersedia untuk pengujian tim tanpa mengekspos data asli mitra. *(Bukti: `04_audit_gitignore_env.png`)* | **PASS** |
| **AUD-03** | COBIT **APO14** / ISO 27001 **Integrity** | `endpoints.py` & `csv_parser.py` (`min_quality_score = 85.0`) | Menguji unggahan berkas transaksi bersih (`.csv`) serta berkas format tidak diizinkan (`.xlsx`) dan berkas rusak (`backend/tests/edge_cases/`). | Berkas valid meraih `"skor_kualitas_data": 100` (`0` duplikat); berkas `.xlsx` ditolak terkendali dengan status HTTP `400 Bad Request` (`"Format berkas harus berupa .csv"`). *(Bukti: `01_audit_api_200_dan_omset.png`, `02_audit_pii_quality_dan_fallback.png`, & `03_audit_validasi_input_400.png`)* | **PASS** |
| **AUD-04** | COBIT **APO14** / ISO 27001 **Integrity** | `ml_pipeline.py` & `analytics_aggregator.py` | Memverifikasi konsistensi agregasi finansial dan kalkulasi anggaran belanja bahan baku terhadap risiko halusinasi LLM. | Sistem mengagregasi omset periode **Rp 85.536.000** (rata-rata **Rp 615.366,91/hari**), laba bersih **Rp 57.759.528**, serta menghitung estimasi anggaran belanja **Rp 509.960** dan potensi hemat grosir **Rp 40.796,8** secara deterministik di Python. *(Bukti: `01_audit_api_200_dan_omset.png` & `02_audit_pii_quality_dan_fallback.png`)* | **PASS** |
| **AUD-05** | COBIT **DSS04** / ISO 27001 **Availability** | `gemini_service.py` & `fallback_service.py` | Mensimulasikan kondisi layanan Google Gemini API nonaktif (`"gemini_configured": false`) saat memanggil `POST /api/v1/analyze-pos`. | Sistem tidak mengalami *crash*, otomatis beralih ke mode cadangan (`"mode_sumber": "mock_setup"` / *rule-based fallback*), dan tetap menghasilkan prediksi stok 7 hari serta jadwal belanja operasional. *(Bukti: `02_audit_pii_quality_dan_fallback.png`)* | **PASS** |
| **AUD-06** | COBIT **BAI07** / ISO 27001 **Integrity** | `docs/API_CONTRACT.md`, `payload.py`, & Swagger UI | Menguji kesesuaian kontrak skema Pydantic serta status respons endpoint FastAPI (`200 OK` dan `400 Bad Request`). | Seluruh endpoint berjalan sesuai kontrak integrasi dan siap dikonsumsi oleh lapisan antarmuka pengguna (*frontend*). *(Bukti: `01_audit_api_200_dan_omset.png` & `03_audit_validasi_input_400.png`)* | **PASS** |

---

## 4. Evaluasi Tingkat Kapabilitas (COBIT 2019 Capability Level)

| Domain COBIT 2019 | Kondisi Awal (*As-Is*) | Kondisi Pasca-Implementasi (*To-Be*) | Capaian Level |
| :--- | :--- | :--- | :--- |
| **APO14** (*Managed Data*) | Pencatatan transaksi POS tidak divalidasi mutunya; perencanaan belanja bahan baku dilakukan secara perkiraan manual tanpa perhitungan kebutuhan. | Validasi otomatis *Data Quality Gate* (skor 100%, 0 duplikat), rekayasa dataset deret waktu 68 fitur (*zero data leakage*), dan kalkulasi kebutuhan 5 bahan baku secara deterministik. | Level 1 menjadi **Level 3 (*Defined*)** |
| **DSS05** (*Managed Security*) | Ekspor data mentah POS memuat nama pelanggan, nomor HP, alamat, dan nama kasir tanpa penyaringan privasi. | Penghapusan otomatis 4 kolom PII sebelum pemrosesan eksternal, arsitektur *stateless*, isolasi kredensial `.env`, serta pembangkitan 1.200 data sintetis untuk pengujian. | Level 0 menjadi **Level 2 (*Managed*)** |
| **DSS04** (*Managed Continuity*) | Proses perencanaan pengadaan terhenti apabila pengelola kedai tidak sempat merekap catatan harian secara manual. | Ketersediaan mekanisme cadangan deterministik (*rule-based fallback* / `mock_setup`) saat layanan AI eksternal tidak tersedia. | Level 1 menjadi **Level 2 (*Managed*)** |
| **BAI07** (*Change Acceptance*) | Belum tersedia kontrak integrasi data maupun pengujian kendali mutu terstruktur. | Tersedia kontrak skema Pydantic (`payload.py` & `ds_schema.py`), pengujian Swagger UI (`200 OK` & `400`), dan pengujian SQA *edge-case*. | Level 0 menjadi **Level 2 (*Managed*)** |

---

## 5. Temuan Audit (*Audit Findings*) & Rekomendasi Tindak Lanjut
1. **Temuan 1 – Belum Diterapkannya Otentikasi Token pada API Lokal (ISO 27001 Access Control / COBIT DSS05):**
   - *Kondisi & Risiko:* Pada tahap prototipe lokal, titik akhir REST API dijalankan tanpa mekanisme otentikasi pengguna (*Bearer Token / JWT*).
   - *Rekomendasi:* Pada tahap implementasi server produksi (*cloud*), tambahkan otentikasi berbasis token dan pembatasan hak akses (*Role-Based Access Control*) antara peran Pemilik (*Owner*) dan Kasir.
2. **Temuan 2 – Penggunaan Protokol HTTP pada Pengujian Jaringan Lokal (ISO 27001 Cryptography / COBIT DSS05):**
   - *Kondisi & Risiko:* Komunikasi antara antarmuka klien dan server lokal selama pengujian menggunakan protokol HTTP standar.
   - *Rekomendasi:* Wajib mengaktifkan sertifikat SSL/TLS (**HTTPS**) saat layanan di-*deploy* ke server produksi agar seluruh pertukaran data transaksi POS terenkripsi selama transit.

---

## 6. Lampiran Bukti Pengujian Audit
- **Lampiran 1:** `docs/audit_evidence/01_audit_api_200_dan_omset.png` — Eksekusi Swagger UI `POST /api/v1/analyze-pos` (HTTP `200 OK` & Omset Rp 85.536.000)
- **Lampiran 2:** `docs/audit_evidence/02_audit_pii_quality_dan_fallback.png` — Hasil JSON Aktual (`skor_kualitas_data: 100`, `Audit Privasi: Aman`, & Mode Cadangan `mock_setup`)
- **Lampiran 3:** `docs/audit_evidence/03_audit_validasi_input_400.png` — Pengujian Penolakan Format Non-CSV (HTTP `400 Bad Request`)
- **Lampiran 4:** `docs/audit_evidence/04_audit_gitignore_env.png` — Konfigurasi Pengecualian Berkas Kredensial `.env` pada `.gitignore`

---
**Disusun dan Diverifikasi oleh:**  
**Gaida Muthmainnah (NIM F52124023)** — *Auditor & Data Science Specialist 1 (Tim A26-CS216)*