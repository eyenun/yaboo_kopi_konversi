import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/analysis_response.dart';
import '../widgets/shared_widgets.dart';

class DashboardPage extends StatelessWidget {
  final AnalysisResponse? analysis;

  const DashboardPage({super.key, required this.analysis});

  Widget _buildChart() {
    final trends = analysis!.trenPenjualan;

    if (trends.isEmpty) {
      return emptyData(
        title: 'Belum ada data tren penjualan',
        description: 'Unggah data transaksi POS untuk menampilkan grafik.',
      );
    }

    final spots = trends.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.totalOmset);
    }).toList();

    final highest = trends
        .map((e) => e.totalOmset)
        .reduce((a, b) => a > b ? a : b);

    final maxY = highest <= 0 ? 1.0 : highest * 1.2;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tren Penjualan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Berdasarkan hasil analisis transaksi POS',
            style: TextStyle(fontSize: 11, color: mutedColor),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 210,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                minX: 0,
                maxX: (spots.length - 1).toDouble() < 1
                    ? 1
                    : (spots.length - 1).toDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) {
                    return const FlLine(color: borderColor, strokeWidth: 0.8);
                  },
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value == 0
                              ? '0'
                              : '${(value / 1000000).toStringAsFixed(1)} jt',
                          style: const TextStyle(
                            fontSize: 9,
                            color: mutedColor,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();

                        if (index < 0 || index >= trends.length) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            trends[index].tanggal,
                            style: const TextStyle(
                              fontSize: 9,
                              color: mutedColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: primaryColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: primaryColor.withValues(alpha: 0.10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsight() {
    final advice = analysis!.rekomendasiAI;

    return Container(
      padding: const EdgeInsets.all(16),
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
              const Icon(Icons.auto_awesome, color: primaryColor),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'AI Business Insight',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              sourceLabel(advice.modeSumber),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            advice.ringkasanKondisi.isEmpty
                ? 'Ringkasan belum tersedia dari backend.'
                : advice.ringkasanKondisi,
            style: const TextStyle(fontSize: 12, height: 1.6, color: textColor),
          ),
          if (advice.catatanStrategis.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Catatan Strategis',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              advice.catatanStrategis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: mutedColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStockPreview() {
    final items = analysis!.prediksiKebutuhanBahan;

    if (items.isEmpty) {
      return emptyData(
        title: 'Prediksi bahan belum tersedia',
        description: 'Backend belum mengembalikan data prediksi bahan.',
        icon: Icons.inventory_2_outlined,
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: items.take(5).map((item) {
          final color = priorityColor(item.statusPrioritas);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: primaryColor,
                  size: 21,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.namaBahan,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatNumber(item.stokPrediksi7Hari)} ${item.satuan}',
                        style: const TextStyle(fontSize: 11, color: mutedColor),
                      ),
                    ],
                  ),
                ),
                Text(
                  item.statusPrioritas,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = analysis;

    final totalTransactions = data == null
        ? 0
        : data.trenPenjualan.fold<int>(
            0,
            (sum, item) => sum + item.jumlahTransaksi,
          );

    return Container(
      color: backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Ringkasan performa bisnis Yaboo Kopi',
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
            const SizedBox(height: 14),
            if (data == null)
              emptyData(
                title: 'Belum ada data analisis',
                description: 'Silakan unggah data transaksi POS melalui halaman Upload untuk menampilkan informasi dashboard.',
                icon: Icons.cloud_upload_outlined,
              )
            else ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: successColor, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Data: ${data.namaFileDiproses}',
                      style: const TextStyle(fontSize: 10, color: mutedColor),
                    ),
                  ),
                  sourceLabel('BACKEND'),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Total Omzet',
                          value: formatRupiah(data.totalOmsetPeriode),
                          subtitle: 'Periode analisis',
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Transaksi',
                          value: formatNumber(totalTransactions),
                          subtitle: 'Total dari tren penjualan',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Estimasi Laba Kotor',
                          value: formatRupiah(data.totalLabaBersih),
                          subtitle: data.totalLabaBersih == null
                              ? 'Data tidak tersedia'
                              : 'Omset - HPP Bahan Baku',
                          icon: Icons.trending_up,
                          iconColor: successColor,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Rata-rata Harian',
                          value: formatRupiah(data.rataRataHarian),
                          subtitle: 'Rata-rata omzet',
                          icon: Icons.analytics_outlined,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              sectionTitle(
                'Analitik Penjualan',
                'Data tren transaksi dari backend',
              ),
              const SizedBox(height: 12),
              _buildChart(),
              const SizedBox(height: 24),
              _buildInsight(),
              const SizedBox(height: 24),
              sectionTitle(
                'Prediksi Kebutuhan Belanja 7 Hari (ML)',
                'Proyeksi kebutuhan bahan baku berdasarkan transaksi POS',
              ),
              const SizedBox(height: 12),
              _buildStockPreview(),
            ],
          ],
        ),
      ),
    );
  }
}
