
import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  final String name;

  const CategoryItem({
    super.key,
    required this.name,
  });

  String get imagePath {
    final category = name.toLowerCase();

    if (category.contains('elektronik')) {
      return 'assets/images/categories/barangElektronik2.jpeg';
    }

    if (category.contains('fashion')) {
      return 'assets/images/categories/fashion.jpeg';
    }

    if (category.contains('kendaraan')) {
      return 'assets/images/categories/kendaraan2.jpeg';
    }

    if (category.contains('furniture')) {
      return 'assets/images/categories/furniture2.jpeg';
    }

    if (category.contains('hobi')) {
      return 'assets/images/categories/hobi.jpeg';
    }

    return '';
  }

  IconData get fallbackIcon {
    final category = name.toLowerCase();

    if (category.contains('elektronik')) {
      return Icons.devices;
    }
    if (category.contains('fashion')) {
      return Icons.checkroom;
    }
    if (category.contains('kendaraan')) {
      return Icons.directions_car_filled;
    }
    if (category.contains('furniture')) {
      return Icons.weekend;
    }
    if (category.contains('hobi')) {
      return Icons.sports_esports;
    }

    return Icons.category;
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath;

    return SizedBox(
      width: 70,
      child: Column(
        children: [
          ClipOval(
            child: path.isEmpty
                ? _fallback()
                : Image.asset(
                    path,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _fallback();
                    },
                  ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        color: Color(0xffEEF1FA),
        shape: BoxShape.circle,
      ),
      child: Icon(
        fallbackIcon,
        size: 26,
        color: const Color(0xff3158C2),
      ),
    );
  }
}
