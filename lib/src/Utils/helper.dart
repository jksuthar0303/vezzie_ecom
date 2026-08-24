import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';

void goToCartFromAnywhere(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
  context.read<BottomNavController>().goCart();
}
