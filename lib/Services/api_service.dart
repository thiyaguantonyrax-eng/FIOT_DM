import 'dart:convert';
import 'dart:io';
import 'package:dio/browser.dart';
import 'package:dio/dio.dart';
import 'package:fiotplatform_web/Models/edge_Device_Cost.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import '../Helper/helper.dart';
import '../Models/Admin/admin_Dashboard_Model.dart';
import '../Models/Device/DeviceAlert_Model.dart';
import '../Models/Device/DeviceEvent_Model.dart';
import '../Models/Device/Device_Suscription_Model.dart';
import '../Models/Device/SNMP_Device_Model.dart';
import '../Models/Device/device_Model.dart';
import '../Models/Device/trend_Config_Model.dart';
import '../Models/Engineer/all_Product_Models/device_Stock_Model.dart';
import '../Models/Engineer/all_Product_Models/get_All_Order_Model.dart';
import '../Models/Engineer/all_Product_Models/get_Shipping_List_Model.dart';
import '../Models/Engineer/component_Model.dart';
import '../Models/Engineer/edge_Device_Model.dart' hide Component;
import '../Models/Engineer/engineer_Registration.dart';
import '../Models/Engineer/engineer_Report_Model.dart';
import '../Models/Engineer/getAllEngineer.dart' hide Engineer;
import '../Models/Engineer/home_Appliances_Model.dart';
import '../Models/Engineer/uploadimage.dart';
import '../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../Models/Engineer/vendors/vendor_Device_Register_Model.dart';
import '../Models/Engineer/vendors/vendor_Post.dart';
import '../Models/Product_buy_Model/get_Order_ById_Model.dart';
import '../Models/Product_buy_Model/payment_Model.dart';
import '../Models/Product_buy_Model/product_Buy.dart';
import '../Models/Product_buy_Model/product_Buy_Post_Model.dart';
import '../Models/Room/room_Model.dart';
import '../Models/Site/site_Model.dart';
import '../Models/User/getAllUser.dart';
import '../Models/User/update_Registration.dart';
import '../Models/User/userRegistrationModel.dart';
import '../Models/Vendor/VendorDashboardResponse.dart';
import '../Models/Vendor/get_Vendor_Device_Model.dart';
import '../Models/Vendor/vendor_model.dart';
import '../Models/all_Edge_Device_Cost.dart';
import '../Models/deviceDashboardModel.dart';
import '../Models/rolebyuser.dart';
import '../Models/subscription/subscription_Model.dart';
import '../Models/systemIntegrator/client_Registration.dart';
import '../Models/systemIntegrator/integrator_Model.dart';
import '../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../Models/systemIntegrator/system_Integrator_Assign.dart';
import '../Models/systemIntegrator/system_Integrator_Dashboard.dart';
import '../Models/systemIntegrator/system_Integrator_Model.dart';
import '../Models/systemIntegrator/system_Integrator_Registation_Model.dart';
import '../Models/trend_Yealy_Model/alert_Trend_Model.dart';
import '../Models/trend_Yealy_Model/device_Trend_Model.dart';
import '../Models/trend_Yealy_Model/stock_Trend_Model.dart';
import '../Models/trend_Yealy_Model/suscrition_Trend_Model.dart';
import '../Models/trend_Yealy_Model/user_Trend_Model.dart';

import '../Presentation/reports_package/ReportModel/ReportModels.dart';

Provider<DioClient> apiProvider = Provider<DioClient>((ref) => DioClient(ref));

class DioClient {

  final Ref ref;
  final client = Dio();
  late final Dio _dio;


