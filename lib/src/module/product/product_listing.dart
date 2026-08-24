import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';
import 'package:vezzie_ecom/src/Resource/components/product_card.dart';
import 'package:vezzie_ecom/src/Resource/components/pink_cart.dart';
import 'package:vezzie_ecom/src/Utils/helper.dart';
import 'package:vezzie_ecom/src/module/product/product_search_screen.dart';
import 'package:vezzie_ecom/src/module/controller/product_controller.dart';
import 'package:vezzie_ecom/src/module/product/product_detail_screen.dart';
import 'package:vezzie_ecom/src/module/product/widgets/category_app_bar.dart';

class ProductListing extends StatelessWidget {
  final String productCatogery;

  const ProductListing({
    super.key,
    required this.productCatogery,
  });

  @override
  Widget build(BuildContext context) {
    return _ProductListingView(
      categoryId: productCatogery,
    );
  }
}

class _ProductListingView extends StatefulWidget {
  final String categoryId;

  const _ProductListingView({
    required this.categoryId,
  });

  @override
  State<_ProductListingView> createState() => _ProductListingViewState();
}

class _ProductListingViewState extends State<_ProductListingView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ProductController>()
          .fetchProductsForCategory(widget.categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productCtrl = context.watch<ProductController>();
    final products = productCtrl.productsByCategory(widget.categoryId);

    return SafeArea(
      top: false,
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.white,
        appBar: CategoryAppBar(
          title: "Products",
          onBack: () => Navigator.pop(context),
          onSearch: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProductSearchListingScreen(),
              ),
            );
          },
        ),
        body: Stack(
          children: [
            /// MAIN CONTENT
            productCtrl.loading && products.isEmpty
                ? const CommonLoader(size: 300)
                : products.isEmpty
                    ? const Center(
                        child: Text(
                          "No Product Found",
                          style: TextStyle(color: Colors.black54),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          10,
                          10,
                          10,
                          100, // space for PinkCart
                        ),
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    productData: product,
                                    productCatogeryID: product.category,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),

            ///  FLOATING PINK CART
            if (products.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: PinkCart(
                  onTap: () {
                    goToCartFromAnywhere(context);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
