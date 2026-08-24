import 'dart:convert' as convert;
import 'dart:io';

import 'package:action_broadcast/action_broadcast.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../Network connectivity/network.dart';
import '../../Resource/const/const.dart';
import '../Exceptions/app_exceptions.dart';
import '../local data/prefrence.dart';
import 'base_api_services.dart';

const _timeoutDuration = Duration(seconds: 35);

class NetworkApiService extends BaseAPiServices {
  /* ============================ GET ============================ */

  @override
  Future<void> httpGet({
    bool showLoader = false,
    required String api,
    bool offlineSupport = false,
    void Function(dynamic data)? offlineData,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  }) async {
    bool offlineDataFound = false;

    final token = await Pref.getToken();
    if (kDebugMode) print("token = $token");

    // ---- OFFLINE DATA ----
    if (offlineSupport) {
      final cached = await Pref.getAPIResponse(api: api);
      if (cached.isNotEmpty) {
        offlineDataFound = true;
        offlineData?.call(convert.jsonDecode(cached));
      }
    }

    if (showLoader) sendBroadcast(Const.showLoader);

    // ---- NETWORK CHECK ----
    if (Network.status == NetworkState.DISCONNECTED) {
      failure?.call("No internet connection");
      sendBroadcast(Const.hideLoader);
      return;
    }

    try {
      final headers = _headers(token);
      final uri = Uri.parse(Uri.encodeFull(api));

      if (kDebugMode) print("API => $api");

      final response =
          await http.get(uri, headers: headers).timeout(_timeoutDuration);

      final responseJson = _returnResponse(response);

      if (offlineSupport && response.statusCode == 200) {
        Pref.setAPIResponse(api: api, responseBody: response.body);
      }

      success?.call(responseJson);
    } on TimeoutException {
      if (!offlineDataFound) {
        failure?.call("Server timeout");
      }
    } catch (e) {
      if (!offlineDataFound) {
        failure?.call(e.toString());
      }
    } finally {
      sendBroadcast(Const.hideLoader);
    }
  }

  /* ============================ POST ============================ */

  @override
  Future<void> httpPost({
    bool showLoader = false,
    required String api,
    dynamic parameters,
    Map<String, String>? header_,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  }) async {
    if (Network.status != NetworkState.CONNECTED) {
      failure?.call("No internet connection");
      return;
    }

    if (showLoader) sendBroadcast(Const.showLoader);

    final token = await Pref.getToken();
    if (kDebugMode) print("API => $api");

    try {
      final uri = Uri.parse(Uri.encodeFull(api));
      final body = parameters != null ? convert.jsonEncode(parameters) : null;

      final response = await http
          .post(uri, headers: header_ ?? _headers(token), body: body)
          .timeout(_timeoutDuration);

      final responseJson = _returnResponse(response);
      success?.call(responseJson);
    } catch (e) {
      failure?.call(e.toString());
    } finally {
      sendBroadcast(Const.hideLoader);
    }
  }

  /* ============================ PUT ============================ */

  @override
  Future<void> httpPut({
    bool showLoader = false,
    required String api,
    dynamic parameters,
    Map<String, String>? header_,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  }) async {
    if (showLoader) sendBroadcast(Const.showLoader);

    try {
      final token = await Pref.getToken();
      final uri = Uri.parse(Uri.encodeFull(api));

      final response = await http
          .put(uri,
              headers: header_ ?? _headers(token),
              body: convert.jsonEncode(parameters))
          .timeout(_timeoutDuration);

      success?.call(_returnResponse(response));
    } catch (e) {
      failure?.call(e.toString());
    } finally {
      sendBroadcast(Const.hideLoader);
    }
  }

  /* ============================ DELETE ============================ */

  @override
  Future<void> httpDelete({
    bool showLoader = false,
    required String api,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  }) async {
    if (showLoader) sendBroadcast(Const.showLoader);

    try {
      final token = await Pref.getToken();
      final uri = Uri.parse(Uri.encodeFull(api));

      final response = await http
          .delete(uri, headers: _headers(token))
          .timeout(_timeoutDuration);

      success?.call(_returnResponse(response));
    } catch (e) {
      failure?.call(e.toString());
    } finally {
      sendBroadcast(Const.hideLoader);
    }
  }

  /* ============================ HELPERS ============================ */

  Map<String, String> _headers(String token) => {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      };

  dynamic _returnResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return convert.jsonDecode(response.body);
      case 400:
        throw BadRequestException(response.body);
      case 401:
        throw UnauthorizedExceptions(response.body);
      case 404:
        throw FetchDataException("Not Found");
      default:
        throw FetchDataException("Server error ${response.statusCode}");
    }
  }
}

/* ============================ HTTPS OVERRIDE ============================ */

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
