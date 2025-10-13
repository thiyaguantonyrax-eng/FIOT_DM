import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Helper/Route_Helper.dart';
import 'Helper/helper.dart';
import 'Presentation/Admin/admin_SI_List.dart';
import 'Presentation/Dashboard/DeviceDashboard.dart';
import 'Presentation/Dashboard/forgot_Password/forgot_Password_Screen.dart';
import 'Presentation/Dashboard/forgot_Password/forgot_otp.dart';
import 'Presentation/Dashboard/forgot_Password/new_Password_Enter.dart';
import 'Presentation/Engineer/system_Integrator_List.dart';
import 'Presentation/System_Integrator/systemIntegrator.dart';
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

/// 🔔 FCM background handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //await NotificationService.instance.initLocalNotifications();
  //await NotificationService.instance.showFromRemoteMessage(message);
}

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register background handler BEFORE any 'onMessage' listeners
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // (Optional) Debug: print FCM token
  final token = await FirebaseMessaging.instance.getToken();
  if (kDebugMode) debugPrint('FCM token: $token');

  // App opened from background via notification tap (FCM push)
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    final route = message.data['route'];
    if (route != null && route is String && route.isNotEmpty) {
      navigatorKey.currentState?.pushNamed(route);
    }
  });

  // App launched from terminated state via notification tap (FCM push)
  final initial = await FirebaseMessaging.instance.getInitialMessage();
  if (initial != null) {
    final route = initial.data['route'];
    if (route != null && route is String && route.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed(route);
      });
    }
  }

  final isLoggedIn = await autoLogin();
  final startRoute = isLoggedIn ? Routes.dashboard : Routes.signUp;

  runApp(ProviderScope(child: FiotWebApp(startRoute: startRoute)));

}

class FiotWebApp extends StatefulWidget {
  const FiotWebApp({super.key, required this.startRoute});
  final String startRoute;

  @override
  State<FiotWebApp> createState() => _FiotWebAppState();
}

class _FiotWebAppState extends State<FiotWebApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FIOT Digital Master',
      debugShowCheckedModeBanner: false,
      theme: metronicLight(),
      darkTheme: metronicDark(),
      themeMode: ThemeMode.light,
      onGenerateRoute: AppRouter.generateRoute,
      home: const EmailSignupScreen(),
      initialRoute: widget.startRoute,
      //home: const DashboardPage(),
    );
  }
}

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    late final Widget page;

    switch (settings.name) {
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
  final mobilenumber = pref.getString("mobileNo") ?? "";
  final emailid = pref.getString("email") ?? "";

  if (kDebugMode) {
    debugPrint("UserID autolog --> $userIDValue");
  }

  final loggedIn = userIDValue.isNotEmpty;

  if (loggedIn) {
    Helper.userId = userIDValue;
    Helper.Imagecustomerid = imageCustomerID;
    Helper.profileImage = imageUrl;
    Helper.userName = username;
    Helper.userType = userType;
    Helper.currentMobileNo = mobilenumber;
    Helper.email = emailid;
    if (kDebugMode) debugPrint("User image --> ${Helper.profileImage}");
  } else {
    // Optional: clear any stale Helper data
    Helper.userId = "";
    Helper.Imagecustomerid = "";
    Helper.profileImage = "";
    Helper.userName = "";
    Helper.userType = "";
    Helper.email = "";
  }

  return loggedIn;
}


