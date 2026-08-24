abstract class BaseAPiServices {
  Future<void> httpGet({
    bool showLoader = false,
    required String api,
    bool offlineSupport = false,
    void Function(dynamic data)? offlineData,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  });

  Future<void> httpPost({
    bool showLoader = false,
    required String api,
    dynamic parameters,
    Map<String, String>? header_,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  });

  Future<void> httpPut({
    bool showLoader = false,
    required String api,
    dynamic parameters,
    Map<String, String>? header_,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  });

  Future<void> httpDelete({
    bool showLoader = false,
    required String api,
    void Function(dynamic data)? success,
    void Function(dynamic error)? failure,
  });
}
