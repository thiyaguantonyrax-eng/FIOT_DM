/*
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Riverpod/registration.dart';
import 'otpverification.dart';

class EmailSignupScreen extends ConsumerStatefulWidget {
  const EmailSignupScreen({super.key});

  @override
  ConsumerState<EmailSignupScreen> createState() => _EmailSignupScreenState();
}

class _EmailSignupScreenState extends ConsumerState<EmailSignupScreen> {
  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final TextEditingController mobileNumber = TextEditingController();

  // --- UI state ---
  String? _errorText;
  bool _isLoading = false;

  // 10-digit mobile validation (India-style). Change if needed.
  final RegExp _phoneRegex = RegExp(r'^\d{10}$');

  @override
  void dispose() {
    mobileNumber.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Column(
        children: [
          Container(
            height: 60,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'FIOT DIGITAL MASTER',
                    style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.language, size: 18),
                      const SizedBox(width: 6),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<Locale>(
                          value: _selected,
                          alignment: Alignment.centerLeft,
                          items: _locales
                              .map(
                                (l) => DropdownMenuItem(
                              value: l,
                              child: Text(
                                '${_nameOf(l)} (${l.countryCode})',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ).toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selected = v);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --------- CONTENT ---------
          Expanded(
            child: Row(
              children: [
                // Left pane
                Expanded(
                  flex: isWide ? 1 : 2,
                  child: Container(
                    color: Colors.white,
                    margin:
                    const EdgeInsets.only(left: 16, right: 8, bottom: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 50),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Welcome to",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black54,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "FIOT Digital Master",
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Manage your devices, sites, alerts and analytics all in one place.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 28),

                            TextField(
                              controller: mobileNumber,
                              maxLength: 10,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: "Enter Your Mobile Number",
                                errorText: _errorText,
                                filled: true,
                                fillColor: const Color(0xFFF6F7F9),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE5E7EB)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE5E7EB)),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                  const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                  const BorderSide(color: Colors.red),
                                ),
                              ),
                              onChanged: (_) {
                                if (_errorText != null) {
                                  setState(() => _errorText = null);
                                }
                              },
                            ),
                            const SizedBox(height: 14),

                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _onContinue,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                    AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                                    : const Text("Continue"),
                              ),
                            ),

                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                    onPressed: (){
                                      Navigator.pushNamed(context,Routes.memberLogin);

                                    }, child: Text("Member Login ?",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "By signing up, you agree to the Terms of Service and Privacy Policy.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Right image pane
                if (isWide)
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: const EdgeInsets.only(
                          right: 16, left: 8, bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF5F7FA),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        "assets/images/loginBackground.png",
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();

    final text = mobileNumber.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Mobile number is required');
      return;
    }
    if (!_phoneRegex.hasMatch(text)) {
      setState(() => _errorText = 'Enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {

      await Future.delayed(const Duration(milliseconds: 500));
      _sendOtp(mobileNumber.text);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendOtp(String mobileNo) async {

    print("RESPONSE DATA===${mobileNo}");

    try {
      final notifier = ref.read(registrationOTPNotifier.notifier);

      if (notifier == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context,onRetry: _onContinue,detail: "Please Try Again");
        }
        return;
      }
      Helper.currentMobileNo = mobileNo;
      final responseString = await notifier.sendRegisterOTP(mobileNo);

      if (responseString == null || responseString.trim().isEmpty) {
        if (mounted) {
          showSomethingWentWrongDialog(context,onRetry: _onContinue,detail: "Please Try Again");
        }
        return;
      }

      Map<String, dynamic>? response;
      try {
        final decoded = json.decode(responseString);
        if (decoded is Map<String, dynamic>) {
          response = decoded;
        }
      } catch (_) {

      }

      final data = response?['Data'];
      if (data == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context,onRetry: _onContinue,detail: "Please Try Again");
        }
        return;
      }

      final dataStr = data.toString();

      print("response======>${dataStr}");

      if (dataStr.contains("Exsist")) {
        if (!mounted) return;
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          Navigator.of(context).pushNamed(Routes.password);
        });
        return;
      }

      Helper.sentOTP = dataStr;
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          showotpDialog(context,reason: "6 Digit OTP Send Your Mobile Number",number : mobileNo);
        });
      }
    } catch (e) {
      if (mounted) {
        showSomethingWentWrongDialog(context,onRetry: _onContinue,detail: "Please Try Again");
      }
    }
  }

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

}

enum LoginDialogType { success, failed, error }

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
  String? smallDetail, // optional: shows stack/exception text
}) {
  // style per type
  Color bg, fg;
  IconData icon;
  switch (type) {
    case LoginDialogType.success:
      bg = const Color(0xFFEFFAF1);
      fg = const Color(0xFF16A34A); // green
      icon = Icons.check_rounded;
      break;
    case LoginDialogType.failed:
      bg = const Color(0xFFFEF2F2);
      fg = const Color(0xFFDC2626); // red
      icon = Icons.close_rounded;
      break;
    case LoginDialogType.error:
      bg = const Color(0xFFFFF7ED);
      fg = const Color(0xFFF59E0B); // amber
      icon = Icons.warning_rounded;
      break;
  }

  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: fg),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          if (smallDetail != null) ...[
            const SizedBox(height: 8),
            Text(
              smallDetail,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black38, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              if (secondaryText != null && onSecondary != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () { Navigator.of(context).pop(); onSecondary(); },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(secondaryText),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () { */
