import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';

  ThemeMode _themeMode = ThemeMode.light;
  String _language = 'id';


  ThemeMode get themeMode => _themeMode;

  String get language => _language;

  bool get isDark => _themeMode == ThemeMode.dark;


  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString(_themeKey);
    final savedLanguage = prefs.getString(_languageKey);

    // Theme
    if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }

    // Language
    if (savedLanguage != null &&
        _supportedLanguages.contains(savedLanguage)) {
      _language = savedLanguage;
    } else {
      _language = 'id';
    }

    notifyListeners();
  }

  // ============================================================
  // SET THEME
  // ============================================================

  Future<void> setTheme(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );

    notifyListeners();
  }

  // ============================================================
  // SET LANGUAGE
  // ============================================================

  Future<void> setLanguage(String language) async {
    // Kalau bahasa tidak tersedia, jangan dipaksakan.
    if (!_supportedLanguages.contains(language)) {
      return;
    }

    if (_language == language) return;

    _language = language;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _languageKey,
      language,
    );

    notifyListeners();
  }

  // ============================================================
  // SUPPORTED LANGUAGES
  // ============================================================

  static const List<String> _supportedLanguages = [
    'id',
    'en',
    'ms',
    'zh',
  ];

  List<String> get supportedLanguages =>
      List.unmodifiable(_supportedLanguages);

  // ============================================================
  // TRANSLATION
  // ============================================================

  String text(String key) {
    final translations = {
      // ==========================================================
      // INDONESIA
      // ==========================================================

      'id': {
        'profile': 'Profil',
        'user': 'Pengguna',

        'edit_profile': 'Edit Profil',

        'account': 'Akun',
        'edit_account': 'Edit Akun',
        'edit_account_desc': 'Ubah informasi akun',

        'language': 'Bahasa',
        'theme': 'Tema',

        'light': 'Terang',
        'dark': 'Gelap',

        'purchase': 'Pembelian',
        'purchase_history': 'Riwayat Pembelian',
        'purchase_history_desc':
            'Lihat barang yang pernah dibeli',

        'sales': 'Penjualan',
        'sales_history': 'Riwayat Penjualan',
        'sales_history_desc':
            'Lihat barang yang pernah dijual',

        'logout': 'Logout',
        'logout_desc': 'Keluar dari akun',

        'choose_language': 'Pilih Bahasa',
        'choose_theme': 'Pilih Tema',

        'indonesia': 'Indonesia',
        'english': 'English',
        'malaysia': 'Melayu (Malaysia)',
        'china': '中文 (中国)',

        'hello': 'Halo',
        'home_subtitle':
            'Yuk, temukan barang impianmu hari ini',

        'my_products': 'Produk Saya',
        'my_products_desc': 'Kelola barang yang kamu jual',

        'rating': 'Rating',
        'rating_desc': 'Rating dari pembeli',

        'chat': 'Chat',
        'chat_desc': 'Percakapan dengan pengguna lain',

        'saved_items': 'Barang Tersimpan',
        'saved_items_desc': 'Barang yang kamu simpan',

        'notifications': 'Notifikasi',
        'notifications_desc':
            'Atur pemberitahuan Loopify',

        'profile_info': 'Informasi Profil',
        'profile_info_desc':
            'Nama, email, lokasi, dan profil',

        'see_purchases': 'Lihat',
      },

      // ==========================================================
      // ENGLISH
      // ==========================================================

      'en': {
        'profile': 'Profile',
        'user': 'User',

        'edit_profile': 'Edit Profile',

        'account': 'Account',
        'edit_account': 'Edit Account',
        'edit_account_desc': 'Change account information',

        'language': 'Language',
        'theme': 'Theme',

        'light': 'Light',
        'dark': 'Dark',

        'purchase': 'Purchases',
        'purchase_history': 'Purchase History',
        'purchase_history_desc':
            'View your purchased items',

        'sales': 'Sales',
        'sales_history': 'Sales History',
        'sales_history_desc':
            'View items you have sold',

        'logout': 'Log Out',
        'logout_desc': 'Sign out of your account',

        'choose_language': 'Choose Language',
        'choose_theme': 'Choose Theme',

        'indonesia': 'Indonesian',
        'english': 'English',
        'malaysia': 'Malay (Malaysia)',
        'china': 'Chinese (China)',

        'hello': 'Hello',
        'home_subtitle':
            'Find the items you are looking for today',

        'my_products': 'My Products',
        'my_products_desc':
            'Manage the items you are selling',

        'rating': 'Rating',
        'rating_desc': 'Rating from buyers',

        'chat': 'Chat',
        'chat_desc':
            'Conversations with other users',

        'saved_items': 'Saved Items',
        'saved_items_desc':
            'Items you have saved',

        'notifications': 'Notifications',
        'notifications_desc':
            'Manage Loopify notifications',

        'profile_info': 'Profile Information',
        'profile_info_desc':
            'Name, email, location, and profile',

        'see_purchases': 'View',
      },

      // ==========================================================
      // MALAY / MALAYSIA
      // ==========================================================

      'ms': {
        'profile': 'Profil',
        'user': 'Pengguna',

        'edit_profile': 'Edit Profil',

        'account': 'Akaun',
        'edit_account': 'Edit Akaun',
        'edit_account_desc':
            'Ubah maklumat akaun',

        'language': 'Bahasa',
        'theme': 'Tema',

        'light': 'Cerah',
        'dark': 'Gelap',

        'purchase': 'Pembelian',
        'purchase_history': 'Sejarah Pembelian',
        'purchase_history_desc':
            'Lihat barang yang pernah dibeli',

        'sales': 'Jualan',
        'sales_history': 'Sejarah Jualan',
        'sales_history_desc':
            'Lihat barang yang pernah dijual',

        'logout': 'Log Keluar',
        'logout_desc': 'Keluar daripada akaun',

        'choose_language': 'Pilih Bahasa',
        'choose_theme': 'Pilih Tema',

        'indonesia': 'Indonesia',
        'english': 'English',
        'malaysia': 'Melayu (Malaysia)',
        'china': '中文 (China)',

        'hello': 'Helo',
        'home_subtitle':
            'Cari barang yang anda perlukan hari ini',

        'my_products': 'Produk Saya',
        'my_products_desc':
            'Urus barang yang anda jual',

        'rating': 'Penilaian',
        'rating_desc':
            'Penilaian daripada pembeli',

        'chat': 'Sembang',
        'chat_desc':
            'Perbualan dengan pengguna lain',

        'saved_items': 'Barang Disimpan',
        'saved_items_desc':
            'Barang yang anda simpan',

        'notifications': 'Pemberitahuan',
        'notifications_desc':
            'Urus pemberitahuan Loopify',

        'profile_info': 'Maklumat Profil',
        'profile_info_desc':
            'Nama, emel, lokasi, dan profil',

        'see_purchases': 'Lihat',
      },

      // ==========================================================
      // CHINESE
      // ==========================================================

      'zh': {
        'profile': '个人资料',
        'user': '用户',

        'edit_profile': '编辑资料',

        'account': '账户',
        'edit_account': '编辑账户',
        'edit_account_desc': '修改账户信息',

        'language': '语言',
        'theme': '主题',

        'light': '浅色',
        'dark': '深色',

        'purchase': '购买',
        'purchase_history': '购买记录',
        'purchase_history_desc':
            '查看购买过的商品',

        'sales': '销售',
        'sales_history': '销售记录',
        'sales_history_desc':
            '查看出售过的商品',

        'logout': '退出登录',
        'logout_desc': '退出当前账户',

        'choose_language': '选择语言',
        'choose_theme': '选择主题',

        'indonesia': '印度尼西亚',
        'english': '英语',
        'malaysia': '马来语（马来西亚）',
        'china': '中文（中国）',

        'hello': '你好',
        'home_subtitle':
            '寻找你今天需要的商品',

        'my_products': '我的商品',
        'my_products_desc':
            '管理你正在出售的商品',

        'rating': '评分',
        'rating_desc':
            '买家给出的评分',

        'chat': '聊天',
        'chat_desc':
            '与其他用户聊天',

        'saved_items': '收藏商品',
        'saved_items_desc':
            '你收藏的商品',

        'notifications': '通知',
        'notifications_desc':
            '管理 Loopify 通知',

        'profile_info': '个人资料信息',
        'profile_info_desc':
            '姓名、邮箱、位置和个人资料',

        'see_purchases': '查看',
      },
    };

    return translations[_language]?[key] ??
        translations['id']?[key] ??
        key;
  }
}