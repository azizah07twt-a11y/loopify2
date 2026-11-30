import 'package:supabase_flutter/supabase_flutter.dart';

class RajaOngkirService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> searchDestination(
    String search,
  ) async {
    final response = await supabase.functions.invoke(
      'search-destination',
      body: {
        'search': search,
      },
    );

    final data = response.data;

    if (data is Map && data['data'] is List) {
      return List<Map<String, dynamic>>.from(
        (data['data'] as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      );
    }

    throw Exception(
      data is Map
          ? data['error'] ?? 'Gagal mencari lokasi.'
          : 'Gagal mencari lokasi.',
    );
  }

  Future<List<Map<String, dynamic>>> calculateShipping({
    required int origin,
    required int destination,
    required int weight,
    required String courier,
  }) async {
    final response = await supabase.functions.invoke(
      'calculate-shipping',
      body: {
        'origin': origin,
        'destination': destination,
        'weight': weight,
        'courier': courier,
      },
    );

    final data = response.data;

    if (data is Map && data['data'] is List) {
      return List<Map<String, dynamic>>.from(
        (data['data'] as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      );
    }

    throw Exception(
      data is Map
          ? data['error'] ?? 'Gagal menghitung ongkir.'
          : 'Gagal menghitung ongkir.',
    );
  }
}