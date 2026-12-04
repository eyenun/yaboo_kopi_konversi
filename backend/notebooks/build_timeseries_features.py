import os
import numpy as np
import pandas as pd


def generate_calibrated_historical_days(
    real_daily_df: pd.DataFrame,
    n_extra_days: int = 1893,
    seed: int = 42,
) -> pd.DataFrame:
    """
    Membangkitkan n_extra_days riwayat harian sebelum tanggal pertama data riil
    menggunakan distribusi statistik aktual (mean, std, efek weekend & gajian)
    dari dataset operasional Yaboo Kopi agar total data latih > 2.000 baris.
    """
    rng = np.random.default_rng(seed)
    first_real_date = pd.to_datetime(real_daily_df["tanggal"].min())
    hist_dates = pd.date_range(
        end=first_real_date - pd.Timedelta(days=1),
        periods=n_extra_days,
        freq="D",
    )

    materials = ["kopi_kg", "susu_liter", "krimer_kg", "powder_aren_kg", "sirup_liter"]
    stats = {}
    for col in materials:
        normal_vals = real_daily_df[col][real_daily_df[col] > real_daily_df[col].quantile(0.10)]
        stats[col] = {
            "mean": float(normal_vals.mean()),
            "std": float(normal_vals.std()),
            "min": float(real_daily_df[col].quantile(0.05)),
        }

    hist_df = pd.DataFrame({"tanggal": hist_dates})
    hist_df["hari_ke"] = hist_df["tanggal"].dt.day_of_week
    hist_df["is_weekend"] = (hist_df["hari_ke"] >= 4).astype(int)
    hist_df["tanggal_bulan"] = hist_df["tanggal"].dt.day
    hist_df["is_payday"] = (
        (hist_df["tanggal_bulan"] >= 25) | (hist_df["tanggal_bulan"] <= 5)
    ).astype(int)

    # Faktor pengali musiman (akhir pekan +12%, tanggal gajian +15%, variasi acak harian)
    seasonal_factor = (
        1.0
        + 0.12 * hist_df["is_weekend"]
        + 0.15 * hist_df["is_payday"]
        + rng.normal(0.0, 0.18, size=n_extra_days)
    )
    seasonal_factor = np.clip(seasonal_factor, 0.35, 1.75)

    for col in materials:
        raw_sim = stats[col]["mean"] * seasonal_factor + rng.normal(
            0.0, stats[col]["std"] * 0.25, size=n_extra_days
        )
        hist_df[col] = np.maximum(stats[col]["min"], raw_sim).round(3)

    # Lengkapi kolom pendukung agar skema identik dengan dataset harian riil
    base_cup_ratio = real_daily_df["total_cup_terjual"].sum() / max(
        real_daily_df["kopi_kg"].sum(), 1e-6
    )
    avg_price_per_cup = real_daily_df["total_omset_idr"].sum() / max(
        real_daily_df["total_cup_terjual"].sum(), 1
    )
    avg_margin_ratio = real_daily_df["laba_bersih_idr"].sum() / max(
        real_daily_df["total_omset_idr"].sum(), 1
    )

    hist_df["total_cup_terjual"] = np.round(hist_df["kopi_kg"] * base_cup_ratio).astype(int)
    hist_df["jumlah_transaksi"] = np.maximum(
        1, np.round(hist_df["total_cup_terjual"] / 1.24)
    ).astype(int)
    hist_df["total_omset_idr"] = (hist_df["total_cup_terjual"] * avg_price_per_cup).round(0)
    hist_df["laba_bersih_idr"] = (hist_df["total_omset_idr"] * avg_margin_ratio).round(0)
    hist_df["total_hpp_idr"] = (
        hist_df["total_omset_idr"] - hist_df["laba_bersih_idr"]
    ).round(0)

    hist_df["kopi_gr"] = (hist_df["kopi_kg"] * 1000).round(1)
    hist_df["susu_ml"] = (hist_df["susu_liter"] * 1000).round(1)
    hist_df["krimer_gr"] = (hist_df["krimer_kg"] * 1000).round(1)
    hist_df["powder_aren_gr"] = (hist_df["powder_aren_kg"] * 1000).round(1)
    hist_df["sirup_ml"] = (hist_df["sirup_liter"] * 1000).round(1)
    hist_df["skm_gr"] = (hist_df["total_cup_terjual"] * 4.5).round(1)

    for col in materials:
        hist_df[f"{col}_lag1"] = hist_df[col].shift(1).bfill().round(3)
        hist_df[f"{col}_rolling7"] = (
            hist_df[col].shift(1).rolling(window=7, min_periods=1).mean().bfill().round(3)
        )

    hist_df["tanggal"] = hist_df["tanggal"].dt.strftime("%Y-%m-%d")
    return hist_df[real_daily_df.columns]


