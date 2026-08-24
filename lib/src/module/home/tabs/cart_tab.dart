// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';

import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/controller/product_controller.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/controller/home_controller.dart';
import 'package:vezzie_ecom/src/Resource/components/service_unavailable_view.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';

import 'package:vezzie_ecom/src/module/home/widgets/bottom_payment_bar.dart';
import 'package:vezzie_ecom/src/module/home/widgets/cart_list_view.dart';
import 'package:vezzie_ecom/src/module/home/widgets/payment_detail_card.dart';
import 'package:vezzie_ecom/src/module/home/widgets/product_horizontal_list.dart';

import 'package:vezzie_ecom/src/module/payment/payment_screen.dart';
import 'package:vezzie_ecom/src/module/product/product_listing.dart';

import 'coupen.dart';

const String kDefaultCategoryId = "64abd47a77cc1c048266d3be";

class CartScreenTab extends StatefulWidget {
  const CartScreenTab({super.key});

  @override
  State<CartScreenTab> createState() => _CartScreenTabState();
}

class _CartScreenTabState extends State<CartScreenTab> {
  final Map<String, dynamic> coupenID = {};

  static const String kNamkeenCategoryId = "64abd47a77cc1c048266d3be";
  static const String kVegetablesCategoryId = "64afcb850212917ecbe0afcd";

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<CartController>().init();

      final productCtrl = context.read<ProductController>();

      productCtrl.fetchProductsForCategory(kNamkeenCategoryId);
      productCtrl.fetchProductsForCategory(kVegetablesCategoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final isDelivery = context.watch<HomeController>().appSetting?.isDelivery ?? true;

    return Scaffold(
      body: cart.initialLoading
          ? const CommonLoader(size: 150)
          : !isDelivery
              ? const ServiceUnavailableView()
              : _body(cart),
      bottomNavigationBar: cart.hasItems && isDelivery
          ? BottomPaymentBar(
              totalAmount: cart.cartInfo.total.toDouble(),
              onContinue: () => _onContinue(cart),
            )
          : null,
    );
  }

  /* ---------------- ACTION ---------------- */

  void _onContinue(CartController cart) {
    final address = context.read<AddressController>().selectedAddress;

    if (address == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          address: address,
          totalAmount: cart.cartInfo.total.toString(),
        ),
      ),
    );
  }

  /* ---------------- BODY ---------------- */

  Widget _body(CartController cart) {
    final productCtrl = context.watch<ProductController>();

    final namkeenProducts = productCtrl.productsByCategory(kNamkeenCategoryId);

    final vegetableProducts =
        productCtrl.productsByCategory(kVegetablesCategoryId);

    if (!cart.hasItems) {
      return const Center(
        child: Text(
          "Cart is empty ! 🛒",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView(
      children: [
        _quickDeliveryBanner(),
        const SizedBox(height: 8),
        _freeDeliveryCard(),
        const CartListView(),

        /// 🔥 BIKANER NAMKEEN
        _sectionHeader(
          title: "Bikaner Namkeen",
          categoryId: kNamkeenCategoryId,
        ),
        ProductHorizontalList(products: namkeenProducts),

        _sectionHeader(
          title: "Vegetables",
          categoryId: kVegetablesCategoryId,
        ),
        ProductHorizontalList(products: vegetableProducts),

        const SizedBox(height: 8),
        CouponScreen(couponId: coupenID),
        PaymentDetailCard(
          subTotal: cart.cartInfo.subTotal.toDouble(),
          deliveryFee: cart.cartInfo.deliveryCharge.toDouble(),
          discount: cart.cartInfo.discount.toDouble(),
        ),
      ],
    );
  }

  /* ---------------- UI PARTS ---------------- */

  Widget _quickDeliveryBanner() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Color(0xff9336B4),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: const Center(
        child: Text(
          "Quick Delivery",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _freeDeliveryCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          Image.asset(AppImages.scooterCart, width: 60),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "Get Free Home Delivery on Orders above ₹299*",
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required String categoryId,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListing(
                    productCatogery: categoryId,
                  ),
                ),
              );
            },
            child: const Text(
              "See All",
              style: TextStyle(color: AppColors.pink),
            ),
          ),
        ],
      ),
    );
  }
}
