import 'package:flutter/material.dart';

class DeliveryFeaturesBanner extends StatelessWidget {
  const DeliveryFeaturesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF), // Soft lavender purple background
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Expanded(child: _FeatureBadge(title: '₹0 Handling Fee')),
              Expanded(child: _FeatureBadge(title: '₹0 Rain & Surge Fee')),
              Expanded(child: _FeatureBadge(title: '₹0 Delivery Fee')),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            "*T&C Apply, Above specific minimum order value",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6A1B9A),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  final String title;

  const _FeatureBadge({required this.title});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Color(0xFF00C853), // Green checkmark circle
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 10,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C0066),
            ),
          ),
        ],
      ),
    );
  }
}
