class API {
  // Use http://10.0.2.2:8080/api for Android Emulator, http://localhost:8080/api for iOS / Web
  static const baseUrl = "https://vezzie.in/api";
  // static const baseUrl = "http://192.168.31.59:8080/api";
  // static const baseUrl =
  //     "https://6a23-2409-40d4-2436-bd0a-e410-79f2-ec1f-cf1e.ngrok-free.app/api";
  static const loginOrRegister = '$baseUrl/user/register';

  static const getProfileData = '$baseUrl/user/profile';
  static const updateProfileData = '$baseUrl/user/profile/update';

  static const termsAndCondtion = "$baseUrl/termcondition";
  static const getBannerImage = "$baseUrl/getbannerimage";
  static const getCatogery = "$baseUrl/category/list";
  static const getproduct = "$baseUrl/product/list";
  static const uplaodeProfilePic = "$baseUrl/user/profile/avatar";
  static const addCart = "$baseUrl/cart/item/add";

  static const removeFromCart = "$baseUrl/cart/item/remove";
  static const getCartInfo = "$baseUrl/cart/info";
  static const cartView = "$baseUrl/cart/view";
  static const addressList = "$baseUrl/address/list";
  static const addNewAddress = "$baseUrl/address/create";
  static const placeOrder = "$baseUrl/order/create";
  static const updateAddress = "$baseUrl/address/update";
  static const deleteAddress = "$baseUrl/address/delete";
  static const searchAPI = "$baseUrl/product/search?search=";
  static const coupensAPI = "$baseUrl/coupon/list";
  static const applyCoupens = "$baseUrl/coupon/add/";
  static const removeCoupens = "$baseUrl/coupon/remove/";
  static const appSettings = "$baseUrl/app/setting/view";
  static const myOrderListing = "$baseUrl/order/list";
  static const checkUpdate = "$baseUrl/app/check-update";
}
