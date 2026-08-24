import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CommonLoader extends StatelessWidget {
  final double size;

  const CommonLoader({
    Key? key,
    this.size = 120, //
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/lottie/loading.json',
        width: size,
        height: size,
        repeat: true,
        fit: BoxFit.contain,
      ),
    );
  }
}
