import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';

class ChangePasscodeView extends StatefulWidget {
  const ChangePasscodeView({super.key, this.onSubmit});

  /// Provide this to call your API. Throw to show error.
  final Future<void> Function(String newPasscode)? onSubmit;

  @override
  State<ChangePasscodeView> createState() => _ChangePasscodeViewState();
}

class _ChangePasscodeViewState extends State<ChangePasscodeView> {
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _showNew = false;
  bool _showConfirm = false;
  bool _submitting = false;

  // Validation rules
  bool get _hasMin => _newCtrl.text.length >= 8;
  bool get _hasUpper => RegExp(r'[A-Z]').hasMatch(_newCtrl.text);
  bool get _hasLower => RegExp(r'[a-z]').hasMatch(_newCtrl.text);
  bool get _hasNum => RegExp(r'\d').hasMatch(_newCtrl.text);
  bool get _hasSpec => RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-\[\]\\;/+=~`]').hasMatch(_newCtrl.text);
  bool get _matches => _newCtrl.text.isNotEmpty && _newCtrl.text == _confirmCtrl.text;

  // Strength 0..1
  double get _strength {
    int score = 0;
    if (_hasMin) score++;
    if (_hasUpper) score++;
    if (_hasLower) score++;
    if (_hasNum) score++;
    if (_hasSpec) score++;
    return score / 5.0;
  }

  Color _barColor() {
    final s = _strength;
    if (s < 0.4) return Colors.redAccent;
    if (s < 0.7) return Colors.orange;
    return Colors.green;
  }

  String _strengthLabel() {
    final s = _strength;
    if (s < 0.4) return 'Weak';
    if (s < 0.7) return 'Medium';
    return 'Strong';
  }

  bool get _canSubmit =>
      _hasMin && _hasUpper && _hasLower && _hasNum && _hasSpec && _matches && !_submitting;

  Future<void> _handleSubmit() async {
    if (!_canSubmit) return;
    setState(() => _submitting = true);
    try {
      if (widget.onSubmit != null) {
        await widget.onSubmit!.call(_newCtrl.text);
      }
      if (!mounted) return;
      Helper.showOverlaySuccessMessage(context, 'Passcode updated successfully');
      Navigator.pushNamedAndRemoveUntil(context, Routes.signUp, (_) => false);
    } catch (e) {
      if (!mounted) return;
      Helper.showOverlayErrorMessage(context, 'Failed to update: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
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
              color: const Color(0xFFF3F6FF), // soft blue like your mock
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // LEFT: image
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
                      constraints: const BoxConstraints(maxWidth: 560),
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title + subtitle
                                Text(
                                  'Set new passcode',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Create a strong passcode and confirm it to continue',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // New passcode
                                TextFormField(
                                  controller: _newCtrl,
                                  obscureText: !_showNew,
                                  inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    labelText: 'New passcode',
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                    hintText: 'Enter new passcode',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: _showNew ? 'Hide' : 'Show',
                                      onPressed: () => setState(() => _showNew = !_showNew),
                                      icon: Icon(_showNew
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                      const BorderSide(color: Color(0xFFE5E7EB)),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Confirm passcode
                                TextFormField(
                                  controller: _confirmCtrl,
                                  obscureText: !_showConfirm,
                                  inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    labelText: 'Confirm passcode',
                                    floatingLabelBehavior: FloatingLabelBehavior.never,
                                    hintText: 'Re-enter passcode',
                                    prefixIcon: const Icon(Icons.shield_outlined),
                                    suffixIcon: IconButton(
                                      tooltip: _showConfirm ? 'Hide' : 'Show',
                                      onPressed: () =>
                                          setState(() => _showConfirm = !_showConfirm),
                                      icon: Icon(_showConfirm
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                      const BorderSide(color: Color(0xFFE5E7EB)),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 16),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Strength bar + label
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: _strength.clamp(0, 1),
                                          minHeight: 8,
                                          backgroundColor: const Color(0xFFF1F5F9),
                                          valueColor: AlwaysStoppedAnimation<Color>(_barColor()),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      _strengthLabel(),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Requirements (desktop-style checklist)
                                _RulesChecklist(
                                  hasMin: _hasMin,
                                  hasUpper: _hasUpper,
                                  hasLower: _hasLower,
                                  hasNum: _hasNum,
                                  hasSpec: _hasSpec,
                                  matches: _matches,
                                ),

                                const SizedBox(height: 14),

                                // Save button
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: _canSubmit ? _handleSubmit : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: _submitting
                                        ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                        : const Text('Save'),
                                  ),
                                ),

                                const SizedBox(height: 12),
                                Text(
                                  'This helps keep your account secure.',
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RulesChecklist extends StatelessWidget {
  const _RulesChecklist({
    required this.hasMin,
    required this.hasUpper,
    required this.hasLower,
    required this.hasNum,
    required this.hasSpec,
    required this.matches,
  });

  final bool hasMin, hasUpper, hasLower, hasNum, hasSpec, matches;

  Widget _row(String text, bool ok) {
    return Row(
      children: [
        Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18, color: ok ? Colors.green : Colors.grey),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Passcode requirements',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _row('At least 8 characters', hasMin),
            const SizedBox(height: 6),
            _row('At least one uppercase (A–Z)', hasUpper),
            const SizedBox(height: 6),
            _row('At least one lowercase (a–z)', hasLower),
            const SizedBox(height: 6),
            _row('At least one number (0–9)', hasNum),
            const SizedBox(height: 6),
            _row('At least one special (!@#…)', hasSpec),
            const Divider(height: 18),
            _row('Matches confirmation', matches),
          ],
        ),
      ),
    );
  }
}
