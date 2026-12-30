/// Purpose:
///   Multipart file upload client for Eduvia's backend `POST /uploads` endpoint.
///
/// Responsibilities:
///   - Upload board images (`board-images`), PDFs (`documents`), and student handwritten
///     answers (`student-responses`) using the authenticated `ApiClient` Dio instance.
///   - Return typed [UploadedAsset] metadata (`url`, `fileKey`, `name`, `mimeType`, `sizeBytes`).
library;

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';

class UploadedAsset {
  const UploadedAsset({
    required this.url,
    required this.fileKey,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String url;
  final String fileKey;
  final String name;
  final String mimeType;
  final int sizeBytes;

  factory UploadedAsset.fromJson(Map<String, dynamic> json) {
    return UploadedAsset(
      url: json['url']?.toString() ?? '',
      fileKey: json['fileKey']?.toString() ?? '',
      name: json['name']?.toString() ?? 'file',
      mimeType: json['mimeType']?.toString() ?? 'application/octet-stream',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }
}

class StorageUploadService {
  StorageUploadService(this._apiClient);

  final ApiClient _apiClient;

  /// Uploads raw file bytes via multipart `POST /uploads`.
  Future<UploadedAsset> uploadBytes({
    required List<int> bytes,
    required String filename,
    required String folder,
    String? orgId,
    String? contentType,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: contentType != null ? DioMediaType.parse(contentType) : null,
      ),
      'folder': folder,
      if (orgId != null && orgId.isNotEmpty) 'orgId': orgId,
    });

    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/uploads',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final data = response.data;
    if (data == null) {
      throw StateError('Upload returned an empty response body.');
    }
    return UploadedAsset.fromJson(data);
  }
}
