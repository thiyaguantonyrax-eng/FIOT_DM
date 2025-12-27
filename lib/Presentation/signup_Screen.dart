import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';

import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Riverpod/registration.dart';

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

  // Phone stage
  final TextEditingController mobileNumber = TextEditingController();
  String? _errorText;
  bool _isLoading = false;
  final RegExp _phoneRegex = RegExp(r'^\d{10}$');

  // OTP stage (inline)
  bool _otpStage = false;
  final TextEditingController _otpController = TextEditingController();
  bool _isVerifying = false;
  Timer? _timer;
  int _secondsLeft = 30;

  // Toast overlay
  OverlayEntry? _toastEntry;
  Timer? _toastTimer;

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
    _timer?.cancel();
    _otpController.dispose();
    mobileNumber.dispose();
    _introCtrl.dispose();
    _typeCtrl.dispose();
    _shimmerCtrl.dispose();
    _pulseCtrl.dispose();
    _kenBurnsCtrl.dispose();
    _removeToast(immediate: true);
    super.dispose();
  }

  // ---------------- OTP helpers ----------------
  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    if (_otpController.text.length != 6) {
      _showFiotToast('Please enter the 6-digit OTP.', type: FiotToastType.error);
      return;
    }

    setState(() => _isVerifying = true);

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;

      final entered = _otpController.text.trim();
      final expected = (Helper.sentOTP ?? "").toString().trim();

      if (entered.isNotEmpty && entered == expected) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFFAF1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, size: 36, color: Color(0xFF16A34A)),
                ),
                const SizedBox(height: 16),
                const Text('OTP Verified', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Verification successful. Welcome!',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(Routes.signUpDetails);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        _showFiotToast('Invalid OTP', type: FiotToastType.error);
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  void _editNumber() {
    setState(() {
      _otpStage = false;
      _otpController.clear();
      _timer?.cancel();
    });
  }

  // --------------- UI ---------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;

    final pinTheme = PinTheme(
      width: 52,
      height: 58,
      textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Stack(
        children: [
          // Main layout
          Column(
            children: [
              // Content area
              Expanded(
                child: Row(
                  children: [
                    // IMAGE PANE (LEFT)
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
                                animation: _kenBurnsCtrl,
                                builder: (context, _) {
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
                              // Caption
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

                    // CONTENT PANE (RIGHT)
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
                                // FIOT logo
                                Center(
                                  child: Image.asset(
                                    "assets/images/FIOTALTEREDLOGO.png",
                                    width: 120.w,
                                    height: 120.w,
                                  ),
                                ),
                                SizedBox(height: 12.h),

                                // Welcome
                                FadeTransition(
                                  opacity: _welcomeFade,
                                  child: SlideTransition(
                                    position: _welcomeSlide,
                                    child: Text(
                                      "Welcome to FIOT Digital Master",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 26.sp,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                        letterSpacing: 0.15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 15.h),

                                // Description (changes a bit in OTP stage)
                                FadeTransition(
                                  opacity: _descFade,
                                  child: SlideTransition(
                                    position: _descSlide,
                                    child: Text(
                                      _otpStage ? "Enter the 6-digit OTP sent to ${Helper.currentMobileNo}" : "Sign In to your account",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.grey.shade700,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 40.h),

                                // ====== FIELD BLOCK ======
                                FadeTransition(
                                  opacity: _fieldFade,
                                  child: SlideTransition(
                                    position: _fieldSlide,
                                    child: _otpStage
                                        ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // OTP input
                                        Center(
                                          child: Pinput(
                                            controller: _otpController,
                                            length: 6,
                                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                            defaultPinTheme: pinTheme,
                                            focusedPinTheme: pinTheme.copyWith(
                                              decoration: pinTheme.decoration!.copyWith(
                                                border: Border.all(color: Colors.black),
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 16.h),
                                        // Resend + Edit number
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              _secondsLeft == 0 ? "Didn't get it?  " : "Resend in $_secondsLeft s  ",
                                              style: TextStyle(fontSize: 13.sp),
                                            ),
                                            TextButton(
                                              onPressed: _secondsLeft == 0
                                                  ? () {
                                                if (Helper.currentMobileNo?.isNotEmpty ?? false) {
                                                  _sendOtp(Helper.currentMobileNo!);
                                                }
                                              }
                                                  : null,
                                              child: Text(
                                                'Resend',
                                                style: TextStyle(
                                                  color: _secondsLeft == 0 ? const Color(0xFF3B82F6) : Colors.grey,
                                                  fontSize: 13.sp,
                                                ),
                                              ),
                                            ),
                                            const Text("•"),
                                            TextButton(
                                              onPressed: _editNumber,
                                              child: Text(
                                                'Edit number',
                                                style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                        : TextField(
                                      cursorColor: Colors.black,
                                      controller: mobileNumber,
                                      maxLength: 10,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      decoration: InputDecoration(
                                        counterText: '',
                                        hintText: "Mobile Number",
                                        hintStyle: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14.sp,
                                        ),
                                        labelStyle: const TextStyle(color: Colors.grey),
                                        errorText: _errorText,
                                        filled: true,
                                        fillColor: const Color(0xFFF6F7F9),
                                        focusColor: Colors.black,
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 16.h, horizontal: 12.w),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10.r),
                                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10.r),
                                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                          borderSide: const BorderSide(color: Colors.black, width: 2.0),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10.r),
                                          borderSide: const BorderSide(color: Colors.red),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10.r),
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

                                SizedBox(height: 25.h),

                                // ====== BUTTON ======
                                FadeTransition(
                                  opacity: _buttonFade,
                                  child: SlideTransition(
                                    position: _buttonSlide,
                                    child: AnimatedBuilder(
                                      animation: _pulseCtrl,
                                      builder: (context, child) {
                                        final t = (_pulseCtrl.value);
                                        final scale = 0.98 + (math.sin(t * math.pi) * 0.02);
                                        return Transform.scale(
                                          scale: scale,
                                          child: child,
                                        );
                                      },
                                      child: SizedBox(
                                        width: double.infinity,
                                        height: 55.h,
                                        child: ElevatedButton(
                                          onPressed: _otpStage
                                              ? (_isVerifying ? null : _verifyOtp)
                                              : (_isLoading ? null : _onContinue),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.black,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10.r),
                                            ),
                                          ),
                                          child: _otpStage
                                              ? (_isVerifying
                                              ? SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child: const CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                              : Text("Verify & Proceed", style: TextStyle(fontSize: 14.sp)))
                                              : (_isLoading
                                              ? SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child: const CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                              : Text("Continue", style: TextStyle(fontSize: 14.sp))),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 14.h),

                                // Links & TOS (unchanged)
                                FadeTransition(
                                  opacity: _linksFade,
                                  child: SlideTransition(
                                    position: _linksSlide,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                       /* Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            TextButton(
                                              onPressed: () => Navigator.pushNamed(context, Routes.memberLogin),
                                              child: Text(
                                                "Member Login ?",
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14.sp,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),*/
                                        SizedBox(height: 14.h),
                                        RichText(
                                          textAlign: TextAlign.center,
                                          text: TextSpan(
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey.shade600,
                                              height: 1.4,
                                            ),
                                            children: [
                                              const TextSpan(text: "By signing up, you agree to the "),
                                              TextSpan(
                                                text: "Terms of Service",
                                                style: TextStyle(
                                                  color: Colors.blue,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: TextDecoration.underline,
                                                  fontSize: 12.sp,
                                                ),
                                                recognizer: TapGestureRecognizer()..onTap = () {},
                                              ),
                                              const TextSpan(text: " and "),
                                              TextSpan(
                                                text: "Privacy Policy",
                                                style: TextStyle(
                                                  color: Colors.blue,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: TextDecoration.underline,
                                                  fontSize: 12.sp,
                                                ),
                                                recognizer: TapGestureRecognizer()..onTap = () {},
                                              ),
                                              const TextSpan(text: "."),
                                            ],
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
                  ],
                ),
              ),
            ],
          ),

          // LANGUAGE ICON
          Positioned(
            top: 12.h,
            right: 12.w,
            child: IconButton(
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

  // CHANGED: Popup menu (kept)
  Future<void> _openLanguagePicker() async {
    final size = MediaQuery.sizeOf(context);

    final RelativeRect position = RelativeRect.fromLTRB(
      size.width - 12.w - 200.w,
      48.h,
      12.w,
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
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  // ======== Original Continue flow, now switches into OTP stage instead of navigation ========
  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();

    final text = mobileNumber.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Mobile number is required');
      _showFiotToast('Mobile number is required', type: FiotToastType.warning);
      return;
    }
    if (!_phoneRegex.hasMatch(text)) {
      setState(() => _errorText = 'Enter a valid 10-digit mobile number');
      _showFiotToast('Enter a valid 10-digit mobile number', type: FiotToastType.warning);
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      await _sendOtp(text);
    } catch (e) {
      if (!mounted) return;
      _showFiotToast('Something went wrong: $e', type: FiotToastType.error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendOtp(String mobileNo) async {
    // ignore: avoid_print
    print("RESPONSE DATA===${mobileNo}");

    try {
      final notifier = ref.read(registrationOTPNotifier.notifier);

      if (notifier == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
        }
        return;
      }
      Helper.currentMobileNo = mobileNo;
      final responseString = await notifier.sendRegisterOTP(mobileNo);

      if (responseString == null || responseString.trim().isEmpty) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
        }
        return;
      }

      Map<String, dynamic>? response;
      try {
        final decoded = json.decode(responseString);
        if (decoded is Map<String, dynamic>) {
          response = decoded;
        }
      } catch (_) {}

      final data = response?['Data'];
      if (data == null) {
        if (mounted) {
          showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
        }
        return;
      }

      final dataStr = data.toString();

      // ignore: avoid_print
      print("response======>${dataStr}");

      // Existing user -> go to password (unchanged)
      if (dataStr.contains("Exsist")) {
        if (!mounted) return;
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          Navigator.of(context).pushNamed(Routes.password);
        });
        return;
      }

      // New user -> inline OTP (NO navigation)
      Helper.sentOTP = dataStr;
      if (!mounted) return;

      setState(() {
        _otpStage = true;
        _otpController.clear();
      });
      _startTimer();

      _showFiotToast('OTP sent successfully', type: FiotToastType.success);
    } catch (e) {
      if (mounted) {
        showSomethingWentWrongDialog(context, onRetry: _onContinue, detail: "Please Try Again");
      }
    }
  }

  // ===== Styled FIOT top-center toast =====
  void _showFiotToast(
      String message, {
        FiotToastType type = FiotToastType.info,
        Duration duration = const Duration(milliseconds: 2200),
      }) {
    _removeToast();

    final theme = _toastTheme(type);
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final media = MediaQuery.of(context);
    final topPadding = media.padding.top + 12.0;

    _toastEntry = OverlayEntry(
      builder: (context) {
        return Positioned.fill(
          child: IgnorePointer(
            ignoring: false,
            child: Stack(
              children: [
                // Top center container
                Align(
                  alignment: Alignment.topCenter,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.only(top: 12.0),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: -20, end: 0),
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        builder: (context, dy, child) {
                          return Transform.translate(
                            offset: Offset(0, dy),
                            child: child,
                          );
                        },
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 520),
                            margin: EdgeInsets.symmetric(horizontal: 16.w),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: theme.bg,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.10),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                              border: Border.all(color: theme.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // FIOT logo (left)
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: theme.border),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Padding(
                                    padding: const EdgeInsets.all(2.5),
                                    child: Image.asset(
                                      "assets/images/FIOTALTEREDLOGO.png",
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Content (right)
                                Flexible(
                                  child: Text(
                                    message,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: theme.fg,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Close
                                InkWell(
                                  onTap: () => _removeToast(),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Icon(Icons.close_rounded, size: 18, color: theme.fg.withOpacity(0.7)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    overlay.insert(_toastEntry!);

    _toastTimer = Timer(duration, _removeToast);
  }

  void _removeToast({bool immediate = false}) {
    _toastTimer?.cancel();
    _toastTimer = null;
    if (_toastEntry != null) {
      if (immediate) {
        _toastEntry?.remove();
      } else {
        // quick fade-out animation by rebuilding not trivial here; just remove
        _toastEntry?.remove();
      }
      _toastEntry = null;
    }
  }

  _FiotToastTheme _toastTheme(FiotToastType type) {
    switch (type) {
      case FiotToastType.success:
        return _FiotToastTheme(
          bg: const Color(0xFFEFFAF1),
          border: const Color(0xFFB7E2C4),
          fg: const Color(0xFF166534),
        );
      case FiotToastType.warning:
        return _FiotToastTheme(
          bg: const Color(0xFFFFF7ED),
          border: const Color(0xFFFAD7A0),
          fg: const Color(0xFF92400E),
        );
      case FiotToastType.error:
        return _FiotToastTheme(
          bg: const Color(0xFFFEF2F2),
          border: const Color(0xFFF5B1B1),
          fg: const Color(0xFF7F1D1D),
        );
      case FiotToastType.info:
      default:
        return _FiotToastTheme(
          bg: const Color(0xFFF1F5F9),
          border: const Color(0xFFD8E0EA),
          fg: const Color(0xFF0F172A),
        );
    }
  }
}

// ===== Shared dialogs (unchanged) =====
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
                    child: Text(secondaryText, style: TextStyle(color: Colors.black, fontSize: 14.sp)),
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
                        : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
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

// ===== Toast helpers =====
enum FiotToastType { info, success, warning, error }

class _FiotToastTheme {
  final Color bg;
  final Color border;
  final Color fg;
  _FiotToastTheme({required this.bg, required this.border, required this.fg});
}
