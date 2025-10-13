import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Riverpod/registration.dart';

class ForgotPasswordOtpView extends ConsumerStatefulWidget {
  const ForgotPasswordOtpView({super.key});

  @override
  ConsumerState<ForgotPasswordOtpView> createState() => _ForgotPasswordOtpViewState();
}

class _ForgotPasswordOtpViewState extends ConsumerState<ForgotPasswordOtpView> {
  final TextEditingController _otpCtrl = TextEditingController();
  final StreamController<ErrorAnimationType> _errorCtr = StreamController<ErrorAnimationType>();

  Timer? _timer;
  int _secondsLeft = 60;
  bool _submitting = false;
  bool _verifying = false;

  String? _contact;
  String _flag = "0"; // "1"=email, "0"=mobile

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _contact = args['contact']?.toString();
      final f = args['flag']?.toString();
      if (f == "0" || f == "1") _flag = f!;
    } else {
      if ((_contact == null || _contact!.isEmpty) && (Helper.currentMobileNo ?? '').isNotEmpty) {
        _contact = Helper.currentMobileNo;
        _flag = "0";
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    _errorCtr.close();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String _maskedContact() {
    final c = (_contact ?? '').trim();
    if (c.isEmpty) return '';
    if (_flag == "1" || c.contains('@')) {
      final parts = c.split('@');
      if (parts.length != 2) return c;
      final name = parts[0];
      final domain = parts[1];
      final visible = name.isNotEmpty ? name[0] : '';
      return '$visible***@$domain';
    } else {
      final digits = c.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 4) return c;
      final last4 = digits.substring(digits.length - 4);
      return '******$last4';
    }
  }

  Future<void> _verifyAndProceed() async {
    FocusScope.of(context).unfocus();
    final entered = _otpCtrl.text.trim();
    final expected = (Helper.sentOTP ?? '').toString().trim();

    if (entered.length != 6) {
      _errorCtr.add(ErrorAnimationType.shake);
      Helper.showOverlayErrorMessage(context, 'Please enter 6 digits');
      return;
    }
    if (entered != expected) {
      _errorCtr.add(ErrorAnimationType.shake);
      Helper.showOverlayErrorMessage(context, 'Invalid OTP');
      return;
    }

    setState(() => _verifying = true);
    try {
      await Future.delayed(const Duration(milliseconds: 350));
      Helper.showOverlaySuccessMessage(context, 'OTP Verified');
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.forgotPasswordEnter);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _submitting) return;
    if ((Helper.userId ?? '').isEmpty) {
      Helper.showOverlayErrorMessage(context, 'User not found. Please go back and try again.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final resp = await ref.read(registrationOTPNotifier.notifier)
          .sendOtpForgotPassword(Helper.userId, _flag);

      if (resp.toString().contains('Not Matched')) {
        Helper.showOverlayErrorMessage(context, 'Something went wrong, please try again');
        return;
      }
      Helper.sentOTP = resp.toString();
      Helper.showOverlaySuccessMessage(context, 'OTP re-sent');
      _otpCtrl.clear();
      _startCooldown();
    } catch (e) {
      Helper.showOverlayErrorMessage(context, 'Failed to resend: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (text.length >= 6) {
      setState(() => _otpCtrl.text = text.substring(0, 6));
      await _verifyAndProceed();
    } else if (text.isNotEmpty) {
      setState(() => _otpCtrl.text = text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 992;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FF), // soft blue like the mock
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // LEFT: big image
                if (isWide)
                  Expanded(
                    flex: 5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/loginBackground.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                        errorBuilder: (_, __, ___) =>
                            Container(color: const Color(0xFFEFF4FF)),
                      ),
                    ),
                  ),

                if (isWide) const SizedBox(width: 24),

                // RIGHT: card
                Expanded(
                  flex: 6,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 30,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + subtitle
                              Text(
                                'Enter verification code',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _maskedContact().isEmpty
                                    ? 'Please enter the 6-digit code'
                                    : 'We sent a 6-digit code to ${_maskedContact()}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 18),

                              // OTP boxes (clean, generous size)
                              Row(
                                children: [
                                  Expanded(
                                    child: PinCodeTextField(
                                      appContext: context,
                                      controller: _otpCtrl,
                                      length: 6,
                                      autoFocus: true,
                                      animationType: AnimationType.fade,
                                      cursorColor: Colors.black,
                                      enableActiveFill: true,
                                      keyboardType: TextInputType.number,
                                      errorAnimationController: _errorCtr,
                                      beforeTextPaste: (text) => true,
                                      onChanged: (_) {},
                                      onCompleted: (_) => _verifyAndProceed(),
                                      textStyle: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                      pinTheme: PinTheme(
                                        shape: PinCodeFieldShape.box,
                                        borderRadius: BorderRadius.circular(12),
                                        fieldHeight: 56,
                                        fieldWidth: 44,
                                        activeFillColor: Colors.white,
                                        selectedFillColor: Colors.white,
                                        inactiveFillColor: Colors.white,
                                        activeColor: const Color(0xFF111827),
                                        selectedColor: const Color(0xFF2563EB),
                                        inactiveColor: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: 'Paste from clipboard',
                                    child: IconButton(
                                      onPressed: _pasteFromClipboard,
                                      icon: const Icon(Icons.content_paste_outlined),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // Resend (right aligned, like “Forgot password?”)
                              Row(
                                children: [
                                  const Spacer(),
                                  TextButton(
                                    onPressed:
                                    (_secondsLeft == 0 && !_submitting) ? _resend : null,
                                    style: TextButton.styleFrom(
                                      foregroundColor: (_secondsLeft == 0 && !_submitting)
                                          ? Colors.black87
                                          : Colors.black26,
                                    ),
                                    child: (_submitting)
                                        ? const SizedBox(
                                      width: 16, height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                        : Text(
                                      _secondsLeft == 0
                                          ? 'Resend code'
                                          : 'Resend in 00:${_secondsLeft.toString().padLeft(2, "0")}',
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Continue
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: _verifying ? null : _verifyAndProceed,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _verifying
                                      ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                      : const Text('Continue'),
                                ),
                              ),

                              const SizedBox(height: 12),
                              Text(
                                'This is a secure area of your account.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
