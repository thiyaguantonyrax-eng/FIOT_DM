import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Helper/Route_Helper.dart';
import '../Helper/helper.dart';
import '../Riverpod/userRegistration_Notifier/userLogin.dart';

class EnterPasswordPage extends ConsumerStatefulWidget {
  const EnterPasswordPage({super.key, this.email});
  final String? email;

  @override
  ConsumerState<EnterPasswordPage> createState() => _EnterPasswordPageState();
}

class _EnterPasswordPageState extends ConsumerState<EnterPasswordPage> with TickerProviderStateMixin {

  final List<Locale> _locales = const [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
  ];
  Locale _selected = const Locale('en', 'US');

  final _form = GlobalKey<FormState>();
  final _pwd = TextEditingController();
  final _pwdFocus = FocusNode();

  bool _obscure = true;
  bool _loading = false;
  bool _rememberMe = true;

  late final AnimationController _shakeCtrl;
  late final Animation<double> _shake;

  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  late final AnimationController _eyeCtrl;
  late final Animation<double> _eyeTurn;

  late final AnimationController _kenCtrl;

  double _strength = 0;

  @override
  void initState() {
    super.initState();

    _pwdFocus.addListener(() {
      if (_pwdFocus.hasFocus) {
        _glowCtrl.forward();
      } else {
        _glowCtrl.reverse();
      }
      setState(() {}); // to rebuild suffix icon hover color etc.
    });

    _shakeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _shake = Tween<double>(begin: 0, end: 12).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeCtrl);

    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _glow = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOutCubic);

    _eyeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _eyeTurn = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _eyeCtrl, curve: Curves.easeOut),
    );

    _kenCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);

    _pwd.addListener(_recalcStrength);
  }

  @override
  void dispose() {
    _pwd.removeListener(_recalcStrength);
    _pwd.dispose();
    _pwdFocus.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    _eyeCtrl.dispose();
    _kenCtrl.dispose();
    super.dispose();
  }

  void _recalcStrength() {
    final t = _pwd.text;
    // super lightweight heuristic just for UX (not security)
    double s = 0;
    if (t.isNotEmpty) s += 0.2;
    if (t.length >= 6) s += 0.2;
    if (RegExp(r'[A-Z]').hasMatch(t)) s += 0.2;
    if (RegExp(r'[0-9]').hasMatch(t)) s += 0.2;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(t)) s += 0.2;
    setState(() => _strength = s.clamp(0, 1));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      _triggerShake();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    // If empty, shake and skip
    if (_pwd.text.trim().isEmpty) {
      _triggerShake();
      setState(() => _loading = false);
      return;
    }

    try {
      await Future.delayed(const Duration(milliseconds: 350));
      await loginUser();
    } catch (e) {
      if (!mounted) return;
      _triggerShake();
      showSomethingWentWrongDialog(context, onRetry: loginUser, detail: "Please Try Again");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _triggerShake() {
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 420), () {
      if (mounted) _shakeCtrl.stop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 1000;
    const cardMaxWidth = 480.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ---------------- TOP BAR ----------------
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
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: .2,
                      fontSize: 20,
                    ),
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
                              .map(
                                (l) => DropdownMenuItem(
                              value: l,
                              child: Text(
                                _nameOf(l),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          )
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

          // ---------------- Main area ----------------
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFEAF1FF), Color(0xFFF4F7FF)],
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    // LEFT: Ken-burns background (only wide)
                    if (isWide)
                      Expanded(
                        flex: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedBuilder(
                            animation: _kenCtrl,
                            builder: (_, __) {
                              // gentle move + scale
                              final t = Curves.easeInOut.transform(_kenCtrl.value);
                              final scale = 1.0 + .04 * (1 - (t - .5).abs() * 2);
                              final dx = 18.0 * (t - .5);
                              final dy = 10.0 * (0.5 - (t - .5)).abs();
                              return Transform.scale(
                                scale: scale,
                                child: Transform.translate(
                                  offset: Offset(dx, dy),
                                  child: Container(
                                    margin: const EdgeInsets.only(
                                        right: 16, left: 2, bottom: 16),
                                    color: const Color(0xFFF5F7FA),
                                    child: Image.asset(
                                      "assets/images/loginBackground.png",
                                      fit: BoxFit.cover,
                                      alignment: Alignment.centerRight,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                    // RIGHT: Form card with glow + shake
                    Expanded(
                      flex: isWide ? 1 : 2,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: cardMaxWidth),
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_glowCtrl, _shakeCtrl]),
                            builder: (_, __) {
                              final glowRadius = 18.0 * _glow.value;
                              final dx = mathSinDeg(_shake.value) * 8; // ±8px
                              return Transform.translate(
                                offset: Offset(dx, 0),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      // base
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                      // focus glow
                                      if (glowRadius > 0)
                                        BoxShadow(
                                          color: const Color(0xFF2563EB)
                                              .withOpacity(0.18 * _glow.value),
                                          blurRadius: 20 + glowRadius,
                                          spreadRadius: 1.2 * _glow.value,
                                        ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.white,
                                    elevation: 0,
                                    borderRadius: BorderRadius.circular(14),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 24, vertical: 26),
                                      child: _buildForm(),
                                    ),
                                  ),
                                ),
                              );
                            },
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

  Widget _buildForm() {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          const Text(
            'Enter your password',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.email?.isNotEmpty == true
                ? "Signed in as ${widget.email}"
                : "Please confirm your password to continue",
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Password field
          TextFormField(
            focusNode: _pwdFocus,
            controller: _pwd,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            inputFormatters: [
              FilteringTextInputFormatter.deny(RegExp(r'\s')),
            ],
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: '••••••••',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: RotationTransition(
                turns: _eyeTurn,
                child: IconButton(
                  tooltip: _obscure ? 'Show' : 'Hide',
                  onPressed: () {
                    setState(() => _obscure = !_obscure);
                    if (_obscure) {
                      _eyeCtrl.reverse();
                    } else {
                      _eyeCtrl.forward();
                    }
                  },
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 6) return 'Use at least 6 characters';
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),

          const SizedBox(height: 12),

          // Remember me + Forgot password
          Row(
            children: [
              AnimatedScale(
                scale: _rememberMe ? 1.0 : 0.96,
                duration: const Duration(milliseconds: 120),
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: (v) => setState(() => _rememberMe = v ?? true),
                ),
              ),
              const Text(
                'Remember me',
                style: TextStyle(color: Colors.black),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, Routes.forgotPassword);
                },
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Continue button
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: _pwdFocus.hasFocus ? 3 : 0,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _loading
                    ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : const Text(
                  key: ValueKey('text'),
                  'Continue',
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          const Text(
            "This is a secure area of your account.",
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _strengthLabel(double v) {
    if (v <= 0.2) return 'Very weak';
    if (v <= 0.4) return 'Weak';
    if (v <= 0.6) return 'Okay';
    if (v <= 0.8) return 'Strong';
    return 'Very strong';
  }

  String _nameOf(Locale l) {
    if (l.languageCode == 'en' && l.countryCode == 'US') return 'English (US)';
    if (l.languageCode == 'en' && l.countryCode == 'GB') return 'English (UK)';
    if (l.languageCode == 'hi') return 'Hindi';
    if (l.languageCode == 'ta') return 'Tamil';
    return '${l.languageCode}-${l.countryCode ?? ''}';
  }

  Future<void> loginUser() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      String? token;
      try {
        token = await FirebaseMessaging.instance.getToken();
        // ignore: avoid_print
        print("Mobile Key : $token");
      } catch (e) {
        debugPrint("FCM token error: $e");
        token = null;
      }

      final notifier = ref.read(loginUserNotifier.notifier);

      final state = await notifier.loginUser(
        Helper.currentMobileNo,
        _pwd.text,
        token,
      );

      if (state == null || state.toString().trim().isEmpty) {
        if (mounted) {
          _triggerShake();
          showLoginFailedDialog(context, "Login Failed");
        }
        return;
      }

      dynamic decoded;
      try {
        decoded = json.decode(state);
      } catch (_) {
        decoded = null;
      }

      Map<String, dynamic>? data;
      if (decoded is Map) {
        final m = decoded as Map;
        final maybeData = m['Data'] ?? m['data'];
        if (maybeData is Map) {
          data = Map<String, dynamic>.from(maybeData);
        } else if (m.isNotEmpty) {
          data = Map<String, dynamic>.from(m.cast<String, dynamic>());
        }
      }

      String message = '';
      String _pickMsg(Map<String, dynamic> m) {
        final v = m['Msg'] ?? m['Message'] ?? m['msg'] ?? m['message'];
        return (v is String) ? v : '';
      }

      if (data != null) message = _pickMsg(data);
      if (message.isEmpty && decoded is Map) {
        message = _pickMsg(Map<String, dynamic>.from(decoded.cast<String, dynamic>()));
      }
      if (message.isEmpty) message = state.toString();

      bool isFailure = false;
      if (decoded is Map) {
        final s1 = decoded['Success'];
        final s2 = decoded['success'];
        if (s1 is bool) isFailure = !s1;
        if (s2 is bool) isFailure = !s2;
      }
      final msgLower = message.toLowerCase();
      if (msgLower.contains('failed') ||
          msgLower.contains('not found') ||
          msgLower.contains('invalid') ||
          msgLower.contains('error')) {
        isFailure = true;
      }
      if (data != null) {
        final dMsg = (data['Msg'] ?? '').toString();
        if (dMsg.contains('Failed') || dMsg.contains('Not Found')) {
          isFailure = true;
        }
      }

      if (isFailure) {
        if (mounted) {
          _triggerShake();
          showLoginFailedDialog(context, "Login Failed");
        }
        return;
      }

      // SUCCESS
      if (data != null) {
        Helper.userId = data['UserId'].toString();
        Helper.userName = data['UserName'].toString();
        Helper.email = data['EmailId'].toString();
      }

      if (mounted) {
        await showLoginSuccessDialog(context);

        saveUserDetails(
          data?["UserName"].toString() ?? "",
          Helper.currentMobileNo,
          _pwd.text,
          data?["UserId"].toString() ?? "",
          "",
          data?["ImageUrl"].toString() ?? "",
          "Customer",
          data?['EmailId'].toString() ?? "",
        );

        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) Navigator.pushNamed(context, Routes.dashboard);
        });
      }

      Helper.userType = "Customer";
    } catch (e) {
      debugPrint("Login error: $e");
      if (mounted) {
        _triggerShake();
        showSomethingWentWrongDialog(context, onRetry: loginUser, detail: "Please Try Again");
      }
    }
  }

  saveUserDetails(
      String username,
      String mobileNo,
      String password,
      String userId,
      String Imagecustomerid,
      String imageUrl,
      String type,
      String email,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("username", username);
    prefs.setString("mobileNo", mobileNo);
    prefs.setString("password", password);
    prefs.setString("userId", userId);
    prefs.setString("imagecustomerid", Imagecustomerid);
    prefs.setString("imageUrl", imageUrl);
    prefs.setString("userType", type);
    prefs.setString("Email", email);
  }
}

double mathSinDeg(double x) {
  // x is "amplitude" parameter; we just flip sign left-right for shake
  // using a small triangle-ish oscillation look:
  // map 0..12 into -1..1 quickly
  final n = (x % 12) / 12;
  final s = (n < .5) ? (n * 4 - 1) : (3 - n * 4); // ranges -1..1
  return s;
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
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: fg),
          ),
          const SizedBox(height: 16),
          Text(title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
          if (smallDetail != null) ...[
            const SizedBox(height: 8),
            Text(
              smallDetail,
              textAlign: TextAlign.center,
              style:
              const TextStyle(color: Colors.black38, fontSize: 12),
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
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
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
                        : (type == LoginDialogType.failed
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF3B82F6)),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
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

Future<void> showLoginSuccessDialog(BuildContext context) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.success,
    title: 'Login successful',
    message: 'We’ve verified your mobile number.',
    primaryText: 'Continue',
    onPrimary: () {},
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

Future<void> showLoginFailedDialog(
    BuildContext context,
    String s,
    ) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.failed,
    title: 'Login failed',
    message: s.isNotEmpty
        ? s
        : 'Invalid mobile number or password. Please try again.',
    primaryText: 'Try again',
    onPrimary: () {},
    barrierDismissible: true,
  );
}

enum LoginDialogType { success, failed, error }
