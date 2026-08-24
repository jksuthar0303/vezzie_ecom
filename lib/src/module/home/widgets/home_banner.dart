import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/module/product/model/app_settings_model.dart';

class HomeBanner extends StatelessWidget {
  final AppSettings? appSetting;

  const HomeBanner({super.key, this.appSetting});

  @override
  Widget build(BuildContext context) {
    final banner = appSetting?.settings.banner;

    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(
          AppImages.deliveryBanner,
          width: double.infinity,
          fit: BoxFit.cover,
        ),

        /// LEFT TEXT
        Positioned(
          top: 5,
          left: 5,
          child: Text(
            "Delivery\nFREE\nAbove ₹ 299",
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),

        /// CENTER TITLE
        Positioned(
          top: 20,
          child: Text(
            banner?.title ?? "Delivering in 45 Mins",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),

        /// RIGHT TEXT
        Positioned(
          top: 5,
          right: 5,
          child: Text(
            (banner?.titleRight ?? "Available \n Only In \n Bikaner")
                .replaceAll('\n ', '\n'),
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
