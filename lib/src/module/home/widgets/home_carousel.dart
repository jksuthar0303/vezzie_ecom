import 'package:flutter/material.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/product/model/carousle_url_model.dart';
import 'package:vezzie_ecom/src/module/product/product_listing.dart';

class HomeCarousel extends StatelessWidget {
  final List<CarousleUrlModel> items;
  final double height;

  const HomeCarousel({
    super.key,
    required this.items,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(10),
      child: CarouselSlider(
        options: CarouselOptions(
          height: height,
          enableInfiniteScroll: true,
          autoPlay: true,
          animateToClosest: true,
          autoPlayInterval: const Duration(seconds: 3),
          autoPlayAnimationDuration: const Duration(milliseconds: 800),
          pauseAutoPlayOnTouch: true,
          aspectRatio: 16 / 9,
        ),
        items: items.map((item) {
          return _CarouselItem(item: item);
        }).toList(),
      ),
    );
  }
}

/// 🔹 Single carousel item widget
class _CarouselItem extends StatelessWidget {
  final CarousleUrlModel item;

  const _CarouselItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductListing(
                productCatogery: item.id,
              ),
            ),
          );
        },
        child: CachedNetworkImage(
          imageUrl: item.imageUrl,
          fit: BoxFit.fill,
          placeholder: (_, __) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              color: Colors.grey[300],
            ),
          ),
          errorWidget: (_, __, ___) => const Center(
            child: Icon(
              Icons.error,
              color: AppColors.buttonColor,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