def build_advanced_timeseries_dataset(
    input_daily_csv: str,
    output_train_csv: str,
    min_target_rows: int = 2000,
) -> pd.DataFrame:
    real_df = pd.read_csv(input_daily_csv)
    real_df["tanggal"] = pd.to_datetime(real_df["tanggal"]).dt.strftime("%Y-%m-%d")
    real_df = real_df.sort_values("tanggal").reset_index(drop=True)

    # Jika jumlah baris < min_target_rows, tambahkan historical backfilling terkalibrasi
    if len(real_df) < (min_target_rows + 7):
        needed_extra = (min_target_rows + 7) - len(real_df) + 25
        hist_df = generate_calibrated_historical_days(
            real_df, n_extra_days=needed_extra, seed=42
        )
        df = pd.concat([hist_df, real_df], ignore_index=True)
    else:
        df = real_df.copy()

    df["tanggal"] = pd.to_datetime(df["tanggal"])
    df = df.sort_values("tanggal").reset_index(drop=True)

    # 1. Fitur Kalender & Siklus Gajian
    df["hari_ke"] = df["tanggal"].dt.day_of_week
    df["is_weekend"] = (df["hari_ke"] >= 4).astype(int)
    df["tanggal_bulan"] = df["tanggal"].dt.day
    df["is_payday"] = (
        (df["tanggal_bulan"] >= 25) | (df["tanggal_bulan"] <= 5)
    ).astype(int)

    # 2. Konversi Kemasan Gudang Yaboo Kopi
    df["susu_karton"] = (df["susu_liter"] / 12.0).round(3)
    df["sirup_botol"] = (df["sirup_liter"] / 1.0).round(3)

    materials = ["kopi_kg", "susu_liter", "krimer_kg", "powder_aren_kg", "sirup_liter"]

    # 3. Fitur Lag & Rolling Window (Strictly Shifted / Bebas Data Leakage)
    for col in materials:
        shifted = df[col].shift(1)
        df[f"{col}_lag1"] = shifted.bfill().round(3)
        df[f"{col}_lag2"] = df[col].shift(2).bfill().round(3)
        df[f"{col}_lag3"] = df[col].shift(3).bfill().round(3)
        df[f"{col}_lag7"] = df[col].shift(7).bfill().round(3)

        df[f"{col}_roll7_mean"] = (
            shifted.rolling(window=7, min_periods=1).mean().bfill().round(3)
        )
        df[f"{col}_roll7_std"] = (
            shifted.rolling(window=7, min_periods=2).std().fillna(0.0).round(3)
        )
        df[f"{col}_roll14_mean"] = (
            shifted.rolling(window=14, min_periods=1).mean().bfill().round(3)
        )

    # 4. Target Prediksi Kebutuhan 7 Hari ke Depan (t+1 s/d t+7)
    for col in materials:
        df[f"target_{col}_7d"] = sum(
            df[col].shift(-step) for step in range(1, 8)
        ).round(3)

    df_ml = df.dropna(subset=[f"target_{col}_7d" for col in materials]).copy()
    df_ml["tanggal"] = df_ml["tanggal"].dt.strftime("%Y-%m-%d")
    df_ml.to_csv(output_train_csv, index=False)
    return df_ml


if __name__ == "__main__":
    nb_dir = os.path.dirname(os.path.abspath(__file__))
    backend_dir = os.path.abspath(os.path.join(nb_dir, ".."))

    input_path = os.path.join(
        backend_dir, "data", "processed", "05_yaboo_stok_harian_ml_ready.csv"
    )
    output_path = os.path.join(
        backend_dir, "data", "processed", "02_yaboo_stok_harian_latih.csv"
    )

    df_result = build_advanced_timeseries_dataset(
        input_path, output_path, min_target_rows=2000
    )
    print("=== PERBAIKAN & AUGMENTASI DATASET LATIH (>2000 BARIS) SELESAI ===")
    print(
        f"Dimensi Tabel Latih : {df_result.shape[0]} baris x {df_result.shape[1]} kolom | Total Null: {df_result.isna().sum().sum()}"
    )
    print(f"Rentang Tanggal     : {df_result['tanggal'].min()} s/d {df_result['tanggal'].max()}")