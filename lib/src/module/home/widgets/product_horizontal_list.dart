import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/components/product_card.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';
import 'package:vezzie_ecom/src/module/product/product_detail_screen.dart';

class ProductHorizontalList extends StatelessWidget {
  final List<Product> products;

  const ProductHorizontalList({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 235,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: products.length,
        itemBuilder: (_, index) {
          return ProductCard(
            product: products[index],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    productData: products[index],
                    productCatogeryID: products[index].category,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
