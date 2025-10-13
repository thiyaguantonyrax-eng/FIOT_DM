import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Riverpod/registration.dart';
import '../../../Riverpod/user_Notifier/get_Userbymobile.dart';


class ForgotPasswordWebScreen extends ConsumerStatefulWidget {
  const ForgotPasswordWebScreen({super.key});

  @override
  ConsumerState<ForgotPasswordWebScreen> createState() => _ForgotPasswordWebScreenState();
}

class _ForgotPasswordWebScreenState extends ConsumerState<ForgotPasswordWebScreen> with TickerProviderStateMixin {
  final TextEditingController _contactCtrl = TextEditingController();
  String? _errorText;
  bool _isLoading = false;

  // Animations (subtle, web-friendly)
  late final AnimationController _introCtrl;
  late final Animation<double> _fadeHeader, _fadeContent, _fadeButton, _fadeLinks;
  late final Animation<Offset> _slideHeader, _slideContent, _slideButton, _slideLinks;

  // Right pane slow zoom
  late final AnimationController _kenBurnsCtrl;

  @override
  void initState() {
    super.initState();

    _introCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

    _fadeHeader  = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.00, 0.25, curve: Curves.easeOut));
    _slideHeader = Tween(begin: const Offset(0, -0.12), end: Offset.zero).animate(_fadeHeader);

    _fadeContent  = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.15, 0.55, curve: Curves.easeOut));
    _slideContent = Tween(begin: const Offset(0, 0.18), end: Offset.zero).animate(_fadeContent);

    _fadeButton  = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.45, 0.80, curve: Curves.easeOut));
    _slideButton = Tween(begin: const Offset(0, 0.22), end: Offset.zero).animate(_fadeButton);

    _fadeLinks  = CurvedAnimation(parent: _introCtrl, curve: const Interval(0.65, 1.00, curve: Curves.easeOut));
    _slideLinks = Tween(begin: const Offset(0, 0.24), end: Offset.zero).animate(_fadeLinks);

    _kenBurnsCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _contactCtrl.dispose();
    _introCtrl.dispose();
    _kenBurnsCtrl.dispose();
    super.dispose();
  }

  bool _isValidContact(String value) {
    final s = value.trim();
    if (s.isEmpty) return false;

    // email quick check
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (emailRegex.hasMatch(s)) return true;

    // 10-digit mobile
    final digits = s.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return true;

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 960;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Column(
        children: [
          // Top bar
          FadeTransition(
            opacity: _fadeHeader,
            child: SlideTransition(
              position: _slideHeader,
              child: Container(
                height: 64,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'FIOT DIGITAL MASTER',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    //_LanguageChip(),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: Row(
              children: [
                // LEFT PANE (form)
                Expanded(
                  flex: isWide ? 1 : 2,
                  child: Container(
                    color: Colors.white,
                    margin: const EdgeInsets.only(left: 16, right: 8, bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FadeTransition(
                              opacity: _fadeContent,
                              child: SlideTransition(
                                position: _slideContent,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'welcome', // e.g., "Welcome to"
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: Colors.black54,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Forgot Password', // e.g., "Forgot Password"
                                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Enter your registered email or mobile number to receive an OTP and reset your password.',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey.shade700,
                                        height: 1.6,
                                      ),
                                    ),
                                    const SizedBox(height: 28),

                                    Text('Email / Mobile Number', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _contactCtrl,
                                      keyboardType: TextInputType.emailAddress,
                                      inputFormatters: const <TextInputFormatter>[],
                                      decoration: InputDecoration(
                                        hintText: 'Enter your email or 10-digit mobile',
                                        errorText: _errorText,
                                        filled: true,
                                        fillColor: const Color(0xFFF6F7F9),
                                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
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
                                        if (_errorText != null) setState(() => _errorText = null);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Continue button
                            FadeTransition(
                              opacity: _fadeButton,
                              child: SlideTransition(
                                position: _slideButton,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 46,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _onContinue,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                    )
                                        : Text('continue'),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),
                            Text(
                              'By continuing, you agree to the Terms of Service and Privacy Policy.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                            ),

                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // RIGHT PANE (image)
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
                          final progress = Curves.easeInOut.transform(_kenBurnsCtrl.value);
                          final scale = 1.0 + (0.06 * math.sin(progress * math.pi));
                          final dx = 0.02 * math.sin(progress * 2 * math.pi);
                          final dy = 0.02 * math.cos(progress * 2 * math.pi);
                          return Transform.scale(
                            scale: scale,
                            child: Transform.translate(
                              offset: Offset(40 * dx, 30 * dy),
                              child: Image.asset(
                                'assets/images/loginBackground.png',
                                fit: BoxFit.cover,
                                alignment: Alignment.centerRight,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [Color(0xFFEFF4FF), Color(0xFFDCE6F9)],
                                      ),
                                    ),
                                  );
                                },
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

    final contact = _contactCtrl.text.trim();
    if (!_isValidContact(contact)) {
      setState(() => _errorText = 'Please enter a valid email or 10-digit mobile');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _getUserThenSendOtp(contact);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _getUserThenSendOtp(String contact) async {
    // 1) Get user by email/mobile (your API accepts either)
    final responseString = await ref.read(getUserByMobNotifier.notifier).getUserByMobile(contact);

    dynamic decoded;
    try {
      decoded = json.decode(responseString);
    } catch (_) {
      decoded = null;
    }
    final Map<String, dynamic>? response = decoded is Map ? Map<String, dynamic>.from(decoded as Map) : null;

    if (response == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed: invalid server response')));
      return;
    }

    if (response['Data'] != null) {
      Helper.userId = response['Data']["UserId"].toString();

      if (_contactCtrl.text.contains("@gmail.com")) {
        await _sendOtp(Helper.userId, "1");
      } else {
        await _sendOtp(Helper.userId, "0");
      }
    } else {
      if (!mounted) return;
      Helper.showOverlayErrorMessage(context, 'User Not Found');
      Helper.sentOTP = response["Data"]?.toString() ?? "";
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }
  }

  Future<void> _sendOtp(String userId, String flag) async {
    final responseString = await ref.read(registrationOTPNotifier.notifier).sendOtpForgotPassword(userId, flag);

    dynamic decoded;
    try {
      decoded = json.decode(responseString);
    } catch (_) {
      decoded = null;
    }
    final Map<String, dynamic>? response = decoded is Map ? Map<String, dynamic>.from(decoded as Map) : null;

    if (response == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed: invalid server response')));
      return;
    }

    if (response['Data'].toString().contains("Not Matched")) {
      if (!mounted) return;
      Helper.showOverlayErrorMessage(context, 'Something went wrong, please try again');
    } else {
      if (!mounted) return;
      Helper.showOverlaySuccessMessage(context, 'OTP Sent Successfully');
      Helper.sentOTP = response["Data"].toString();

      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.forgotPasswordOtp);
    }
  }
}

/*/// Compact language picker using your EasyLocalization `LanguageService`.
class _LanguageChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final options = LanguageService.instance.options;
    final current = context.locale;

    return PopupMenuButton(
      tooltip: 'change_language',
      itemBuilder: (ctx) => [
        for (final o in options)
          CheckedPopupMenuItem<bool>(
            checked: o.locale.languageCode == current.languageCode && o.locale.countryCode == current.countryCode,
            value: true,
            child: Row(
              children: [
                Text(o.flag),
                const SizedBox(width: 8),
                Text(o.name),
              ],
            ),
            onTap: () async {
              await context.setLocale(o.locale);
            },
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 18),
            const SizedBox(width: 6),
            Text('change_language'.trim()),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}*/
