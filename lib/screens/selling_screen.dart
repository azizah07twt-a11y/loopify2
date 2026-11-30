import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SellingScreen extends StatefulWidget {
  const SellingScreen({super.key});

  @override
  State<SellingScreen> createState() =>
      _SellingScreenState();
}

class _SellingScreenState
    extends State<SellingScreen> {
  final SupabaseClient supabase =
      Supabase.instance.client;

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController priceController =
      TextEditingController();

  final TextEditingController locationController =
      TextEditingController();

  bool isSaving = false;

  Future<void> sellProduct() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        locationController.text
            .trim()
            .isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi semua data terlebih dahulu',
          ),
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await supabase.from('products').insert({
        'name':
            nameController.text.trim(),

        'price': int.parse(
          priceController.text.trim(),
        ),

        'location':
            locationController.text.trim(),

        'seller_id': user.id,

        'is_featured': false,

        'is_active': true,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Barang berhasil dijual',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint(
        'SELL PRODUCT ERROR: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menjual barang',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    locationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Jual Barang',
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.add_a_photo_outlined,
                size: 40,
                color: Colors.grey.shade500,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: nameController,
              decoration:
                  const InputDecoration(
                labelText: 'Nama Barang',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: priceController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText: 'Harga',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              decoration:
                  const InputDecoration(
                labelText: 'Lokasi',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    isSaving
                        ? null
                        : sellProduct,
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xff2855B8),
                  foregroundColor:
                      Colors.white,
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Jual Barang',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}