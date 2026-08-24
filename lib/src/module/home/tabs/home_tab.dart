import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/service_unavailable_view.dart';
import 'package:vezzie_ecom/src/Resource/components/pink_cart.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/controller/category_controller.dart';
import 'package:vezzie_ecom/src/module/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/module/controller/product_controller.dart';
import 'package:vezzie_ecom/src/module/home/widgets/category_grid.dart';
import 'package:vezzie_ecom/src/module/home/widgets/delivery_features_banner.dart';
import 'package:vezzie_ecom/src/module/home/widgets/home_banner.dart';
import 'package:vezzie_ecom/src/module/home/widgets/home_carousel.dart';
import 'package:vezzie_ecom/src/module/home/widgets/product_horizontal_list.dart';
import 'package:vezzie_ecom/src/module/product/product_listing.dart';

final List<Map<String, String>> homeCategories = [
  {
    "id": "64abd47a77cc1c048266d3be",
    "title": "Bikaneri Namkeens",
  },
  {
    "id": "64afcb850212917ecbe0afcd",
    "title": "Vegetables",
  },
  {
    "id": "64b4d9d4f651a05b4b53ddb1",
    "title": "Fruits",
  },
  {
    "id": "64b687c12f539959f15cacbf",
    "title": "Cold Drink & Juice",
  },
  {
    "id": "64e89420b71f32a76b15e8eb",
    "title": "Dairy Product & Bread",
  },
  {
    "id": "651d8d395f76c1ffc8e27f51",
    "title": "Chips",
  },
  {
    "id": "651e6b5a766939a956a4e2af",
    "title": "Ice Cream",
  },
  {
    "id": "651e6bb6766939a956a4e2e6",
    "title": "Biscuits",
  },
  {
    "id": "651e6c24766939a956a4e31d",
    "title": "Package Food",
  },
  {
    "id": "651e6cac766939a956a4e354",
    "title": "Atta, Rice & Oil",
  },
  {
    "id": "651e6cfb766939a956a4e38b",
    "title": "Masala",
  },
  {
    "id": "651e743ee263c5b96745aad6",
    "title": "Breakfast & Souce",
  },
  {
    "id": "652d5c202d3d77e9ab07f0db",
    "title": "Sweet Cravings",
  },
  {
    "id": "652d5c512d3d77e9ab07f165",
    "title": "Tea, Coffee & Sugar",
  },
  {
    "id": "652d5c692d3d77e9ab07f193",
    "title": "Dry Fruits",
  },
  {
    "id": "652d5c8b2d3d77e9ab07f1c1",
    "title": "Bath & Body",
  },
  {
    "id": "652d5cab2d3d77e9ab07f1ef",
    "title": "Cleaning Essentials",
  },
  {
    "id": "65f96790d57cb6336d2c9ae7",
    "title": "Hyginic & Grooming",
  },
  {
    "id": "687a167264a4d036ab930fdf",
    "title": "Pharmacy & Wellness",
  },
];

class HomeScreenTab extends StatefulWidget {
  const HomeScreenTab({super.key});

  @override
  State<HomeScreenTab> createState() => _HomeScreenTabState();
}

class _HomeScreenTabState extends State<HomeScreenTab> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeController>().getAppSetting();
      context.read<CategoryController>().fetchCategories();

      context.read<ProductController>().fetchHomeCategories(
            homeCategories.map((e) => e["id"]!).toList(),
          );

      context.read<CartController>().fetchCartView();
    });
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      context.read<HomeController>().getAppSetting(),
      context.read<CategoryController>().fetchCategories(),
      context.read<ProductController>().fetchHomeCategories(
            homeCategories.map((e) => e["id"]!).toList(),
          ),
      context.read<CartController>().fetchCartView(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final category = context.watch<CategoryController>();
    final home = context.watch<HomeController>();
    final product = context.watch<ProductController>();

    final isInitialLoading = (home.appSetting == null && home.loading) ||
        (category.categories.isEmpty && category.loading);
    final isDelivery = home.appSetting?.isDelivery ?? true;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          isInitialLoading
              ? const Center(child: CommonLoader(size: 300))
              : !isDelivery
                  ? const ServiceUnavailableView()
                  : RefreshIndicator(
                      color: AppColors.buttonColor,
                      onRefresh: _handleRefresh,
                      child: _body(context, home, category, product),
                    ),

          //  FLOATING PINK CART
          if (!isInitialLoading && isDelivery)
            Positioned(
              left: 0,
              right: 0,
              bottom: 5,
              child: PinkCart(
                onTap: () {
                  context.read<BottomNavController>().goCart();
                },
              ),
            ),
        ],
      ),
    );
  }
}

Widget _body(
  BuildContext context,
  HomeController home,
  CategoryController category,
  ProductController productCtrl,
) {
  return ListView(
    children: [
      HomeBanner(appSetting: home.appSetting),

      HomeCarousel(items: home.carouselOne),

      const DeliveryFeaturesBanner(),

      CategoryGrid(categories: category.categories),

      if (home.appSetting != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Text(
            home.appSetting!.settings.banner2.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

      HomeCarousel(items: home.carouselTwo),

      /// Banner image click
      if (home.appSetting != null)
        Padding(
          padding: const EdgeInsets.all(8),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListing(
                    productCatogery: home.appSetting!.settings.banner2.routeId,
                  ),
                ),
              );
            },
            child: CachedNetworkImage(
              imageUrl: home.appSetting!.settings.banner2.imgUrl,
            ),
          ),
        ),

      /// 🔥 AUTO PRODUCT SECTIONS (yahin add kiya)
      ...homeCategories.map((cat) {
        return productSection(
          context: context,
          title: cat["title"]!,
          categoryId: cat["id"]!,
          productCtrl: productCtrl,
        );
      }).toList(),

      const SizedBox(height: 80),
    ],
  );
}

Widget productSection({
  required BuildContext context,
  required String title,
  required String categoryId,
  required ProductController productCtrl,
}) {
  final products = productCtrl.productsByCategory(categoryId);

  if (products.isEmpty) return const SizedBox.shrink();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
                "See all",
                style: TextStyle(color: AppColors.pink),
              ),
            ),
          ],
        ),
      ),
      ProductHorizontalList(products: products),
    ],
  );
}
