import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../models/analysis_response.dart';
import '../services/api_service.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/dashed_border_painter.dart';

class UploaderPage extends StatefulWidget {
  final ValueChanged<AnalysisResponse> onAnalysisReady;
  final bool hasAnalysis;

  const UploaderPage({
    super.key,
    required this.onAnalysisReady,
    required this.hasAnalysis,
  });

  @override
  State<UploaderPage> createState() => _UploaderPageState();
}

class _UploaderPageState extends State<UploaderPage> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls'],
      );

      if (file == null || !mounted) return;

      final fileSize = await file.length();

      if (fileSize == null || fileSize == 0) {
        _showMessage('File kosong atau tidak dapat dibaca.');
        return;
      }

      if (fileSize > 10 * 1024 * 1024) {
        _showMessage('Ukuran file maksimal 10 MB.');
        return;
      }

      setState(() {
        _selectedFile = file;
      });
    } catch (e) {
      _showMessage('Gagal memilih file: $e');
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? dangerColor : successColor,
      ),
    );
  }

  Future<void> _uploadFile() async {
    final file = _selectedFile;

    if (file == null || _isUploading) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        throw const ApiException('File tidak memiliki isi.');
      }

      final result = await ApiService.analyzeCsv(
        fileBytes: bytes,
        fileName: file.name,
      );

      if (!mounted) return;

      widget.onAnalysisReady(result);

      setState(() {
        _selectedFile = null;
      });

      _showMessage(
        'Analisis berhasil. Omzet: ${formatRupiah(result.totalOmsetPeriode)}',
      );
    } catch (e) {
      _showMessage('Gagal memproses file: $e', error: true);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(12),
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
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              fontSize: 10,
              height: 1.4,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WORKSPACE / DATA MANAGEMENT',
              style: TextStyle(fontSize: 10, color: mutedColor),
            ),
            const SizedBox(height: 4),
            const Text(
              'Import Data',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola dan unggah data transaksi Yaboo Kopi.',
              style: TextStyle(fontSize: 12, color: mutedColor),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.description_outlined,
                    label: 'CSV, XLSX, XLS',
                    title: 'Supported Format',
                    description: 'Format data transaksi yang didukung backend.',
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.verified_user_outlined,
                    label: 'Validation',
                    title: 'Data Quality',
                    description: 'Data diperiksa sebelum diproses.',
                    color: successColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Upload Transaction File',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      sourceLabel('REQUIRED'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  CustomPaint(
                    painter: DashedBorderPainter(),
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 12,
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
                                color: primaryColor,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Select your transaction file',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'CSV, XLSX atau XLS maksimal 10 MB',
                              style: TextStyle(fontSize: 11, color: mutedColor),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _isUploading ? null : _pickFile,
                              icon: const Icon(
                                Icons.folder_open_outlined,
                                size: 17,
                              ),
                              label: const Text('Browse Files'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_selectedFile != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _selectedFile!.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _isUploading
                                ? null
                                : () {
                                    setState(() {
                                      _selectedFile = null;
                                    });
                                  },
                            icon: const Icon(Icons.close, color: dangerColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedFile != null && !_isUploading
                          ? _uploadFile
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        disabledBackgroundColor: const Color(0xFFFFC7A6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isUploading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('Processing file...'),
                              ],
                            )
                          : const Text(
                              'Continue to Upload',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (widget.hasAnalysis)
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: successColor),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Data analisis tersedia dan telah dibagikan ke seluruh halaman aplikasi.',
                        style: TextStyle(fontSize: 11, color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
