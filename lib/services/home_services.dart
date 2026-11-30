import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import '../models/category.dart';
import '../models/banner_model.dart';

class HomeService {
  final SupabaseClient supabase = Supabase.instance.client;


  Future<List<Category>> getCategories() async {
    final response = await supabase
        .from('categories')
        .select('*')
        .order('id');

    return (response as List)
        .map((item) => Category.fromMap(item))
        .toList();
  }


  Future<List<BannerModel>> getBanners() async {
    final response = await supabase
        .from('banners')
        .select()
        .eq('is_active', true)
        .order('sort_order');

    return (response as List)
        .map((item) => BannerModel.fromMap(item))
        .toList();
  }


  Future<List<Product>> getProducts() async {
  final response = await supabase
      .from('products')
      .select('''
        *,
        profiles (
          id,
          full_name,
          avatar_url,
          rating
        )
      ''')
      .order('created_at', ascending: false);

  return (response as List)
      .map((item) => Product.fromMap(item))
      .toList();
}



  Future<List<Product>> getProductS() async {
  final response = await supabase
      .from('products')
      .select('''
        *,
        profiles (
          id,
          full_name,
          avatar_url,
          rating,
          latitude,
          longitude
        )
      ''')
      .order('created_at', ascending: false);

  return (response as List)
      .map((item) => Product.fromMap(item))
      .toList();
}

  // ==============================
  // GET WEEKLY PRODUCTS
  // ==============================

  Future<List<Product>> getWeeklyProducts() async {
    final response = await supabase
        .from('products')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(10);

    return (response as List)
        .map((item) => Product.fromMap(item))
        .toList();
  }
}