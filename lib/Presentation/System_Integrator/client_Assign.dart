import 'dart:convert';

import 'package:fiotplatform_web/Models/systemIntegrator/client_Registration.dart';
import 'package:fiotplatform_web/Models/systemIntegrator/system_Integrator_Registration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Models/systemIntegrator/system_Integrator_Assign.dart';
import '../../Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class ClientAssignDialog extends ConsumerStatefulWidget {
  /// If you want to support editing an existing integrator, pass a map/object here.
  final Map<String, dynamic>? initialData;
  const ClientAssignDialog({Key? key, this.initialData}) : super(key: key);

  @override
  _ClientAssignDialogState createState() => _ClientAssignDialogState();
}

class _ClientAssignDialogState extends ConsumerState<ClientAssignDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  get onRetry => null;

  @override
  void initState() {
    super.initState();
    final init = widget.initialData;
    if (init != null) {
      _nameController.text = init['IntegratorName']?.toString() ?? '';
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

  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    UserRequest payload = UserRequest(
      userId: 0,
      userName: _nameController.text,
      password: _passwordController.text,
      mobileNo: _mobileController.text,
      emailId: _emailController.text,
      isActive: true,
    );

    try {
      final res = await ref.read(SystemIntegConfigNotifier.notifier).ClientRegister(payload);

      final response = (res is String) ? jsonDecode(res) : res as Map<String, dynamic>?;

      if (response == null) {
        Helper.showOverlayErrorMessage(context, "Empty response.");
        return;
      }

      int _asInt(dynamic v) {
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 0;
        return 0;
      }

      String _asString(dynamic v) => v?.toString() ?? "";

      final rawData = response['Data'];

      final msg = (rawData is Map)
          ? _asString(rawData['Msg'])
          : _asString(rawData);

      final userId = _asInt(response['UserId'] ?? (rawData is Map ? rawData['UserId'] : null));
      Helper.userId = userId.toString();

      print("msg=$msg userId=$userId");

      if (msg.toLowerCase().contains("wrong")) {
        showSomethingWentWrongDialog(context, detail: "Please Try Again");
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      } else if (msg.toLowerCase().contains("success")) {
        Navigator.pop(context);
        _submitAssignment();
      } else if (msg.toLowerCase().contains("already exists")) {
        showLoginFailedDialog1(context);
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      } else {
        showLoginFailedDialog(context);
        await Future.delayed(const Duration(seconds: 1));
        refresh();
      }
    } catch (e, st) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final dialogWidth = width > 800 ? 600.0 : width * 0.95;

    return Dialog(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero, // 👈 removes radius
      ),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.initialData == null ? 'Register Client' : 'Edit Client',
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
                  // Client Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Client Name',
                      hintText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _validateNotEmpty(v, 'Client Name'),
                  ),
                  const SizedBox(height: 12),

                  // Mobile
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

                  // Email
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

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Pass@123',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        ),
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
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ) : const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

  }

  void refresh() async {
    return await ref.refresh(getSystemIntegratorNotifier(Helper.systemIntegID));
  }

  Future<void> _submitAssignment() async {

    setState(() => _isSubmitting = true);

    try {
      final now = DateTime.now();
      final clients = [
        Client(
          clientId: int.parse(Helper.userId),
          createdDate: now,
          updatedDate: now,
          assignDate: now,
        )
      ];

      final payload = ClientAssign(
        clientAssignId: 0,
        integratorId: Helper.systemIntegID,
        clients: clients,
        isActive: true,
      );

      // call your notifier (keeps your existing behavior)
      final responseString = await ref.read(SystemIntegConfigNotifier.notifier).AddSystemConfig(payload);

      dynamic response;
      try {
        response = json.decode(responseString);
      } catch (e) {
        response = null;
        print("Exception during decode : $e");
      }

      if (response != null && response['Data'] != null) {
        if (response['UserId'] != null) {
          Helper.userId = response['UserId'].toString();
        }

        final msg = response['Data']['Msg']?.toString() ?? '';

        if (msg.contains("wrong")){
          showSomethingWentWrongDialog(context, detail: "Please Try Again");
          await Future.delayed(Duration(seconds: 1));
          refresh();
        } else if (msg.contains("Successfully")){
          showLoginSuccessDialog(context);
          await Future.delayed(Duration(seconds: 1));
          refresh();
        } else if (msg.contains("already exists")){
          Helper.showOverlaySuccessMessage(context, "Configuration same name already exists");
          await Future.delayed(Duration(seconds: 1));
          refresh();
        } else {
          showLoginFailedDialog(context);
          await Future.delayed(Duration(seconds: 1));
          refresh();
        }
      } else {
        Helper.showOverlayErrorMessage(context, "Request failed.");
      }
    } catch (e) {
      print("Exception during AddAlertConfig: $e");
      Helper.showOverlayErrorMessage(context, "Something went wrong. Try again.");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> showLoginFailedDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.failed,
      title: 'Updated failed',
      message: '',
      primaryText: 'Try again',
      onPrimary: () {},
      barrierDismissible: true,
    );
  }

  Future<void> showLoginFailedDialog1(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.failed,
      title: 'Mobile Number Already Exits',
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
      title: 'Client Saved Successful',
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
