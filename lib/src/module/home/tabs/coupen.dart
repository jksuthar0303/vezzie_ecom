import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/module/controller/coupen_controller.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';

class CouponScreen extends StatelessWidget {
  const CouponScreen({super.key, required this.couponId});
  final Map<String, dynamic> couponId;

  @override
  Widget build(BuildContext context) {
    final coupon = context.watch<CouponController>();

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        coupon.init(couponId);
        _showCouponBottomSheet(context);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.commonTextColor.withOpacity(.25),
          ),
        ),
        child: Row(
          children: [
            Image.asset(AppImages.offer, height: 42, width: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.applied ? "Coupon Applied" : "Apply Coupon",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: coupon.applied
                          ? AppColors.blackColor
                          : AppColors.pink,
                    ),
                  ),
                  if (coupon.applied)
                    Text(
                      coupon.appliedCoupon["code"] ?? "",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonColor,
                      ),
                    ),
                ],
              ),
            ),
            if (coupon.applied)
              InkWell(
                onTap: () => coupon.remove(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.pink.withOpacity(.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "Remove",
                    style: TextStyle(
                      color: AppColors.pink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showCouponBottomSheet(BuildContext context) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Consumer<CouponController>(
          builder: (context, coupon, _) {
            final bottomPadding = MediaQuery.of(context).viewInsets.bottom > 0
                ? MediaQuery.of(context).viewInsets.bottom + 16
                : MediaQuery.of(context).padding.bottom + 16;
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: bottomPadding,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// INPUT
                  TextField(
                    controller: controller,
                    cursorColor: AppColors.pink,
                    decoration: InputDecoration(
                      hintText: "Enter coupon code",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: InkWell(
                        onTap: () => coupon.apply(
                          controller.text.trim(),
                          context,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: AppColors.pink,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (coupon.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CommonLoader(size: 100),
                    )
                  else if (coupon.coupons.isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: coupon.coupons.length,
                      itemBuilder: (_, i) {
                        final c = coupon.coupons[i];
                        return ListTile(
                          leading: const Icon(
                            Icons.local_offer,
                            color: AppColors.pink,
                          ),
                          title: Text(c.title),
                          subtitle: Text(c.description),
                          trailing: InkWell(
                            onTap: () => coupon.apply(c.code, context),
                            child: const Text(
                              "Apply",
                              style: TextStyle(
                                color: AppColors.pink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    )

                  /// ❌ EMPTY
                  else
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        "No coupons available",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