/* close then run *//*
 Navigator.of(context).pop(); onPrimary(); },
                  style: FilledButton.styleFrom(
                    backgroundColor: type == LoginDialogType.success
                        ? Colors.black
                        : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : const Color(0xFF3B82F6)),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(primaryText),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showotpDialog(BuildContext context, {String? reason,required String number}) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.success,
    title: 'OTP Send Successfully',
    message: reason!,
    primaryText: 'OK',
    onPrimary: () {
      Navigator.of(context).pushNamed(Routes.otp);
      }, // just closes
    barrierDismissible: true,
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
    smallDetail: detail, // optional: show exception text
    primaryText: 'Retry',
    onPrimary: onRetry,
    secondaryText: 'Cancel',
    onSecondary: () {},
  );
}
*/

import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Riverpod/registration.dart';
import 'otpverification.dart';

class EmailSignupScreen extends ConsumerStatefulWidget {
  const EmailSignupScreen({super.key});

  @override
  ConsumerState<EmailSignupScreen> createState() => _EmailSignupScreenState();
}

class _EmailSignupScreenState extends ConsumerState<EmailSignupScreen>
    with TickerProviderStateMixin {
  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final TextEditingController mobileNumber = TextEditingController();

  String? _errorText;
  bool _isLoading = false;

  final RegExp _phoneRegex = RegExp(r'^\d{10}$');

  // Animations
  late final AnimationController _introCtrl;       // overall stagger
  late final AnimationController _typeCtrl;        // typewriter for title
  late final AnimationController _shimmerCtrl;     // shimmer for title
  late final AnimationController _pulseCtrl;       // button pulse
  late final AnimationController _kenBurnsCtrl;    // right image slow zoom

  // Staggered tweens
  late final Animation<double> _barFade;
  late final Animation<Offset> _barSlide;

  late final Animation<double> _welcomeFade;
  late final Animation<Offset> _welcomeSlide;

  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;

  late final Animation<double> _descFade;
  late final Animation<Offset> _descSlide;

  late final Animation<double> _fieldFade;
  late final Animation<Offset> _fieldSlide;

  late final Animation<double> _buttonFade;
  late final Animation<Offset> _buttonSlide;

  late final Animation<double> _linksFade;
  late final Animation<Offset> _linksSlide;

  @override
  void initState() {
    super.initState();

    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _typeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
      lowerBound: 0.0,
      upperBound: 1.0,
    )..repeat(reverse: true);

    _kenBurnsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat(reverse: true);

    // Stagger intervals
    _barFade   = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.00, 0.20, curve: Curves.easeOut));
    _barSlide  = Tween(begin: const Offset(0, -0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.00, 0.20, curve: Curves.easeOut)));

    _welcomeFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.15, 0.35, curve: Curves.easeOut));
    _welcomeSlide = Tween(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.15, 0.35, curve: Curves.easeOut)));

    _titleFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.25, 0.45, curve: Curves.easeOut));
    _titleSlide = Tween(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.25, 0.45, curve: Curves.easeOut)));

    _descFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.38, 0.55, curve: Curves.easeOut));
    _descSlide = Tween(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.38, 0.55, curve: Curves.easeOut)));

    _fieldFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.52, 0.70, curve: Curves.easeOut));
    _fieldSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.52, 0.70, curve: Curves.easeOut)));

    _buttonFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.65, 0.85, curve: Curves.easeOut));
    _buttonSlide = Tween(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.65, 0.85, curve: Curves.easeOut)));

    _linksFade = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.76, 1.00, curve: Curves.easeOut));
    _linksSlide = Tween(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introCtrl, curve: const Interval(0.76, 1.00, curve: Curves.easeOut)));
  }

  @override
  void dispose() {
    mobileNumber.dispose();
    _introCtrl.dispose();
    _typeCtrl.dispose();
    _shimmerCtrl.dispose();
    _pulseCtrl.dispose();
    _kenBurnsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Column(
        children: [
          // Top bar with fade/slide
          FadeTransition(
            opacity: _barFade,
            child: SlideTransition(
              position: _barSlide,
              child: Container(
                height: 60,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'FIOT DIGITAL MASTER',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ),
                    _LanguageDropdown(
                      selected: _selected,
                      locales: _locales,
                      onChanged: (v) => setState(() => _selected = v),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Row(
              children: [
                // LEFT PANE
                Expanded(
                  flex: isWide ? 1 : 2,
                  child: Container(
                    color: Colors.white,
                    margin: const EdgeInsets.only(left: 16, right: 8, bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Welcome
                            FadeTransition(
                              opacity: _welcomeFade,
                              child: SlideTransition(
                                position: _welcomeSlide,
                                child: const Text(
                                  "Welcome to",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black54,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Big Title with Typewriter + Shimmer underline
                            FadeTransition(
                              opacity: _titleFade,
                              child: SlideTransition(
                                position: _titleSlide,
                                child: _TypewriterShimmerTitle(
                                  controller: _typeCtrl,
                                  shimmer: _shimmerCtrl,
                                  text: "FIOT Digital Master",
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Description
                            FadeTransition(
                              opacity: _descFade,
                              child: SlideTransition(
                                position: _descSlide,
                                child: Text(
                                  "Manage your devices, sites, alerts and analytics all in one place.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade700,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Phone Field
                            FadeTransition(
                              opacity: _fieldFade,
                              child: SlideTransition(
                                position: _fieldSlide,
                                child: TextField(
                                  controller: mobileNumber,
                                  maxLength: 10,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  decoration: InputDecoration(
                                    counterText: '',
                                    hintText: "Enter Your Mobile Number",
                                    errorText: _errorText,
                                    filled: true,
                                    fillColor: const Color(0xFFF6F7F9),
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 16, horizontal: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Colors.red),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Colors.red),
                                    ),
                                  ),
                                  onChanged: (_) {
                                    if (_errorText != null) {
                                      setState(() => _errorText = null);
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Continue Button with pulse
                            FadeTransition(
                              opacity: _buttonFade,
                              child: SlideTransition(
                                position: _buttonSlide,
                                child: AnimatedBuilder(
                                  animation: _pulseCtrl,
                                  builder: (context, child) {
                                    final t = (_pulseCtrl.value);
                                    // Smooth in-out scale between 0.98 and 1.0
                                    final scale = 0.98 + (math.sin(t * math.pi) * 0.02);
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _onContinue,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.black,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                          : const Text("Continue"),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Links & TOS
                            FadeTransition(
                              opacity: _linksFade,
                              child: SlideTransition(
                                position: _linksSlide,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      mainAxisAlignment:MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () => Navigator.pushNamed(context, Routes.memberLogin),
                                          child: Text(
                                            "Member Login ?",
                                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                     SizedBox(height: 14),
                                    Text(
                                      "By signing up, you agree to the Terms of Service and Privacy Policy.",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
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
                  ),
                ),

                // RIGHT PANE with Ken Burns
                if (isWide)
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: const EdgeInsets.only(right: 16, left: 8, bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF5F7FA),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: AnimatedBuilder(
                        animation: _kenBurnsCtrl,
                        builder: (context, _) {
                          // scale from 1.0 -> 1.07 -> 1.0, pan slightly
                          final progress = Curves.easeInOut.transform(_kenBurnsCtrl.value);
                          final scale = 1.0 + (0.07 * math.sin(progress * math.pi));
                          final dx = 0.02 * math.sin(progress * 2 * math.pi);
                          final dy = 0.02 * math.cos(progress * 2 * math.pi);
                          return Transform.scale(
                            scale: scale,
                            child: Transform.translate(
                              offset: Offset(40 * dx, 30 * dy),
                              child: Image.asset(
                                "assets/images/loginBackground.png",
                                fit: BoxFit.cover,
                                alignment: Alignment.centerRight,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();

    final text = mobileNumber.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Mobile number is required');
      return;
    }
    if (!_phoneRegex.hasMatch(text)) {
      setState(() => _errorText = 'Enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      /*ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("http://192.168.1.71:5001/FIOT_Gateway/User/SendOTPByMobileNo?MobileNo=${mobileNumber.text.trim()}")),
      );*/
      _sendOtp(mobileNumber.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendOtp(String mobileNo) async {

    print("RESPONSE DATA===${mobileNo}");

    try {
      final notifier = ref.read(registrationOTPNotifier.notifier);

      if (notifier == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
          //Helper.showOverlayErrorMessage(context, 'Data0====http://192.168.1.71:5001/FIOT_Gateway');
        }
        return;
      }
      Helper.currentMobileNo = mobileNo;
      final responseString = await notifier.sendRegisterOTP(mobileNo);

      if (responseString == null || responseString.trim().isEmpty) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
          //Helper.showOverlayErrorMessage(context, 'Data1====http://192.168.1.71:5001/FIOT_Gateway');
        }
        return;
      }

      Map<String, dynamic>? response;
      try {
        final decoded = json.decode(responseString);
        if (decoded is Map<String, dynamic>) {
          response = decoded;
        }
      } catch (_) {

      }

      final data = response?['Data'];
      if (data == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
          //Helper.showOverlayErrorMessage(context, 'Data2===http://192.168.1.71:5001/FIOT_Gateway');
        }
        return;
      }

      final dataStr = data.toString();

      print("response======>${dataStr}");

      if (dataStr.contains("Exsist")) {
        if (!mounted) return;
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          Navigator.of(context).pushNamed(Routes.password);
        });
        return;
      }

      Helper.sentOTP = dataStr;

      if (mounted) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          showotpDialog(context, reason: "6 Digit OTP Send Your Mobile Number", number: mobileNo);
        });
      }
    } catch (e) {
      if (mounted) {
        showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
        //Helper.showOverlayErrorMessage(context, e.toString());
      }
    }
  }
}

class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({
    required this.selected,
    required this.locales,
    required this.onChanged,
  });

  final Locale selected;
  final List<Locale> locales;
  final ValueChanged<Locale> onChanged;

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(Icons.language, size: 18),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<Locale>(
              value: selected,
              alignment: Alignment.centerLeft,
              items: locales
                  .map(
                    (l) => DropdownMenuItem(
                  value: l,
                  child: Text(
                    '${_nameOf(l)} (${l.countryCode})',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TypewriterShimmerTitle extends StatelessWidget {
  const _TypewriterShimmerTitle({
    required this.controller,
    required this.shimmer,
    required this.text,
    required this.style,
  });

  final AnimationController controller; // typewriter
  final AnimationController shimmer;    // shimmer
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, shimmer]),
      builder: (context, _) {
        final count = (controller.value * text.length).clamp(0, text.length).toInt();
        final visible = text.substring(0, count);
        // Shimmer gradient for underline
        final shift = shimmer.value; // 0..1
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Typewriter text
            Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Text(visible, style: style),
                // Blinking caret
                if (count < text.length)
                  Positioned(
                    left: _textWidth(context, visible, style),
                    bottom: 6,
                    child: Opacity(
                      opacity: ((DateTime.now().millisecondsSinceEpoch ~/ 300) % 2 == 0) ? 1 : 0,
                      child: Container(width: 8, height: style.fontSize! * 0.9, color: Colors.black),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // Animated shimmer underline
            ShaderMask(
              shaderCallback: (rect) {
                return LinearGradient(
                  begin: Alignment(-1 + shift * 2, 0),
                  end: Alignment(1 + shift * 2, 0),
                  colors: const [
                    Color(0x11000000),
                    Color(0x33000000),
                    Color(0x11000000),
                  ],
                  stops: const [0.25, 0.5, 0.75],
                ).createShader(rect);
              },
              blendMode: BlendMode.srcATop,
              child: Container(
                height: 4,
                width: _textWidth(context, visible.isEmpty ? " " : visible, style),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  double _textWidth(BuildContext context, String s, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.size.width;
  }

}

enum LoginDialogType { success, failed, error }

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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: fg),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          if (smallDetail != null) ...[
            const SizedBox(height: 8),
            Text(
              smallDetail,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black38, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(secondaryText),
                  ),
                ),
                const SizedBox(width: 10),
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
                        : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(primaryText),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showotpDialog(BuildContext context, {String? reason, required String number}) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.success,
    title: 'OTP Send Successfully',
    message: reason!,
    primaryText: 'OK',
    onPrimary: () {
      Navigator.of(context).pushNamed(Routes.otp);
    },
    barrierDismissible: true,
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
