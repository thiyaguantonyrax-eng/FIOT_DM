import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../Models/systemIntegrator/system_Integrator_Registation_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import '../Admin/assign_Client.dart';

Future<bool?> showSystemIntegratorRegisterDialog(
    BuildContext context, {
      Map<String, dynamic>? initialData,
      bool barrierDismissible = false,
    }) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => SystemIntegratorRegisterDialog(initialData: initialData),
  );
}

class SystemIntegratorRegisterDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;
  const SystemIntegratorRegisterDialog({super.key, this.initialData});

  @override
  ConsumerState createState() => _SystemIntegratorRegisterDialogState();
}

class _SystemIntegratorRegisterDialogState extends ConsumerState<SystemIntegratorRegisterDialog> {

  final _formKey = GlobalKey<FormState>();

  final _fetchMobileCtrl = TextEditingController();
  bool _isFetching = false;
  String? _error;
  SimpleUser? _fetchedUser;

  // -------- Basic --------
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _imageUrlController = TextEditingController();

  // -------- Company --------
  final _companyNameController = TextEditingController();
  final _brandNameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _altMobileController = TextEditingController();
  final _gstController = TextEditingController();
  final _aadharController = TextEditingController();
  final _panController = TextEditingController();
  final _websiteController = TextEditingController();
  final _logoUrlController = TextEditingController();

  // -------- AddressDetails --------
  final _addrController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();
  final _pinController = TextEditingController();

  // -------- BankDetails --------
  final _bankNameController = TextEditingController();
  final _branchController = TextEditingController();
  final _ifscController = TextEditingController();
  final _accNoController = TextEditingController();
  final _upiController = TextEditingController();

  // -------- LicenseDetails --------
  DateTime? _licenseDate;
  DateTime? _renewDate;
  DateTime? _expiryDate;

  // -------- MobileKey (chips) --------
  final _mobileKeyCtrl = TextEditingController();
  final List<String> _mobileKeys = [];

  bool _isSubmitting = false;
  bool _isActive = true;

  bool get isEdit => widget.initialData != null;

  // Theme (match your Vendor dialog)
  static const Color _navy = Color(0xFF0B1020);
  static const Color _cyan = Color(0xFF0EA5E9);
  static const Color _amber = Color(0xFFF59E0B);

  static const Color _slate = Color(0xFF64748B);
  static const Color _blue = Color(0xFF2563EB);
  static const Color _green = Color(0xFF22C55E);
  static const Color _purple = Color(0xFF7C3AED);
  static const Color _orange = Color(0xFFF97316);

  @override
  void initState() {
    super.initState();

    final init = widget.initialData;
    if (init != null) {
      // basic
      _nameController.text = init['IntegratorName']?.toString() ?? '';
      _mobileController.text = init['MobileNo']?.toString() ?? '';
      _emailController.text = init['EmailId']?.toString() ?? '';
      _imageUrlController.text = init['ImageUrl']?.toString() ?? '';
      _isActive = init['IsActive'] == true;

      // company
      _companyNameController.text = init['CompanyName']?.toString() ?? '';
      _brandNameController.text = init['BrandName']?.toString() ?? '';
      _contactPersonController.text = init['ContactPerson']?.toString() ?? '';
      _altMobileController.text = init['AlternativeMobile']?.toString() ?? '';
      _gstController.text = init['GSTIN']?.toString() ?? '';
      _aadharController.text = init['AadharNo']?.toString() ?? '';
      _panController.text = init['PAN']?.toString() ?? '';
      _websiteController.text = init['WebSite']?.toString() ?? '';
      _logoUrlController.text = init['LogoUrl']?.toString() ?? '';

      // address
      final addr = (init['AddressDetails'] is Map) ? init['AddressDetails'] as Map : {};
      _addrController.text = addr['Address']?.toString() ?? '';
      _cityController.text = addr['City']?.toString() ?? '';
      _stateController.text = addr['State']?.toString() ?? '';
      _countryController.text = addr['Country']?.toString() ?? '';
      _pinController.text = addr['PinCode']?.toString() ?? '';

      // bank
      final bank = (init['BankDetails'] is Map) ? init['BankDetails'] as Map : {};
      _bankNameController.text = bank['BankName']?.toString() ?? '';
      _branchController.text = bank['Branch']?.toString() ?? '';
      _ifscController.text = bank['IFSC_Code']?.toString() ?? '';
      _accNoController.text = bank['AccountNo']?.toString() ?? '';
      _upiController.text = bank['UPI_ID']?.toString() ?? '';

      // license
      final lic = (init['License'] is Map) ? init['License'] as Map : {};
      _licenseDate = _tryParseDate(lic['LicenseDate']);
      _renewDate = _tryParseDate(lic['RenewDate']);
      _expiryDate = _tryParseDate(lic['ExpiryDate']);

      // mobile keys
      final mk = init['MobileKey'];
      if (mk is List) {
        _mobileKeys
          ..clear()
          ..addAll(mk.map((e) => e.toString()).where((e) => e.trim().isNotEmpty));
      }
    }
  }

