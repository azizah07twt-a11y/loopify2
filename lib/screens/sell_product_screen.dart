import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/app_settings.dart';
import 'location_picker_screen.dart';

class SellProductScreen extends StatefulWidget {
  const SellProductScreen({super.key});

  @override
  State<SellProductScreen> createState() => _SellProductScreenState();
}

class _SellProductScreenState extends State<SellProductScreen> {
  final supabase = Supabase.instance.client;
  final imagePicker = ImagePicker();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final descriptionController = TextEditingController();

  final conditions = [
    'Baru',
    'Seperti Baru',
    'Bekas',
  ];

  List<Map<String, dynamic>> categories = [];

  // XFile bisa digunakan di Android, iOS, dan Web.
  List<XFile> selectedImages = [];

  String? selectedCategory;
  int? selectedCategoryId;

  String? selectedCondition;

  String? selectedLocation;
  double? selectedLatitude;
  double? selectedLongitude;

  bool isLoading = false;
  bool isLoadingCategories = true;
  int currentStep = 0;

  // ============================================================
  // TRANSLATION
  // ============================================================

  String tr(
    AppSettings settings,
    String key,
  ) {
    final en = <String, String>{
      'sell_product': 'Sell Item',
      'headline': 'Give your item a new story.',
      'subtitle':
          'Sell your used items and give them a chance to be used again.',
      'add_photos': 'Add item photos',
      'max_photos': 'Maximum 5 photos',
      'item_name': 'Item name',
      'item_name_hint': 'Example: Black Hoodie',
      'item_name_subtitle':
          'Give your item a name buyers can easily find',
      'price': 'Item price',
      'price_hint': 'Example: 150000',
      'price_subtitle':
          'Set a price that matches the item condition',
      'category': 'Category',
      'category_subtitle': 'Choose your item category',
      'choose_category': 'Choose a category',
      'condition': 'Item condition',
      'condition_subtitle':
          'Choose the current condition of your item',
      'quantity': 'Available quantity',
      'quantity_subtitle': 'Enter how many items are available',
      'quantity_hint': 'Example: 5',
      'invalid_quantity': 'Enter a valid quantity of at least 1.',
      'new': 'New',
      'like_new': 'Like New',
      'used': 'Used',
      'description': 'Description',
      'description_subtitle':
          'Tell buyers about the condition, size, and item details',
      'description_hint': 'Write your item description...',
      'location': 'Item location',
      'location_subtitle':
          'Choose the item location through Maps',
      'choose_location': 'Choose location on Maps',
      'publish': 'Sell Item',
      'complete_data':
          'Please complete photos, item details, condition, and location.',
      'login_required': 'You must log in first.',
      'category_not_found':
          'The selected category could not be found.',
      'invalid_price': 'Please enter a valid price.',
      'success': 'Item successfully published.',
      'upload_failed': 'Failed to upload item',
      'loading_categories': 'Loading categories...',
      'image_pick_failed': 'Failed to select images.',
      'photo_upload_failed': 'Failed to upload item photos.',
    };

    final id = <String, String>{
      'sell_product': 'Jual Barang',
      'headline': 'Barang yang punya cerita baru.',
      'subtitle':
          'Jual barang bekasmu dan beri kesempatan untuk digunakan kembali.',
      'add_photos': 'Tambahkan foto barang',
      'max_photos': 'Maksimal 5 foto',
      'item_name': 'Nama barang',
      'item_name_hint': 'Contoh: Hoodie hitam',
      'item_name_subtitle':
          'Beri nama yang mudah ditemukan pembeli',
      'price': 'Harga barang',
      'price_hint': 'Contoh: 150000',
      'price_subtitle':
          'Tentukan harga yang sesuai dengan kondisi barang',
      'category': 'Kategori',
      'category_subtitle': 'Pilih kategori barangmu',
      'choose_category': 'Pilih kategori',
      'condition': 'Kondisi barang',
      'condition_subtitle':
          'Pilih kondisi barang saat ini',
      'quantity': 'Jumlah produk tersedia',
      'quantity_subtitle': 'Masukkan jumlah barang yang tersedia',
      'quantity_hint': 'Contoh: 5',
      'invalid_quantity': 'Masukkan jumlah minimal 1 dengan benar.',
      'new': 'Baru',
      'like_new': 'Seperti Baru',
      'used': 'Bekas',
      'description': 'Deskripsi',
      'description_subtitle':
          'Ceritakan kondisi, ukuran, dan detail barang',
      'description_hint': 'Tulis deskripsi barang...',
      'location': 'Lokasi barang',
      'location_subtitle':
          'Pilih lokasi barang melalui Maps',
      'choose_location': 'Pilih lokasi di Maps',
      'publish': 'Jual Barang',
      'complete_data':
          'Lengkapi foto, data barang, kondisi, dan lokasi.',
      'login_required': 'Kamu harus login terlebih dahulu.',
      'category_not_found':
          'Kategori yang dipilih tidak ditemukan.',
      'invalid_price': 'Masukkan harga yang valid.',
      'success': 'Barang berhasil dipublikasikan.',
      'upload_failed': 'Gagal mengunggah barang',
      'loading_categories': 'Memuat kategori...',
      'image_pick_failed': 'Gagal memilih gambar.',
      'photo_upload_failed': 'Gagal mengunggah foto barang.',
    };

    final language = settings.language;

    if (language == 'en') {
      return en[key] ?? id[key] ?? key;
    }

    return id[key] ?? en[key] ?? key;
  }

