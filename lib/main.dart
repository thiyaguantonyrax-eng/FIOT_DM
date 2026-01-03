import 'package:fiotplatform_web/Presentation/Vendor/vendor_dashboard_screen.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_profile_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // ✅ ScreenUtil

import 'Helper/Route_Helper.dart';
import 'Helper/helper.dart';
import 'Presentation/Admin/admin_SI_List.dart';
import 'Presentation/Dashboard/DeviceDashboard.dart';
import 'Presentation/Dashboard/forgot_Password/forgot_Password_Screen.dart';
import 'Presentation/Dashboard/forgot_Password/forgot_otp.dart';
import 'Presentation/Dashboard/forgot_Password/new_Password_Enter.dart';
import 'Presentation/Engineer/systemIntegrator1.dart';
import 'Presentation/Engineer/system_Integrator_List.dart';
import 'Presentation/System_Integrator/systemIntegrator.dart';
import 'Presentation/Vendor/vendor_Overview.dart';
import 'Presentation/google_Signup.dart';
import 'Presentation/management_Screens/site_List.dart';
import 'Presentation/member_Login.dart';
import 'Presentation/otpverification.dart';
import 'Presentation/password_Screen.dart';
import 'Presentation/signup_Manually.dart';
import 'Presentation/signup_Screen.dart';
import 'Theme/theme.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// 🔔 FCM background handler (MOBILE ONLY; web uses the service worker)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Your local notification logic (mobile) can go here if needed.
}

Future<void> _initFirebaseAndFCMForCurrentPlatform() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // MOBILE ONLY — register background handler
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  final messaging = FirebaseMessaging.instance;

  try {
    if (kIsWeb) {
      // Web needs explicit permission + VAPID key
      await messaging.requestPermission();

      // TODO: put your **public** VAPID key here
      const vapidKey =
          'BKEPgG8K5xsZUx9Ek7q5d9mxMJmUc3rQhZNzAHnZ0ZbUYUrzmWHbG0qb8iX5ON49PVRNGtrqEPDulBOj9hm59Zk';
      final token = await messaging.getToken(vapidKey: vapidKey);
      if (kDebugMode) debugPrint('FCM web token: $token');
    } else {
      // Mobile platform token
      final token = await messaging.getToken();
      if (kDebugMode) debugPrint('FCM mobile token: $token');
    }
  } catch (e, st) {
    if (kDebugMode) {
      debugPrint('FCM token error: $e');
      debugPrint('$st');
    }
  }

  // Foreground message handling (web/mobile)
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final title = message.notification?.title ?? 'FIOT';
    final body = message.notification?.body ?? '';
    debugPrint('🔔 onMessage → $title - $body');

    // Example: trigger in-app UX via navigatorKey if needed
    // final route = message.data['route'];
    // if (route is String && route.isNotEmpty) {
    //   navigatorKey.currentState?.pushNamed(route);
    // }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    final route = message.data['route'];
    if (route is String && route.isNotEmpty) {
      navigatorKey.currentState?.pushNamed(route);
    }
  });

  if (!kIsWeb) {
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      final route = initial.data['route'];
      if (route is String && route.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState?.pushNamed(route);
        });
      }
    }
  }
}

