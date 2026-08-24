import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/module/home/widgets/category_card.dart';
import '../../product/product_listing.dart';
import '../../controller/category_controller.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';

class CatogeriesTabScreen extends StatefulWidget {
  const CatogeriesTabScreen({super.key});

  @override
  State<CatogeriesTabScreen> createState() => _CatogeriesTabScreenState();
}

class _CatogeriesTabScreenState extends State<CatogeriesTabScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<CategoryController>().fetchCategories();
      if (mounted) {
        setState(() => _loading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoryCtrl = context.watch<CategoryController>();

    return Scaffold(
      body: _loading
          ? const CommonLoader(size: 150)
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 14 / 12,
              ),
              itemCount: categoryCtrl.categories.length,
              itemBuilder: (_, index) {
                final category = categoryCtrl.categories[index];

                return CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductListing(
                          productCatogery: category.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