  String conditionText(
    AppSettings settings,
    String condition,
  ) {
    switch (condition) {
      case 'Baru':
        return tr(settings, 'new');
      case 'Seperti Baru':
        return tr(settings, 'like_new');
      case 'Bekas':
        return tr(settings, 'used');
      default:
        return condition;
    }
  }

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  // ============================================================
  // LOAD CATEGORIES FROM SUPABASE
  // ============================================================

  Future<void> loadCategories() async {
    try {
      final response = await supabase
          .from('categories')
          .select('id, name')
          .order('name');

      if (!mounted) return;

      setState(() {
        categories = List<Map<String, dynamic>>.from(response);
        isLoadingCategories = false;
      });
    } catch (error) {
      debugPrint('CATEGORY ERROR: $error');

      if (!mounted) return;

      setState(() {
        isLoadingCategories = false;
      });
    }
  }

  // ============================================================
  // PICK IMAGES
  // ============================================================

  Future<void> pickImages() async {
    try {
      final images = await imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (images.isEmpty) return;

      final remainingSlots = 5 - selectedImages.length;

      if (remainingSlots <= 0) {
        return;
      }

      final availableImages = images
          .where(
            (image) => !selectedImages.any(
              (selected) => selected.path == image.path,
            ),
          )
          .take(remainingSlots)
          .toList();

      if (availableImages.isEmpty || !mounted) return;

      setState(() {
        selectedImages = [
          ...selectedImages,
          ...availableImages,
        ];
      });
    } catch (error) {
      debugPrint('IMAGE PICKER ERROR: $error');

      if (!mounted) return;

      final settings = context.read<AppSettings>();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${tr(settings, 'image_pick_failed')}: $error',
          ),
          backgroundColor: const Color(0xffB42318),
        ),
      );
    }
  }

  // ============================================================
  // BUILD IMAGE PREVIEW
  // Flutter Web tidak mendukung Image.file().
  // XFile dibaca menjadi bytes lalu ditampilkan dengan Image.memory().
  // ============================================================

  Widget buildImagePreview(
    XFile image, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    return FutureBuilder<Uint8List>(
      future: image.readAsBytes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            width: width,
            height: height,
            color: Colors.black12,
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xff315BCB),
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError ||
            snapshot.data == null) {
          return Container(
            width: width,
            height: height,
            color: Colors.black12,
            child: const Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: Colors.grey,
                size: 32,
              ),
            ),
          );
        }

        Widget imageWidget = Image.memory(
          snapshot.data!,
          width: width,
          height: height,
          fit: fit,
          gaplessPlayback: true,
        );

        if (borderRadius != null) {
          imageWidget = ClipRRect(
            borderRadius: borderRadius,
            child: imageWidget,
          );
        }

        return imageWidget;
      },
    );
  }

  // ============================================================
  // PICK LOCATION
  // ============================================================

  Future<void> pickLocation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LocationPickerScreen(),
      ),
    );

    if (result == null) return;

    if (!mounted) return;

    setState(() {
      selectedLocation = result['address']?.toString();

      selectedLatitude =
          double.tryParse(
        result['latitude'].toString(),
      );

      selectedLongitude =
          double.tryParse(
        result['longitude'].toString(),
      );
    });
  }

  // ============================================================
  // SELECT CATEGORY
  // ============================================================

  void selectCategory(String? categoryName) {
    if (categoryName == null) return;

    final category = categories.firstWhere(
      (item) =>
          item['name'].toString() == categoryName,
      orElse: () => {},
    );

    setState(() {
      selectedCategory = categoryName;

      if (category.isNotEmpty) {
        selectedCategoryId =
            int.tryParse(
          category['id'].toString(),
        );
      } else {
        selectedCategoryId = null;
      }
    });
  }

  // ============================================================
  // PARSE PRICE
  // ============================================================

  double? parsePrice(String value) {
    final cleaned = value
        .replaceAll('Rp', '')
        .replaceAll('.', '')
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .trim();

    return double.tryParse(cleaned);
  }

  // ============================================================
  // SUBMIT PRODUCT
  // ============================================================

  Future<void> submitProduct() async {
    final settings = context.read<AppSettings>();

    final quantity = int.tryParse(quantityController.text.trim());

    if (selectedImages.isEmpty ||
        nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        quantity == null ||
        quantity < 1 ||
        selectedCategoryId == null ||
        selectedCondition == null ||
        selectedLocation == null ||
        selectedLocation!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(settings, 'complete_data'),
          ),
        ),
      );
      return;
    }

    final price = parsePrice(
      priceController.text,
    );

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(settings, 'invalid_price'),
          ),
        ),
      );
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(settings, 'login_required'),
          ),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ========================================================
      // UPLOAD IMAGES
      //
      // Flutter Web tidak bisa memakai:
      // storage.upload(filePath, File(...))
      //
      // Karena itu kita baca XFile sebagai bytes dan memakai
      // uploadBinary().
      // ========================================================

      final imageUrls = <String>[];

      for (
        int i = 0;
        i < selectedImages.length;
        i++
      ) {
        final file = selectedImages[i];

        final timestamp =
            DateTime.now().millisecondsSinceEpoch;

        final filePath =
            '${user.id}/$timestamp-$i.jpg';

        final bytes = await file.readAsBytes();

        await supabase.storage
            .from('product-images')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
              ),
            );

        final imageUrl = supabase.storage
            .from('product-images')
            .getPublicUrl(
              filePath,
            );

        imageUrls.add(imageUrl);
      }

      if (imageUrls.isEmpty) {
        throw Exception(
          tr(settings, 'photo_upload_failed'),
        );
      }

      // ========================================================
      // INSERT PRODUCT
      // ========================================================

      await supabase.from('products').insert({
        'seller_id': user.id,
        'name': nameController.text.trim(),
        'price': price,
        'stock': quantity,
        'category_id': selectedCategoryId,
        'description':
            descriptionController.text.trim(),
        'location': selectedLocation,
        'image_url': imageUrls.first,
        'image_urls': imageUrls,
        'is_featured': false,
        'is_active': true,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(settings, 'success'),
          ),
          backgroundColor: const Color(0xff18A866),
        ),
      );

      // true dikirim ke halaman sebelumnya supaya
      // HomeScreen bisa melakukan reload produk.
      Navigator.pop(context, true);
    } catch (error) {
      debugPrint(
        'SELL PRODUCT ERROR: $error',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${tr(settings, 'upload_failed')}: $error',
          ),
          backgroundColor: const Color(0xffB42318),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }


  bool validateCurrentStep() {
    final settings = context.read<AppSettings>();
    String? message;

    if (currentStep == 0 && selectedImages.isEmpty) {
      message = tr(settings, 'complete_data');
    } else if (currentStep == 1) {
      final quantity = int.tryParse(quantityController.text.trim());
      if (nameController.text.trim().isEmpty ||
          selectedCategoryId == null ||
          selectedCondition == null) {
        message = tr(settings, 'complete_data');
      } else if (quantity == null || quantity < 1) {
        message = tr(settings, 'invalid_quantity');
      }
    } else if (currentStep == 2) {
      final price = parsePrice(priceController.text);
      if (price == null || price <= 0) {
        message = tr(settings, 'invalid_price');
      } else if (selectedLocation == null ||
          selectedLocation!.trim().isEmpty) {
        message = tr(settings, 'complete_data');
      }
    }

    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xff20234F),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    return true;
  }

  void goToNextStep() {
    if (!validateCurrentStep()) return;
    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    }
  }

  void goToPreviousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  Widget buildStepIndicator(Color textColor, Color mutedColor) {
    final labels = ['Foto', 'Detail', 'Harga', 'Tinjau'];

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index == currentStep;
        final completed = index < currentStep;

        return Expanded(
          child: Row(
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active || completed
                          ? const Color(0xff20234F)
                          : mutedColor.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      completed ? '✓' : '${index + 1}',
                      style: TextStyle(
                        color: active || completed
                            ? Colors.white
                            : mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[index],
                    style: TextStyle(
                      color: active ? textColor : mutedColor,
                      fontSize: 10,
                      fontWeight:
                          active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (index != labels.length - 1)
                Expanded(
                  child: Container(
                    height: 1,
                    margin: const EdgeInsets.only(
                      left: 7,
                      right: 7,
                      bottom: 18,
                    ),
                    color: index < currentStep
                        ? const Color(0xff3158C2)
                        : mutedColor.withValues(alpha: 0.22),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget buildPhotoStep(
    AppSettings settings,
    Color surface,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tampilkan barangmu dengan foto terbaik',
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Foto yang jelas membantu pembeli mengenali kondisi barang.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: isLoading ? null : pickImages,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            height: selectedImages.isEmpty ? 220 : 190,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
            ),
            child: selectedImages.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: const Color(0xff3158C2)
                              .withValues(alpha: 0.09),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: Color(0xff3158C2),
                          size: 29,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr(settings, 'add_photos'),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tr(settings, 'max_photos'),
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        buildImagePreview(
                          selectedImages.first,
                          width: double.infinity,
                          height: 190,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.58),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${selectedImages.length}/5 foto',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 13),
        if (selectedImages.isNotEmpty)
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (_, index) {
                if (index == selectedImages.length) {
                  return GestureDetector(
                    onTap: selectedImages.length >= 5 || isLoading
                        ? null
                        : pickImages,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: borderColor),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Color(0xff3158C2),
                      ),
                    ),
                  );
                }

                return Stack(
                  children: [
                    buildImagePreview(
                      selectedImages[index],
                      width: 76,
                      height: 76,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    Positioned(
                      top: 3,
                      right: 3,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedImages.removeAt(index);
                          });
                        },
                        child: Container(
                          width: 21,
                          height: 21,
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        const SizedBox(height: 18),
        Text(
          'Tips: gunakan pencahayaan yang cukup dan tampilkan kondisi barang dari beberapa sisi.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget buildDetailsStep(
    AppSettings settings,
    Color surface,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ceritakan tentang barangmu',
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Isi informasi utama agar pembeli tahu apa yang kamu jual.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 26),
        buildLabel(
          settings,
          tr(settings, 'item_name'),
          tr(settings, 'item_name_subtitle'),
        ),
        buildTextField(
          context,
          controller: nameController,
          hint: tr(settings, 'item_name_hint'),
        ),
        const SizedBox(height: 23),
        buildLabel(
          settings,
          tr(settings, 'category'),
          tr(settings, 'category_subtitle'),
        ),
        buildDropdown(
          context,
          settings,
          surface,
          textColor,
          mutedColor,
          borderColor,
        ),
        const SizedBox(height: 23),
        buildLabel(
          settings,
          tr(settings, 'condition'),
          tr(settings, 'condition_subtitle'),
        ),
        buildConditionSelector(
          settings,
          surface,
          textColor,
          borderColor,
        ),
        const SizedBox(height: 23),
        buildLabel(
          settings,
          tr(settings, 'quantity'),
          tr(settings, 'quantity_subtitle'),
        ),
        buildTextField(
          context,
          controller: quantityController,
          hint: tr(settings, 'quantity_hint'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 23),
        buildLabel(
          settings,
          tr(settings, 'description'),
          tr(settings, 'description_subtitle'),
        ),
        buildTextField(
          context,
          controller: descriptionController,
          hint: tr(settings, 'description_hint'),
          maxLines: 5,
        ),
      ],
    );
  }

  Widget buildPriceLocationStep(
    AppSettings settings,
    Color surface,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tentukan harga dan lokasi',
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Beri harga yang sesuai dan tentukan lokasi barang berada.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 26),
        buildLabel(
          settings,
          tr(settings, 'price'),
          tr(settings, 'price_subtitle'),
        ),
        buildTextField(
          context,
          controller: priceController,
          hint: tr(settings, 'price_hint'),
          keyboardType: TextInputType.number,
          prefixText: 'Rp ',
        ),
        const SizedBox(height: 25),
        buildLabel(
          settings,
          tr(settings, 'location'),
          tr(settings, 'location_subtitle'),
        ),
        InkWell(
          onTap: isLoading ? null : pickLocation,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xff3158C2),
                  size: 21,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedLocation ?? tr(settings, 'choose_location'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selectedLocation == null
                          ? mutedColor
                          : textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: mutedColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildReviewStep(
    AppSettings settings,
    Color surface,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    final price = parsePrice(priceController.text);
    final formattedPrice = price == null
        ? '-'
        : 'Rp ${price.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (match) => '.',
          )}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Periksa sebelum diterbitkan',
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pastikan informasi barangmu sudah benar.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        if (selectedImages.isNotEmpty)
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (_, index) => buildImagePreview(
                selectedImages[index],
                width: 112,
                height: 112,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _reviewLine('Nama barang', nameController.text.trim(), textColor, mutedColor),
              _reviewLine('Kategori', selectedCategory ?? '-', textColor, mutedColor),
              _reviewLine(
                'Kondisi',
                selectedCondition == null
                    ? '-'
                    : conditionText(settings, selectedCondition!),
                textColor,
                mutedColor,
              ),
              _reviewLine('Harga', formattedPrice, textColor, mutedColor),
              _reviewLine('Jumlah tersedia', quantityController.text.trim().isEmpty ? '-' : quantityController.text.trim(), textColor, mutedColor),
              _reviewLine('Lokasi', selectedLocation ?? '-', textColor, mutedColor),
              _reviewLine(
                'Deskripsi',
                descriptionController.text.trim().isEmpty
                    ? '-'
                    : descriptionController.text.trim(),
                textColor,
                mutedColor,
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewLine(
    String title,
    String value,
    Color textColor,
    Color mutedColor, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xff101114)
        : const Color(0xffF7F8FC);
    final surface = isDark
        ? const Color(0xff1A1B20)
        : Colors.white;
    final textColor = isDark
        ? Colors.white
        : const Color(0xff20243A);
    final mutedColor = isDark
        ? const Color(0xff9DA3B0)
        : const Color(0xff9296AA);
    final borderColor = isDark
        ? const Color(0xff30323A)
        : const Color(0xffE3E6EF);

    final stepContent = switch (currentStep) {
      0 => buildPhotoStep(
          settings,
          surface,
          textColor,
          mutedColor,
          borderColor,
        ),
      1 => buildDetailsStep(
          settings,
          surface,
          textColor,
          mutedColor,
          borderColor,
        ),
      2 => buildPriceLocationStep(
          settings,
          surface,
          textColor,
          mutedColor,
          borderColor,
        ),
      _ => buildReviewStep(
          settings,
          surface,
          textColor,
          mutedColor,
          borderColor,
        ),
    };

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textColor,
          ),
          onPressed: goToPreviousStep,
        ),
        title: Text(
          tr(settings, 'sell_product'),
          style: TextStyle(
            color: textColor,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: buildStepIndicator(textColor, mutedColor),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: SingleChildScrollView(
                  key: ValueKey<int>(currentStep),
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: stepContent,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: BoxDecoration(
                color: surface,
                border: Border(
                  top: BorderSide(
                    color: borderColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isLoading ? null : goToPreviousStep,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff20234F),
                          side: const BorderSide(
                            color: Color(0xffD9DFEF),
                          ),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'Kembali',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : currentStep == 3
                              ? submitProduct
                              : goToNextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff20234F),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            const Color(0xff20234F).withValues(alpha: 0.5),
                        elevation: 0,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              currentStep == 3
                                  ? tr(settings, 'publish')
                                  : 'Lanjut',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LABEL
  // ============================================================

  Widget buildLabel(
    AppSettings settings,
    String title,
    String subtitle,
  ) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final textColor = isDark
        ? Colors.white
        : const Color(0xff20243A);

    final mutedColor = isDark
        ? const Color(0xff9DA3B0)
        : const Color(0xff9296AA);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          subtitle,
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? prefixText,
  }) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final surface = isDark
        ? const Color(0xff1A1B20)
        : Colors.white;

    final textColor = isDark
        ? Colors.white
        : const Color(0xff20243A);

    final mutedColor = isDark
        ? const Color(0xff9DA3B0)
        : const Color(0xffA3A7BA);

    final borderColor = isDark
        ? const Color(0xff30323A)
        : const Color(0xffE3E4EC);

    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(
        color: textColor,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefixText,
        prefixStyle: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(
          color: mutedColor,
        ),
        contentPadding:
            const EdgeInsets.all(18),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: BorderSide(
            color: borderColor,
          ),
        ),
        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: BorderSide(
            color: borderColor,
          ),
        ),
        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide:
              const BorderSide(
            color: Color(0xff315BCB),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CATEGORY DROPDOWN
  // ============================================================

  Widget buildDropdown(
    BuildContext context,
    AppSettings settings,
    Color surface,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    if (isLoadingCategories) {
      return Container(
        height: 58,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 18,
        ),
        decoration:
            BoxDecoration(
          color: surface,
          borderRadius:
              BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Align(
          alignment:
              Alignment.centerLeft,
          child: Text(
            tr(
              settings,
              'loading_categories',
            ),
            style: TextStyle(
              color: mutedColor,
            ),
          ),
        ),
      );
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      decoration:
          BoxDecoration(
        color: surface,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child:
          DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCategory,
          isExpanded: true,
          dropdownColor: surface,
          icon: Icon(
            Icons
                .keyboard_arrow_down_rounded,
            color: mutedColor,
          ),
          hint: Text(
            tr(
              settings,
              'choose_category',
            ),
            style: TextStyle(
              color: mutedColor,
            ),
          ),
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight:
                FontWeight.w600,
          ),
          items:
              categories.map(
            (category) {
              final name =
                  category['name']
                      .toString();

              return DropdownMenuItem<
                  String>(
                value: name,
                child: Text(name),
              );
            },
          ).toList(),
          onChanged: isLoading
              ? null
              : selectCategory,
        ),
      ),
    );
  }

  // ============================================================
  // CONDITION
  // ============================================================

  Widget buildConditionSelector(
    AppSettings settings,
    Color surface,
    Color textColor,
    Color borderColor,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          conditions.map(
        (condition) {
          final isSelected =
              selectedCondition ==
                  condition;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCondition =
                    condition;
              });
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration:
                  BoxDecoration(
                color: isSelected
                    ? const Color(
                        0xff315BCB,
                      )
                    : surface,
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
                border: Border.all(
                  color: isSelected
                      ? const Color(
                          0xff315BCB,
                        )
                      : borderColor,
                ),
              ),
              child: Text(
                conditionText(
                  settings,
                  condition,
                ),
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : textColor,
                  fontWeight:
                      FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ).toList(),
    );
  }
}