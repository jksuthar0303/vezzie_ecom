// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';
import 'package:vezzie_ecom/src/Resource/components/pink_cart.dart';
import 'package:vezzie_ecom/src/Resource/components/product_card.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';
import 'package:vezzie_ecom/src/module/product/product_detail_screen.dart';
import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import 'model/product_list_model.dart';
import '../../Resource/const/api.dart';

class ProductSearchListingScreen extends StatefulWidget {
  const ProductSearchListingScreen({super.key});

  @override
  State<ProductSearchListingScreen> createState() =>
      _ProductSearchListingScreenState();
}

class _ProductSearchListingScreenState
    extends State<ProductSearchListingScreen> {
  final TextEditingController controller = TextEditingController();
  final FocusNode focusNode = FocusNode();
  final BaseAPiServices apiServices = NetworkApiService();

  List<Product> products = [];
  bool loading = false;
  bool hasSearched = false;

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  void searchProduct(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        hasSearched = false;
        products.clear();
        loading = false;
      });
      return;
    }

    setState(() {
      loading = true;
      hasSearched = true;
    });

    apiServices.httpGet(
      api: "${API.searchAPI}$query",
      showLoader: false,
      success: (success) {
        final data = getProductFromJson(json.encode(success));
        setState(() {
          products = data.products;
          loading = false;
        });
      },
      failure: (_) {
        setState(() => loading = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.buttonColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                height: 38,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  cursorColor: AppColors.buttonColor,
                  autofocus: true,
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    hintText: "Search products...",
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),

                    /// BORDER
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.buttonColor,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: searchProduct,
                ),
              ),
            ),
          ),

          /// BODY
          body: Stack(
            children: [
              /// MAIN CONTENT
              loading
                  ? const CommonLoader(size: 150)
                  : !hasSearched
                      ? const SizedBox.shrink()
                      : products.isEmpty
                          ? const Center(child: Text("No products found"))
                          : Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: GridView.builder(
                                padding: const EdgeInsets.only(
                                    bottom: 90), // 🔥 SPACE
                                itemCount: products.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.72,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemBuilder: (context, index) {
                                  final product = products[index];
                                  return ProductCard(
                                    product: product,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ProductDetailScreen(
                                            search: controller.text,
                                            productData: product,
                                            productCatogeryID: product.category,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),

              /// FLOATING PINK CART
              if (hasSearched)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  child: PinkCart(
                    onTap: () async {
                      final canProceed = await checkAuthAndProceed(context);
                      if (!canProceed) return;

                      Navigator.of(context).pop();
                      context.read<BottomNavController>().goCart();
                    },
                  ),
                ),
            ],
          )),
    );
  }
}
