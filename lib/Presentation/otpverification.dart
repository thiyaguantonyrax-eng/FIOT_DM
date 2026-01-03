import 'dart:async';
import 'package:fiotplatform_web/Presentation/signup_Screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';
import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  // Top bar language (same as your previous screen)
  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final _otpController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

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

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit OTP.')),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      final entered = _otpController.text.trim();
      final expected = (Helper.sentOTP ?? "").toString().trim();

      if (entered.isNotEmpty && entered == expected) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                  child: const Icon(Icons.check_rounded,
                      size: 36, color: Color(0xFF16A34A)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'OTP Verified',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Verification successful. Welcome!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: (){
                      Navigator.of(context).pushNamed(Routes.signUpDetails);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        Helper.showOverlayErrorMessage(context, 'Invalid OTP');
      }

      // TODO: Navigate to your home/dashboard screen here if needed.
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 1000;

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
     backgroundColor: Colors.white,
      body: Column(
        children: [
          // --------- TOP BAR (same design language) ---------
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
                          items: _locales
                              .map((l) => DropdownMenuItem(
                            value: l,
                            child: Text(
                              _nameOf(l),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selected = v ?? _selected),
                        ),
                      ),
                    ],
                  ),
                ),

              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [

                    Expanded(
                      flex: 2,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420,maxHeight: 500),
                          child: Material(
                            color: Colors.white,
                            elevation: 8,
                            shadowColor: Colors.black.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 26),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'OTP Verification',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Enter OTP code sent to ${Helper.currentMobileNo}',
                                    style: const TextStyle(
                                        color: Colors.black54, fontSize: 13),
                                  ),
                                  const SizedBox(height: 20),

                                  // OTP input
                                  Center(
                                    child: Pinput(
                                      controller: _otpController,
                                      length: 6,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      defaultPinTheme: pinTheme,
                                      focusedPinTheme: pinTheme.copyWith(
                                        decoration: pinTheme.decoration!
                                            .copyWith(
                                            border: Border.all(
                                                color: Colors.black)),
                                      ),
                                      onCompleted: (pin) {
                                        // Optional auto-verify hook
                                      },
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // Resend section
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text("Didn't receive OTP code? ",
                                          style: TextStyle(fontSize: 13)),
                                      /*TextButton(
                                        onPressed: _secondsLeft == 0
                                            ? () {
                                          // TODO: Call resend API
                                          _startTimer();
                                        }
                                            : null,
                                        child: Text(
                                          _secondsLeft == 0
                                              ? 'Resend Code'
                                              : 'Resend in $_secondsLeft s',
                                          style: TextStyle(
                                            color: _secondsLeft == 0
                                                ? const Color(0xFF3B82F6)
                                                : Colors.grey,
                                          ),
                                        ),
                                      ),*/
                                    ],
                                  ),

                                  const SizedBox(height: 6),

                                  SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton(
                                      onPressed:
                                      _isVerifying ? null : _verifyOtp,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color(0xFF3B82F6),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: _isVerifying
                                          ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                          AlwaysStoppedAnimation<
                                              Color>(Colors.white),
                                        ),
                                      )
                                          : const Text('Verify & Proceed'),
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
        ],
      ),
    );
  }

  /*Future<void> _sendOtp(String mobileNo) async {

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
  }*/

  Future<void> showLoginFailedDialog(BuildContext context, {String? reason}) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.failed,
      title: 'Login failed',
      message: reason ?? 'Invalid mobile number or OTP. Please try again.',
      primaryText: 'Try again',
      onPrimary: () {}, // just closes
      barrierDismissible: true,
    );
  }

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
                    onPressed: () { /* close then run */ Navigator.of(context).pop(); onPrimary(); },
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

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English (US)';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  Future<void> showLoginSuccessDialog(BuildContext context, String mobile) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Login successful',
      message: 'We’ve verified your mobile number.',
      primaryText: 'Continue',
      onPrimary: () {
        Navigator.of(context).pushNamed(Routes.otp);
      },
    );
  }


}
