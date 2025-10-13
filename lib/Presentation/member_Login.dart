import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Riverpod/userRegistration_Notifier/memberLogin.dart';

class MemberSignupScreen extends ConsumerStatefulWidget {
  const MemberSignupScreen({super.key});

  @override
  ConsumerState<MemberSignupScreen> createState() => _MemberSignupScreenState();
}

class _MemberSignupScreenState extends ConsumerState<MemberSignupScreen> {
  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final TextEditingController mobileNumber = TextEditingController();
  final TextEditingController customermobileNumber = TextEditingController();

  // --- UI state ---
  String? _errorText;
  bool _isLoading = false;

  // 10-digit mobile validation (India-style). Change if needed.
  final RegExp _phoneRegex = RegExp(r'^\d{10}$');
  final _pwd = TextEditingController();
  bool _obscure = true;
  bool _remember = false;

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
                        child: SingleChildScrollView(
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
                                controller: customermobileNumber,
                                maxLength: 10,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: "Enter Customer Mobile Number",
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

                              TextFormField(
                                controller: _pwd,
                                obscureText: _obscure,
                                autofillHints: const [AutofillHints.password],
                                inputFormatters: [
                                  // example policy: no spaces
                                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  hintText: '••••••••',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _obscure ? 'Show' : 'Hide',
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                    icon: Icon(_obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined),
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Password is required';
                                  if (v.length < 6) return 'Use at least 6 characters';
                                  return null;
                                },
                                onFieldSubmitted: (_) => _onContinue(),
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

    final text = customermobileNumber.text.trim();
    final text1 = mobileNumber.text.trim();

    if (text.isEmpty) {
      setState(() => _errorText = 'Customer Mobile number is required');
      return;
    }
    if (text1.isEmpty) {
      setState(() => _errorText = 'Mobile number is required');
      return;
    }
    if (!_phoneRegex.hasMatch(text)) {
      setState(() => _errorText = 'Enter a valid 10-digit mobile number');
      return;
    }

    if (!_phoneRegex.hasMatch(text1)) {
      setState(() => _errorText = 'Enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {

      await Future.delayed(const Duration(milliseconds: 500));
      loginMember();

    } catch (e) {
      if (!mounted) return;
      showSomethingWentWrongDialog(context,onRetry: loginMember,detail: "Please Try Again");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> loginMember() async {

    try {
      setState(() {
        _isLoading = true;
      });

      String? token = await FirebaseMessaging.instance.getToken();
      print("Mobile Key : $token");

      // Await the login result directly
      final responseString = await ref.read(memberLoginNotifier.notifier).loginMember(
        mobileNumber.text,
        customermobileNumber.text,
        _pwd.text,
        token,
      );

      final response = json.decode(responseString);
      final msg = response["Data"]["Msg"].toString();

      if (msg.contains("Failed") || msg.contains("Not Found") || msg.contains("Bad Request!.")) {
        showLoginFailedDialog(context,"Login Failed");
        setState(() {
          _isLoading = false;
        });
        return;
      }

      Future.delayed(Duration(seconds: 1));
      showLoginSuccessDialog(context);
      Helper.userId = response["Data"]["MemberId"].toString();
      Helper.Imagecustomerid = response["Data"]["UserId"].toString();
      Helper.profileImage = response["Data"]["ImageUrl"].toString();
      Helper.userName = response["Data"]["UserName"].toString();
      Helper.userType = "Member";

      print("MEMBER USER ID ==> ${Helper.userId}");
      print("customer USER ID ==> ${Helper.Imagecustomerid}");

      if (_remember == true) {
        saveUserDetails(
          response["Data"]["UserName"].toString(),
          mobileNumber.text,
          _pwd.text,
          response["Data"]["MemberId"].toString(),
          response["Data"]["UserId"].toString(),
          response["Data"]["ImageUrl"].toString(),
          "Member",
        );
      }

      await Future.delayed(Duration(milliseconds: 200));
      Navigator.pushNamed(context, Routes.dashboard);
    } catch (e) {
      print("Login exception: $e");
      Helper.showOverlayErrorMessage(context, "Login Failed");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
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

  Future<void> showLoginFailedDialog(BuildContext context, String s, ) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.failed,
      title: 'Login failed',
      message: s ?? 'Invalid mobile number or OTP. Please try again.',
      primaryText: 'Try again',
      onPrimary: () {}, // just closes
      barrierDismissible: true,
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

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  saveUserDetails(
      String username,
      String mobileNo,
      String password,
      String userId,
      String Imagecustomerid,
      String imageUrl,
      String type,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("username", username);
    prefs.setString("mobileNo", mobileNo);
    prefs.setString("password", password);
    prefs.setString("userId", userId);
    prefs.setString("imagecustomerid", Imagecustomerid);
    prefs.setString("imageUrl", imageUrl);
    prefs.setString("userType", type);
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
