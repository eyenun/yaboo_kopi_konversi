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

```mermaid
flowchart TB
    subgraph AsIs["Kondisi Saat Ini (As-Is)"]
        direction TB
        A1["1. Transaksi dicatat di POS Santai Scale<br/>& stok dicatat manual di buku album"]
        A2["2. Pemilik memantau stok fisik menipis<br/>secara manual & instingtif"]
        A3["3. Belanja bahan baku harian mendadak<br/>(hand-to-mouth) tanpa jadwal"]
        A4["4. Rekapitulasi keuangan manual,<br/>hilang peluang diskon grosir & arus kas tidak stabil"]
        A1 --> A2 --> A3 --> A4
    end

    subgraph ToBe["Kondisi yang Dirancang (To-Be)"]
        direction TB
        B1["1. Pemilik mengunggah file CSV<br/>transaksi POS Santai Scale ke Web App"]
        B2["2. Sistem mengolah data menjadi dasbor<br/>visualisasi penjualan & ringkasan keuangan"]
        B3["3. Model ML (Demand Forecasting) memprediksi<br/>kebutuhan stok 7-14 hari ke depan"]
        B4["4. AI Advisor (Gemini API) menyusun<br/>jadwal & estimasi anggaran belanja mingguan"]
        B5["5. Pengadaan terstruktur, peluang diskon grosir,<br/>waktu pemilik hemat & arus kas stabil"]
        B1 --> B2 --> B3 --> B4 --> B5
    end
```