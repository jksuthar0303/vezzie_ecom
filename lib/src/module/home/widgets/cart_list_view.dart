import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'cart_list_item.dart';

class CartListView extends StatelessWidget {
  const CartListView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    if (cart.cartItems.isEmpty) {
      return const Center(
        child: Text("Your cart is empty"),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cart.cartItems.length,
      itemBuilder: (context, index) {
        final item = cart.cartItems[index];
        return CartListItem(item: item);
      },
    );
  }
}
