// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';
import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'package:vezzie_ecom/src/Resource/components/pink_cart.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';
import 'package:vezzie_ecom/src/Utils/helper.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/controller/product_controller.dart';
import 'package:vezzie_ecom/src/module/home/widgets/product_horizontal_list.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';
import 'package:vezzie_ecom/src/module/product/widgets/product_basic_info.dart';
import 'package:vezzie_ecom/src/module/product/widgets/product_description.dart';
import 'package:vezzie_ecom/src/module/product/widgets/product_image_carousel.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product productData;
  final String productCatogeryID;
  final String productKey;
  final String search;

  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productCatogeryID,
    this.productKey = "",
    this.search = "",
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isExpanded = false;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ProductController>()
          .fetchProductsForCategory(widget.productCatogeryID);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productCtrl = context.watch<ProductController>();
    final cartCtrl = context.watch<CartController>();
    final int qty = cartCtrl.qtyOf(widget.productData.id);

    final relatedProducts = productCtrl
        .productsByCategory(widget.productCatogeryID)
        .where((p) => p.id != widget.productData.id)
        .toList();

    return SafeArea(
      top: false,
      child: Scaffold(
        extendBody: true,
        appBar: CustomAppBarWithSearch(
          showBackButton: true,
          showCart: true,
          onTapCart: () async {
            final canProceed = await checkAuthAndProceed(context);
            if (!canProceed) return;

            goToCartFromAnywhere(context);
          },
        ),
        body: Stack(
          children: [
            /// MAIN CONTENT
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                80, //  space for PinkCart
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductImageCarousel(
                    images: widget.productData.images,
                    currentIndex: currentIndex,
                    onChanged: (i) => setState(() => currentIndex = i),
                  ),
                  const SizedBox(height: 12),
                  ProductBasicInfo(
                    product: widget.productData,
                    count: qty,
                    onAdd: () {
                      cartCtrl.addToCart(widget.productData.id);
                    },
                    onInc: () {
                      cartCtrl.addToCart(widget.productData.id);
                    },
                    onDec: () {
                      if (qty == 0) return;
                      cartCtrl.removeFromCart(widget.productData.id);
                    },
                  ),
                  const Divider(thickness: 2),
                  ProductDescription(
                    description: widget.productData.description,
                    expanded: isExpanded,
                    onToggle: () => setState(() => isExpanded = !isExpanded),
                  ),
                  const Divider(thickness: 2),
                  if (productCtrl.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CommonLoader(size: 100),
                    )
                  else if (relatedProducts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                      "Related Products",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ProductHorizontalList(
                      products: relatedProducts,
                    ),
                  ],
                ],
              ),
            ),

            ///  FLOATING PINK CART
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: PinkCart(
                onTap: () async {
                  final canProceed = await checkAuthAndProceed(context);
                  if (!canProceed) return;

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
