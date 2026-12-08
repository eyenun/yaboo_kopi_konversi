import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/analysis_response.dart';

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    final configured = _configuredBaseUrl.trim();

    if (configured.isNotEmpty) {
      return configured.replaceFirst(RegExp(r'/+$'), '');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }

    return 'http://127.0.0.1:8000/api/v1';
  }

  static Map<String, dynamic> _decodeObject(String body) {
    if (body.trim().isEmpty) {
      throw const ApiException('Server mengirim respons kosong.');
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is! Map) {
        throw const ApiException(
          'Format respons server tidak sesuai objek JSON.',
        );
      }

      return Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw const ApiException('Server tidak mengirim JSON yang valid.');
    }
  }

  static String _serverMessage(Map<String, dynamic> data) {
    final detail = data['detail'];

    if (detail is String && detail.isNotEmpty) {
      return detail;
    }

    if (detail is List) {
      return detail
          .map((e) => e is Map ? (e['msg'] ?? e.toString()) : e.toString())
          .join('\n');
    }

    return data['message']?.toString() ?? 'Terjadi kesalahan pada server.';
  }

  // ==========================================
  // ANALISIS FILE POS
  // ==========================================

  static Future<AnalysisResponse> analyzeCsv({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (fileBytes.isEmpty) {
      throw const ApiException('File yang dipilih kosong.');
    }

    final uri = Uri.parse('$baseUrl/analyze-pos');

    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
    );

    try {
      final streamed = await request.send().timeout(
        const Duration(seconds: 120),
      );

      final response = await http.Response.fromStream(streamed);

      final data = _decodeObject(response.body);

      if (response.statusCode != 200) {
        throw ApiException(
          _serverMessage(data),
          statusCode: response.statusCode,
        );
      }

      final result = AnalysisResponse.fromJson(data);

      if (result.status != 'success') {
        throw const ApiException(
          'Backend tidak mengonfirmasi analisis berhasil.',
        );
      }

      return result;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Upload melewati batas waktu 120 detik.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke backend. '
        'Periksa IP, jaringan, dan server.',
      );
    } catch (e) {
      throw ApiException('Gagal memproses file: $e');
    }
  }

  // ==========================================
  // AI ADVISOR
  // ==========================================

  static Future<AdvisorReply> sendAdvisorQuestion({
    required String question,
    AnalysisResponse? analysisContext,
  }) async {
    final cleanQuestion = question.trim();

    if (cleanQuestion.length < 3) {
      throw const ApiException('Pertanyaan minimal 3 karakter.');
    }

    final body = <String, dynamic>{'pertanyaan': cleanQuestion};

    if (analysisContext != null) {
      body['konteks_analisis'] = analysisContext.rawJson;
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chat-advisor'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));

      final data = _decodeObject(response.body);

      if (response.statusCode != 200) {
        throw ApiException(
          _serverMessage(data),
          statusCode: response.statusCode,
        );
      }

      final reply = AdvisorReply.fromJson(data);

      if (reply.status != 'success' || reply.jawaban.isEmpty) {
        throw const ApiException('AI Advisor tidak memberikan jawaban valid.');
      }

      return reply;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('AI Advisor melewati batas waktu 60 detik.');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke AI Advisor.');
    } catch (e) {
      throw ApiException('Gagal memproses pertanyaan: $e');
    }
  }
}

// ==========================================
// MODEL RESPONS AI ADVISOR
// ==========================================

class AdvisorReply {
  final String status;
  final String modeSumber;
  final String jawaban;

  const AdvisorReply({
    required this.status,
    required this.modeSumber,
    required this.jawaban,
  });

  factory AdvisorReply.fromJson(Map<String, dynamic> json) {
    return AdvisorReply(
      status: json['status']?.toString() ?? '',
      modeSumber: json['mode_sumber']?.toString() ?? '',
      jawaban: json['jawaban']?.toString() ?? '',
    );
  }
}

// ==========================================
// API EXCEPTION
// ==========================================

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