/// ✅ Decide start route based on login + saved role
Future<String> _resolveStartRoute() async {
  // First: check if user logged in and populate Helper.*
  final isLoggedIn = await autoLogin();
  if (!isLoggedIn) {
    return Routes.signUp;
  }

  // Now decide which dashboard to open based on role
  final role = (Helper.userType ?? '').trim().toLowerCase();

  if (kDebugMode) {
    debugPrint('autoLogin -> userType = "$role"');
  }

  switch (role) {
    case 'Admin':
      return Routes.admin; // AdminSystemIntegratorList
    case 'system integrator':
    case 'system_integrator':
    case 'si':
      return Routes.systemIntegrator; // SystemIntegratorShell
    case 'engineer':
      return Routes.engineer; // SystemIntegratorList
    case 'engineersi':
    // if you have a separate route for engineer SI table
      return Routes.engineerSI; // SystemIntegratorTableWeb

  // 🔹 CUSTOMER / MEMBER / SITE → go directly to main customer dashboard
    case 'member':
    case 'customer':
    case 'site':
      return Routes.dashboard; // 🔸 Customer DashboardPage
      // return Routes.vendorprofilepage;
      // return Routes.Dashbordfull;

    default:
    // Fallback: generic dashboard
      return Routes.dashboard; // DashboardPage
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initFirebaseAndFCMForCurrentPlatform();

  // ✅ Use role-based start route
  final startRoute = await _resolveStartRoute();

  runApp(ProviderScope(child: FiotDashboardApp(startRoute: startRoute)));
}

class FiotDashboardApp extends StatefulWidget {
  final String startRoute;
  const

  FiotDashboardApp({super.key, required this.startRoute});

  @override
  State<FiotDashboardApp> createState() => _FiotDashboardAppState();
}

class _FiotDashboardAppState extends State<FiotDashboardApp> {
  @override
  Widget build(BuildContext context) {
    const base = TextTheme(
      displayLarge:
      TextStyle(fontSize: 28, height: 1.1, fontWeight: FontWeight.w800),
      headlineSmall:
      TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w800),
      titleLarge:
      TextStyle(fontSize: 16, height: 1.2, fontWeight: FontWeight.w800),
      titleMedium:
      TextStyle(fontSize: 14, height: 1.2, fontWeight: FontWeight.w700),
      bodyMedium:
      TextStyle(fontSize: 12, height: 1.35, fontWeight: FontWeight.w500),
      bodySmall:
      TextStyle(fontSize: 11, height: 1.30, color: Color(0xFF64748B)),
      labelSmall:
      TextStyle(fontSize: 10, height: 1.10, fontWeight: FontWeight.w700),
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3F51B5),
        primary: const Color(0xFF3F51B5),
        secondary: const Color(0xFF26A69A),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      textTheme: GoogleFonts.poppinsTextTheme(base),
      cardTheme:
      CardThemeData(color: Colors.white, surfaceTintColor: Colors.white),
    );

    // ✅ ScreenUtilInit wraps MaterialApp so .w/.h/.sp work across the app
    return ScreenUtilInit(
      designSize: const Size(1440, 900),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'FIOT Digital Master',
          debugShowCheckedModeBanner: false,
          theme: theme,
          onGenerateRoute: AppRouter.generateRoute,
          initialRoute: widget.startRoute,
          navigatorKey: navigatorKey,
          // You can also pass 'child' here if you prefer building outside.
        );
      },
    );
  }
}

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    late final Widget page;

    switch (settings.name) {
      case '/': // optional default
        page = const EmailSignupScreen();
        break;
      case Routes.otp:
        page = const OtpVerificationScreen();
        break;
      case Routes.password:
        page = const EnterPasswordPage();
        break;
      case Routes.signUp:
        page = const EmailSignupScreen();
        break;
      case Routes.signUpDetails:
        page = const SignInChoiceScreen();
        break;
      case Routes.signUpGoogle:
        page = const ManualSignInScreen();
        break;
      case Routes.dashboard:
        page = const DashboardPage();
        break;

      case Routes.vendorprofilepage:
        page = const VendorProfilePage();
        break;

      case Routes.Dashbordfull:
        page = const VendorDashboardScreen();
        break;
      case Routes.memberLogin:
        page = const MemberSignupScreen();
        break;
      case Routes.forgotPassword:
        page = const ForgotPasswordWebScreen();
        break;
      case Routes.forgotPasswordOtp:
        page = const ForgotPasswordOtpView();
        break;
      case Routes.forgotPasswordEnter:
        page = const ChangePasscodeView();
        break;
      case Routes.siteListScreen:
        page = const SitesListWebUI();
        break;
      case Routes.systemIntegrator:
        page = const SystemIntegratorShell();
        break;
      case Routes.engineer:
        page = const SystemIntegratorList();
        break;
      case Routes.admin:
        page = const AdminSystemIntegratorList();
        break;
      case Routes.engineerSI:
        page = const SystemIntegratorTableWeb();
        break;
      case Routes.vendor:
        page = const VendorOverviewNew();
        break;
      default:
        page = const EmailSignupScreen();
        break;
    }
    return _animatedRoute(page, settings);
  }

  static PageRoute _animatedRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final slide =
        Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero)
            .animate(curved);
        final fade = Tween<double>(begin: 0, end: 1).animate(curved);
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }
}

Future<bool> autoLogin() async {
  final pref = await SharedPreferences.getInstance();
  final userIDValue = pref.getString("userId") ?? "";
  final imageCustomerID = pref.getString("imagecustomerid") ?? "";
  final imageUrl = pref.getString("imageUrl") ?? "";
  final username = pref.getString("username") ?? "";
  final userType = pref.getString("userType") ?? "";
  final userroleid = pref.getString("userType") ?? "";
  final mobilenumber = pref.getString("mobileNo") ?? "";
  final emailid = pref.getString("email") ?? "";

  if (kDebugMode) debugPrint("UserID autolog --> $userIDValue");

  final loggedIn = userIDValue.isNotEmpty;

  if (loggedIn) {
    Helper.userId = userIDValue;
    Helper.Imagecustomerid = imageCustomerID;
    Helper.profileImage = imageUrl;
    Helper.userName = username;
    Helper.userType = userType; // 👈 used by _resolveStartRoute
    Helper.currentMobileNo = mobilenumber;
    Helper.email = emailid;
    if (kDebugMode) debugPrint("User image --> ${Helper.profileImage}");
  } else {
    Helper.userId = "";
    Helper.Imagecustomerid = "";
    Helper.profileImage = "";
    Helper.userName = "";
    Helper.userType = "";
    Helper.email = "";
  }

  return loggedIn;
}
