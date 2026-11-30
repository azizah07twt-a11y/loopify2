
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class SellerVerificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getVerificationStatus() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return await _supabase
        .from('seller_verifications')
        .select()
        .eq('user_id', user.id)
        .order('submitted_at', ascending: false)
        .limit(1)
        .maybeSingle();
  }

  Future<void> submitVerification({
    required String fullName,
    required String idNumber,
    required Uint8List documentBytes,
    required String fileExtension,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final extension =
        fileExtension.toLowerCase().replaceAll('.', '');

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.$extension';

    final storagePath = '${user.id}/$fileName';

    final contentType = extension == 'png'
        ? 'image/png'
        : extension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    var uploaded = false;

    try {
      await _supabase.storage
          .from('seller-documents')
          .uploadBinary(
            storagePath,
            documentBytes,
            fileOptions: FileOptions(
              contentType: contentType,
              upsert: true,
            ),
          );

      uploaded = true;

      final existing = await _supabase
          .from('seller_verifications')
          .select('id')
          .eq('user_id', user.id)
          .order('submitted_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final now = DateTime.now().toIso8601String();

      final verificationData = {
        'user_id': user.id,
        'full_name': fullName,
        'id_number': idNumber,
        'document_path': storagePath,
        'document_url': storagePath,
        'status': 'pending',
        'rejection_reason': null,
        'submitted_at': now,
        'updated_at': now,
        'reviewed_at': null,
        'reviewed_by': null,
      };

      if (existing != null) {
        await _supabase
            .from('seller_verifications')
            .update(verificationData)
            .eq('id', existing['id']);
      } else {
        await _supabase
            .from('seller_verifications')
            .insert(verificationData);
      }
    } catch (e) {
      if (uploaded) {
        try {
          await _supabase.storage
              .from('seller-documents')
              .remove([storagePath]);
        } catch (_) {}
      }

      rethrow;
    }
  }
}
