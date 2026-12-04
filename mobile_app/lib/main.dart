
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const YabooKopiApp());
}

class YabooKopiApp extends StatelessWidget {
  const YabooKopiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yaboo Kopi - AI Inventory & Cashflow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF26A21),
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// MAIN NAVIGATION

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    UploaderSkeletonPage(), //Area Frontend & Data Wrangling (Ahmad & Gaida)
    DashboardSkeletonPage(), // Area Visualisasi Analitik (Tim DS)
    AIAdvisorSkeletonPage(), // Area Next-Gen AI Engineer (Nur Ainun)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // HEADER BRAND UTAMA
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 76,
        backgroundColor: const Color(0xFFF26A21),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.coffee,
                color: Color(0xFFF26A21),
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yaboo Kopi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'ANALYTICS PLATFORM',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.notifications_none,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),

      // KONTEN HALAMAN
      body: _pages[_selectedIndex],

      // NAVBAR BAWAH
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.upload_file),
            label: 'Upload CSV',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Dasbor',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy),
            label: 'AI Advisor',
          ),
        ],
      ),
    );
  }
}

// 1. HALAMAN UPLOADER CSV

class UploaderSkeletonPage extends StatefulWidget {
  const UploaderSkeletonPage({super.key});

  @override
  State<UploaderSkeletonPage> createState() =>
      _UploaderSkeletonPageState();
}

class _UploaderSkeletonPageState
    extends State<UploaderSkeletonPage> {
  List<PlatformFile> selectedFiles = [];

  // MEMILIH FILE CSV

  Future<void> _pickCsvFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      // Jika pengguna membatalkan pemilihan
      if (files.isEmpty) return;

      if (!mounted) return;

      setState(() {
        for (final file in files) {
          // Mencegah file yang sama masuk dua kali
          final alreadyExists = selectedFiles.any(
            (existing) =>
                existing.name == file.name &&
                existing.lengthSync() == file.lengthSync(),
          );

          if (!alreadyExists) {
            selectedFiles.add(file);
          }
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih file: $e'),
        ),
      );
    }
  }

  // MENGHAPUS SATU FILE
  void _removeFile(int index) {
    setState(() {
      selectedFiles.removeAt(index);
    });
  }

  // MENGHAPUS SEMUA FILE
  void _removeAllFiles() {
    setState(() {
      selectedFiles.clear();
    });
  }



  // KARTU INFORMASI
  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String title,
    required String description,
  }) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFEEEEEE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF252525),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF252525),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              fontSize: 10,
              height: 1.4,
              color: Color(0xFF777777),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU UPLOAD
  Widget _buildUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEEEEEE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // JUDUL DAN BADGE
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Upload Transaction File',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252525),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Required',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF26A21),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // AREA DROP FILE
          CustomPaint(
            painter: DashedBorderPainter(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 24,
              ),
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0E7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      color: Color(0xFFF26A21),
                      size: 30,
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Drop your CSV here',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF252525),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'or click to browse from your device',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF777777),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // TOMBOL BROWSE FILES
                  ElevatedButton.icon(
                    onPressed: _pickCsvFile,
                    icon: const Icon(
                      Icons.folder_open_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    label: const Text(
                      'Browse Files',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF26A21),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  // INFORMASI FILE YANG DIPILIH
                  if (selectedFiles.isNotEmpty) ...[
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Selected Files (${selectedFiles.length})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF252525),
                            ),
                          ),
                        ),

                        TextButton(
                          onPressed: _removeAllFiles,
                          child: const Text(
                            'Remove All',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC4545),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8,),

                    // DAFTAR FILE
                    ...List.generate(selectedFiles.length, (index) {
                      final file = selectedFiles[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFFFD9C2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              color: Color(0xFFF26A21),
                              size: 22,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                file.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF252525),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF23865B),
                              size: 17,
                            ),

                            const SizedBox(width: 4),

                            // TOMBOL HAPUS FILE
                            IconButton(
                              onPressed: () => _removeFile(index),
                              icon: const Icon(
                                Icons.close,
                                color: Color(0xFFDC4545),
                                size: 19,
                              ),
                              tooltip: 'Remove File',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),  
          ),

          // KETERANGAN FORMAT FILE
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: Color(0xFF777777),
                size: 15,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Format file harus CSV dan mengikuti struktur kolom data transaksi POS.',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    color: Color(0xFF777777),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // TOMBOL CONTINUE TO UPLOAD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFFF26A21),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue to Upload',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PAGE HEADER
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WORKSPACE / DATA MANAGEMENT',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Import Data',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252525),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kelola dan unggah data transaksi untuk insight bisnis Yaboo Kopi.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF777777),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // INFORMATION CARDS
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFFF26A21),
                    label: 'CSV',
                    title: 'Supported Format',
                    description:
                        'Format file yang didukung untuk impor data transaksi.',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.verified_user_outlined,
                    iconColor: const Color(0xFF23865B),
                    label: 'Secure',
                    title: 'Data Validation',
                    description:
                        'Data diperiksa sebelum diproses lebih lanjut.',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // UPLOAD TRANSACTION FILE
            _buildUploadCard(),
          ],
        ),
      ),
    );
  }
}

// CUSTOM PAINTER GARIS PUTUS-PUTUS

class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double radius = 12;
    const double dashWidth = 7;
    const double dashSpace = 5;

    final paint = Paint()
      ..color = const Color(0xFFF26A21)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(
          0.0,
          metric.length,
        );

        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );

        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// 2. SKELETON HALAMAN DASBOR

class DashboardSkeletonPage extends StatelessWidget {
  const DashboardSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insights,
              size: 64,
              color: Colors.brown,
            ),
            SizedBox(height: 16),
            Text(
              'Dasbor Analitik & Prediksi Stok',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Area widget grafik tren penjualan harian & estimasi stok 7-14 hari.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// 3. SKELETON HALAMAN AI ADVISOR

class AIAdvisorSkeletonPage extends StatelessWidget {
  const AIAdvisorSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 64,
              color: Colors.brown,
            ),
            SizedBox(height: 16),
            Text(
              'AI Advisor Perencanaan Belanja',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Rekomendasi jadwal & anggaran belanja mingguan berbasis Gemini API.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
