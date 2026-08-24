import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';

import 'tabs/home_tab.dart';
import 'tabs/catogeries_tab.dart';
import '../profile/profile_screen.dart';
import 'tabs/cart_tab.dart';
import '../../Resource/components/app_bar_with_search.dart';
import '../../Resource/images/app_images.dart';

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomNav = context.watch<BottomNavController>();
    final cart = context.watch<CartController>();

    final tabs = const [
      HomeScreenTab(),
      CatogeriesTabScreen(),
      ProfileScreen(),
      CartScreenTab(),
    ];

    return Scaffold(
      appBar: CustomAppBarWithSearch(
        onTapHome: bottomNav.goHome,
      ),
      body: SafeArea(
        bottom: false,
        child: tabs[bottomNav.currentIndex],
      ),
      bottomNavigationBar: _bottomBar(
        context,
        bottomNav,
        cart.cartItems.length,
      ),
    );
  }

  Widget _bottomBar(
    BuildContext context,
    BottomNavController bottomNav,
    int cartCount,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: bottomNav.currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: AppColors.buttonColor,
          unselectedItemColor: const Color(0xFF222222),
          selectedFontSize: 12,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
          onTap: (index) async {
            if (index == 3) {
              final canProceed = await checkAuthAndProceed(context);
              if (!canProceed) return;
            }
            bottomNav.changeTab(index);
          },
          items: [
            // --- HOME TAB ---
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppImages.appLogo,
                    height: 25,
                    width: 25,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.buttonColor, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.buttonColor.withOpacity(0.35),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppImages.appLogo,
                    height: 25,
                    width: 25,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              label: 'Home',
            ),

            // --- CATEGORY TAB ---
            BottomNavigationBarItem(
              icon: const Icon(
                Icons.grid_view_outlined,
                size: 24,
                color: Color(0xFF222222),
              ),
              activeIcon: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.buttonColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.grid_view,
                  size: 24,
                  color: AppColors.buttonColor,
                ),
              ),
              label: 'Category',
            ),

            // --- PROFILE TAB ---
            BottomNavigationBarItem(
              icon: const Icon(
                Icons.person_outline,
                size: 24,
                color: Color(0xFF222222),
              ),
              activeIcon: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.buttonColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person,
                  size: 24,
                  color: AppColors.buttonColor,
                ),
              ),
              label: 'Profile',
            ),

            // --- CART TAB ---
            BottomNavigationBarItem(
              label: 'Cart',
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 24,
                    color: Color(0xFF222222),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$cartCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.buttonColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.shopping_cart,
                      size: 24,
                      color: AppColors.buttonColor,
                    ),
                    if (cartCount > 0)
                      Positioned(
                        right: -8,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
