// lib/services/report_service.dart
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_downloader/flutter_downloader.dart'; // ✅ Import this
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:convert';
import 'package:frontend/config/config.dart';
import 'package:frontend/services/token_service.dart';
import 'package:path_provider/path_provider.dart';

class ReportService {
  final TokenService _tokenService = TokenService();

  Future<void> generateAndDownloadReport({
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required String reportType,
  }) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available. Please log in.');
    }

    // 1. Request storage permission
    var status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception('Storage permission not granted. Cannot save report.');
    }

    // 2. We will now use FlutterDownloader to handle the API call and download
    final url = ApiConfig.reportGeneration;
    final fileName = 'health_report_${DateTime.now().millisecondsSinceEpoch}.pdf';

    // Create a temporary file to store the API response
    final tempDir = await getTemporaryDirectory();
    final tempFilePath = '${tempDir.path}/$fileName';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'patient_name': name,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'report_type': reportType,
        }),
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body)['error'] ?? 'Failed to generate report.';
        throw Exception(error);
      }

      // Save the response bytes to a temporary file
      final tempFile = File(tempFilePath);
      await tempFile.writeAsBytes(response.bodyBytes);

      // Now, enqueue the temporary file for download to a public directory
      final taskId = await FlutterDownloader.enqueue(
        url: 'file://$tempFilePath', // Use the temp file path as the URL
        savedDir: (await getApplicationDocumentsDirectory()).path,
        fileName: fileName,
        showNotification: true,
        openFileFromNotification: true,
      );

    } catch (e) {
      throw Exception('An error occurred during report generation or download: $e');
    }
  }
}