  DioClient(this.ref) : _dio = Dio(BaseOptions(
    //baseUrl: "http://192.168.1.47:5001/FIOT_Gateway",
    //baseUrl: "http://192.168.1.69:5001/FIOT_Gateway",
    baseUrl: "https://platform.fiot.app/FIOT_Gateway",
    //baseUrl: "http://iot.ssmsportal.com:5304/FIOT_Gateway",
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    responseType: ResponseType.json,
  )) {

    if (kIsWeb) {
     _dio.httpClientAdapter =  BrowserHttpClientAdapter();
    }

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (opts, handler) {
        debugPrint('→ ${opts.method} ${opts.uri}');
        return handler.next(opts);
      },
      onResponse: (r, handler) {
        debugPrint('← ${r.statusCode} ${r.requestOptions.uri}');
        return handler.next(r);
      },
      onError: (e, handler) {
        debugPrint('! ${e.message} ${e.requestOptions.uri}');
        return handler.next(e);
      },
    ));

  }

  Future<String> getOtpByMobile({required String mobileNo}) async {

    print("/User/SendOTPByMobileNo?MobileNo=$mobileNo");
    try {
      final response = await _dio.post(
        "/User/SendOTPByMobileNo?MobileNo=$mobileNo",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print user register == >$response");
      return response.toString();
    } catch (e) {

      print("print user register == >$e");
      return e.toString();
    }
  }

  Future<UserDashboardData> getUserDashboard({
    required String userId,
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.parse(
      'http://192.168.1.69:5001/DashboardManagement/api/Dashboard/GetDashboardBySiteId',
      //'https://platform.fiot.app/FIOT_Gateway/Dashboard/GetDashboardBySiteId',
    ).replace(queryParameters: {
      'UserId': userId.split("-")[0],
      'SiteId':  userId.split("-")[1],
    });

    try {
      final res = await _dio.getUri(
        uri,
        options: Options(
          responseType: ResponseType.json, // still parse if backend sends String
          headers: {'Content-Type': 'application/json'},
        ),
        cancelToken: cancelToken,
      );

      final body = res.data;
      debugPrint('[DashboardService] status=${res.statusCode} type=${body.runtimeType}');


      if (body is Map<String, dynamic>) {
        print("DASHBOARD DATA ===> ${UserDashboardData.fromJson(body).data.siteName}");
        return UserDashboardData.fromJson(body);
      }

      if (body is String) {
        final sanitized = body.trim();
        final decoded = jsonDecode(sanitized);
        if (decoded is Map<String, dynamic>) {
          return UserDashboardData.fromJson(decoded);
        }
        throw const FormatException('Decoded JSON is not an object');
      }

      if (body is List<int>) {
        final text = utf8.decode(body);
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) {
          return UserDashboardData.fromJson(decoded);
        }
        throw const FormatException('Decoded bytes are not a JSON object');
      }

      throw FormatException('Unexpected response type: ${body.runtimeType}');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final respData = e.response?.data;

      String? serverMsg;
      if (respData is String) {
        serverMsg = respData;
      } else if (respData is Map && respData['message'] != null) {
        serverMsg = respData['message'].toString();
      } else {
        serverMsg = e.message;
      }
      throw DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: 'GetDashboard failed (${status ?? 'no status'}): $serverMsg',
      );
    } on FormatException catch (e) {
      throw FormatException('GetDashboard parse error: ${e.message}');
    }
  }

  Future<String> createUser({required UserModelRegis user}) async {
    print("createUser ===> ${jsonEncode(user)}");
    try {
      final response = await _dio.post(
        "/User/UserRegistration",
        data: jsonEncode(user),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print user register == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<dynamic> CustomerLogin(var mobileNo, var password, var mobileKey) async {
    final data = {
      "UserId": 0,
      "UserName": "",
      "Password": password,
      "MobileNo": mobileNo,
      "EmailId": "",
      "IsActive": true,
      "IsOtpSent": true,
      "ImageUrl": "",
      "Groups": [],
      "MobileKey": mobileKey,
      "MobileModel":"abcd"
    };

    print("LOGIN DATA => $data");

    try {

      final response = await _dio.post(
        "/User/UserLogin",
        data: data,
        options: Options(
          headers: {
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
      );
      print("LOGIN RESPONSE => ${response.data}");
      return response.toString();
    } catch (e) {
      print("LOGIN ERROR => $e");
      return e.toString();
    }
  }

  Future<dynamic> MemberLogin(var mobileNo,var cMobileNo, var password, var mobileKey) async {

    final data = {
      "UserId": 0,
      "UserName": "",
      "Password": password,
      "MobileNo": mobileNo,
      "CustomerMobileNo": cMobileNo,
      "EmailId": "",
      "IsActive": true,
      "IsOtpSent": true,
      "ImageUrl": "",
      "Groups": [],
      "MobileKey": mobileKey,
    };

    try {
      final response = await _dio.post(
        "/User/MemberLogin",
        data: data,
        options: Options(
            headers: {HttpHeaders.contentTypeHeader: "application/json",}),);
      print(response);
      return response.toString();
    } catch (e) {
      print("LOGIN ===>$e");
      return e;
    }
  }

  Future<UserResponse> getAllUsers() async {
    final String url = '/User/GetAllUser';

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      // response.data is the full JSON object
      final Map<String, dynamic> json = Map<String, dynamic>.from(response.data);

      print("User Data: ${json['Data']}");

      // Parse full response
      return UserResponse.fromJson(json);
    } else {
      print("Failed response: $response");
      throw Exception('Failed to load users');
    }
  }

  ///SITE

  Future<List<SiteModel>> getAllSiteByUserId({required String userID}) async {

    final String url = '/Site/GetAllSitesByUserID?UserId=${userID}';

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = response.data["Data"];

      print("workorder Datas;;$jsonList");

      return jsonList.map((e) => SiteModel.fromJson(e)).toList();
    } else {
      print("workorder Datas;$response");
      throw Exception('Failed to load dashboard');
    }
  }

  ///ROOM

  Future<List<RoomModel>> allRoomByUser({required String userId}) async {

    final String url = '/Room/GetAllRooms?UserId=${Helper.userId}';

    print("ROOM URL=====>$url");

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = response.data["Data"];

      print("workorder Datas;;$jsonList");

      return jsonList.map((e) => RoomModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load dashboard');
    }
  }

  ///DEVICE

  Future<DeviceResponse> getAllDeviceByUserId(String userId) async {
    try {
      final Response res = await _dio.get(
        '/Device/GetAllDevices?UserId=$userId',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      final model = DeviceResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<DeviceResponse> getAllDevice(String userId) async {
    try {
      final Response res = await _dio.get(
        '/Device/GetAllDevices?UserId=$userId',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      final model = DeviceResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> getDeviceByDeviceId(String id) async {
    print("passing id  ==> $id");
    print("passing id  ==> ${"/Device/GetDeviceById?DeviceID=${id.split("-")[0]}&UserId=${id.split("-")[1]}"}");
    try {
      final response = await _dio.get(
        "/Device/GetDeviceById?DeviceID=${id.split("-")[0]}&UserId=${id.split("-")[1]}",
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            // Add any auth token headers here if required
          },
        ),
      );

      // Print or return the data
      print("Response: ${response.data}");
      return response.toString();
    } on DioException catch (e) {
      print("Dio Error: ${e.message}");
      print("Status code: ${e.response?.statusCode}");
      print("Response body: ${e.response?.data}");
      return e.toString();
    } catch (e) {
      print("Unknown Error: $e");
      return e.toString();
    }
  }

  Future<String> getTrendData(String data) async {

    print("trend data ---> $data");
    print("TREND REQ ===>${Helper.userId}-${"/KeepAlive/GetTrendData?UserId=${Helper.userId}&Flag=${data.split("#")[0]}&CurrentDate=${data.split("#")[1]}&MacId=${data.split("#")[2]}&EdgeId=${data.split("#")[3]}&ComId=${data.split("#")[4]}"}");
    try {
      final response = await _dio.get(
        "/KeepAlive/GetTrendData?Flag=${data.split("#")[0]}&CurrentDate=${data.split("#")[1]}&MacId=${data.split("#")[2]}&EdgeId=${data.split("#")[3]}&UserId=${Helper.userId}&ComponentId=${data.split("#")[4]}",
        //KeepAlive/GetTrendData?Flag=1&CurrentDate=2025-11-13&MacId=D8132A70F8F8&EdgeId=1&UserId=3&ComponentId=1
        //"/KeepAlive/GetTrendData?UserId=${Helper.userId}&Flag=${data.split("#")[0]}&CurrentDate=${data.split("#")[1]}&MacId=${data.split("#")[2]}&EdgeId=${data.split("#")[3]}&ComId=${data.split("#")[4]}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("GET TREND RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("GET TREND RESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  Future<AlertResponse> getDeviceAlertsByUserId(String userId) async {
    try {
      final Response res = await _dio.get(
        '/Dashboard/GetAlertsbyLoginUsers?MobileNo=${userId}',
        //queryParameters: {'UserId': userId},
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      final model = AlertResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<GetDeviceEventModel> getDeviceEventsByUserId(String userId) async {
    try {
      final Response res = await _dio.get(
        '/Dashboard/GetEventsbyLoginUsers?MobileNo=${userId}',
        queryParameters: {'UserId': userId},
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      final model = GetDeviceEventModel.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> profileGetAPI({required var userId}) async {
    try {
      final response = await _dio.get(
        "/User/GetUserById?UserID=$userId",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("OTP REGISTRATION RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("OTP REGISTRATION RESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }


  //sri changes
  // Get single vendor device by ID

// Delete vendor device


  Future<VendorDevice?> getVendorDeviceById({required int vendorDeviceId}) async {
    try {
      final Response res = await _dio.get(
        '/Vendor/GetVendorDeviceById?VendorDeviceId=$vendorDeviceId',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) : (body as Map<String, dynamic>);

      if (jsonMap['Data'] != null) {
        return VendorDevice.fromJson(jsonMap['Data']);
      }
      return null;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

// Delete vendor device
  Future<String> deleteVendorDevice({required int vendorDeviceId}) async {
    try {
      final response = await _dio.delete(
        "/Vendor/DeleteVendorDevice?VendorDeviceId=$vendorDeviceId",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("Delete response: $response");
      return response.toString();
    } catch (e) {
      print("Delete error: $e");
      return e.toString();
    }
  }

// Toggle vendor device status
  Future<String> toggleVendorDeviceStatus({
    required int vendorDeviceId,
    required bool isActive,
  }) async {
    try {
      final response = await _dio.post(
        "/Vendor/UpdateVendorDeviceStatus?VendorDeviceId=$vendorDeviceId&IsActive=$isActive",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("Toggle status response: $response");
      return response.toString();
    } catch (e) {
      print("Toggle status error: $e");
      return e.toString();
    }
  }


// Toggle vendor device status


  Future<String> updateUser({required UserModel user}) async {
    print("user data ==> ${jsonEncode(user)}");
    try {
      final response = await _dio.post(
        "/User/UpdateUser?UserId=${user.userId}",
        data: jsonEncode(user),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("updateUser RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("updateUserRESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  Future<String> uploadImage(File imageFile, String userId) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: basename(imageFile.path),
        ),
        'UserID': userId,
      });

      final response = await _dio.post(
        "/User/UploadImage",
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 200) {
        print("Upload successful: ${response.data}");
      } else {
        print("Upload failed: ${response.statusCode} - ${response.statusMessage}");
      }
      return response.toString();
    } catch (e) {
      print("Upload error: $e");
      return e.toString();
    }
  }

  Future<UploadResult> uploadImageBytes({
    required List<int> bytes,
    required String filename,
    required String userId,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
      'UserID': userId,
    });

    final res = await _dio.post(
      '/User/UploadImage',
      data: form,
      options: Options(contentType: 'multipart/form-data'),
    );

    // Parse response.data safely
    final data = res.data;
    final Map<String, dynamic> map =
    data is String ? (jsonDecode(data) as Map<String, dynamic>) : (data as Map<String, dynamic>);

    // adapt to your API shape
    return UploadResult(
      url: map['Data'] is String ? map['Data'] as String : null,
      userId: map['UserId']?.toString(),
      raw: map,
    );
  }

  Future<String> getUserByMobile(String mobileNo) async {
    try {
      final response = await _dio.get(
        "/User/GetUserByMobile?MobileNo=$mobileNo",
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            // Add any auth token headers here if required
          },
        ),
      );

      // Print or return the data
      print("Response: ${response.data}");
      return response.toString();
    } on DioException catch (e) {
      print("Dio Error: ${e.message}");
      print("Status code: ${e.response?.statusCode}");
      print("Response body: ${e.response?.data}");
      return e.toString();
    } catch (e) {
      print("Unknown Error: $e");
      return e.toString();
    }
  }

  Future<String> sendOtpForgotPassword({required var userId, required var flg}) async {
    try {
      final response = await _dio.post(
        "/User/SendOTP?UserID=$userId&Flg=$flg",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("OTP REGISTRATION RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("OTP REGISTRATION RESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  ///SYSTEM INTEGRATOR

  Future<List<IntegratorData>> systemIntegratorGetAPI({required String userId}) async {
    final response = await _dio.get(
      "/Integrator/GetIntegratorByMobile?MobileNo=$userId",
      options: Options(headers: {
        HttpHeaders.contentTypeHeader: "application/json",
      }),
    );

    // Log the actual JSON, not the Response object
    print("OTP REGISTRATION RESPONSE ---> ${jsonEncode(response.data)}");

    if (response.statusCode == 200) {
      final data = response.data?["Data"];

      // No data? return empty list gracefully
      if (data == null) return const [];

      // Case 1: API returns a list
      if (data is List) {
        return data.map((e) => IntegratorData.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      // Case 2: API returns a single object (your current response)
      if (data is Map) {
        return [IntegratorData.fromJson(Map<String, dynamic>.from(data))];
      }

      // Anything else is unexpected
      throw const FormatException("Unexpected 'Data' shape from API");
    } else {
      throw Exception('Failed to load integrator: ${response.statusCode} ${response.statusMessage}');
    }
  }

  Future<List<IntegratorData>> getSystemIntegrator({required int systemInteg}) async {

    final String url = '/Integrator/GetIntegratorById?IntegratorId=$systemInteg';

    final response = await _dio.get(url,
      options: Options(headers: {
        HttpHeaders.contentTypeHeader: "application/json",
      }),
    );

    if (response.statusCode == 200) {
      final data = response.data?["Data"];

      if (data == null) return const [];

      if (data is List) {
        return data.map((e) => IntegratorData.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      if (data is Map) {
        return [IntegratorData.fromJson(Map<String, dynamic>.from(data))];
      }

      throw const FormatException("Unexpected 'Data' shape from API");
    } else {
      throw Exception('Failed to load integrator: ${response.statusCode} ${response.statusMessage}');
    }
  }

  Future<DashboardSummaryResponse> getSystemIntegratorDashboard({required int integratorid}) async {

    final String url = '/Integrator/GetDashboardData?IntegratorId=1';

    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final jsonData = response.data;

        print("Dashboard Data: $jsonData");

        if (jsonData is Map<String, dynamic>) {
          return DashboardSummaryResponse.fromJson(jsonData);
        }

        else if (jsonData is List && jsonData.isNotEmpty) {
          return DashboardSummaryResponse.fromJson(jsonData.first);
        }

        throw Exception("No dashboard data available");
      } else {
        throw Exception('Failed to load dashboard: ${response.statusCode} ${response.statusMessage}');
      }
    } catch (e, st) {
      print("Error fetching dashboard: $e\n$st");
      rethrow;
    }
  }


  Future<VendorProfileResponse> getVendorById({required int vendorId}) async {
    try {
      //https://platform.fiot.app/FIOT_Gateway/Vendor/GetVendorById?VendorId=2
      final Response res = await _dio.get(
        '/Vendor/GetVendorById?VendorId='+vendorId.toString(),

        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      print("Vendor Profile Data: ${jsonMap}");

      return VendorProfileResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<VendorDashboardResponse> getVendorDashboard({
    required int vendorId,
  }) async {
    try {
      final Response res = await _dio.get(
        'https://platform.fiot.app/FIOT_Gateway/VendorDashboard/GetVendorDashboard',
        queryParameters: {'VendorId': vendorId},
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      print("Vendor Dashboard Data: $jsonMap");

      return VendorDashboardResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception(
          'Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddSystemConfig({required ClientAssign Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Integrator/SaveAssignByIntegrator",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<List<IntegratorData>> getSystemIntegratorById({required integID}) async {

    final String url = '/Integrator/GetIntegratorById?IntegratorId=${integID}';

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = response.data["Data"];

      print("workorder Datas;;$jsonList");

      return jsonList.map((e) => IntegratorData.fromJson(e)).toList();
    } else {
      print("workorder Datas;$response");
      throw Exception('Failed to load dashboard');
    }
  }

  Future<String> SystemConfigRegister({required SystemIntegratorPost Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Integrator/IntegratorRegistration",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> SystemIntegratorUpdate({required SystemIntegratorPost Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.put(
        "/Integrator/UpdateIntegrator?IntegratorId=${Alertconfig.integratorId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> SystemIntegratorDelete({required int integid}) async {
    print("insert Device ===> ${integid}");
    try {
      final response = await _dio.put(
        "/Integrator/IsActiveIntegrator?IntegratorId=${integid}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> ClientAssignDelete({required String integid}) async {
    print("insert Device ===> ${integid}");
    try {
      final response = await _dio.put(
        "/Integrator/IsActiveClientbyIntegrator?ClientAssignId=${integid}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> ClientRegister({required UserRequest Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/User/UserRegistration",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<List<SubscriptionData>> getSubscritionIntegrator() async {

    final String url = '/Integrator/GetAllClientSubscription';

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = response.data["Data"];

      print("workorder Datas;;$jsonList");

      return jsonList.map((e) => SubscriptionData.fromJson(e)).toList();
    } else {
      print("workorder Datas;$response");
      throw Exception('Failed to load dashboard');
    }
  }

  Future<List<SubscriptionData>> getSubscritionByIdIntegrator() async {

    final String url = '/Integrator/GetAllClientSubscription';

    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = response.data["Data"];

      print("workorder Datas;;$jsonList");

      return jsonList.map((e) => SubscriptionData.fromJson(e)).toList();
    } else {
      print("workorder Datas;$response");
      throw Exception('Failed to load dashboard');
    }
  }

  ///ENGINEER

  Future<String> AddEngineer({required Engineer EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/Engineer/EngineerRegistration",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<SubscriptionRoot> getSubscriptionById({required int id}) async {
    try {
      final Response res = await _dio.get(
        '/DeviceSubscription/GetSubscriptionByEdgeId?EdgeId=$id',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = SubscriptionRoot.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddSubcription({required EdgeSubscriptionModel EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/DeviceSubscription/AddDeviceSubscription",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateSubcription({required EdgeSubscriptionModel EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/DeviceSubscription/UpdateDeviceSubscription?EdgeId=${EngineerRegis.edgeId}",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<EngineerResponse> getAllEngineer() async {
    try {
      final Response res = await _dio.get(
        '/Engineer/GetAllEngineer',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = EngineerResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> EnginnerDelete({required int integid}) async {
    print("insert Device ===> ${integid}");
    try {
      final response = await _dio.put(
        "/Engineer/IsActiveEngineer?EngineerId=${integid}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateEngineer({required Engineer EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/Engineer/UpdateEngineer?EngineerId=${EngineerRegis.engineerId}",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<List<SystemIntegratorModel>> getSystemIntegratorAll() async {

    final String url = '/Integrator/GetAllIntegrator';

    //final response = await _dio.get(url);

    final response = await _dio.get(url,
      options: Options(headers: {
        HttpHeaders.contentTypeHeader: "application/json",
      }),
    );

    if (response.statusCode == 200) {
      final data = response.data?["Data"];

      // No data? return empty list gracefully
      if (data == null) return const [];

      // Case 1: API returns a list
      if (data is List) {
        return data.map((e) => SystemIntegratorModel.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      // Case 2: API returns a single object (your current response)
      if (data is Map) {
        return [SystemIntegratorModel.fromJson(Map<String, dynamic>.from(data))];
      }

      // Anything else is unexpected
      throw const FormatException("Unexpected 'Data' shape from API");
    } else {
      throw Exception('Failed to load integrator: ${response.statusCode} ${response.statusMessage}');
    }
  }

  Future<List<SystemIntegratorModel>> getSystemIntegratorEngineer({required int integratorid}) async {

    //final String url = '/Engineer/GetIntegratorbyEngineer?EngineerId=$integratorid';
    final String url = 'http://192.168.1.69:5001/FIOT_Gateway/Engineer/GetIntegratorbyEngineer?EngineerId=$integratorid';

    //final response = await _dio.get(url);

    final response = await _dio.get(url,
      options: Options(headers: {
        HttpHeaders.contentTypeHeader: "application/json",
      }),
    );

    if (response.statusCode == 200) {
      final data = response.data?["Data"];

      // No data? return empty list gracefully
      if (data == null) return const [];

      // Case 1: API returns a list
      if (data is List) {
        return data.map((e) => SystemIntegratorModel.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      // Case 2: API returns a single object (your current response)
      if (data is Map) {
        return [SystemIntegratorModel.fromJson(Map<String, dynamic>.from(data))];
      }

      // Anything else is unexpected
      throw const FormatException("Unexpected 'Data' shape from API");
    } else {
      throw Exception('Failed to load integrator: ${response.statusCode} ${response.statusMessage}');
    }
  }

  Future<PostComponentsPayload> getEdgeComponents() async {
    try {
      final Response res = await _dio.get(
        '/Component/GetAllComponents',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);

      final model = PostComponentsPayload.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddEngineerComponent({required Component Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Component/InsertComponent",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateEngineerComponent({required Component Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Component/UpdateComponent?ComponentId=${Alertconfig.componentId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> DeleteComponent({required int Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Component/IsActiveComponent?componentId=$Alertconfig",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<DevicesPayload> getAddEdge() async {
    try {
      final Response res = await _dio.get(
        '/EdgeDevice/GetAllEdgeDevices',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = DevicesPayload.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddEdgeDevice({required EdgeDeviceModel Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/EdgeDevice/InsertEdgeDevice",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }
// ==========================================
// ADD THESE METHODS TO api_service.dart
// Add after line 1535 (after UpdateVendorDevice method)
// ==========================================

// Get single vendor device by ID


  Future<String> UpdateEdgeDevice({required EdgeDeviceModel Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/EdgeDevice/UpdateEdgeDevice?edgeId=${Alertconfig.edgeId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> AddSnmpDevice({required SnmpDevicePostModel Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/SNMP/CreateSNMPEdgeDevices",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> DeleteEdgeDevice({required int Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/EdgeDevice/EdgeDeviceDeactivate?edgeId=$Alertconfig",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<VendorRootModel> getVendorList() async {
    try {
      final Response res = await _dio.get(
        '/Vendor/GetAllVendor',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = VendorRootModel.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<VendorRootModel> getVendorListById({required int userId}) async {
    try {
      final Response res = await _dio.get(
        '/Vendor/GetVendorsbyEngineer?EngineerId=$userId',
        //'http://192.168.1.69:5001/FIOT_Gateway/Vendor/GetVendorsbyEngineer?EngineerId=1',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = VendorRootModel.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddVendorRegistration({required VendorPostModel Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Vendor/VendorRegistration",
        //"http://192.168.1.69:5001/FIOT_Gateway/Vendor/VendorRegistration",
        data: jsonEncode(Alertconfig.toJson()),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> VendorUpdate({required VendorPostModel Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.put(
        "/Vendor/UpdateVendor?VendorId=${Alertconfig.vendorId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> VendorDelete({required int integid}) async {
    print("insert Device ===> ${integid}");
    try {
      final response = await _dio.put(
        "/Vendor/IsActiveVendor?VendorId=${integid}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }
  Future<VendorDeviceResponse> GetVendorDeviceByVendor() async {
    try {
      String vendorId = Helper.userId ?? "0";

      final Response res = await _dio.get(
        '/Vendor/GetVendorDeviceByVendor?VendorId='+vendorId,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = VendorDeviceResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  Future<VendorDeviceResponse> getVendorDeviceList() async {
    try {
      final Response res = await _dio.get(
        '/Vendor/GetAllVendorDevices',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = VendorDeviceResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
  Future<String> DeleteVendorDeviceRegister({required int deviceId, required bool isActive}) async {
    print("delete/isActive Device Registration ===> DeviceId: $deviceId, IsActive: $isActive");
    try {
      final response = await _dio.post(
        "/Vendor/IsActiveVendorDeviceReg?DeviceId=$deviceId&IsActive=$isActive",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("delete/isActive response == > ${response.data}");
      return response.toString();
    } catch (e) {
      print("delete/isActive error == > $e");
      return e.toString();
    }
  }
  Future<DeviceApprovalRoot> getAllVendorDevicesRegister1() async {
   // https://platform.fiot.app/FIOT_Gateway/Vendor/GetVendorDeviceByVendor?VendorId=2
    https://platform.fiot.app/FIOT_Gateway/Vendor/GetRegistratedDevicesByVendorId?VendorId=2
    final vendorId = Helper.userId ?? "0";
    try {
      final Response res = await _dio.get(
        //'/Vendor/GetAllVendorDeviceRegistrations',
        "/Vendor/GetRegistratedDevicesByVendorId?VendorId="+vendorId,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = DeviceApprovalRoot.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddVendorDevice({required VendorDevice Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Vendor/InsertVendorDevice",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateVendorDevice({required VendorDevice Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Vendor/UpdateVendorDevice?VendorDeviceID=${Alertconfig.vendorDeviceId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<RoleResponse?> getUserRole({required String mNo}) async {
    try {
      final response = await _dio.get(
        "/User/GetRolebyMobile?MobileNo=$mNo",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );

      print("getUserRole RESPONSE ---> ${response.data}");

      return RoleResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Catch network and server errors properly
      print("getUserRole ERROR ---> ${e.message}");
      return null;
    } catch (e) {
      print("getUserRole UNEXPECTED ERROR ---> $e");
      return null;
    }
  }

  Future<RoleBasedDashboardResponse> getAdminDashboard({required int id, required String role}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetRoleDashboardData?Id=$id&Role=$role',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = RoleBasedDashboardResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddDeviceCost({required DeviceCost Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Cost/SaveDeviceCost",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateDeviceCost({required DeviceCost Alertconfig}) async {
    print("insert Device ===> ${jsonEncode(Alertconfig)}");
    try {
      final response = await _dio.post(
        "/Cost/UpdateDeviceCost?DeviceCostId=${Alertconfig.deviceCostId}",
        data: jsonEncode(Alertconfig),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<ProductCatalogResponse> getProductDeviceList() async {
    try {
      final Response res = await _dio.get(
        '/Cost/GetAllEdgewithCost',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = ProductCatalogResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> productorder({required EkartOrder user}) async {
    print("user data ==> ${jsonEncode(user)}");
    try {
      final response = await _dio.post(
        "/Ekart/CreateOrder",
        data: jsonEncode(user),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("updateUser RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("updateUserRESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  Future<List<EkartOrder1>> getOrderByIdAPI({required String userId}) async {
    final response = await _dio.get(
      "/Ekart/GetOrdersByUserId?UserId=$userId",
      options: Options(headers: {
        HttpHeaders.contentTypeHeader: "application/json",
      }),
    );

    // Log the actual JSON, not the Response object
    print("OTP REGISTRATION RESPONSE ---> ${jsonEncode(response.data)}");

    if (response.statusCode == 200) {
      final data = response.data?["Data"];

      // No data? return empty list gracefully
      if (data == null) return const [];

      // Case 1: API returns a list
      if (data is List) {
        return data.map((e) => EkartOrder1.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      // Case 2: API returns a single object (your current response)
      if (data is Map) {
        return [EkartOrder1.fromJson(Map<String, dynamic>.from(data))];
      }

      // Anything else is unexpected
      throw const FormatException("Unexpected 'Data' shape from API");
    } else {
      throw Exception('Failed to load integrator: ${response.statusCode} ${response.statusMessage}');
    }
  }

  Future<String> razorpay({required PaymentRequest user}) async {
    print("user data ==> ${jsonEncode(user)}");
    try {
      final response = await _dio.post(
        "/Payment/GetOrderId",
        data: jsonEncode(user),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("updateUser RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("updateUserRESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  Future<List<DeviceInfo>> engineerReport({
    required String id,
    required String role,
  }) async {
    try {
      final res = await _dio.get(
        '/Report/GetDeviceCostByRoleIdReport?Role=$role&Id=$id',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data is String ? jsonDecode(res.data) : res.data;

      // ✅ Top-level array
      if (body is List) {
        return body
            .map((e) => DeviceInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // If server ever wraps it, fallbacks:
      if (body is Map && body['data'] is List) {
        return (body['data'] as List)
            .map((e) => DeviceInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // no list found
      return const <DeviceInfo>[];
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<UserTrendChartResponse> yearlyuserchart({required String id,required String role,required String Year}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetUsersTrendData?Id=$id&YearFlag=$Year&Role=$role',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = UserTrendChartResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<DeviceTrendResponse> yearlyDevicechart({required String id,required String role,required String Year}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetDeviceTrendData?Id=$id&YearFlag=$Year&Role=$role',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = DeviceTrendResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<AlertsTrendResponse> yearlyAlertchart({required String id,required String role,required String Year}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetAlertsTrendData?Id=$id&YearFlag=$Year&Role=$role',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = AlertsTrendResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<SubscriptionTrendResponse> yearlySubscriptionchart({required String id,required String role,required String Year}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetSubscriptionTrendData?Id=$id&YearFlag=$Year&Role=$role',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = SubscriptionTrendResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<DeviceCountTrendResponse> yearlyStockchart({required String Year}) async {
    try {
      final Response res = await _dio.get(
        '/RoleDashboard/GetStockTrendData?YearFlag=$Year',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = DeviceCountTrendResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<DeviceResponseTotalCost> getAddEdgeDeviceCost() async {
    try {
      final Response res = await _dio.get(
        '/Cost/GetAllEdgewithCost',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = DeviceResponseTotalCost.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<List<DeviceInfo>> AdminReport() async {
    try {
      final res = await _dio.get(
        '/Report/GetAllCostDetailReport',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data is String ? jsonDecode(res.data) : res.data;

      // ✅ Top-level array
      if (body is List) {
        return body
            .map((e) => DeviceInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // If server ever wraps it, fallbacks:
      if (body is Map && body['data'] is List) {
        return (body['data'] as List)
            .map((e) => DeviceInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // no list found
      return const <DeviceInfo>[];
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<SnmpDevicePostModel> getAllSnmpDevice() async {
    try {
      final Response res = await _dio.get(
        '/SNMP/GetAllSNMPEdgeDevices',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = SnmpDevicePostModel.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> AddDeviceTrend({required TrendConfigModel EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/KeepAlive/InsertTrendConfiguration",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> AddHomeAppliances({required ApplianceModel EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/Appliance/InsertAppliance",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateHomeAppliances({required ApplianceModel EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/Appliance/UpdateAppliance",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> DeleteHomeAppliances({required int EngineerRegis}) async {
    print("insert Device ===> ${jsonEncode(EngineerRegis)}");
    try {
      final response = await _dio.post(
        "/Appliance/IsActivateAppliances?ApplianceId=${EngineerRegis}",
        data: jsonEncode(EngineerRegis),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<ApplianceResponse> getAllAppliances() async {
    try {
      final Response res = await _dio.get(
        '/Appliance/GetAllAppliance',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      // Ensure 2xx
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      // Dio may give you a Map (already decoded) or a String (needs decoding)
      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = ApplianceResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }



  ///Stock Management

  Future<GetAllProductModelResponse> getAllProductList() async {
    try {
      final Response res = await _dio.get(
        '/Stock/GetAllProducts',
        //'http://192.168.1.69:5001/FIOT_Gateway/Stock/GetAllProducts',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = GetAllProductModelResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> UpdateStockCount({required int productId, required int stockQty, required int minQty}) async {

    try {
      final response = await _dio.post(
        "/Stock/UpdateStockQuantity",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }




  Future<EkartOrderListResponse> getAllOrderList() async {
    try {
      final vendorId = Helper.userId ?? "0";

      final Response res = await _dio.get(
        '/Vendor/GetVendorDeviceOrderList?VendorId='+vendorId,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = EkartOrderListResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> UpdateOrder({required int productId, required int stockQty, required String minQty}) async {
    try {
      final response = await _dio.post(
        "/Stock/UpdateStockQuantity",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }
// ============================================
// REPORTS API METHODS
// ============================================
//
// INSTALLATION INSTRUCTIONS:
//
// 1. Open: lib/Services/api_service.dart
//
// 2. Add this import at the TOP of the file (around line 5):
//    import '../Models/ReportModel/ReportModel.dart';
//
// 3. Scroll to the BOTTOM of the ApiService class (around line 2595)
//    Look for the closing brace: }
//
// 4. PASTE ALL CODE BELOW before that closing brace
//
// 5. Save the file
//
// That's it! ✅
//
// ============================================

  // ============================================
  // 1. DEVICE REGISTRATION STATUS REPORT
  // ============================================

  Future<DeviceRegistrationReportResponse> getDeviceRegistrationStatusReport({
    required int vendorId,
    String? status, // null = All, "Pending", "Verified", "Approved", "Reject", "Inprogress"
  }) async
  {
    try {
      String url = '/Vendor/GetReportRegistratedDevicesByStatus?VendorId=$vendorId';

      if (status != null && status.isNotEmpty) {
        url += '&Status=$status';
      }

      print("Fetching device registration report: $url");

      final response = await _dio.get(
        url,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('HTTP $statusCode: ${response.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = response.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      return DeviceRegistrationReportResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      print("Error getting device registration report: $e");
      throw Exception('Failed to load report: ${e.message}');
    }
  }

  // ============================================
  // 2. VENDOR ORDER STATUS REPORT
  // ============================================

  Future<OrderStatusReportResponse> getVendorOrderStatusReport({
    required int vendorId,
    String? status, // "Pending", "Completed", etc.
  }) async
  {
    try {
      String url = '/Vendor/GetVendorOrderStatusReport?VendorId=$vendorId';

      if (status != null && status.isNotEmpty) {
        url += '&Status=$status';
      }

      print("Fetching order status report: $url");

      final response = await _dio.get(
        url,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('HTTP $statusCode: ${response.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = response.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      return OrderStatusReportResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      print("Error getting order status report: $e");
      throw Exception('Failed to load report: ${e.message}');
    }
  }

  // ============================================
  // 3. SUBSCRIPTION REPORT BY STATUS
  // ============================================

  Future<SubscriptionReportResponse> getSubscriptionReportByStatus({
    required int vendorId,
    String? status, // "Basic", "Active", "Expired", etc.
  }) async
  {
    try {
      String url = '/Vendor/GetReportSubscriptionByStatus?VendorId=$vendorId';

      if (status != null && status.isNotEmpty) {
        url += '&Status=$status';
      }

      print("Fetching subscription report: $url");

      final response = await _dio.get(
        url,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('HTTP $statusCode: ${response.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = response.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      return SubscriptionReportResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      print("Error getting subscription report: $e");
      throw Exception('Failed to load report: ${e.message}');
    }
  }

  // ============================================
  // 4. STOCK REPORT
  // ============================================

  Future<StockReportResponse> getStockReport({
    required int vendorId,
  }) async
  {
    try {
      String url = '/Vendor/GetReportStock?VendorId=$vendorId';

      print("Fetching stock report: $url");

      final response = await _dio.get(
        url,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('HTTP $statusCode: ${response.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = response.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      return StockReportResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      print("Error getting stock report: $e");
      throw Exception('Failed to load report: ${e.message}');
    }
  }

  // ============================================
  // 5. DEVICE LIVE REPORT (MONITORING)
  // ============================================

  Future<DeviceLiveReportResponse> getDeviceLiveReport({
    required int vendorId,
  }) async
  {
    try {
      String url = '/Vendor/GetDeviceLiveReport?VendorId=$vendorId';

      print("Fetching device live report: $url");

      final response = await _dio.get(
        url,
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('HTTP $statusCode: ${response.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = response.data;
      final Map<String, dynamic> jsonMap = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : (body as Map<String, dynamic>);

      return DeviceLiveReportResponse.fromJson(jsonMap);
    } on DioException catch (e) {
      print("Error getting device live report: $e");
      throw Exception('Failed to load report: ${e.message}');
    }
  }

// ============================================
// END OF REPORTS API METHODS
// ============================================
//
// REMINDER: Don't forget to add the import at the top:
// import '../Models/ReportModel/ReportModel.dart';
//
// ============================================
  Future<String> getOrderByOrderId({required var orderId}) async {
    try {
      final response = await _dio.get(
        "/Ekart/GetOrderByOrderId?OrderId=$orderId",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("ORDER RESPONSE ---> $response");

      return response.toString();
    } catch (e) {
      print("ORDER RESPONSE ---> ${e.toString()}");
      return e.toString();
    }
  }

  Future<StockShippingListResponse> getShippingListById({required String userId}) async {
    try {
      final Response res = await _dio.get(
        '/Stock/GetShippingList?UserId=$userId',
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          responseType: ResponseType.json,
        ),
      );

      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw Exception('HTTP $status: ${res.statusMessage ?? 'Unknown error'}');
      }

      final dynamic body = res.data;
      final Map<String, dynamic> jsonMap =
      body is String ? jsonDecode(body) as Map<String, dynamic> : (body as Map<String, dynamic>);


      final model = StockShippingListResponse.fromJson(jsonMap);
      return model;
    } on DioException catch (e) {
      // Network / server / decode errors
      final code = e.response?.statusCode;
      final msg = e.message ?? 'Network error';
      throw Exception('Request failed${code != null ? ' (HTTP $code)' : ''}: $msg');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> UpdateShippingDate({required String OrderID, required int ShippingDays}) async {
    try {
      final response = await _dio.post(
        "/Stock/UpdateShipping?OrderId=${OrderID}&ShippingDays=${ShippingDays}&UserId=${Helper.userId}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> ShippingRejected({required String OrderID, required String ShippingRejected}) async {
    try {
      final response = await _dio.post(
        "/Stock/RejectOrder?OrderId=$OrderID&Remarks=$ShippingRejected&UserId=${Helper.userId}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> UpdateDelivery({required String OrderID,required String remark}) async {
    try {
      final response = await _dio.post(
        "/Stock/UpdateShipping?OrderId=${OrderID}&Status=${remark}&UserId=${Helper.userId}",
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("print device == >${response}");
      return response.toString();
    } catch (e) {
      return e.toString();
    }
  }

// Insert Vendor Device Registration
  Future<String> AddVendorDeviceRegister({required VendorDeviceRegistration config}) async {
    print("insert Device Registration ===> ${jsonEncode(config)}");
    try {
      final response = await _dio.post(
        "/Vendor/InsertVendorDeviceRegistration",
        data: jsonEncode(config),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("insert response == > ${response.data}");
      return response.toString();
    } catch (e) {
      print("insert error == > $e");
      return e.toString();
    }
  }

// Update Vendor Device Registration
  Future<String> UpdateVendorDeviceRegister({required VendorDeviceRegistration config}) async {
    print("update Device Registration ===> ${jsonEncode(config)}");
    try {
      final response = await _dio.post(
        "/Vendor/UpdateVendorDeviceRegistration?DeviceId=${config.deviceId}",
        data: jsonEncode(config),
        options: Options(
          headers: {HttpHeaders.contentTypeHeader: "application/json"},
        ),
      );
      print("update response == > ${response.data}");
      return response.toString();
    } catch (e) {
      print("update error == > $e");
      return e.toString();
    }
  }

// Upload Datasheet Document
  Future<String> uploadDatasheetDoc({
    required String deviceId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'DeviceId': deviceId,
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/Vendor/UploadDocDatasheet',
        data: formData,
        options: Options(
          headers: {
            HttpHeaders.contentTypeHeader: 'multipart/form-data',
          },
        ),
      );

      print("datasheet upload response == > ${response.data}");
      return response.data.toString();
    } catch (e) {
      print("datasheet upload error == > $e");
      return e.toString();
    }
  }

// Upload Other Attachments
  Future<String> uploadOtherAttachments({
    required String deviceId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'DeviceId': deviceId,
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/Vendor/UploadDocsOther',
        data: formData,
        options: Options(
          headers: {
            HttpHeaders.contentTypeHeader: 'multipart/form-data',
          },
        ),
      );

      print("attachment upload response == > ${response.data}");
      return response.data.toString();
    } catch (e) {
      print("attachment upload error == > $e");
      return e.toString();
    }
  }

}
