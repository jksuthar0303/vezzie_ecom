// ignore_for_file: use_build_context_synchronously
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';
import 'package:vezzie_ecom/src/module/controller/order_controller.dart';
import 'package:vezzie_ecom/src/module/home/tabs/cart_tab.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';

import '../home/models/my_order_model.dart';
import 'order_detail.dart';

class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({super.key});

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderController>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBarWithSearch(
        title: "My Orders",
        showBackButton: true,
        height: 60,
        topPadding: 5,
        showCart: true,
        onTapCart: () async {
          final canProceed = await checkAuthAndProceed(context);
          if (canProceed) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartScreenTab(),
              ),
            );
          }
        },
      ),

      /// 🔹 BODY
      body: Consumer<OrderController>(
        builder: (_, controller, __) {
          if (controller.loading) {
            return const CommonLoader(size: 150);
          }

          if (controller.orders.isEmpty) {
            return const Center(
              child: Text(
                "No Orders Found Buy Something!",
                style: TextStyle(
                  color: AppColors.commonTextColor,
                  fontSize: 18,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.orders.length,
            itemBuilder: (_, index) {
              return orderCard(
                context,
                order: controller.orders[index],
                controller: controller,
              );
            },
          );
        },
      ),
    );
  }

  /// 🔹 ORDER CARD
  Widget orderCard(
    BuildContext context, {
    required Order order,
    required OrderController controller,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrderDetail(order: order),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                /// IMAGE
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CachedNetworkImage(
                      imageUrl: order.products.first.product.images.first,
                      errorWidget: (_, __, ___) => const Icon(Icons.error),
                    ),
                  ),
                ),

                /// DETAILS
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "₹ ${order.total}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.getOrderStatusText(order.status),
                        style: const TextStyle(
                          color: AppColors.dividerColour,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "(${order.products.length} items)",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                /// ARROW (optional – same action)
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetail(order: order),
                      ),
                    );
                  },
                  icon: const RotatedBox(
                    quarterTurns: 2,
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.buttonColor,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
