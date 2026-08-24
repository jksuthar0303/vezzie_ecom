// ignore_for_file: use_build_context_synchronously

import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Data/local%20data/prefrence.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/profile_update.dart';
import 'package:vezzie_ecom/src/Resource/components/round_button.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';
import 'package:vezzie_ecom/src/Utils/logout_helper.dart';
import 'package:vezzie_ecom/src/module/detail_address/address_screen_detail.dart';
import 'package:vezzie_ecom/src/module/controller/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/components/webview.dart';
import '../../Utils/genral/util.dart';
import '../order/my_order_screen_listing.dart';
import '../detail_address/detail_address_form_screen.dart';
import '../detail_address/faq_screen.dart';
import '../detail_address/list_of_address.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String imageurl = "";
  final BaseAPiServices apiServices = NetworkApiService();

  bool _isLoggedIn = false;
  @override
  void initState() {
    super.initState();
    _checkLogin();

    Future.microtask(() {
      context.read<ProfileController>().loadProfile(
            addNewAddress: false,
            mobileNumber: "",
          );
    });
  }

  Future<void> _checkLogin() async {
    final token = await Pref.getToken();
    setState(() {
      _isLoggedIn = token.isNotEmpty;
    });
  }

  bool get isLoggedIn => _isLoggedIn;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>();
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .055,
                    ),
                    Expanded(
                        flex: 3,
                        child: InkWell(
                          onTap: () async {
                            final isAuth = await checkAuthAndProceed(context);
                            if (!isAuth) return;

                            PofileUpdate().showImageDialog(context);
                            FocusScope.of(context).unfocus();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.5),
                                  spreadRadius: 2,
                                  blurRadius: 10,
                                  offset: const Offset(0,
                                      3), // controls the position of the shadow
                                ),
                              ],
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final size = (constraints.maxWidth * 0.35)
                                    .clamp(80.0, 120.0);

                                return ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: imageurl,
                                    width: size,
                                    height: size,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => CircleAvatar(
                                      radius: size / 2,
                                      backgroundColor: AppColors.buttonColor,
                                      child: const Icon(Icons.person,
                                          size: 26, color: Colors.white),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        )),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .055,
                    ),
                    Expanded(
                      flex: 6,
                      child: InkWell(
                        onTap: () async {
                          final isAuth = await checkAuthAndProceed(context);
                          if (!isAuth) return;

                          route(profile);
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _textWidget(
                              value: profile.fullName.text.isNotEmpty
                                  ? profile.fullName.text
                                  : "Guest User",
                            ),
                            _textWidget(
                              value: profile.mobile.text.isNotEmpty
                                  ? profile.mobile.text
                                  : "Tap to login",
                            ),
                            _textWidget(
                              value: profile.email.text.isNotEmpty
                                  ? profile.email.text
                                  : "",
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                        onPressed: () async {
                          final isAuth = await checkAuthAndProceed(context);
                          if (!isAuth) return;

                          route(profile);
                        },
                        icon: const RotatedBox(
                          quarterTurns: 2,
                          child: Icon(
                            Icons.arrow_back_ios,
                            color: AppColors.pink,
                            size: 14,
                          ),
                        ))
                  ],
                ),
                detailTapWidget(
                    iconName: AppImages.orderBasket,
                    title: "My Orders",
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyOrderScreen(),
                          ));
                    }),
                detailTapWidget(
                    iconName: AppImages.faq,
                    title: "Customer Support & FAQ",
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FAQScreen(),
                          ));
                    }),
                detailTapWidget(
                    iconName: AppImages.logo,
                    title: "About Vezzie office",
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OurAddressScreen(),
                          ));
                    }),
                detailTapWidget(
                    iconName: AppImages.locaction,
                    title: "Addresses",
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddressList(),
                          ));
                    }),
                // detailTapWidget(
                //     iconName: AppImages.refund,
                //     title: "Refunds",
                //     onPressed: () {}),
                detailTapWidget(
                    iconName: AppImages.info,
                    title: "Genral Information",
                    //  color: Colors.blue,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (context) {
                          return const MyWebView(
                            title: "",
                            url: "https://vezzie.in/about-us",
                          );
                        },
                      ));
                    }),
                detailTapWidget(
                    iconName: AppImages.watsapp,
                    title: "WhatsApp Us",
                    onPressed: () {
                      //   openWhatsapp(context: context, number: "9079840103");
                      openWatsapp(
                        9511513819,
                        context,
                      );
                    }),
                if (isLoggedIn)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: RoundButton(
                      title: "Log Out",
                      transparentButton: true,
                      onPress: () async {
                        await LogoutHelper.logout(context);
                      },
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void openWhatsapp(
  //     {required BuildContext context, required String number}) async {
  //   var whatsapp = number; //+92xx enter like this
  //   var whatsappURlAndroid = "whatsapp://send?phone=$whatsapp";
  //   // var whatsappURLIos = "https://wa.me/$whatsapp?text=${Uri.tryParse(text)}";

  //   // android , web
  //   if (await canLaunchUrl(Uri.parse(whatsappURlAndroid))) {
  //     await launchUrl(Uri.parse(whatsappURlAndroid));
  //   } else {
  //     showWerror();
  //   }
  // }
  openWatsapp(number, BuildContext context) {
    try {
      launchUrl(Uri.parse('https://wa.me/+91$number?text=Hi'),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      // showWerror(context);
    }
  }

  void showWerror() {
    Utils.flushBarErrorMessage(
        message: "Whatsapp not installed", context: context);
  }

  route(ProfileController profile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailAddressScreenForm(
          mobileNumber: profile.mobile.text,
        ),
      ),
    );
  }

  Widget detailTapWidget(
      {required String iconName,
      required String title,
      void Function()? onPressed}) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Divider(
                thickness: 1,
                color: AppColors.dividerColour.withOpacity(.5),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                (iconName == AppImages.logo || iconName == AppImages.faq)
                    ? Image.asset(
                        iconName,
                        width: (AppImages.faq == iconName) ? 22 : 22,
                        color: AppColors.buttonColor,
                      )
                    : Image.asset(
                        iconName,
                        width: 22,
                      ),
                const SizedBox(
                  width: 20,
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                    onPressed: onPressed,
                    icon: const RotatedBox(
                      quarterTurns: 2,
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.pink,
                        size: 14,
                      ),
                    ))
              ],
            )
          ],
        ),
      ),
    );
  }

  _textWidget({required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(
        value,
        style: const TextStyle(color: Colors.black, fontSize: 14),
      ),
    );
  }
}
