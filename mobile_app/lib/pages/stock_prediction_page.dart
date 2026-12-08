import 'package:flutter/material.dart';

import '../models/analysis_response.dart';
import '../widgets/shared_widgets.dart';

class StockPredictionPage extends StatelessWidget {
  final AnalysisResponse? analysis;

  const StockPredictionPage({super.key, required this.analysis});

  Widget _buildStockCard(PrediksiKebutuhanBahan item) {
    final color = priorityColor(item.statusPrioritas);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEFE5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.namaBahan,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.statusPrioritas,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 25, color: borderColor),
          const Text(
            'Kebutuhan belanja 7 hari',
            style: TextStyle(fontSize: 11, color: mutedColor),
          ),
          const SizedBox(height: 5),
          Text(
            '${formatNumber(item.stokPrediksi7Hari)} ${item.satuan}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimasi biaya satuan',
                style: TextStyle(fontSize: 11, color: mutedColor),
              ),
              Text(
                formatRupiah(item.estimasiBiayaSatuan),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation() {
    final advice = analysis!.rekomendasiAI;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEFE5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3D5C0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: primaryColor),
              SizedBox(width: 10),
              Text(
                'Rekomendasi Pengadaan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            advice.catatanStrategis.isEmpty
                ? 'Catatan strategis belum tersedia.'
                : advice.catatanStrategis,
            style: const TextStyle(fontSize: 12, height: 1.5, color: textColor),
          ),
          if (advice.jadwalBelanjaDisarankan.isNotEmpty) ...[
            const SizedBox(height: 15),
            const Text(
              'Jadwal belanja disarankan',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...advice.jadwalBelanjaDisarankan.map(
              (schedule) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        schedule,
                        style: const TextStyle(fontSize: 11, color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = analysis;

    return Container(
      color: backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Prediksi Belanja Bahan Baku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Proyeksi kebutuhan bahan berdasarkan resep dan transaksi POS',
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
            const SizedBox(height: 20),
            if (data == null)
              emptyData(
                title: 'Belum ada hasil prediksi',
                description: 'Unggah data POS untuk mendapatkan prediksi kebutuhan bahan dari backend.',
                icon: Icons.inventory_2_outlined,
              )
            else ...[
              sourceLabel('ML BACKEND'),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;
                  final items = data.prediksiKebutuhanBahan;

                  final restock = items.where((item) {
                    return item.statusPrioritas.toLowerCase() != 'aman';
                  }).length;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Total Bahan',
                          value: formatNumber(items.length),
                          subtitle: 'Jenis bahan diprediksi',
                          icon: Icons.inventory_2_outlined,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Prioritas',
                          value: formatNumber(restock),
                          subtitle: 'Bukan status aman',
                          icon: Icons.warning_amber_outlined,
                          iconColor: warningColor,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Anggaran Estimasi',
                          value: formatRupiah(
                            data.rekomendasiAI.totalAnggaranEstimasi,
                          ),
                          subtitle: 'Dari rekomendasi AI',
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Potensi Hemat',
                          value: formatRupiah(
                            data.rekomendasiAI.potensiHematGrosir,
                          ),
                          subtitle: 'Estimasi backend',
                          icon: Icons.savings_outlined,
                          iconColor: successColor,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              sectionTitle(
                'Prediksi Kebutuhan Belanja 7 Hari (ML)',
                'Proyeksi jumlah bahan baku yang dibutuhkan',
              ),
              const SizedBox(height: 14),
              if (data.prediksiKebutuhanBahan.isEmpty)
                emptyData(
                  title: 'Tidak ada item prediksi',
                  description: 'Backend mengembalikan daftar prediksi kosong.',
                )
              else
                ...data.prediksiKebutuhanBahan.map(_buildStockCard),
              const SizedBox(height: 12),
              _buildRecommendation(),
            ],
          ],
        ),
      ),
    );
  }
}
