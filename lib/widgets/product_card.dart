import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(price);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(
              product: product,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          // CARD MENGIKUTI TEMA
          color: isDark
              ? const Color(0xff1A1B20)
              : Colors.white,

          borderRadius: BorderRadius.circular(8),

          border: Border.all(
            color: isDark
                ? Colors.white10
                : Colors.transparent,
            width: 0.7,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                isDark ? 0.25 : 0.10,
              ),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),

        clipBehavior: Clip.antiAlias,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: product.imageUrl.isEmpty
                    ? Container(
                        color: isDark
                            ? const Color(0xff25262C)
                            : Colors.grey.shade200,
                        child: Icon(
                          Icons.image_outlined,
                          color: isDark
                              ? Colors.white38
                              : Colors.grey,
                          size: 35,
                        ),
                      )
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return Container(
                            color: isDark
                                ? const Color(0xff25262C)
                                : Colors.grey.shade200,
                            child: Icon(
                              Icons.image_outlined,
                              color: isDark
                                  ? Colors.white38
                                  : Colors.grey,
                              size: 35,
                            ),
                          );
                        },
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                8,
                6,
                8,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAMA PRODUK
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? Colors.white
                          : const Color(0xff202124),
                    ),
                  ),

                  const SizedBox(height: 2),

                  // HARGA
                  Text(
                    formatPrice(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff1559BD),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 3),

                  // LOKASI
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 11,
                        color: isDark
                            ? Colors.white54
                            : Colors.grey,
                      ),

                      const SizedBox(width: 2),

                      Expanded(
                        child: Text(
                          product.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 8,
                            color: isDark
                                ? Colors.white54
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}