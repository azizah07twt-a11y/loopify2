import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() =>
      _SalesHistoryScreenState();
}

class _SalesHistoryScreenState
    extends State<SalesHistoryScreen> {
  final SupabaseClient supabase =
      Supabase.instance.client;

  List<Map<String, dynamic>> sales = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSales();
  }

  Future<void> loadSales() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final data = await supabase
          .from('products')
          .select()
          .eq('seller_id', user.id)
          .order(
            'created_at',
            ascending: false,
          );

      if (!mounted) return;

      setState(() {
        sales =
            List<Map<String, dynamic>>.from(
          data,
        );

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'SALES ERROR: $e',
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
          'Riwayat Penjualan',
        ),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : sales.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada barang yang dijual',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(
                    16,
                  ),
                  itemCount: sales.length,
                  itemBuilder: (
                    context,
                    index,
                  ) {
                    final item =
                        sales[index];

                    return Card(
                      margin:
                          const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: ListTile(
                        leading:
                            item['image_url'] !=
                                    null
                                ? Image.network(
                                    item[
                                        'image_url'],
                                    width: 55,
                                    height: 55,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(
                                    Icons.image,
                                  ),

                        title: Text(
                          item['name'] ??
                              'Produk',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          'Rp${item['price']}',
                        ),

                        trailing:
                            const Icon(
                          Icons.chevron_right,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}