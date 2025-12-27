import 'dart:convert';
import 'package:fiotplatform_web/Riverpod/user_Notifier/getUserRole.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Models/rolebyuser.dart';
import '../Riverpod/userRegistration_Notifier/userLogin.dart';

class EnterPasswordPage extends ConsumerStatefulWidget {
  const EnterPasswordPage({super.key, this.email});
  final String? email;

  @override
  ConsumerState<EnterPasswordPage> createState() => _EnterPasswordPageState();
}

class _EnterPasswordPageState extends ConsumerState<EnterPasswordPage> with TickerProviderStateMixin {

  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final _form = GlobalKey<FormState>();
  final _pwd = TextEditingController();
  final _pwdFocus = FocusNode();

  bool _obscure = true;
  bool _loading = false;
  bool _rememberMe = true;

  late final AnimationController _shakeCtrl;
  late final Animation<double> _shake;

  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  late final AnimationController _eyeCtrl;
  late final Animation<double> _eyeTurn;

  late final AnimationController _kenCtrl;

  // for language icon popup anchor
  final GlobalKey _langBtnKey = GlobalKey();

  double _strength = 0;

  @override
  void initState() {
    super.initState();

    _pwdFocus.addListener(() {
      if (_pwdFocus.hasFocus) {
        _glowCtrl.forward();
      } else {
        _glowCtrl.reverse();
      }
      setState(() {});
    });

    _shakeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _shake = Tween<double>(begin: 0, end: 12).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeCtrl);

    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _glow = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOutCubic);

    _eyeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _eyeTurn = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _eyeCtrl, curve: Curves.easeOut),
    );

    _kenCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);

    _pwd.addListener(_recalcStrength);
  }

  @override
  void dispose() {
    _pwd.removeListener(_recalcStrength);
    _pwd.dispose();
    _pwdFocus.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    _eyeCtrl.dispose();
    _kenCtrl.dispose();
    super.dispose();
  }

  void _recalcStrength() {
    final t = _pwd.text;
    double s = 0;
    if (t.isNotEmpty) s += 0.2;
    if (t.length >= 6) s += 0.2;
    if (RegExp(r'[A-Z]').hasMatch(t)) s += 0.2;
    if (RegExp(r'[0-9]').hasMatch(t)) s += 0.2;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(t)) s += 0.2;
    setState(() => _strength = s.clamp(0, 1));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      _triggerShake();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    if (_pwd.text.trim().isEmpty) {
      _triggerShake();
      setState(() => _loading = false);
      return;
    }

    try {
      await Future.delayed(const Duration(milliseconds: 350));
      await loginUser();
    } catch (e) {
      if (!mounted) return;
      _triggerShake();
      showSomethingWentWrongDialog(context, onRetry: loginUser, detail: "Please Try Again");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _triggerShake() {
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 420), () {
      if (mounted) _shakeCtrl.stop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 1000;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ---------- Main layout ----------
          Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    // ---------- IMAGE PANE (LEFT) ----------
                    if (isWide)
                      Expanded(
                        flex: 1,
                        child: Container(
                          margin: EdgeInsets.only(left: 16.w, right: 8.w, bottom: 16.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(0.r),
                            color: const Color(0xFFF5F7FA),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AnimatedBuilder(
                                animation: _kenCtrl,
                                builder: (_, __) {
                                  final t = Curves.easeInOut.transform(_kenCtrl.value);
                                  final scale = 1.0 + .04 * (1 - (t - .5).abs() * 2);
                                  final dx = 18.0 * (t - .5);
                                  final dy = 10.0 * (0.5 - (t - .5)).abs();
                                  return Transform.scale(
                                    scale: scale,
                                    child: Transform.translate(
                                      offset: Offset(dx, dy),
                                      child: Image.asset(
                                        "assets/images/loginBackground.png",
                                        fit: BoxFit.cover,
                                        alignment: Alignment.centerRight,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              // ---- Caption (moved to start/left) ----
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 20.h,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "IoT-Based Solutions",
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: (size.width >= 1200 ? 26.sp : 22.sp),
                                          fontWeight: FontWeight.w800,
                                          height: 1.25,
                                          letterSpacing: 0.15,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        "FIOT is a modern IoT-based security platform that empowers users to monitor and manage their devices seamlessly",
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: (size.width >= 1200 ? 16.sp : 13.sp),
                                          fontWeight: FontWeight.w600,
                                          height: 1.3,
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // ---------- CONTENT PANE (RIGHT) ----------

                    Expanded(
                      flex: isWide ? 1 : 2,
                      child: Container(
                        color: Colors.white,
                        margin: EdgeInsets.only(
                          left: isWide ? 8.w : 16.w,
                          right: 16.w,
                          bottom: 16.h,
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 50.h),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 420.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Centered FIOT logo exactly above welcome text
                                Center(
                                  child: Image.asset(
                                    "assets/images/FIOTALTEREDLOGO.png",
                                    width: 120.w,
                                    height: 120.w,
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Welcome
                                _buildForm(size),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
               /*     Expanded(
                      flex: isWide ? 1 : 2,
                      child: Center(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_glowCtrl, _shakeCtrl]),
                          builder: (_, __) {
                            final glowRadius = 18.0 * _glow.value;
                            final dx = mathSinDeg(_shake.value) * 8; // ±8px
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                  if (glowRadius > 0)
                                    BoxShadow(
                                      color: const Color(0xFF2563EB).withOpacity(0.18 * _glow.value),
                                      blurRadius: 20 + glowRadius,
                                      spreadRadius: 1.2 * _glow.value,
                                    ),
                                ],
                              ),
                              child: Material(
                                color: Colors.white,
                                elevation: 0,
                                borderRadius: BorderRadius.circular(14.r),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 26.h),
                                  child: _buildForm(size),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),*/
                  ],
                ),
              ),
            ],
          ),

          // ---------- LANGUAGE ICON (top-right) opens popup menu ----------
          Positioned(
            top: 12.h,
            right: 12.w,
            child: IconButton(
              key: _langBtnKey,
              icon: Icon(Icons.language, size: 22.sp, color: Colors.black87),
              onPressed: _openLanguagePicker,
              tooltip: 'Change language',
              splashRadius: 22.r,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(Size size) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Enter your password',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -.2,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            widget.email?.isNotEmpty == true
                ? "Signed in as ${widget.email}"
                : "Please confirm your password to continue",
            style: TextStyle(color: Colors.black54, fontSize: 13.sp),
          ),
          SizedBox(height: 30.h),

          // Password field
          TextFormField(
            cursorColor: Colors.black,
            focusNode: _pwdFocus,
            controller: _pwd,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            inputFormatters: [
              FilteringTextInputFormatter.deny(RegExp(r'\s')),
            ],
            decoration: InputDecoration(
              labelText: 'Password',
              labelStyle: const TextStyle(color: Colors.grey),
              hintText: 'Password',
              hintStyle:  TextStyle(color: Colors.grey,fontSize: 16.sp),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: Colors.black, width: 2.0),
              ),
              prefixIcon:  Icon(Icons.lock,size: 15.sp,),
              suffixIcon: RotationTransition(
                turns: _eyeTurn,
                child: IconButton(
                  tooltip: _obscure ? 'Show' : 'Hide',
                  onPressed: () {
                    setState(() => _obscure = !_obscure);
                    if (_obscure) {
                      _eyeCtrl.reverse();
                    } else {
                      _eyeCtrl.forward();
                    }
                  },
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                    size: 15.sp,
                  ),
                ),
              ),
            ),
            style: TextStyle(fontSize: 14.sp),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 6) return 'Use at least 6 characters';
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),

          SizedBox(height: 17.h),

          // Remember me + Forgot password
          Row(
            children: [
              AnimatedScale(
                scale: _rememberMe ? 1.0 : 0.96,
                duration: const Duration(milliseconds: 120),
                child: Checkbox(
                  activeColor: Color(0xFF456795),
                  value: _rememberMe,
                  onChanged: (v) => setState(() => _rememberMe = v ?? true),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              Text('Remember me', style: TextStyle(color: Colors.black, fontSize: 13.sp)),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, Routes.forgotPassword),
                child: Text('Forgot password?', style: TextStyle(color: Color(
                    0xFF456795), fontSize: 13.sp,fontWeight: FontWeight.w600)),
              ),
            ],
          ),

          SizedBox(height: 18.h),

          // Continue button
          SizedBox(
            width: double.infinity,
            height: 55.h,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                elevation: _pwdFocus.hasFocus ? 3 : 0,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _loading
                    ? SizedBox(
                  key: const ValueKey('loading'),
                  width: 20.w,
                  height: 20.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                  key: const ValueKey('text'),
                  'Sign In',
                  style: TextStyle(fontSize: 14.sp),
                ),
              ),
            ),
          ),

          SizedBox(height: 12.h),
          Text(
            "This is a secure area of your account.",
            style: TextStyle(color: Colors.black45, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  // ---- language popup (like signup) ----
  Future<void> _openLanguagePicker() async {
    final RenderBox box = _langBtnKey.currentContext!.findRenderObject() as RenderBox;
    final Offset topRight = box.localToGlobal(Offset(box.size.width, 0));
    final Offset bottomRight = box.localToGlobal(Offset(box.size.width, box.size.height));

    final RelativeRect position = RelativeRect.fromLTRB(
      topRight.dx - 200.w, // left
      bottomRight.dy + 6.h, // top
      12.w, // right padding from screen edge
      0,
    );

    final selected = await showMenu<Locale>(
      context: context,
      position: position,
      items: _locales.map((l) {
        final isSel = l == _selected;
        return PopupMenuItem<Locale>(
          value: l,
          child: Row(
            children: [
              if (isSel) Icon(Icons.check, size: 18.sp, color: Colors.black),
              if (isSel) SizedBox(width: 8.w),
              Text(
                _nameOf(l),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      elevation: 4,
    );

    if (selected != null) {
      setState(() => _selected = selected);
    }
  }

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English (US)';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  Future<void> loginUser() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      String? token;
      try {
        token = await FirebaseMessaging.instance.getToken();
        // ignore: avoid_print
        print("Mobile Key : $token");
      } catch (e) {
        debugPrint("FCM token error: $e");
        token = null;
      }

      final notifier = ref.read(loginUserNotifier.notifier);

      final state = await notifier.loginUser(
        Helper.currentMobileNo,
        _pwd.text,
        token,
      );

      if (state == null || state.toString().trim().isEmpty) {
        if (mounted) {
          _triggerShake();
          showLoginFailedDialog(context, "Login Failed");
        }
        return;
      }

      dynamic decoded;
      try {
        decoded = json.decode(state);
      } catch (_) {
        decoded = null;
      }

      Map<String, dynamic>? data;
      if (decoded is Map) {
        final m = decoded as Map;
        final maybeData = m['Data'] ?? m['data'];
        if (maybeData is Map) {
          data = Map<String, dynamic>.from(maybeData);
        } else if (m.isNotEmpty) {
          data = Map<String, dynamic>.from(m.cast<String, dynamic>());
        }
      }

      String message = '';
      String _pickMsg(Map<String, dynamic> m) {
        final v = m['Msg'] ?? m['Message'] ?? m['msg'] ?? m['message'];
        return (v is String) ? v : '';
      }

      if (data != null) message = _pickMsg(data);
      if (message.isEmpty && decoded is Map) {
        message = _pickMsg(Map<String, dynamic>.from(decoded.cast<String, dynamic>()));
      }
      if (message.isEmpty) message = state.toString();

      bool isFailure = false;
      if (decoded is Map) {
        final s1 = decoded['Success'];
        final s2 = decoded['success'];
        if (s1 is bool) isFailure = !s1;
        if (s2 is bool) isFailure = !s2;
      }
      final msgLower = message.toLowerCase();
      if (msgLower.contains('failed') ||
          msgLower.contains('not found') ||
          msgLower.contains('invalid') ||
          msgLower.contains('error')) {
        isFailure = true;
      }
      if (data != null) {
        final dMsg = (data['Msg'] ?? '').toString();
        if (dMsg.contains('Failed') || dMsg.contains('Not Found')) {
          isFailure = true;
        }
      }

      if (isFailure) {
        if (mounted) {
          _triggerShake();
          showLoginFailedDialog(context, "Login Failed");
        }
        return;
      }

      // SUCCESS
      if (data != null) {
        Helper.userId = data['UserId'].toString();
        Helper.userName = data['UserName'].toString();
        Helper.email = data['EmailId'].toString();
      }

      if (mounted) {
        saveUserDetails(
          data?["UserName"].toString() ?? "",
          Helper.currentMobileNo,
          _pwd.text,
          data?["UserId"].toString() ?? "",
          "",
          data?["ImageUrl"].toString() ?? "",
          "Customer",
          data?['EmailId'].toString() ?? "",
        );

        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) getUserRole(Helper.currentMobileNo);
        });
      }

      Helper.userType = "Customer";
    } catch (e) {
      debugPrint("Login error: $e");
      if (mounted) {
        _triggerShake();
        showSomethingWentWrongDialog(context, onRetry: loginUser, detail: "Please Try Again");
      }
    }
  }

  getUserRole(String mNo) async {
    try {
      dynamic resp = await ref.read(getUserRoleNotifier.notifier).getUserRole(mNo);
      if (!mounted) return false;

      if (resp == null) {
        Helper.showOverlayErrorMessage(context, "err_try_again");
        return false;
      }
      final roles = resp.data;
      if (roles.isEmpty) {
        Helper.showOverlayErrorMessage(context, "No roles found");
        return false;
      }

      final RoleItem first = roles.first;
      final roleName = first.role.trim().toLowerCase();
      print("Role Name: $roleName");
      print("Role ID: ${first.id}");

      Future.delayed(const Duration(seconds: 2),(){
        if (!mounted) return;
        if (roleName == 'customer') {
          Helper.Engineerid = first.id.toString();
          Helper.role = "Customer";
          Navigator.pushNamed(context, Routes.dashboard);
        } else if (roleName == 'vendor') {
          // Navigator.pushNamed(context, Routes.vendorDashboard);
        } else if (roleName == 'field engineer') {
          Helper.Engineerid = first.id.toString();
          print("IF ELSE CONDITION====${Helper.Engineerid}");
          Helper.role = "Field Engineer";
          Navigator.pushNamed(context, Routes.engineer);
        } else if (roleName == 'admin') {
          Helper.Engineerid = first.id.toString();
          print("IF ELSE CONDITION====${Helper.Engineerid}");
          Helper.role = "Admin";
          Navigator.pushNamed(context, Routes.admin);
        } else if (roleName == 'system integrator') {
          Helper.Engineerid = first.id.toString();
          Helper.role = "System Integrator";
          Navigator.pushNamed(context, Routes.systemIntegrator);
        } else {
          // no-op
        }
      });

      return true;
    } catch (e) {
      debugPrint("Error in getUserRole: $e");
      return false;
    }
  }

  saveUserDetails(
      String username,
      String mobileNo,
      String password,
      String userId,
      String Imagecustomerid,
      String imageUrl,
      String type,
      String email,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("username", username);
    prefs.setString("mobileNo", mobileNo);
    prefs.setString("password", password);
    prefs.setString("userId", userId);
    prefs.setString("imagecustomerid", Imagecustomerid);
    prefs.setString("imageUrl", imageUrl);
    prefs.setString("userType", type);
    prefs.setString("Email", email);
  }
}

// shake helper
double mathSinDeg(double x) {
  final n = (x % 12) / 12;
  final s = (n < .5) ? (n * 4 - 1) : (3 - n * 4); // ranges -1..1
  return s;
}

// ----- Dialog helpers (unchanged flows) -----

Future<void> _showLoginDialog({
  required BuildContext context,
  required LoginDialogType type,
  required String title,
  required String message,
  required String primaryText,
  required VoidCallback onPrimary,
  String? secondaryText,
  VoidCallback? onSecondary,
  bool barrierDismissible = false,
  String? smallDetail,
}) {
  Color bg, fg;
  IconData icon;
  switch (type) {
    case LoginDialogType.success:
      bg = const Color(0xFFEFFAF1);
      fg = const Color(0xFF16A34A);
      icon = Icons.check_rounded;
      break;
    case LoginDialogType.failed:
      bg = const Color(0xFFFEF2F2);
      fg = const Color(0xFFDC2626);
      icon = Icons.close_rounded;
      break;
    case LoginDialogType.error:
      bg = const Color(0xFFFFF7ED);
      fg = const Color(0xFFF59E0B);
      icon = Icons.warning_rounded;
      break;
  }

  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 36.sp, color: fg),
          ),
          SizedBox(height: 16.h),
          Text(title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700)),
          SizedBox(height: 8.h),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 14.sp)),
          if (smallDetail != null) ...[
            SizedBox(height: 8.h),
            Text(
              smallDetail,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black38, fontSize: 12.sp),
            ),
          ],
          SizedBox(height: 20.h),
          Row(
            children: [
              if (secondaryText != null && onSecondary != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onSecondary();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    ),
                    child: Text(secondaryText, style: TextStyle(fontSize: 14.sp)),
                  ),
                ),
                SizedBox(width: 10.w),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onPrimary();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: type == LoginDialogType.success
                        ? Colors.black
                        : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : const Color(0xFF3B82F6)),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    minimumSize: Size.fromHeight(44.h),
                  ),
                  child: Text(primaryText, style: TextStyle(fontSize: 14.sp)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showLoginSuccessDialog(BuildContext context) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.success,
    title: 'Login successful',
    message: 'We’ve verified your mobile number.',
    primaryText: 'Continue',
    onPrimary: () {},
  );
}

Future<void> showSomethingWentWrongDialog(
    BuildContext context, {
      required VoidCallback onRetry,
      String? detail,
    }) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.error,
    title: 'Something went wrong',
    message: 'We couldn’t complete your request.',
    smallDetail: detail,
    primaryText: 'Retry',
    onPrimary: onRetry,
    secondaryText: 'Cancel',
    onSecondary: () {},
  );
}

Future<void> showLoginFailedDialog(BuildContext context, String s) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.failed,
    title: 'Login failed',
    message: s.isNotEmpty ? s : 'Invalid mobile number or password. Please try again.',
    primaryText: 'Try again',
    onPrimary: () {},
    barrierDismissible: true,
  );
}

enum LoginDialogType { success, failed, error }
