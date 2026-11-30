import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PurchaseHistoryScreen extends StatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  State<PurchaseHistoryScreen> createState() =>
      _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState
    extends State<PurchaseHistoryScreen> {
  final SupabaseClient supabase =
      Supabase.instance.client;

  List<Map<String, dynamic>> purchases = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPurchases();
  }

  Future<void> loadPurchases() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final data = await supabase
          .from('purchases')
          .select(
            'id, price, status, created_at, products(name, image_url)',
          )
          .eq('buyer_id', user.id)
          .order(
            'created_at',
            ascending: false,
          );

      if (!mounted) return;

      setState(() {
        purchases =
            List<Map<String, dynamic>>.from(
          data,
        );

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'PURCHASE ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Pembelian',
        ),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : purchases.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada riwayat pembelian',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(
                    16,
                  ),
                  itemCount: purchases.length,
                  itemBuilder: (
                    context,
                    index,
                  ) {
                    final purchase =
                        purchases[index];

                    final product =
                        purchase['products']
                            as Map<String, dynamic>?;

                    return Card(
                      margin:
                          const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: ListTile(
                        leading: product?[
                                    'image_url'] !=
                                null
                            ? Image.network(
                                product![
                                    'image_url'],
                                width: 55,
                                height: 55,
                                fit: BoxFit.cover,
                              )
                            : const Icon(
                                Icons.image,
                              ),

                        title: Text(
                          product?['name'] ??
                              'Produk',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          'Rp${purchase['price']}',
                        ),

                        trailing: Text(
                          purchase['status'] ??
                              'pending',
                          style:
                              const TextStyle(
                            fontSize: 11,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}