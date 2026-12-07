import io
import os
from typing import Any, Dict
import joblib
import pandas as pd
from app.services.analytics_aggregator import YabooAnalyticsAggregator
from app.services.csv_parser import DataQualityError, YabooPOSPreprocessor


def _read_pos_bytes(file_bytes: bytes, filename: str) -> pd.DataFrame:
    """Membaca unggahan POS baik format Excel (.xlsx/.xls) maupun CSV (, atau ;)."""
    lower_name = filename.lower()
    if lower_name.endswith((".xlsx", ".xls")):
        try:
            return pd.read_excel(io.BytesIO(file_bytes), sheet_name=0)
        except Exception as exc:
            raise DataQualityError(f"Gagal membaca berkas Excel POS: {str(exc)}")

    for encoding in ("utf-8-sig", "utf-8", "latin-1"):
        try:
            df = pd.read_csv(io.BytesIO(file_bytes), encoding=encoding)
            if len(df.columns) == 1:
                df_semi = pd.read_csv(io.BytesIO(file_bytes), sep=";", encoding=encoding)
                if len(df_semi.columns) > 1:
                    return df_semi
            return df
        except UnicodeDecodeError:
            continue
    raise DataQualityError("Format encoding berkas CSV tidak didukung. Gunakan UTF-8.")


def _predict_7_day_quantities(daily_df: pd.DataFrame) -> Dict[str, float]:
    """
    Menghitung proyeksi kebutuhan 7 hari untuk 5 bahan baku asli Yaboo Kopi.
    Otomatis memakai model terlatih Syahril (.joblib) jika tersedia di backend/models/,
    dan menggunakan rata-rata bergerak 7 hari terakhir sebagai baseline aman.
    """
    service_dir = os.path.dirname(os.path.abspath(__file__))
    model_path = os.path.abspath(
        os.path.join(service_dir, "..", "..", "models", "stock_forecaster.joblib")
    )

    if os.path.exists(model_path):
        try:
            artifact = joblib.load(model_path)
            if isinstance(artifact, dict) and "model" in artifact and "features" in artifact:
                latest_features = daily_df[artifact["features"]].iloc[[-1]]
                preds = artifact["model"].predict(latest_features)[0]
                targets = artifact.get(
                    "targets",
                    ["kopi_kg", "susu_liter", "krimer_kg", "powder_aren_kg", "sirup_liter"],
                )
                return {t: max(round(float(val), 2), 0.1) for t, val in zip(targets, preds)}
        except Exception as exc:
            print(f"[ML Pipeline Warning] Model .joblib gagal dimuat, fallback ke rolling-7: {exc}")

    recent_7 = daily_df.tail(7)
    return {
        "kopi_kg": max(round(float(recent_7["kopi_kg"].mean()) * 7, 2), 0.25),
        "susu_liter": max(round(float(recent_7["susu_liter"].mean()) * 7, 2), 1.0),
        "krimer_kg": max(round(float(recent_7["krimer_kg"].mean()) * 7, 2), 0.25),
        "powder_aren_kg": max(round(float(recent_7["powder_aren_kg"].mean()) * 7, 2), 0.25),
        "sirup_liter": max(round(float(recent_7["sirup_liter"].mean()) * 7, 2), 0.25),
    }


def run_pos_forecast_pipeline(file_bytes: bytes, filename: str) -> Dict[str, Any]:
    df_raw = _read_pos_bytes(file_bytes, filename)

    preprocessor = YabooPOSPreprocessor(min_quality_score=85.0)
    df_clean, quality_report = preprocessor.clean_and_validate(df_raw)
    daily_df = preprocessor.build_daily_ml_features(df_clean)

    # Jalankan agregator analitik milik Ellen di atas data yang baru diunggah
    aggregator = YabooAnalyticsAggregator(df_trx=df_clean, df_daily=daily_df)
    top_menus = aggregator.get_top_menus(top_n=5)
    try:
        payment_methods = aggregator.get_payment_methods()
    except KeyError:
        payment_methods = []

    total_omset_periode = round(float(daily_df["total_omset_idr"].sum()), 2)
    total_laba_bersih = round(float(daily_df["laba_bersih_idr"].sum()), 2)
    rata_rata_harian = round(float(daily_df["total_omset_idr"].mean()), 2)

    tren_penjualan = [
        {
            "tanggal": str(row["tanggal"]),
            "total_omset": float(row["total_omset_idr"]),
            "jumlah_transaksi": int(row["jumlah_transaksi"]),
        }
        for _, row in daily_df.iterrows()
    ]

    qty_7d = _predict_7_day_quantities(daily_df)

    prediksi_kebutuhan_bahan = [
        {
            "nama_bahan": "Biji Kopi Arabika House Blend",
            "satuan": "kg",
            "stok_prediksi_7_hari": qty_7d["kopi_kg"],
            "estimasi_biaya_satuan": 185000.0,
            "status_prioritas": "Tinggi" if qty_7d["kopi_kg"] >= 1.5 else "Sedang",
        },
        {
            "nama_bahan": "Susu UHT Full Cream",
            "satuan": "liter",
            "stok_prediksi_7_hari": qty_7d["susu_liter"],
            "estimasi_biaya_satuan": 19500.0,
            "status_prioritas": "Tinggi" if qty_7d["susu_liter"] >= 10.0 else "Sedang",
        },
        {
            "nama_bahan": "Powder Gula Aren",
            "satuan": "kg",
            "stok_prediksi_7_hari": qty_7d["powder_aren_kg"],
            "estimasi_biaya_satuan": 65000.0,
            "status_prioritas": "Tinggi" if qty_7d["powder_aren_kg"] >= 1.5 else "Sedang",
        },
        {
            "nama_bahan": "Krimer Nabati (Non-Dairy Creamer)",
            "satuan": "kg",
            "stok_prediksi_7_hari": qty_7d["krimer_kg"],
            "estimasi_biaya_satuan": 48000.0,
            "status_prioritas": "Sedang" if qty_7d["krimer_kg"] >= 1.0 else "Aman",
        },
        {
            "nama_bahan": "Sirup Perisa (Caramel/Butterscotch/Vanilla)",
            "satuan": "liter",
            "stok_prediksi_7_hari": qty_7d["sirup_liter"],
            "estimasi_biaya_satuan": 85000.0,
            "status_prioritas": "Sedang" if qty_7d["sirup_liter"] >= 1.0 else "Aman",
        },
    ]

    stripped_cols = quality_report.get("pii_columns_stripped", [])
    if stripped_cols:
        catatan_audit_pii = (
            f"Audit Privasi: {len(stripped_cols)} kolom PII ({', '.join(stripped_cols)}) otomatis disanitasi."
        )
    else:
        catatan_audit_pii = "Audit Privasi: Aman (tidak ditemukan atribut PII pelanggan)."

    return {
        "nama_file_diproses": filename,
        "total_omset_periode": total_omset_periode,
        "total_laba_bersih": total_laba_bersih,
        "rata_rata_harian": rata_rata_harian,
        "tren_penjualan": tren_penjualan,
        "prediksi_kebutuhan_bahan": prediksi_kebutuhan_bahan,
        "skor_kualitas_data": quality_report.get("quality_score_pct"),
        "catatan_audit_pii": catatan_audit_pii,
        "top_menu": top_menus,
        "metode_pembayaran": payment_methods,
    }