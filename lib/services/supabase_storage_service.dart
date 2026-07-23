import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================
  // Upload Receipt Image
  // =====================================
  Future<String> uploadReceipt(
    File imageFile,
  ) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final storagePath =
          'receipts/$fileName';

      await _supabase.storage
          .from('receipts')
          .upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(
              upsert: true,
            ),
          );

      final imageUrl = _supabase.storage
          .from('receipts')
          .getPublicUrl(storagePath);

      return imageUrl;
    } catch (e) {
      throw Exception(
        'Receipt upload failed: $e',
      );
    }
  }

  // =====================================
  // Upload Profile Image
  // =====================================
  Future<String> uploadProfileImage(
    File imageFile,
  ) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final storagePath =
          'profiles/$fileName';

      await _supabase.storage
          .from('profiles')
          .upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(
              upsert: true,
            ),
          );

      final imageUrl = _supabase.storage
          .from('profiles')
          .getPublicUrl(storagePath);

      return imageUrl;
    } catch (e) {
      throw Exception(
        'Profile image upload failed: $e',
      );
    }
  }
}
