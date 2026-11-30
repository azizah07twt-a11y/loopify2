import 'package:flutter/material.dart';
import '../screens/product_detail_screen.dart';
import '../models/banner_model.dart';

class BannerCard extends StatelessWidget {
  final BannerModel banner;

  const BannerCard({
    super.key,
    required this.banner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        color: const Color(0xff175CA8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              banner.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xff175CA8),
                );
              },
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 18,
            top: 24,
            right: 120,
            child: Text(
              banner.title,
              maxLines: 3,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                height: 1.05,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          if (banner.subtitle.isNotEmpty)
            Positioned(
              left: 18,
              bottom: 15,
              right: 100,
              child: Text(
                banner.subtitle,
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
            ),
        ],
      ),
    );
  }
}