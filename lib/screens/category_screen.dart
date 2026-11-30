import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import '../widgets/product_card.dart';
import '../services/app_settings.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  List<Map<String, dynamic>> categories = [];

  final List<Color> categoryColors = [
    const Color(0xffE8F0FF),
    const Color(0xffFFF0DF),
    const Color(0xffFCE8F3),
    const Color(0xffE8F7EF),
    const Color(0xffF0EAFE),
  ];

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      final response = await supabase
          .from('categories')
          .select('id, name')
          .order('id');

      if (!mounted) return;

      setState(() {
        categories = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      final language = context.read<AppSettings>().language;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'en'
                ? 'Failed to load categories'
                : 'Gagal mengambil kategori',
          ),
        ),
      );
    }
  }

  IconData getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'kendaraan':
        return Icons.directions_car_rounded;

      case 'barang elektronik':
        return Icons.devices_rounded;

      case 'fashion':
        return Icons.checkroom_rounded;

      case 'furniture':
        return Icons.weekend_rounded;

      case 'hobi':
        return Icons.sports_esports_rounded;

      default:
        return Icons.category_rounded;
    }
  }

  String translateCategoryName(
    String name,
    String language,
  ) {
    if (language == 'en') {
      switch (name.toLowerCase()) {
        case 'barang elektronik':
          return 'Electronics';

        case 'hobi':
          return 'Hobbies';

        case 'furniture':
          return 'Furniture';

        case 'kendaraan':
          return 'Vehicles';

        case 'fashion':
          return 'Fashion';

        default:
          return name;
      }
    }

    return name;
  }

  void openCategory(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(
          categoryId: category['id'],
          categoryName: category['name'] ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        final isDark =
            settings.themeMode == ThemeMode.dark;

        final language = settings.language;

        final backgroundColor = isDark
            ? const Color(0xff0F172A)
            : const Color(0xffF8F9FC);

        final primaryText = isDark
            ? Colors.white
            : const Color(0xff17233C);

        final secondaryText = isDark
            ? const Color(0xff9AA7BD)
            : const Color(0xff8A91A3);

        final borderColor = isDark
            ? const Color(0xff2A3A58)
            : const Color(0xffE9ECF3);

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // =====================================================
                // HEADER
                // =====================================================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      22,
                      24,
                      22,
                      0,
                    ),
                    child: Text(
                      language == 'en'
                          ? 'Categories'
                          : 'Kategori',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                // =====================================================
                // LOADING
                // =====================================================
                if (isLoading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(50),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: isDark
                              ? const Color(0xff8EABFF)
                              : const Color(0xff2949A8),
                        ),
                      ),
                    ),
                  )

                // =====================================================
                // EMPTY
                // =====================================================
                else if (categories.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          language == 'en'
                              ? 'No categories yet'
                              : 'Belum ada kategori',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  )

                // =====================================================
                // CATEGORY GRID
                // =====================================================
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                    ),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final category = categories[index];

                          final name =
                              category['name']?.toString() ?? '';

                          final displayName =
                              translateCategoryName(
                            name,
                            language,
                          );

                          final cardColor =
                              categoryColors[
                                  index % categoryColors.length];

                          // Ikon sengaja tetap navy gelap.
                          // Jangan dibuat putih di dark mode,
                          // karena background ikon sudah pastel.
                          const iconColor =
                              Color(0xff172B55);

                          return InkWell(
                            borderRadius:
                                BorderRadius.circular(23),
                            onTap: () =>
                                openCategory(category),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(17),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xff172033)
                                    : Colors.white,
                                borderRadius:
                                    BorderRadius.circular(23),
                                border: Border.all(
                                  color: borderColor,
                                ),
                                boxShadow: isDark
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: Colors.black
                                              .withOpacity(
                                            0.035,
                                          ),
                                          blurRadius: 14,
                                          offset:
                                              const Offset(
                                            0,
                                            5,
                                          ),
                                        ),
                                      ],
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // =================================================
                                  // ICON
                                  // =================================================
                                  Container(
                                    width: 53,
                                    height: 53,
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius:
                                          BorderRadius.circular(
                                        17,
                                      ),
                                    ),
                                    child: Icon(
                                      getCategoryIcon(name),
                                      color: iconColor,
                                      size: 28,
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  // =================================================
                                  // CATEGORY NAME
                                  // =================================================
                                  Text(
                                    displayName,
                                    maxLines: 2,
                                    overflow:
                                        TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 14,
                                      height: 1.25,
                                      fontWeight:
                                          FontWeight.w800,
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  // =================================================
                                  // VIEW ITEMS
                                  // =================================================
                                  Row(
                                    children: [
                                      Text(
                                        language == 'en'
                                            ? 'View items'
                                            : 'Lihat barang',
                                        style: TextStyle(
                                          color: secondaryText,
                                          fontSize: 10,
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),

                                      const Spacer(),

                                      Icon(
                                        Icons
                                            .arrow_forward_rounded,
                                        color: isDark
                                            ? const Color(
                                                0xff8EABFF,
                                              )
                                            : const Color(
                                                0xff2949A8,
                                              ),
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: categories.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.88,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ===============================================================
// HALAMAN PRODUK BERDASARKAN KATEGORI
// ===============================================================

class CategoryProductsScreen extends StatefulWidget {
  final dynamic categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends State<CategoryProductsScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final response = await supabase
          .from('products')
          .select()
          .eq('category_id', widget.categoryId)
          .order(
            'created_at',
            ascending: false,
          );

      if (!mounted) return;

      setState(() {
        products = response
            .map<Product>(
              (item) => Product.fromMap(item),
            )
            .toList();

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      final language =
          context.read<AppSettings>().language;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'en'
                ? 'Failed to load products'
                : 'Gagal mengambil produk',
          ),
        ),
      );
    }
  }

  String translateCategoryName(
    String name,
    String language,
  ) {
    if (language == 'en') {
      switch (name.toLowerCase()) {
        case 'barang elektronik':
          return 'Electronics';

        case 'hobi':
          return 'Hobbies';

        case 'furniture':
          return 'Furniture';

        case 'kendaraan':
          return 'Vehicles';

        case 'fashion':
          return 'Fashion';

        default:
          return name;
      }
    }

    return name;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        final isDark =
            settings.themeMode == ThemeMode.dark;

        final language = settings.language;

        final backgroundColor = isDark
            ? const Color(0xff0F172A)
            : const Color(0xffF8F9FC);

        final primaryText = isDark
            ? Colors.white
            : const Color(0xff17233C);

        final secondaryText = isDark
            ? const Color(0xff9AA7BD)
            : const Color(0xff8A91A3);

        return Scaffold(
          backgroundColor: backgroundColor,

          // =========================================================
          // APP BAR
          // =========================================================
          appBar: AppBar(
            backgroundColor: backgroundColor,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            iconTheme: IconThemeData(
              color: primaryText,
            ),
            title: Text(
              translateCategoryName(
                widget.categoryName,
                language,
              ),
              style: TextStyle(
                color: primaryText,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          // =========================================================
          // PRODUCTS
          // =========================================================
          body: isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: isDark
                        ? const Color(0xff8EABFF)
                        : const Color(0xff2949A8),
                  ),
                )
              : products.isEmpty
                  ? Center(
                      child: Text(
                        language == 'en'
                            ? 'No products in this category yet'
                            : 'Belum ada produk di kategori ini',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        18,
                        10,
                        18,
                        25,
                      ),
                      itemCount: products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        return ProductCard(
                          product: products[index],
                        );
                      },
                    ),
        );
      },
    );
  }
}