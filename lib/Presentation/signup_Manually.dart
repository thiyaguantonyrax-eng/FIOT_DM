import 'dart:convert';
import 'package:fiotplatform_web/Presentation/Dashboard/DeviceDashboard.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Models/User/userRegistrationModel.dart';
import '../Riverpod/userRegistration_Notifier/userAdd.dart';

class ManualSignInScreen extends ConsumerStatefulWidget {
  const ManualSignInScreen({super.key});

  @override
  ConsumerState<ManualSignInScreen> createState() => _ManualSignInScreenState();

}

class _ManualSignInScreenState extends ConsumerState<ManualSignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final fullNameCtrl = TextEditingController();
  final emailCtrl    = TextEditingController();
  final pwdCtrl      = TextEditingController();
  final confirmCtrl  = TextEditingController();

  bool _hidePwd = true;
  bool _hideConfirm = true;

  // --- UI state ---
  String? _errorText;
  bool _isLoading = false;

  // 10-digit mobile validation (India-style). Change if needed.
  final RegExp _phoneRegex = RegExp(r'^\d{10}$');

  @override
  void dispose() {
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    pwdCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );

  }

  InputDecoration _dec(String hint, {Widget? prefix, Widget? suffix, IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      prefixIcon: icon != null ? Icon(icon, size: 18) : prefix,
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: isWide ? 1 : 2,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                child: SingleChildScrollView(
                  child: Column(
                    children: [

                      _backArrow(context),                 // <-- back arrow here
                      const SizedBox(height: 16),

                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Sign Up',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            Text("Fill the form to become our family",
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                            const SizedBox(height: 22),

                            // Full Name
                            const Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: fullNameCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: _dec('Full Name'),
                              validator: (v) => (v == null || v.trim().length < 3)
                                  ? 'Please enter your full name'
                                  : null,
                            ),

                            const SizedBox(height: 16),
                            const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: _dec('Email'),
                              validator: (v) {
                                final s = v?.trim() ?? '';
                                final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(s);
                                return ok ? null : 'Enter a valid email';
                              },
                            ),

                            const SizedBox(height: 16),
                            const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: pwdCtrl,
                              obscureText: _hidePwd,
                              textInputAction: TextInputAction.next,
                              decoration: _dec(
                                'Password',
                                suffix: IconButton(
                                  icon: Icon(_hidePwd ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _hidePwd = !_hidePwd),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Minimum 6 characters'
                                  : null,
                            ),

                            const SizedBox(height: 16),
                            const Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: confirmCtrl,
                              obscureText: _hideConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: _dec(
                                'Confirm Password',
                                suffix: IconButton(
                                  icon: Icon(_hideConfirm ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _hideConfirm = !_hideConfirm),
                                ),
                              ),
                              validator: (v) => (v != pwdCtrl.text) ? 'Passwords do not match' : null,
                            ),

                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: (){
                                  registerNewUser();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Sign Up'),
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {/* TODO: go to login */},
                              child: Text(
                                "Already have an account? Login",
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
            if (isWide)
              Expanded(
                flex: 1,
                child: Container(
                  margin: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/loginBackground.png', // <-- your image here
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

  }

  Future<void> registerNewUser() async {

    final text = fullNameCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Full Name is required');
      return;
    }
    final text1 = emailCtrl.text.trim();
    if (text1.isEmpty) {
      setState(() => _errorText = 'Email Id is required');
      return;
    }
    final text2 = pwdCtrl.text.trim();
    if (text2.isEmpty) {
      setState(() => _errorText = 'Password is required');
      return;
    }
    final text3 = fullNameCtrl.text.trim();
    if (text3.isEmpty) {
      setState(() => _errorText = 'Confirm Password is required');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      // FCM token is optional; failure should not crash
      String? token;
      try {
        token = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        debugPrint('FCM token error: $e');
      }

      final notifier = ref.read(addUserNotifier.notifier);
      if (notifier == null) {
        if (mounted) {
          Helper.showOverlayErrorMessage(context, 'Something went wrong');
        }
        return;
      }

      final model = UserModelRegis(
        userId: 0,
        userName: fullNameCtrl.text.trim(),
        password: pwdCtrl.text,
        mobileNo: Helper.currentMobileNo,
        emailId: emailCtrl.text.trim(),
        isActive: true,
        isOtpSent: true,
        groups: const [],
        imageUrl: '',
      );

      //LoadingHelper.closeLoading(context);

      String? responseString;
      try {
        responseString = await notifier.addUser(model);
      } catch (e) {
        if (mounted) {
          Helper.showOverlayErrorMessage(context, 'Something went wrong. (${e.toString()})');
        }
        return;
      }

      if (responseString == null || responseString.trim().isEmpty) {
        if (mounted) {
          Helper.showOverlayErrorMessage(context, 'Something went wrong. (EMPTY_RESPONSE)');
        }
        return;
      }

      dynamic decoded;
      try {
        decoded = json.decode(responseString);
      } catch (e) {
        decoded = null;
      }

      print("DECODED REG DATA ==> $decoded");

      Helper.userId = decoded['UserId'];

      final parsed = _parseApiResponse(decoded, raw: responseString);

      if (mounted) {
        if (parsed.success) {
          Helper.showOverlaySuccessMessage(context, parsed.message ?? 'Registered successfully');
          Helper.manualUserName = fullNameCtrl.text.trim();
          Future.delayed(const Duration(milliseconds: 200), () {


            Navigator.pushNamed(context, Routes.dashboard);
          });
        } else {
          Helper.showOverlayErrorMessage(
            context,
            parsed.message ?? 'Registration failed',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Helper.showOverlayErrorMessage(context, 'Something went wrong. (${e.toString()})');
      }
    } finally {
      // no-op
    }
  }

  _ParsedResponse _parseApiResponse(dynamic jsonAny, {required String raw}) {
    bool isSuccess = false;
    String? message;

    try {
      if (jsonAny is Map) {
        if (jsonAny.containsKey('Success')) {
          final v = jsonAny['Success'];
          if (v is bool) isSuccess = v;
        }
        if (jsonAny.containsKey('success')) {
          final v = jsonAny['success'];
          if (v is bool) isSuccess = v;
        }
        if (jsonAny.containsKey('Message')) {
          final v = jsonAny['Message'];
          if (v is String && v.trim().isNotEmpty) message = v;
        }
        if (jsonAny.containsKey('message')) {
          final v = jsonAny['message'];
          if (v is String && v.trim().isNotEmpty) message = v;
        }

        if (message == null && jsonAny.containsKey('Data')) {
          final data = jsonAny['Data'];
          if (data is Map) {
            if (data['Msg'] is String && (data['Msg'] as String).trim().isNotEmpty) {
              message = data['Msg'];
            } else if (data['Message'] is String && (data['Message'] as String).trim().isNotEmpty) {
              message = data['Message'];
            } else {
              message = data.toString();
            }
          } else if (data is String && data.trim().isNotEmpty) {
            message = data;
          } else if (data != null) {
            message = data.toString();
          }
        }

        if (message == null && jsonAny['Msg'] is String && (jsonAny['Msg'] as String).trim().isNotEmpty) {
          message = jsonAny['Msg'];
        }

        message ??= jsonAny.toString();

        final msgLower = (message ?? '').toLowerCase();
        if (msgLower.contains('success')) isSuccess = true;
        if (msgLower.contains('created')) isSuccess = true;
        if (msgLower.contains('inserted')) isSuccess = true;

        if (msgLower.contains('exist')) isSuccess = false;
        if (msgLower.contains('duplicate')) isSuccess = false;
        if (msgLower.contains('error')) isSuccess = false;
        if (msgLower.contains('failed')) isSuccess = false;
      } else if (jsonAny is List) {
        message = jsonAny.toString();
        isSuccess = message.toLowerCase().contains('success');
      } else {
        final txt = (jsonAny?.toString() ?? '').trim();
        if (txt.isEmpty) {
          message = raw.trim().isEmpty ? 'Unknown response' : raw.trim();
        } else {
          message = txt;
        }
        final ml = message!.toLowerCase();
        isSuccess = ml.contains('success') || ml.contains('created') || ml.contains('inserted');
        if (ml.contains('exist') || ml.contains('duplicate') || ml.contains('error') || ml.contains('failed')) {
          isSuccess = false;
        }
      }
    } catch (_) {
      message ??= raw.isNotEmpty ? raw : 'Unknown response';
      isSuccess = message!.toLowerCase().contains('success');
    }

    return _ParsedResponse(success: isSuccess, message: message);
  }

  Widget _backArrow(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Ink(
        decoration: const BoxDecoration(
          color: Color(0xFFF6F7F9),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          splashRadius: 22,
          color: Colors.black87,
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Back',
        ),
      ),
    );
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

class _ParsedResponse {
  final bool success;
  final String? message;
  _ParsedResponse({required this.success, this.message});
}


