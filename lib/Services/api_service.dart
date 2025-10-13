import 'dart:convert';
import 'dart:io';
import 'package:dio/browser.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import '../Helper/helper.dart';
import '../Models/Device/DeviceAlert_Model.dart';
import '../Models/Device/DeviceEvent_Model.dart';
import '../Models/Device/device_Model.dart';
import '../Models/Engineer/component_Model.dart';
import '../Models/Engineer/edge_Device_Model.dart' hide Component;
import '../Models/Engineer/uploadimage.dart';
import '../Models/Room/room_Model.dart';
import '../Models/Site/site_Model.dart';
import '../Models/User/getAllUser.dart';
import '../Models/User/update_Registration.dart';
import '../Models/User/userRegistrationModel.dart';
import '../Models/deviceDashboardModel.dart';
import '../Models/systemIntegrator/client_Registration.dart';
import '../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../Models/systemIntegrator/system_Integrator_Assign.dart';
import '../Models/systemIntegrator/system_Integrator_Dashboard.dart';
import '../Models/systemIntegrator/system_Integrator_Model.dart';
import '../Models/systemIntegrator/system_Integrator_Registration.dart';

Provider<DioClient> apiProvider = Provider<DioClient>((ref) => DioClient(ref));

class DioClient {

  final Ref ref;
  final client = Dio();
  late final Dio _dio;


  DioClient(this.ref) : _dio = Dio(BaseOptions(
    baseUrl: "http://192.168.1.71:5001/FIOT_Gateway",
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
    print("userid ==> $userId");
    //print("SiteId ==> ${Helper.siteId}");
    final uri = Uri.parse(
      'http://iot.ssmsportal.com:5001/DashboardManagement/api/Dashboard/GetDashboardBySiteId',
    ).replace(queryParameters: {
      'UserId': userId.split("-")[0],
      'SiteId':  userId.split("-")[1],
      // 'RoomId': '${Helper.roomId}',
    });


    try {
      final res = await _dio.getUri(
        uri,
        options: Options(
          responseType: ResponseType.json, // still parse if backend sends String
          headers: {'Content-Type': 'application/json'},
          // validateStatus: (s) => s != null && s >= 200 && s < 300, // (default)
        ),
        cancelToken: cancelToken,
      );

      final body = res.data;
      debugPrint('[DashboardService] status=${res.statusCode} type=${body.runtimeType}');

      // Map JSON -> model
      if (body is Map<String, dynamic>) {
        print("DASHBOARD DATA ===> ${UserDashboardData.fromJson(body).data.siteName}");
        return UserDashboardData.fromJson(body);
      }

      // Backend might return a JSON string or bytes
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

      // Try to pull a meaningful message from the server response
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
      // JSON shape issues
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
        '/Device/GetAllDevices',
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
    print("TREND REQ ===>${Helper.userId}-${"/KeepAlive/GetTrendData?UserId=${Helper.userId}&Flag=${data.split("#")[0]}&CurrentDate=${data.split("#")[1]}&MacId=${data.split("#")[2]}&EdgeId=${data.split("#")[3]}"}");
    try {
      final response = await _dio.get(
        "/KeepAlive/GetTrendData?UserId=${Helper.userId}&Flag=${data.split("#")[0]}&CurrentDate=${data.split("#")[1]}&MacId=${data.split("#")[2]}&EdgeId=${data.split("#")[3]}",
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

  Future<String> SystemConfigRegister({required Integrator Alertconfig}) async {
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

  Future<List<IntegratorData>> getSystemIntegratorAll() async {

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

}