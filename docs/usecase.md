## Perbandingan Proses Bisnis (*As-Is* vs *To-Be*) – UMKM Yaboo Kopi

### 1. Tabel Perbandingan Aspek Proses Bisnis

| Aspek Proses Bisnis | Kondisi Saat Ini (*As-Is*) | Kondisi yang Dirancang (*To-Be*) |
| :--- | :--- | :--- |
| **Pola Pengadaan & Jadwal Belanja Bahan Baku** | Pembelian bahan baku dilakukan secara harian dan mendadak/reaktif (*hand-to-mouth*) setiap kali stok habis tanpa jadwal yang terstruktur. | Pengadaan bahan baku dilakukan secara terencana dan berkala (mingguan) mengikuti jadwal belanja terstruktur yang dirumuskan oleh AI Advisor (Gemini API). |
| **Metode Penentuan Kebutuhan Stok** | Kebutuhan belanja ditentukan secara instingtif oleh pemilik saat melihat stok fisik menipis, dengan pencatatan stok masih dilakukan secara manual pada buku album tanpa memanfaatkan data penjualan POS. | Kebutuhan kuantitas stok bahan baku utama (seperti kopi, susu, dan sirup) untuk periode 7–14 hari ke depan diprediksi secara otomatis menggunakan model Machine Learning (*Demand Forecasting*) berbasis riwayat transaksi. |
| **Pengolahan & Rekapitulasi Data Transaksi** | Transaksi harian dicatat melalui aplikasi POS Santai Scale, tetapi proses rekapitulasi data operasional, penjualan, dan keuangan kedai masih dilakukan secara manual tanpa visualisasi analitik. | Pemilik mengunggah file ekspor CSV transaksi POS Santai Scale ke aplikasi web, lalu sistem mengolahnya secara otomatis menjadi dasbor visualisasi tren penjualan harian dan ringkasan keuangan interaktif. |
| **Perencanaan Anggaran & Arus Kas (*Cash Flow*)** | Arus kas tidak stabil dan biaya operasional boros karena pola belanja eceran harian menghilangkan potensi potongan harga (diskon) pembelian grosir. | AI Advisor menghasilkan estimasi anggaran belanja mingguan yang terukur sehingga pengeluaran kas lebih terkontrol, membuka peluang diskon pembelian grosir, dan memulihkan stabilitas arus kas. |
| **Alokasi Waktu & Fokus Operasional Pemilik** | Waktu dan energi pemilik kedai (Kak Dani) banyak tersita setiap hari untuk memantau stok tipis, berbelanja bahan baku harian, dan merekap data secara manual. | Waktu operasional pemilik lebih hemat karena rekapitulasi data, kalkulasi stok, dan rencana belanja dibantu sistem secara otomatis, sehingga fokus dapat dialihkan ke strategi pengembangan bisnis. |

### 2. Diagram Alur Transformasi Proses Bisnis

### Diagram Alur Transformasi Digitalisasi (*To-Be*)

```mermaid
flowchart TD
    subgraph S1["1. Tahap Input & Validasi Data (Pemilik / Frontend)"]
        A["Pemilik Kedai (Kak Dani) mengekspor<br/>data transaksi harian dari POS Santai Scale"] --> B["Unggah berkas CSV ke<br/>Antarmuka Web Dasbor"]
        B --> C{"Validasi Format<br/>Berkas CSV"}
        C -- "Tidak Valid<br/>(Non-CSV / Kolom Rusak)" --> D["Tampilkan peringatan:<br/>'Format berkas tidak sesuai'"]
        D -.-> B
    end

    subgraph S2["2. Tahap Pemrosesan Analitik & AI (Backend FastAPI)"]
        C -- "Valid" --> E["REST API Backend (FastAPI)<br/>menerima & meneruskan data"]
        E --> F["Modul Data Science:<br/>Data Wrangling & Agregasi Keuangan"]
        F --> G["Model ML (Demand Forecasting):<br/>Prediksi kebutuhan stok 7–14 hari ke depan<br/>(kopi, susu, sirup)"]
        G --> H{"Integrasi Modul Gen AI<br/>(Gemini API + System Prompt)"}
        H -- "Berhasil" --> I["AI Advisor merumuskan narasi jadwal<br/>& estimasi anggaran belanja mingguan"]
        H -- "Timeout / Rate Limit" --> J["Mekanisme Fallback Backend:<br/>Rekomendasi berbasis pola aturan<br/>(Rule-Based) & opsi Retry"]
    end

    subgraph S3["3. Tahap Penyajian & Transformasi Operasional"]
        F --> K["Dasbor Web Interaktif:<br/>Grafik tren penjualan harian,<br/>ringkasan keuangan, prediksi stok & rencana belanja"]
        I --> K
        J --> K
        K --> L["Kak Dani mengeksekusi belanja bahan baku<br/>secara terstruktur & berkala (mingguan)"]
        L --> M["Dampak Bisnis:<br/>Arus kas stabil, peluang diskon grosir,<br/>& waktu operasional pemilik lebih efisien"]
    end
```

Alur transformasi digitalisasi (*To-Be*) di atas mencakup tiga tahapan utama yang saling terintegrasi:

* **Tahap Input & Validasi Data:** Menggantikan rekapitulasi manual dengan mengunggah ekspor CSV transaksi POS Santai Scale ke aplikasi web, dilengkapi validasi format otomatis sebelum diproses lebih lanjut.
* **Tahap Pemrosesan Analitik & AI:** Backend FastAPI mengorkestrasi pembersihan data, kalkulasi model *Demand Forecasting* untuk memproyeksikan stok 7–14 hari ke depan, serta penerjemahan angka prediksi menjadi jadwal dan anggaran belanja mingguan melalui Gemini API (dengan cadangan *rule-based fallback* jika terjadi *timeout* atau *rate limit*).
* **Tahap Penyajian & Transformasi Operasional:** Seluruh hasil analitik dan rekomendasi disajikan pada dasbor interaktif sebagai dasar bagi pemilik kedai (Kak Dani) untuk beralih dari pembelian harian (*hand-to-mouth*) ke pengadaan mingguan yang terukur, sehingga menekan pemborosan biaya dan menstabilkan arus kas.