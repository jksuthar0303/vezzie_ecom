import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class ProductDescription extends StatelessWidget {
  final String description;
  final bool expanded;
  final VoidCallback onToggle;

  const ProductDescription({
    super.key,
    required this.description,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("About Product",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(
          height: expanded ? null : 220,
          child: Html(data: description),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: onToggle,
            child: Text(
              expanded ? "See Less" : "See More",
              style: const TextStyle(color: AppColors.pink),
            ),
          ),
        ),
      ],
    );
  }
}
