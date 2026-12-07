import io
import json
import os
import pickle
from typing import Any, Dict, List
import joblib
import pandas as pd
from app.services.analytics_aggregator import YabooAnalyticsAggregator
from app.services.csv_parser import DataQualityError, YabooPOSPreprocessor

DEFAULT_FEATURE_COLUMNS: List[str] = [
    "kopi_kg_lag1", "kopi_kg_lag2", "kopi_kg_lag3", "kopi_kg_lag7",
    "kopi_kg_roll7_mean", "kopi_kg_roll7_std", "kopi_kg_roll14_mean",
    "susu_liter_lag1", "susu_liter_lag2", "susu_liter_lag3", "susu_liter_lag7",
    "susu_liter_roll7_mean", "susu_liter_roll7_std", "susu_liter_roll14_mean",
    "krimer_kg_lag1", "krimer_kg_lag2", "krimer_kg_lag3", "krimer_kg_lag7",
    "krimer_kg_roll7_mean", "krimer_kg_roll7_std", "krimer_kg_roll14_mean",
    "powder_aren_kg_lag1", "powder_aren_kg_lag2", "powder_aren_kg_lag3", "powder_aren_kg_lag7",
    "powder_aren_kg_roll7_mean", "powder_aren_kg_roll7_std", "powder_aren_kg_roll14_mean",
    "sirup_liter_lag1", "sirup_liter_lag2", "sirup_liter_lag3", "sirup_liter_lag7",
    "sirup_liter_roll7_mean", "sirup_liter_roll7_std", "sirup_liter_roll14_mean",
    "hari_ke", "is_weekend", "tanggal_bulan", "is_payday",
]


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


def _build_inference_features(daily_df: pd.DataFrame) -> pd.DataFrame:
    """Membangun 39 fitur deret waktu sesuai build_timeseries_features.py milik Syahril."""
    df = daily_df.copy()
    df["tanggal"] = pd.to_datetime(df["tanggal"])
    df = df.sort_values("tanggal").reset_index(drop=True)

    df["hari_ke"] = df["tanggal"].dt.day_of_week
    df["is_weekend"] = (df["hari_ke"] >= 4).astype(int)
    df["tanggal_bulan"] = df["tanggal"].dt.day
    df["is_payday"] = ((df["tanggal_bulan"] >= 25) | (df["tanggal_bulan"] <= 5)).astype(int)

    materials = ["kopi_kg", "susu_liter", "krimer_kg", "powder_aren_kg", "sirup_liter"]
    for col in materials:
        shifted = df[col].shift(1)
        df[f"{col}_lag1"] = shifted.bfill().ffill().fillna(0.0).round(3)
        df[f"{col}_lag2"] = df[col].shift(2).bfill().ffill().fillna(0.0).round(3)
        df[f"{col}_lag3"] = df[col].shift(3).bfill().ffill().fillna(0.0).round(3)
        df[f"{col}_lag7"] = df[col].shift(7).bfill().ffill().fillna(0.0).round(3)

        df[f"{col}_roll7_mean"] = (
            shifted.rolling(window=7, min_periods=1).mean().bfill().ffill().fillna(0.0).round(3)
        )
        df[f"{col}_roll7_std"] = (
            shifted.rolling(window=7, min_periods=2).std().fillna(0.0).round(3)
        )
        df[f"{col}_roll14_mean"] = (
            shifted.rolling(window=14, min_periods=1).mean().bfill().ffill().fillna(0.0).round(3)
        )

    return df


def _predict_7_day_quantities(daily_df: pd.DataFrame) -> Dict[str, float]:
    """
    Memuat model Ridge Regression terlatih milik Syahril (.joblib / .pkl)
    di folder backend/app/models/ untuk memprediksi kebutuhan 5 bahan baku 7 hari ke depan.
    """
    recent_7 = daily_df.tail(7)
    baseline_7d = {
        "kopi_kg": max(round(float(recent_7["kopi_kg"].mean()) * 7, 2), 0.25),
        "susu_liter": max(round(float(recent_7["susu_liter"].mean()) * 7, 2), 1.0),
        "krimer_kg": max(round(float(recent_7["krimer_kg"].mean()) * 7, 2), 0.25),
        "powder_aren_kg": max(round(float(recent_7["powder_aren_kg"].mean()) * 7, 2), 0.25),
        "sirup_liter": max(round(float(recent_7["sirup_liter"].mean()) * 7, 2), 0.25),
    }

    service_dir = os.path.dirname(os.path.abspath(__file__))
    app_models_dir = os.path.abspath(os.path.join(service_dir, "..", "models"))
    root_models_dir = os.path.abspath(os.path.join(service_dir, "..", "..", "models"))

    model_path = None
    active_dir = None
    for folder in (app_models_dir, root_models_dir):
        if os.path.exists(folder):
            matches = [f for f in os.listdir(folder) if f.endswith((".joblib", ".pkl"))]
            if matches:
                model_path = os.path.join(folder, matches[0])
                active_dir = folder
                break

    if not model_path:
        return baseline_7d

    try:
        try:
            artifact = joblib.load(model_path)
        except Exception:
            with open(model_path, "rb") as f:
                artifact = pickle.load(f)

        # Ambil urutan 39 kolom fitur dari training_report.json jika tersedia
        feature_cols = DEFAULT_FEATURE_COLUMNS
        report_path = os.path.join(active_dir, "training_report.json")
        if os.path.exists(report_path):
            with open(report_path, "r", encoding="utf-8") as rf:
                report_data = json.load(rf)
                if "feature_columns" in report_data:
                    feature_cols = report_data["feature_columns"]

        if isinstance(artifact, dict) and "model" in artifact:
            model = artifact["model"]
            feature_cols = artifact.get("features", feature_cols)
        else:
            model = artifact
            if hasattr(model, "feature_names_in_"):
                feature_cols = list(model.feature_names_in_)

        feat_df = _build_inference_features(daily_df)
        latest_features = feat_df[feature_cols].iloc[[-1]]
        raw_preds = model.predict(latest_features)
        pred_values = raw_preds[0] if getattr(raw_preds, "ndim", 1) > 1 else raw_preds

        target_keys = ["kopi_kg", "susu_liter", "krimer_kg", "powder_aren_kg", "sirup_liter"]
        if hasattr(pred_values, "__len__") and len(pred_values) == len(target_keys):
            print(f"[ML Success] Prediksi 7 hari memakai model terlatih: {os.path.basename(model_path)}")
            return {
                key: max(round(float(val), 2), 0.1)
                for key, val in zip(target_keys, pred_values)
            }

        return baseline_7d

    except Exception as exc:
        print(f"[ML Pipeline Warning] Model gagal dijalankan ({exc}), memakai baseline rolling-7.")
        return baseline_7d


def run_pos_forecast_pipeline(file_bytes: bytes, filename: str) -> Dict[str, Any]:
    df_raw = _read_pos_bytes(file_bytes, filename)

    preprocessor = YabooPOSPreprocessor(min_quality_score=85.0)
    df_clean, quality_report = preprocessor.clean_and_validate(df_raw)
    daily_df = preprocessor.build_daily_ml_features(df_clean)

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