  DateTime? _tryParseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    final s = v.toString();
    return DateTime.tryParse(s);
  }

  @override
  void dispose() {
    _fetchMobileCtrl.dispose();

    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _imageUrlController.dispose();

    _companyNameController.dispose();
    _brandNameController.dispose();
    _contactPersonController.dispose();
    _altMobileController.dispose();
    _gstController.dispose();
    _aadharController.dispose();
    _panController.dispose();
    _websiteController.dispose();
    _logoUrlController.dispose();

    _addrController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pinController.dispose();

    _bankNameController.dispose();
    _branchController.dispose();
    _ifscController.dispose();
    _accNoController.dispose();
    _upiController.dispose();

    _mobileKeyCtrl.dispose();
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

  String? _validatePincode(String? v) {
    if (v == null || v.trim().isEmpty) return 'Pincode is required';
    final digits = v.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length < 5) return 'Enter valid pincode';
    return null;
  }

  String? _validateGSTIN(String? v) {
    if (v == null || v.trim().isEmpty) return 'GSTIN is required';
    // Simple GSTIN pattern (India) - enough for UI validation
    final r = RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}Z[A-Z\d]{1}$');
    if (!r.hasMatch(v.trim().toUpperCase())) return 'Enter valid GSTIN';
    return null;
  }

  String? _validatePAN(String? v) {
    if (v == null || v.trim().isEmpty) return 'PAN is required';
    final r = RegExp(r'^[A-Z]{5}\d{4}[A-Z]{1}$');
    if (!r.hasMatch(v.trim().toUpperCase())) return 'Enter valid PAN';
    return null;
  }

  String? _validateAadhaar(String? v) {
    if (v == null || v.trim().isEmpty) return 'Aadhaar is required';
    final digits = v.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) return 'Enter valid 12-digit Aadhaar';
    return null;
  }

  String? _validateIFSC(String? v) {
    if (v == null || v.trim().isEmpty) return 'IFSC is required';
    final r = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
    if (!r.hasMatch(v.trim().toUpperCase())) return 'Enter valid IFSC';
    return null;
  }

  Future<void> _fetchUserByMobile() async {
    final mobile = _fetchMobileCtrl.text.trim();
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
        'https://platform.fiot.app/FIOT_Gateway/User/GetUserByMobile',
        queryParameters: {'MobileNo': mobile},
      );

      final respData = response.data;
      final data = respData is Map ? respData['Data'] : null;

      if (data == null) {
        setState(() => _error = 'No user found for this mobile number');
      } else {
        final uidDynamic = data['UserId'];
        final uid = uidDynamic is int ? uidDynamic : int.tryParse('$uidDynamic') ?? 0;

        _mobileController.text = data['MobileNo']?.toString() ?? mobile;
        _nameController.text = data['UserName']?.toString() ?? '';
        _emailController.text = data['EmailId']?.toString() ?? '';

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_licenseDate == null || _renewDate == null || _expiryDate == null) {
      Helper.showOverlayErrorMessage(context, "Please select License/Renew/Expiry dates.");
      return;
    }

    setState(() => _isSubmitting = true);

    final cfgNotifier = ref.read(SystemIntegConfigNotifier.notifier);

    final int integratorId = int.tryParse(
      widget.initialData?['IntegratorId']?.toString() ?? '0',
    ) ??
        0;

    final payload = SystemIntegratorPost(
      integratorId: integratorId,
      integratorName: _nameController.text.trim(),
      mobileNo: _mobileController.text.trim(),
      emailId: _emailController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
      companyName: _companyNameController.text.trim(),
      brandName: _brandNameController.text.trim(),
      contactPerson: _contactPersonController.text.trim(),
      alternativeMobile: _altMobileController.text.trim(),
      gstin: _gstController.text.trim().toUpperCase(),
      aadharNo: _aadharController.text.trim(),
      pan: _panController.text.trim().toUpperCase(),
      webSite: _websiteController.text.trim(),
      logoUrl: _logoUrlController.text.trim(),
      addressDetails: AddressDetails(
        address: _addrController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        pinCode: _pinController.text.trim(),
      ),
      bankDetails: BankDetails(
        bankName: _bankNameController.text.trim(),
        branch: _branchController.text.trim(),
        ifscCode: _ifscController.text.trim().toUpperCase(),
        accountNo: _accNoController.text.trim(),
        upiId: _upiController.text.trim(),
      ),
      license: LicenseDetails(
        licenseDate: _licenseDate!,
        renewDate: _renewDate!,
        expiryDate: _expiryDate!,
      ),
      mobileKey: List<String>.from(_mobileKeys),
      createdBy: Helper.Engineerid,
      createdDate: DateTime.now(),
      isActive: _isActive,
    );

    try {

      final raw = isEdit
          ? await cfgNotifier.SystemIntegratorUpdate(payload) // <-- update signature
          : await cfgNotifier.SystemIntegratorRegister(payload); // <-- update signature

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return (jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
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
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      final int userId =
      _asInt(response['UserId'] ?? (data is Map ? data['UserId'] : null));
      if (userId > 0) Helper.userId = userId.toString();

      if (!mounted) return;
      final m = msg.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await showLoginSuccessDialog(context);
        if (!mounted) return;
        refresh();
        Navigator.of(context).pop(true);
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else if (m.contains("not registered")) {
        Helper.showOverlayErrorMessage(context, "User not registered");
      } else {
        Helper.showOverlayErrorMessage(context, msg.isEmpty ? "Operation failed" : msg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  IconData _iconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('integrator name')) return Icons.apartment_rounded;
    if (l.contains('mobile')) return Icons.call_rounded;
    if (l.contains('email')) return Icons.email_rounded;
    if (l.contains('company')) return Icons.business_rounded;
    if (l.contains('brand')) return Icons.workspace_premium_rounded;
    if (l.contains('contact person')) return Icons.person_rounded;
    if (l.contains('gst')) return Icons.receipt_long_rounded;
    if (l.contains('aadhaar') || l.contains('aadhar')) return Icons.badge_rounded;
    if (l.contains('pan')) return Icons.credit_card_rounded;
    if (l.contains('website')) return Icons.public_rounded;
    if (l.contains('logo')) return Icons.image_rounded;

    if (l.contains('address')) return Icons.home_work_rounded;
    if (l.contains('city')) return Icons.location_city_rounded;
    if (l.contains('state')) return Icons.map_rounded;
    if (l.contains('country')) return Icons.public_rounded;
    if (l.contains('pin')) return Icons.location_on_rounded;

    if (l.contains('bank')) return Icons.account_balance_rounded;
    if (l.contains('branch')) return Icons.account_tree_rounded;
    if (l.contains('ifsc')) return Icons.pin_rounded;
    if (l.contains('account')) return Icons.numbers_rounded;
    if (l.contains('upi')) return Icons.qr_code_rounded;

    if (l.contains('license')) return Icons.verified_rounded;
    if (l.contains('renew')) return Icons.refresh_rounded;
    if (l.contains('expiry')) return Icons.event_busy_rounded;

    if (l.contains('mobile key')) return Icons.vpn_key_rounded;

    return Icons.info_outline_rounded;
  }

  Color _colorForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('integrator')) return _purple;
    if (l.contains('mobile') || l.contains('phone')) return _green;
    if (l.contains('email') || l.contains('website')) return _blue;
    if (l.contains('gst') || l.contains('pan') || l.contains('aadhaar')) return _amber;
    if (l.contains('bank') || l.contains('ifsc') || l.contains('upi')) return _orange;
    if (l.contains('license') || l.contains('renew') || l.contains('expiry')) return _cyan;
    return _slate;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    int? maxLines,
    Widget? suffixIcon,
  }) {
    final iconColor = _colorForLabel(label);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines ?? 1,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _cyan, width: 1.2),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      ),
      validator: validator,
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w900,
          color: Color(0xFF0B1020),
        ),
      ),
    );
  }

  Widget _softCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: child,
    );
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 14),
    child: Divider(height: 1, color: Color(0xFFE2E8F0)),
  );

  Future<DateTime?> _pickDate(DateTime? current) async {
    final now = DateTime.now();
    final initial = current ?? now;

    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 20),

      // ✅ Force classic Material picker look + blue header
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            useMaterial3: false, // ✅ makes it like your screenshot
            colorScheme: ColorScheme.light(
              primary: Colors.blue, // header + selected day
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
  }


  Widget _dateTile({
    required String label,
    required DateTime? value,
    required VoidCallback onPick,
  }) {
    final c = _colorForLabel(label);
    final text = value == null
        ? "Select date"
        : "${value.year.toString().padLeft(4, '0')}-"
        "${value.month.toString().padLeft(2, '0')}-"
        "${value.day.toString().padLeft(2, '0')}";

    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(_iconForLabel(label), size: 18, color: c),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0B1020),
                      )),
                  const SizedBox(height: 2),
                  Text(text,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      )),
                ],
              ),
            ),
            const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }

  void refresh() {
    // ✅ keep your same refresh pattern (change provider call as per your project)
    ref.refresh(getSystemIntegratorByEngineerNotifier(int.parse(Helper.Engineerid)),);
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Saved Successfully',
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(smallDetail,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black38, fontSize: 12)),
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
                          : (type == LoginDialogType.failed
                          ? const Color(0xFFDC2626)
                          : Colors.black),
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

    final titleText = isEdit ? "Update System Integrator" : "Register System Integrator";
    final primaryText = isEdit ? "Update" : "Save";

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: const BoxDecoration(color: _navy),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _cyan.withOpacity(.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.hub_rounded, color: _cyan, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Basic • Company • Address • Bank • License • Mobile Keys",
                            style: TextStyle(
                              color: Colors.white.withOpacity(.75),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      tooltip: "Close",
                    ),
                  ],
                ),
              ),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        final twoCol = c.maxWidth >= 900;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildFetchCard(),
                            _divider(),
                            if (twoCol)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _leftColumn()),
                                  const SizedBox(width: 16),
                                  Expanded(child: _rightColumn()),
                                ],
                              )
                            else ...[
                              _leftColumn(),
                              const SizedBox(height: 16),
                              _rightColumn(),
                            ],
                            const SizedBox(height: 12),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: Color(0xFF64748B)),
                          const SizedBox(width: 8),
                          Text(
                            _fetchedUser != null
                                ? "Fetched: ${_fetchedUser!.name} • ${_fetchedUser!.mobile}"
                                : "Tip: Fetch by mobile to auto-fill name & email.",
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              fontSize: 11.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text("Cancel", style: TextStyle(color: Colors.black)),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_isSubmitting ? "Saving..." : primaryText),
                      style: FilledButton.styleFrom(
                        backgroundColor: _cyan,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFetchCard() {
    return _softCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle("Fetch User by Mobile"),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _fetchMobileCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "Mobile number",
                    hintText: "e.g. 960062XXXX",
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _amber, width: 1.2),
                    ),
                  ),
                  onSubmitted: (_) => _fetchUserByMobile(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 44,
                child: FilledButton.icon(
                  onPressed: _isFetching ? null : _fetchUserByMobile,
                  icon: _isFetching
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: const Text("Fetch"),
                  style: FilledButton.styleFrom(
                    backgroundColor: _cyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Color(0xFFDC2626), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _leftColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // BASIC
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("Integrator Basic"),
              const SizedBox(height: 10),
              _field(
                controller: _nameController,
                label: "Integrator Name",
                hint: "FIOT System Integrator Chennai",
                validator: (v) => _validateNotEmpty(v, "Integrator Name"),
              ),
              const SizedBox(height: 12),
              _field(
                controller: _mobileController,
                label: "Mobile Number",
                hint: "9876543210",
                validator: _validateMobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _emailController,
                label: "Email Address",
                hint: "support@fiot.io",
                validator: _validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _field(
                controller: _imageUrlController,
                label: "Image URL",
                hint: "https://cdn.fiot.io/integrators/1001/profile.png",
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // COMPANY
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("Company Details"),
              const SizedBox(height: 10),
              _field(
                controller: _companyNameController,
                label: "Company Name",
                hint: "FIOT Technologies Pvt Ltd",
                validator: (v) => _validateNotEmpty(v, "Company Name"),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _brandNameController,
                      label: "Brand Name",
                      hint: "FIOT",
                      validator: (v) => _validateNotEmpty(v, "Brand Name"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _contactPersonController,
                      label: "Contact Person",
                      hint: "K. Santhosh",
                      validator: (v) => _validateNotEmpty(v, "Contact Person"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _altMobileController,
                label: "Alternative Mobile",
                hint: "9123456789",
                validator: _validateMobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _gstController,
                      label: "GSTIN",
                      hint: "33ABCDE1234F1Z5",
                      validator: _validateGSTIN,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z]')),
                        LengthLimitingTextInputFormatter(15),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _panController,
                      label: "PAN",
                      hint: "ABCDE1234F",
                      validator: _validatePAN,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z]')),
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _aadharController,
                label: "Aadhaar No",
                hint: "123456789012",
                validator: _validateAadhaar,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _websiteController,
                      label: "Website",
                      hint: "https://www.fiot.io",
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _logoUrlController,
                      label: "Logo URL",
                      hint: "https://cdn.fiot.io/integrators/1001/logo.png",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("Address Details"),
              const SizedBox(height: 10),
              _field(
                controller: _addrController,
                label: "Address",
                hint: "5th Floor, Velachery Road, Medavakkam",
                validator: (v) => _validateNotEmpty(v, "Address"),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _cityController,
                      label: "City",
                      hint: "Chennai",
                      validator: (v) => _validateNotEmpty(v, "City"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _stateController,
                      label: "State",
                      hint: "Tamil Nadu",
                      validator: (v) => _validateNotEmpty(v, "State"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _countryController,
                      label: "Country",
                      hint: "India",
                      validator: (v) => _validateNotEmpty(v, "Country"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _pinController,
                      label: "PinCode",
                      hint: "600100",
                      validator: _validatePincode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rightColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // BANK
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("Bank Details"),
              const SizedBox(height: 10),
              _field(
                controller: _bankNameController,
                label: "Bank Name",
                hint: "HDFC Bank",
                validator: (v) => _validateNotEmpty(v, "Bank Name"),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _branchController,
                      label: "Branch",
                      hint: "Tambaram",
                      validator: (v) => _validateNotEmpty(v, "Branch"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _ifscController,
                      label: "IFSC Code",
                      hint: "HDFC0001234",
                      validator: _validateIFSC,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z]')),
                        LengthLimitingTextInputFormatter(11),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _accNoController,
                label: "Account Number",
                hint: "1234567890",
                validator: (v) => _validateNotEmpty(v, "Account Number"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _upiController,
                label: "UPI ID",
                hint: "fiot@hdfcbank",
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // LICENSE
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("License Details"),
              const SizedBox(height: 10),
              _dateTile(
                label: "License Date",
                value: _licenseDate,
                onPick: () async {
                  final picked = await _pickDate(_licenseDate);
                  if (picked != null) setState(() => _licenseDate = picked);
                },
              ),
              const SizedBox(height: 12),
              _dateTile(
                label: "Renew Date",
                value: _renewDate,
                onPick: () async {
                  final picked = await _pickDate(_renewDate);
                  if (picked != null) setState(() => _renewDate = picked);
                },
              ),
              const SizedBox(height: 12),
              _dateTile(
                label: "Expiry Date",
                value: _expiryDate,
                onPick: () async {
                  final picked = await _pickDate(_expiryDate);
                  if (picked != null) setState(() => _expiryDate = picked);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

