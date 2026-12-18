import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StorageRepository {
  Future<String> uploadFile({
    required XFile file,
    required String path,
  });

  Future<void> deleteFile(String path);
}

class SupabaseStorageRepository implements StorageRepository {
  final SupabaseClient _client;
  final String _bucketName;

  static const int maxFileSizeBytes = 10 * 1024 * 1024;

  SupabaseStorageRepository({
    SupabaseClient? client,
    String bucketName = 'garage-files',
  })  : _client = client ?? Supabase.instance.client,
        _bucketName = bucketName;

  @override
  Future<String> uploadFile({
    required XFile file,
    required String path,
  }) async {
    final bytes = await file.readAsBytes();
    
    if (bytes.lengthInBytes > maxFileSizeBytes) {
      throw Exception('File size exceeds the 10 MB limit.');
    }

    final mimeType = file.mimeType ?? 'image/jpeg';

    await _client.storage.from(_bucketName).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: mimeType,
          ),
        );

    return _client.storage.from(_bucketName).getPublicUrl(path);
  }

  @override
  Future<void> deleteFile(String path) async {
    await _client.storage.from(_bucketName).remove([path]);
  }
}