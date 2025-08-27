// lib/services/report_service.dart
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart'; // ✅ Import the new package
import 'package:frontend/config/config.dart';
import 'package:frontend/services/token_service.dart';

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

    final url = ApiConfig.reportGeneration;
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };

    final body = jsonEncode({
      'patient_name': name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'report_type': reportType,
    });

    try {
      // 1. Make API request to get the download URL
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body)['error'] ?? 'Failed to generate report.';
        throw Exception(error);
      }

      final responseBody = jsonDecode(response.body);
      final downloadUrl = responseBody['url'];

      // 2. Download the file content
      final fileResponse = await http.get(Uri.parse(downloadUrl));
      if (fileResponse.statusCode != 200) {
        throw Exception('Failed to download the file from the provided URL.');
      }

      // 3. Save the file to a temporary directory
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/report.pdf');
      await tempFile.writeAsBytes(fileResponse.bodyBytes);

      // 4. Use FlutterFileDialog to save the file with a native "Save As" dialog
      final params = SaveFileDialogParams(
        sourceFilePath: tempFile.path,
        fileName: 'health_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      final finalPath = await FlutterFileDialog.saveFile(params: params);

      if (finalPath != null) {
        // You can use a SnackBar to confirm the save
        print('File saved to: $finalPath');
      } else {
        print('User cancelled the save operation.');
      }
    } catch (e) {
      print(e);
      throw Exception('An error occurred during report generation or save: $e');
    }
  }
}