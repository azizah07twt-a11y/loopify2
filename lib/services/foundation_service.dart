import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/foundation.dart';

class FoundationService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<List<Foundation>> getVerifiedFoundations({
    String search = '',
  }) async {
    var query = supabase
        .from('foundations')
        .select()
        .eq('verification_status', 'verified');

    if (search.trim().isNotEmpty) {
      final keyword = search.trim();

      query = query.or(
        'name.ilike.%$keyword%,'
        'city.ilike.%$keyword%',
      );
    }

    final response = await query.order('name');

    return response
        .map<Foundation>(
          (item) => Foundation.fromMap(item),
        )
        .toList();
  }

  Future<Foundation> getFoundationById(
    String id,
  ) async {
    final response = await supabase
        .from('foundations')
        .select()
        .eq('id', id)
        .eq('verification_status', 'verified')
        .single();

    return Foundation.fromMap(response);
  }

  Future<List<String>> getGallery(
    String foundationId,
  ) async {
    final response = await supabase
        .from('foundation_gallery')
        .select('image_url')
        .eq('foundation_id', foundationId)
        .order(
          'created_at',
          ascending: false,
        );

    return response
        .map<String>(
          (item) => item['image_url'] ?? '',
        )
        .where(
          (url) => url.isNotEmpty,
        )
        .toList();
  }

  Future<void> submitFoundation({
    required String name,
    required String description,
    required String address,
    required String city,
    required String phone,
    required String email,
    required String website,
    required String ahuNumber,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu harus login terlebih dahulu.',
      );
    }

    await supabase.from('foundations').insert({
      'name': name.trim(),
      'description': description.trim(),
      'address': address.trim(),
      'city': city.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'website': website.trim(),
      'ahu_number': ahuNumber.trim(),
      'submitted_by': user.id,
      'verification_status': 'pending',
    });
  }
}