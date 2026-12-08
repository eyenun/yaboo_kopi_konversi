class AnalysisResponse {
  final String status;
  final String namaFileDiproses;
  final double totalOmsetPeriode;
  final double rataRataHarian;

  // Null berarti backend tidak menyediakan data laba.
  final double? totalLabaBersih;

  final double? skorKualitasData;
  final String? catatanAuditPii;

  final List<TrendPenjualan> trenPenjualan;
  final List<PrediksiKebutuhanBahan> prediksiKebutuhanBahan;
  final RekomendasiAI rekomendasiAI;
  final List<TopMenu> topMenu;
  final List<MetodePembayaran> metodePembayaran;

  // JSON asli untuk konteks AI Advisor.
  final Map<String, dynamic> rawJson;

  AnalysisResponse({
    required this.status,
    required this.namaFileDiproses,
    required this.totalOmsetPeriode,
    required this.rataRataHarian,
    this.totalLabaBersih,
    this.skorKualitasData,
    this.catatanAuditPii,
    required this.trenPenjualan,
    required this.prediksiKebutuhanBahan,
    required this.rekomendasiAI,
    this.topMenu = const [],
    this.metodePembayaran = const [],
    Map<String, dynamic>? rawJson,
  }) : rawJson = rawJson ?? const {};

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> mapOf(dynamic value) {
      return value is Map
          ? Map<String, dynamic>.from(value)
          : <String, dynamic>{};
    }

    List<T> parseList<T>(
      dynamic value,
      T Function(Map<String, dynamic>) parser,
    ) {
      if (value is! List) return <T>[];

      return value
          .whereType<Map>()
          .map((item) => parser(Map<String, dynamic>.from(item)))
          .toList();
    }

    double? optionalDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return AnalysisResponse(
      status: json['status']?.toString() ?? '',
      namaFileDiproses: json['nama_file_diproses']?.toString() ?? '',
      totalOmsetPeriode: optionalDouble(json['total_omset_periode']) ?? 0,
      rataRataHarian: optionalDouble(json['rata_rata_harian']) ?? 0,
      totalLabaBersih: optionalDouble(json['total_laba_bersih']),
      skorKualitasData: optionalDouble(json['skor_kualitas_data']),
      catatanAuditPii: json['catatan_audit_pii']?.toString(),
      trenPenjualan: parseList(json['tren_penjualan'], TrendPenjualan.fromJson),
      prediksiKebutuhanBahan: parseList(
        json['prediksi_kebutuhan_bahan'],
        PrediksiKebutuhanBahan.fromJson,
      ),
      rekomendasiAI: RekomendasiAI.fromJson(mapOf(json['rekomendasi_ai'])),
      topMenu: parseList(json['top_menu'], TopMenu.fromJson),
      metodePembayaran: parseList(
        json['metode_pembayaran'],
        MetodePembayaran.fromJson,
      ),
      rawJson: Map<String, dynamic>.from(json),
    );
  }
}

double _asDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();

  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();

  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class TrendPenjualan {
  final String tanggal;
  final double totalOmset;
  final int jumlahTransaksi;

  TrendPenjualan({
    required this.tanggal,
    required this.totalOmset,
    required this.jumlahTransaksi,
  });

  factory TrendPenjualan.fromJson(Map<String, dynamic> json) {
    return TrendPenjualan(
      tanggal: json['tanggal']?.toString() ?? '',
      totalOmset: _asDouble(json['total_omset']),
      jumlahTransaksi: _asInt(json['jumlah_transaksi']),
    );
  }
}

class PrediksiKebutuhanBahan {
  final String namaBahan;
  final String satuan;
  final double stokPrediksi7Hari;
  final double estimasiBiayaSatuan;
  final String statusPrioritas;

  PrediksiKebutuhanBahan({
    required this.namaBahan,
    required this.satuan,
    required this.stokPrediksi7Hari,
    required this.estimasiBiayaSatuan,
    required this.statusPrioritas,
  });

  factory PrediksiKebutuhanBahan.fromJson(Map<String, dynamic> json) {
    return PrediksiKebutuhanBahan(
      namaBahan: json['nama_bahan']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? '',
      stokPrediksi7Hari: _asDouble(json['stok_prediksi_7_hari']),
      estimasiBiayaSatuan: _asDouble(json['estimasi_biaya_satuan']),
      statusPrioritas: json['status_prioritas']?.toString() ?? '',
    );
  }
}

class RekomendasiAI {
  final String modeSumber;
  final String ringkasanKondisi;
  final List<String> jadwalBelanjaDisarankan;
  final double totalAnggaranEstimasi;
  final double potensiHematGrosir;
  final String catatanStrategis;

  RekomendasiAI({
    required this.modeSumber,
    required this.ringkasanKondisi,
    required this.jadwalBelanjaDisarankan,
    required this.totalAnggaranEstimasi,
    required this.potensiHematGrosir,
    required this.catatanStrategis,
  });

  factory RekomendasiAI.fromJson(Map<String, dynamic> json) {
    return RekomendasiAI(
      modeSumber: json['mode_sumber']?.toString() ?? '',
      ringkasanKondisi: json['ringkasan_kondisi']?.toString() ?? '',
      jadwalBelanjaDisarankan:
          (json['jadwal_belanja_disarankan'] as List? ?? [])
              .map((item) => item.toString())
              .toList(),
      totalAnggaranEstimasi: _asDouble(json['total_anggaran_estimasi']),
      potensiHematGrosir: _asDouble(json['potensi_hemat_grosir']),
      catatanStrategis: json['catatan_strategis']?.toString() ?? '',
    );
  }
}

class TopMenu {
  final String namaProduk;
  final int totalCup;
  final int jumlahTransaksi;
  final double totalOmsetIdr;
  final double kontribusiCupPct;

  TopMenu({
    required this.namaProduk,
    required this.totalCup,
    required this.jumlahTransaksi,
    required this.totalOmsetIdr,
    required this.kontribusiCupPct,
  });

  factory TopMenu.fromJson(Map<String, dynamic> json) {
    return TopMenu(
      namaProduk: json['nama_produk']?.toString() ?? '',
      totalCup: _asInt(json['total_cup']),
      jumlahTransaksi: _asInt(json['jumlah_transaksi']),
      totalOmsetIdr: _asDouble(json['total_omset_idr']),
      kontribusiCupPct: _asDouble(json['kontribusi_cup_pct']),
    );
  }
}

class MetodePembayaran {
  final String metodeBayar;
  final int jumlahTransaksi;
  final double totalNominalIdr;
  final double persentaseTrx;

  MetodePembayaran({
    required this.metodeBayar,
    required this.jumlahTransaksi,
    required this.totalNominalIdr,
    required this.persentaseTrx,
  });

  factory MetodePembayaran.fromJson(Map<String, dynamic> json) {
    return MetodePembayaran(
      metodeBayar: json['metode_bayar']?.toString() ?? '',
      jumlahTransaksi: _asInt(json['jumlah_transaksi']),
      totalNominalIdr: _asDouble(json['total_nominal_idr']),
      persentaseTrx: _asDouble(json['persentase_trx']),
    );
  }
}
