import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import 'package:vezzie_ecom/src/module/home/models/catogery.dart';

class CategoryCard extends StatelessWidget {
  final Categories category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xfffbecff),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: CachedNetworkImage(
            imageUrl: category.image,
            fit: BoxFit.contain,
            placeholder: (_, __) => Shimmer.fromColors(
              baseColor: const Color(0xfffbecff),
              highlightColor: Colors.grey[200]!,
              child: Container(color: Colors.grey[300]),
            ),
            errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported),
          ),
        ),
      ),
    );
  }
}
