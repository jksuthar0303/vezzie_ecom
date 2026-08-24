import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_autocomplete/easy_autocomplete.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/module/product/product_search_screen.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/detail_address/list_of_address.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';
import '../color/colors.dart';
import '../images/app_images.dart';

class CustomAppBarWithSearch extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBarWithSearch({
    super.key,
    this.onTapHome,
    this.onTapCart,
    this.showBackButton = false,
    this.height = 100,
    this.topPadding = 40,
    this.showCart = false,
    this.title,
  });

  final bool showBackButton;
  final VoidCallback? onTapHome;
  final VoidCallback? onTapCart;
  final double height;
  final double topPadding;
  final bool showCart;
  final String? title;

  @override
  Size get preferredSize => Size.fromHeight(
        (showBackButton == false && title == null) ? 158.0 : 64.0,
      );

  @override
  State<CustomAppBarWithSearch> createState() => _CustomAppBarWithSearchState();
}

class _CustomAppBarWithSearchState extends State<CustomAppBarWithSearch> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  String _activeLocationName = "Select Location...";

  @override
  void initState() {
    super.initState();
    _loadActiveLocationName();
  }

  void _loadActiveLocationName() async {
    final name = await Pref.getLocationName();
    if (name.isNotEmpty && name != _activeLocationName && mounted) {
      setState(() {
        _activeLocationName = name;
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isHome = widget.showBackButton == false && widget.title == null;
    return isHome ? _buildHomeAppBar(context) : _buildStandardAppBar(context);
  }

  /// High-fidelity Home Screen App Bar (Logo, Address Dropdown, deliver-in bubble, Search Bar)
  Widget _buildHomeAppBar(BuildContext context) {
    final addressCtrl = context.watch<AddressController>();
    final address = addressCtrl.selectedAddress;
    final cart = context.watch<CartController>();
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double topPad = statusBarHeight > 0 ? (statusBarHeight + 6) : 36.0;

    String locationText = _activeLocationName;
    if (address != null) {
      locationText = "${address.addressLineOne}, ${address.city}";
    } else {
      _loadActiveLocationName();
    }

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: AppColors.buttonColor,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: AppColors.buttonColor,
        statusBarIconBrightness: Brightness.light,
      ),
      flexibleSpace: Padding(
        padding: EdgeInsets.fromLTRB(14, topPad, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // --- ROW 1: Logo & Notification/Cart Icons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: widget.onTapHome,
                  child: Image.asset(
                    AppImages.appBarLogo,
                    height: 30,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Notification icon
                    IconButton(
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.notifications_none_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Cart icon with badge
                    InkWell(
                      onTap: widget.onTapCart,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                          if (cart.cartItems.isNotEmpty)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  "${cart.cartItems.length}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),

            // --- ROW 2: Deliver to Address Selection & Speed Bubble ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Address Dropdown
                Flexible(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddressList(),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Deliver to",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                locationText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // deliver in few min* bubble
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flash_on,
                        color: Colors.yellow,
                        size: 13,
                      ),
                      SizedBox(width: 2),
                      Text(
                        "deliver in few min*",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // --- ROW 3: Search Bar ---
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProductSearchListingScreen(),
                  ),
                );
              },
              child: AbsorbPointer(
                child: EasyAutocomplete(
                  controller: searchController,
                  focusNode: focusNode,
                  suggestions: const [],
                  decoration: InputDecoration(
                    hintText: "Search for groceries, snacks, cleaning...",
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: Colors.grey,
                    ),
                    suffixIcon: const Icon(
                      Icons.mic,
                      size: 18,
                      color: Colors.grey,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    constraints: const BoxConstraints(
                      minHeight: 36,
                      maxHeight: 36,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Standard screen App Bar (originally designed layout)
  Widget _buildStandardAppBar(BuildContext context) {
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double topPad = statusBarHeight > 0 ? (statusBarHeight + 8) : widget.topPadding;

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: AppColors.buttonColor,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: AppColors.buttonColor,
        statusBarIconBrightness: Brightness.light,
      ),
      flexibleSpace: Padding(
        padding: EdgeInsets.fromLTRB(14, topPad, 14, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// ⬅ BACK OR LOGO
            widget.showBackButton
                ? InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                  )
                : GestureDetector(
                    onTap: widget.onTapHome,
                    child: Image.asset(
                      AppImages.appBarLogo,
                      height: 42,
                    ),
                  ),

            const SizedBox(width: 8),

            ///  SEARCH BAR OR TITLE
            Expanded(
              child: widget.title != null
                  ? Center(
                      child: Text(
                        widget.title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductSearchListingScreen(),
                          ),
                        );
                      },
                      child: AbsorbPointer(
                        child: EasyAutocomplete(
                          controller: searchController,
                          focusNode: focusNode,
                          suggestions: const [],
                          decoration: InputDecoration(
                            hintText: "Search...",
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            isDense: true,
                            constraints: const BoxConstraints(
                              minHeight: 36,
                              maxHeight: 36,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),

            const SizedBox(width: 8),

            if (widget.showCart) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.onTapCart,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 36,
                  width: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
