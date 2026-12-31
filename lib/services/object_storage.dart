import 'dart:io';
import 'dart:typed_data';

import 'package:clue_byok/secret/secret.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minio/minio.dart';

class R2PackageService {
  late final Minio _minio;

  static const Map<String, String> _mimeMap = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'gif': 'image/gif',
    'heic': 'image/heic',
    'heif': 'image/heif',
    'avif': 'image/avif',
  };
  R2PackageService() {
    _minio = Minio(
      endPoint: endPoint,
      accessKey: accessKey,
      secretKey: secretKey,
      region: 'auto',
      useSSL: true,
    );
  }

  String _formatPublicUrl(String objectKey) {
    final domain = publicDomain.replaceAll(RegExp(r'/$'), '');
    final key = objectKey.replaceAll(RegExp(r'^/'), '');
    return '$domain/$key';
  }

  Future<String> _uploadFileBytes({
    required String objectKey,
    required File file,
    required String contentType,
  }) async {
    if (!await file.exists()) {
      throw FileSystemException('File does not exist at path', file.path);
    }

    final int fileSize = await file.length();
    // Stream-based upload to keep memory safe for large images/videos
    final Stream<Uint8List> fileStream = file.openRead().cast<Uint8List>();

    await _minio.putObject(
      bucketName,
      objectKey,
      fileStream,
      size: fileSize,
      metadata: {'content-type': contentType},
    );

    return _formatPublicUrl(objectKey);
  }

  Future<String> uploadAvatar({
    required File file,
    required String userId,
  }) async {
    final extension = file.path.split('.').last.toLowerCase();
    final objectKey = 'users/$userId/avatar.$extension';
    final contentType = _mimeMap[extension] ?? 'application/octet-stream';

    return await _uploadFileBytes(
      objectKey: objectKey,
      file: file,
      contentType: contentType,
    );
  }

  Future<String> uploadClueImage({
    required File file,
    required String userId,
    required String clueId,
  }) async {
    final extension = file.path.split('.').last.toLowerCase();
    final objectKey = 'users/$userId/clues/clue_$clueId.$extension';
    final contentType = _mimeMap[extension] ?? 'application/octet-stream';

    return await _uploadFileBytes(
      objectKey: objectKey,
      file: file,
      contentType: contentType,
    );
  }
}

final objectStorageProvider = Provider((_) => R2PackageService());
