import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Models/systemIntegrator/system_Integrator_Assign.dart';
import '../../Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class SimpleUser {
  final int id;
  final String name;
  final String mobile;
  final String email;
  final bool isActive;

  SimpleUser({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    required this.isActive,
  });
}

Future<T?> showAnimatedAssignUsersDialog<T>({
  required BuildContext context,
  required WidgetRef ref,
  required int integratorId,
  Duration duration = const Duration(milliseconds: 350),
  bool barrierDismissible = false,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierLabel: 'AssignUser',
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black54,
    transitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) {
      // We center the dialog. The dialog widget itself uses ConsumerStatefulWidget so it can use ref inside.
      // Note: we pass integratorId to the widget.
      return Center(child: AssignUsersDialog(integratorId: integratorId));
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

      final scale = Tween<double>(begin: 0.96, end: 1.0).animate(curved);
      final offset = Tween<Offset>(begin: const Offset(0, -0.02), end: Offset.zero).animate(curved);
      final opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

      return FadeTransition(
        opacity: opacity,
        child: SlideTransition(
          position: offset,
          child: ScaleTransition(scale: scale, child: child),
        ),
      );
    },
  );
}

class AssignUsersDialog extends ConsumerStatefulWidget {

  final int integratorId;
  const AssignUsersDialog({Key? key, required this.integratorId}) : super(key: key);

  @override
  _AssignUsersDialogState createState() => _AssignUsersDialogState();

}

class _AssignUsersDialogState extends ConsumerState<AssignUsersDialog> {

  final TextEditingController _mobileController = TextEditingController();
  bool _isFetching = false;
  bool _isSubmitting = false;
  String? _error;
  SimpleUser? _fetchedUser;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserByMobile() async {
    final mobile = _mobileController.text.trim();
    if (mobile.isEmpty) {
      setState(() => _error = 'Please enter a mobile number');
      return;
    }

    setState(() {
      _isFetching = true;
      _error = null;
      _fetchedUser = null;
    });

    try {

      final dio = Dio();
      final response = await dio.get(
        'http://iot.ssmsportal.com:5304/FIOT_Gateway/User/GetUserByMobile',
        queryParameters: {'MobileNo': mobile},
      );

      final respData = response.data;
      final data = respData is Map ? respData['Data'] : null;

      if (data == null) {
        setState(() => _error = 'No user found for this mobile number');
      } else {
        final uidDynamic = data['UserId'];
        final uid = uidDynamic is int ? uidDynamic : int.tryParse('$uidDynamic') ?? 0;

        setState(() {
          _fetchedUser = SimpleUser(
            id: uid,
            name: data['UserName']?.toString() ?? 'Unknown',
            mobile: data['MobileNo']?.toString() ?? mobile,
            email: data['EmailId']?.toString() ?? '',
            isActive: data['IsActive'] == true,
          );
        });
      }
    } on DioError catch (e) {
      setState(() => _error = 'Network error: ${e.message}');
    } catch (e) {
      setState(() => _error = 'Unexpected error: $e');
    } finally {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  Future<void> _submitAssignment() async {
    if (_fetchedUser == null) {
      // Use maybeOf to avoid throwing if no Scaffold is in the tree
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Fetch a user first.')),
      );
      return;
    }

    if (mounted) {
      setState(() => _isSubmitting = true);
    }

    try {
      final now = DateTime.now();
      final clients = [
        Client(
          clientId: _fetchedUser!.id,
          createdDate: now,
          updatedDate: now,
          assignDate: now,
        ),
      ];

      final payload = ClientAssign(
        clientAssignId: 0,
        integratorId: widget.integratorId,
        clients: clients,
        isActive: true,
      );

      // ---- Await the network call ----
      final responseString = await ref
          .read(SystemIntegConfigNotifier.notifier)
          .AddSystemConfig(payload);

      // If the widget was disposed while waiting, bail out
      if (!mounted) return;

      // ---- Decode safely ----
      dynamic response;
      try {
        response = json.decode(responseString);
      } catch (e) {
        response = null;
        debugPrint("Exception during decode: $e");
      }

      if (response != null && response['Data'] != null) {
        if (response['UserId'] != null) {
          Helper.userId = response['UserId'].toString();
        }

        final rawMsg = response['Data']['Msg']?.toString() ?? '';
        final msg = rawMsg.toLowerCase();

        if (msg.contains("wrong")) {
          await showSomethingWentWrongDialog(context, detail: "Please try again");
          if (!mounted) return;
          refresh();
        } else if (msg.contains("successfully")) {
          Future.delayed(Duration(seconds: 1),(){
            Navigator.of(context).pop(true);
          });
          await showLoginSuccessDialog(context);
          if (!mounted) return;
          refresh();
        } else if (msg.contains("already exists")) {
          Helper.showOverlaySuccessMessage(
            context,
            "Configuration with the same name already exists",
          );
          if (!mounted) return;
          refresh();
        } else {
          await showLoginFailedDialog(context);
          if (!mounted) return;
          refresh();
        }

        final nav = Navigator.of(context, rootNavigator: true);
        if (nav.canPop()) {
          nav.pop(true);
        }
      } else {

        Helper.showOverlayErrorMessage(context, "Request failed.");
      }
    } catch (e, st) {
      debugPrint("Exception during AddSystemConfig: $e\n$st");
      if (mounted) {
        Helper.showOverlayErrorMessage(context, "Something went wrong. Try again.");
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void refresh() async {
    //return await ref.refresh(getSystemIntegratorByIdNotifier(Helper.Engineerid));
    return await ref.refresh(getSystemIntegratorAllNotifier);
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
      title: 'Saved Successful',
      message: '',
      primaryText: 'Continue',
      onPrimary: () {},
    );
  }

  get onRetry => () {
    if (_mobileController.text.trim().isNotEmpty) {
      _fetchUserByMobile();
    }
  };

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

  @override
  Widget build(BuildContext context) {

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)), // 👈 removes radius
      ),
      child: Container(
        width: 520,
        padding: EdgeInsets.all(16),
        color: Colors.white,
        constraints: BoxConstraints(maxHeight: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Find & Assign User by Mobile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(false),
                )
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Mobile number',
                      hintText: 'e.g. 960062XXXX',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onSubmitted: (_) => _fetchUserByMobile(),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: _isFetching ? null : _fetchUserByMobile,
                  child: _isFetching ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Fetch'),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (_error != null) ...[
              Text(_error!, style: TextStyle(color: Colors.red)),
              SizedBox(height: 8),
            ],
            if (_fetchedUser != null)
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_fetchedUser!.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.phone, size: 16),
                      SizedBox(width: 6),
                      Text(_fetchedUser!.mobile),
                      SizedBox(width: 16),
                      Icon(Icons.email, size: 16),
                      SizedBox(width: 6),
                      Text(_fetchedUser!.email.isNotEmpty ? _fetchedUser!.email : '—'),
                      Text(_fetchedUser!.id.toString()),
                    ]),
                    SizedBox(height: 8),
                    Text('Active: ${_fetchedUser!.isActive ? 'Yes' : 'No'}'),
                  ]),
                ),
              ),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                  child: Text('Cancel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: (_fetchedUser == null || _isSubmitting) ? null : _submitAssignment,
                  icon: _isSubmitting ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.save),
                  label: Text(_isSubmitting ? 'Saving...' : 'Assign'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

  }

}
