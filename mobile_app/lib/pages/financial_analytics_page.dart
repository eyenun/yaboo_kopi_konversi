import 'package:flutter/material.dart';

import '../models/analysis_response.dart';
import '../widgets/shared_widgets.dart';

class FinancialAnalyticsPage extends StatelessWidget {
  final AnalysisResponse? analysis;

  const FinancialAnalyticsPage({super.key, required this.analysis});

  Widget _buildPaymentMethods() {
    final methods = analysis!.metodePembayaran;

    if (methods.isEmpty) {
      return emptyData(
        title: 'Data pembayaran belum tersedia',
        description: 'Backend belum memberikan rincian metode pembayaran.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: methods.map((method) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.payment_outlined,
                      color: primaryColor,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        method.metodeBayar,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${formatNumber(method.persentaseTrx)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${formatNumber(method.jumlahTransaksi)} transaksi',
                        style: const TextStyle(fontSize: 10, color: mutedColor),
                      ),
                    ),
                    Text(
                      formatRupiah(method.totalNominalIdr),
                      style: const TextStyle(fontSize: 11, color: mutedColor),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSalesTrend() {
    final trends = analysis!.trenPenjualan;

    if (trends.isEmpty) {
      return emptyData(
        title: 'Tren penjualan belum tersedia',
        description: 'Tidak ada data tren dari backend.',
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
        children: trends.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.tanggal,
                    style: const TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ),
                Text(
                  formatRupiah(item.totalOmset),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${item.jumlahTransaksi} trx',
                  style: const TextStyle(fontSize: 10, color: mutedColor),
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

    return Container(
      color: backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analitik Keuangan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Analisis keuangan berdasarkan transaksi POS',
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
            const SizedBox(height: 20),
            if (data == null)
              emptyData(
                title: 'Data analitik belum tersedia',
                description: 'Unggah data transaksi terlebih dahulu.',
              )
            else ...[
              sourceLabel('BACKEND DATA'),
              const SizedBox(height: 14),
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
                          title: 'Total Pendapatan',
                          value: formatRupiah(data.totalOmsetPeriode),
                          subtitle: 'Omzet periode analisis',
                          icon: Icons.trending_up,
                          iconColor: successColor,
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
                          icon: Icons.account_balance_wallet,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Rata-rata Harian',
                          value: formatRupiah(data.rataRataHarian),
                          subtitle: 'Omzet harian',
                          icon: Icons.analytics_outlined,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: SummaryCard(
                          title: 'Kualitas Data',
                          value: data.skorKualitasData == null
                              ? 'Tidak tersedia'
                              : formatNumber(data.skorKualitasData!),
                          subtitle: 'Skor kualitas data',
                          icon: Icons.verified_outlined,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              sectionTitle(
                'Metode Pembayaran',
                'Distribusi transaksi berdasarkan pembayaran',
              ),
              const SizedBox(height: 12),
              _buildPaymentMethods(),
              const SizedBox(height: 24),
              sectionTitle(
                'Riwayat Penjualan',
                'Rincian omzet dan transaksi per tanggal',
              ),
              const SizedBox(height: 12),
              _buildSalesTrend(),
              if (data.catatanAuditPii != null &&
                  data.catatanAuditPii!.isNotEmpty) ...[
                const SizedBox(height: 20),
                sectionTitle(
                  'Catatan Audit Data',
                  'Informasi validasi dari backend',
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Text(
                    data.catatanAuditPii!,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
