import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Models/Engineer/vendors/vendor_Post.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Helper/Route_Helper.dart';
import '../../Models/User/userRegistrationModel.dart';
import '../../Riverpod/userRegistration_Notifier/userAdd.dart';

class AdminCustomerRegisterDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;
  const AdminCustomerRegisterDialog({super.key, this.initialData});

  @override
  ConsumerState createState() => _AdminCustomerRegisterDialogState();
}

class _AdminCustomerRegisterDialogState extends ConsumerState<AdminCustomerRegisterDialog> {

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  get onRetry => null;

  bool get isEdit => widget.initialData != null;

  String? _errorText;

  @override
  void initState() {
    super.initState();
    final init = widget.initialData;
    if (init != null) {
      _nameController.text = init['VendorName']?.toString() ?? '';
      _roleController.text = init['RoleName']?.toString() ?? '';
      _passwordController.text = init['Password']?.toString() ?? '';
      _mobileController.text = init['MobileNo']?.toString() ?? '';
      _emailController.text = init['EmailId']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _passwordController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateNotEmpty(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }

  String? _validateMobile(String? v) {
    if (v == null || v.trim().isEmpty) return 'Mobile number is required';
    final digitsOnly = v.trim().replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7) return 'Enter a valid mobile number';
    return null;
  }

  /*Future<void> _submit() async {

    Navigator.pop(context);

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final int integratorId = int.tryParse(
      widget.initialData?['IntegratorId']?.toString() ?? '0',
    ) ?? 0;

    final payload = Integrator(
      integratorId: integratorId,
      integratorName: _nameController.text.trim(),
      password: _passwordController.text,
      roleName: 'System Integrator',
      mobileNo: _mobileController.text.trim(),
      emailId: _emailController.text.trim(),
      isActive: true,
      isOtpSent: false,
      imageUrl: '',
      groups: <int>[],
      mobileKey: '',
    );

    try {


      final raw = isEdit
          ? await ref.read(SystemIntegConfigNotifier.notifier)
          .SystemIntegratorUpdate(payload) // 👈 call your UPDATE
          : await ref.read(SystemIntegConfigNotifier.notifier)
          .SystemIntegratorRegister(payload); // existing REGISTER

      //final raw = await ref.read(SystemIntegConfigNotifier.notifier).SystemIntegratorRegister(payload);

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try { return (jsonDecode(s) as Map<String, dynamic>); }
          catch (_) { return null; }
        }(),_ => null,
      };

      if (response == null) {
        Helper.showOverlayErrorMessage(context, "Request failed (no/invalid JSON).");
        return;
      }

      int _asInt(dynamic v) {
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 0;
        return 0;
      }

      String _asString(dynamic v) => v?.toString() ?? "";

      final dynamic data = response['Data'];

      final String msg = switch (data) {Map m => _asString(m['Msg']), _ => _asString(data)};

      final int userId = _asInt(response['UserId'] ?? (data is Map ? data['UserId'] : null));

      if (userId > 0) {
        Helper.userId = userId.toString();
      }

      if (data == null && msg.isEmpty) {
        Helper.showOverlayErrorMessage(context, "Request failed (empty Data).");
        return;
      }

      final m = msg.toLowerCase();

      if (m.contains("wrong")) {
        showSomethingWentWrongDialog(context, detail: "Please Try Again");
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      } else if (m.contains("success")) {
        showLoginSuccessDialog(context);
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      } else if (m.contains("already exists")) {
        Helper.showOverlaySuccessMessage(context, "Configuration same name already exists");
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      } else {
        showLoginFailedDialog(context);
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }*/

  Future<void> registerNewUser() async {

    final text = _nameController.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Full Name is required');
      return;
    }
    final text1 = _emailController.text.trim();
    if (text1.isEmpty) {
      setState(() => _errorText = 'Email Id is required');
      return;
    }
    final text2 = _passwordController.text.trim();
    if (text2.isEmpty) {
      setState(() => _errorText = 'Password is required');
      return;
    }
    final text3 = _mobileController.text.trim();
    if (text3.isEmpty) {
      setState(() => _errorText = 'Mobile Number is required');
      return;
    }

    setState(() {
      _errorText = null;
      _isSubmitting = true;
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
        userName: _nameController.text.trim(),
        password: _passwordController.text,
        mobileNo: _mobileController.text,
        emailId: _emailController.text.trim(),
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
          showLoginSuccessDialog(context);
          refresh();
          Future.delayed(Duration(seconds: 1),(){
            Navigator.of(context).pop(true);
          });
        } else {
          showLoginFailedDialog(context);
          refresh();
          Future.delayed(Duration(seconds: 1),(){
            Navigator.of(context).pop(true);
          });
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

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final dialogWidth = width > 800 ? 600.0 : width * 0.95;

    final titleText = isEdit ? 'Edit User' : 'Register User';
    final primaryBtnText = isEdit ? 'Update' : 'Save';

    return Dialog(
      backgroundColor: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)), // 👈 removes radius
      ),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    titleText,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Form(
              key: _formKey,
              child: Column(
                children: [

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'User Name',
                      hintText: 'Raxtech',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _validateNotEmpty(v, 'Vendor Name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile No',
                      hintText: '9626170864',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateMobile,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'admin@raxtech.com',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateEmail,
                  ),
                    const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Pass@123',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) {
                      final res = _validateNotEmpty(v, 'Password');
                      if (res != null) return res;
                      if (v!.length < 6) return 'Password must be at least 6 characters';
                      return null;
                    },
                  ),

                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF38BDF8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : registerNewUser,
                  child: _isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      :  Text(primaryBtnText),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void refresh() async {
    return await ref.refresh(getAllVendors);
  }

  Future<void> showLoginFailedDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.failed,
      title: 'Register failed',
      message: '',
      primaryText: 'Try again',
      onPrimary: () {},
      barrierDismissible: true,
    );
  }

  Future<void> showSomethingWentWrongDialog(
      BuildContext context, {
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

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Register Successful',
      message: '',
      primaryText: 'Continue',
      onPrimary: () {},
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

}

class _ParsedResponse {
  final bool success;
  final String? message;
  _ParsedResponse({required this.success, this.message});
}