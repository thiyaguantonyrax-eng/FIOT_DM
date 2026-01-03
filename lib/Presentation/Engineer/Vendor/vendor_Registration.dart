import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Models/Engineer/vendors/vendor_Post.dart';
import '../../../Riverpod/dashboard_notifier.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Admin/assign_Client.dart';

/// ✅ Usage:
/// await showVendorRegisterDialog(context, initialData: vendorMap);
Future<bool?> showVendorRegisterDialog(
    BuildContext context, {
      Map<String, dynamic>? initialData,
      bool barrierDismissible = false,
      bool hideFetchSection = false,
    }) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => VendorRegisterDialog(initialData: initialData, hideFetchSection: hideFetchSection,),
  );
}

class VendorRegisterDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;
  final bool hideFetchSection;
  const VendorRegisterDialog({super.key, this.initialData, this.hideFetchSection = false,});

  @override
  ConsumerState createState() => _VendorRegisterDialogState();
}

class _VendorRegisterDialogState extends ConsumerState<VendorRegisterDialog> {
  final _formKey = GlobalKey<FormState>();



  // ---- Vendor basic details ----
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _mobileController = TextEditingController();
  final mobileController = TextEditingController(); // fetch by mobile
  final _emailController = TextEditingController();
  final _gstController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _countryController = TextEditingController();

  // ---- Manufacturing details ----
  final _mfgNameController = TextEditingController();
  final _mfgAddressController = TextEditingController();
  final _mfgPhoneController = TextEditingController();

  // ---- Shipping details ----
  final _shipNameController = TextEditingController();
  final _shipAddressController = TextEditingController();
  final _shipPhoneController = TextEditingController();

  // ---- Bank details ----
  final _bankNameController = TextEditingController();
  final _branchController = TextEditingController();
  final _ifscController = TextEditingController();
  final _accountNoController = TextEditingController();
  final _accountTypeController = TextEditingController();
  final _upiController = TextEditingController();

  // ---- Optional ----
  final _roleController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _imageUrl;
  Uint8List? _imageBytes;
  final ImagePicker _imagePicker = ImagePicker();

  bool _isSubmitting = false;
  bool _isActive = true;

  bool get isEdit => widget.initialData != null;

  bool _isFetching = false;
  String? _error;
  SimpleUser? _fetchedUser;

  static const Color _navy = Color(0xFF0B1020);
  static const Color _cyan = Color(0xFF0EA5E9);

  static const Color _amber = Color(0xFFF59E0B);
  static const Color _orange = Color(0xFFF97316);
  static const Color _green = Color(0xFF22C55E);
  static const Color _blue = Color(0xFF2563EB);
  static const Color _purple = Color(0xFF7C3AED);
  static const Color _slate = Color(0xFF64748B);
  static const Color _teal = Color(0xFF0EA5E9);

  IconData _iconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('vendor code')) return Icons.qr_code_2_rounded;
    if (l.contains('vendor name')) return Icons.apartment_rounded;
    if (l.contains('mobile')) return Icons.call_rounded;
    if (l.contains('email')) return Icons.email_rounded;
    if (l.contains('gst')) return Icons.receipt_long_rounded;
    if (l.contains('pincode') || l.contains('pin')) return Icons.location_on_rounded;
    if (l.contains('country')) return Icons.public_rounded;
    if (l.contains('address')) return Icons.home_work_rounded;

    if (l.contains('manufacturing name')) return Icons.factory_rounded;
    if (l.contains('manufacturing phone')) return Icons.support_agent_rounded;
    if (l.contains('manufacturing address')) return Icons.location_city_rounded;

    if (l.contains('shipping contact')) return Icons.local_shipping_rounded;
    if (l.contains('shipping phone')) return Icons.phone_in_talk_rounded;
    if (l.contains('shipping address')) return Icons.warehouse_rounded;

    if (l.contains('bank name')) return Icons.account_balance_rounded;
    if (l.contains('branch')) return Icons.account_tree_rounded;
    if (l.contains('ifsc')) return Icons.pin_rounded;
    if (l.contains('account number')) return Icons.numbers_rounded;
    if (l.contains('account type')) return Icons.wallet_rounded;
    if (l.contains('upi')) return Icons.qr_code_rounded;

    return Icons.info_outline_rounded;
  }

  Color _colorForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('vendor')) return _purple;
    if (l.contains('mobile') || l.contains('phone')) return _green;
    if (l.contains('email')) return _teal;
    if (l.contains('gst') || l.contains('ifsc') || l.contains('account')) return _amber;
    if (l.contains('address') || l.contains('pincode') || l.contains('country')) return _blue;
    if (l.contains('shipping')) return _orange;
    if (l.contains('manufacturing')) return _green;
    if (l.contains('bank')) return _amber;
    return _slate;
  }

  @override
  void initState() {
    super.initState();

    final init = widget.initialData;
    if (init != null) {
      // -------- Vendor Basic Details --------
      _codeController.text = init['VendorCode']?.toString() ?? '';
      _nameController.text = init['VendorName']?.toString() ?? '';
      _addressController.text = init['Address']?.toString() ?? '';
      _countryController.text = init['Country']?.toString() ?? '';
      _pincodeController.text = init['PinCode']?.toString() ?? '';
      _gstController.text = init['GSTNo']?.toString() ?? '';
      _mobileController.text = init['MobileNo']?.toString() ?? '';
      _emailController.text = init['EmailId']?.toString() ?? '';
      _roleController.text = init['RoleName']?.toString() ?? '';
      _passwordController.text = init['Password']?.toString() ?? '';
      _isActive = (init['IsActive'] == true);

      // -------- Manufacturer --------
      _mfgNameController.text = init['MfgName']?.toString() ?? '';
      _mfgAddressController.text = init['MfgAddress']?.toString() ?? '';
      _mfgPhoneController.text = init['MfgPhoneNo']?.toString() ?? '';

      // -------- Shipping --------
      _shipNameController.text = init['ShipName']?.toString() ?? '';
      _shipAddressController.text = init['ShipAddress']?.toString() ?? '';
      _shipPhoneController.text = init['ShipPhoneNo']?.toString() ?? '';

      _bankNameController.text = init['BankName']?.toString() ?? '';
      _branchController.text = init['Branch']?.toString() ?? '';
      _ifscController.text = init['IFSC_Code']?.toString() ?? '';
      _accountNoController.text = init['AccountNo']?.toString() ?? '';
      _accountTypeController.text = init['AccountType']?.toString() ?? '';
      _upiController.text = init['UPI_ID']?.toString() ?? '';
      _imageUrl = init['ImageUrl']?.toString();
    }

  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _mobileController.dispose();
    mobileController.dispose();
    _emailController.dispose();
    _gstController.dispose();
    _pincodeController.dispose();
    _countryController.dispose();

    _mfgNameController.dispose();
    _mfgAddressController.dispose();
    _mfgPhoneController.dispose();

    _shipNameController.dispose();
    _shipAddressController.dispose();
    _shipPhoneController.dispose();

    _bankNameController.dispose();
    _branchController.dispose();
    _ifscController.dispose();
    _accountNoController.dispose();
    _accountTypeController.dispose();
    _upiController.dispose();

    _roleController.dispose();
    _passwordController.dispose();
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

  Future<void> _fetchUserByMobile() async {
    final mobile = mobileController.text.trim();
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

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageUrl = null; // Clear URL when new image is selected
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }


  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final cfgNotifier = ref.read(VendorNotifier.notifier);

    final int vendorId = int.tryParse(widget.initialData?['VendorId']?.toString() ?? '0') ?? 0;

    final payload = VendorPostModel(
      vendorId: vendorId,
      vendorCode: _codeController.text.trim(),
      vendorName: _nameController.text.trim(),
      address: _addressController.text.trim(),
      roleName: "Vendor", // keep as your logic
      mobileNo: _mobileController.text.trim(),
      emailId: _emailController.text.trim(),
      gstNo: _gstController.text.trim(),
      pinCode: _pincodeController.text.trim(),
      country: _countryController.text.trim(),
      manufacturer: Manufacturer(
        name: _mfgNameController.text.trim(),
        address: _mfgAddressController.text.trim(),
        phoneNo: _mfgPhoneController.text.trim(),
      ),
      shipping: Shipping(
        name: _shipNameController.text.trim(),
        address: _shipAddressController.text.trim(),
        phoneNo: _shipPhoneController.text.trim(),
      ),
      bankDetails: BankDetails(
        bankName: _bankNameController.text.trim(),
        branch: _branchController.text.trim(),
        ifscCode: _ifscController.text.trim(),
        accountNo: _accountNoController.text.trim(),
        accountType: _accountTypeController.text.trim(),
        upiId: _upiController.text.trim(),
      ),
      isActive: _isActive,
      imageUrl: "",
      createdBy: Helper.Engineerid,
      createdDate: "",
    );

    try {
      final raw = isEdit
          ? await cfgNotifier.UpdateVendor(payload)
          : await cfgNotifier.AddVendor(payload);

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

      final int userId = _asInt(response['UserId'] ?? (data is Map ? data['UserId'] : null));
      if (userId > 0) {
        Helper.userId = userId.toString();
      }

      if (!mounted) return;
      final m = msg.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("successfully")) {
        await showLoginSuccessDialog(context);
        if (!mounted) return;
        refresh();
        refresh1();
        Navigator.of(context).pop(true);
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, msg.isEmpty ? "Operation failed" : msg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    int? maxLines,
  }) {
    final icon = _iconForLabel(label);
    final iconColor = _colorForLabel(label);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines ?? 1,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
      keyboardType: keyboardType,
      obscureText: obscure,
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
        suffixIcon: suffixIcon,
      ),
      validator: validator,
    );
  }

  Widget _buildImageSection(Size size) {
    // Get vendor name initials
    String getInitials() {
      final name = _nameController.text.trim();
      if (name.isEmpty) return 'VN';

      final parts = name.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    return _softCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _sectionTitle("Vendor Image"),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _imageBytes == null && (_imageUrl == null || _imageUrl!.isEmpty)
                    ? const Color(0xFFE8EAF6) // Light purple background for initials
                    : const Color(0xFFF8FAFC),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
              ),
              child: _imageBytes != null
                  ? ClipOval(
                child: Image.memory(
                  _imageBytes!,
                  fit: BoxFit.cover,
                ),
              )
                  : _imageUrl != null && _imageUrl!.isNotEmpty
                  ? ClipOval(
                child: Image.network(
                  _imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholderWithInitials(getInitials());
                  },
                ),
              )
                  : _buildPlaceholderWithInitials(getInitials()),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.upload_rounded, size: 18),
            label: Text(
              _imageBytes != null || (_imageUrl != null && _imageUrl!.isNotEmpty)
                  ? 'Change Image'
                  : 'Upload Image',
            ),
            style: TextButton.styleFrom(
              foregroundColor: _cyan,
            ),
          ),
          if (_imageBytes != null || (_imageUrl != null && _imageUrl!.isNotEmpty))
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _imageBytes = null;
                  _imageUrl = null;
                });
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Remove Image'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderWithInitials(String initials) {
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: Color(0xFF5B7FBD),
          letterSpacing: 2,
        ),
      ),
    );
  }
  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo_outlined,
            size: 40,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'Add Photo',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }


  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            t,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0B1020),
            ),
          ),
        ],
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



  @override
  Widget build(BuildContext context) {
    final titleText = isEdit ? "Update Vendor" : "Register Vendor";
    final primaryText = isEdit ? "Update" : "Save";

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                      child: const Icon(Icons.apartment_rounded, color: _cyan, size: 20),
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
                            "Vendor • Manufacturing • Shipping • Bank",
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

              // ---------------- BODY ----------------
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        final twoCol = c.maxWidth >= 860;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // CONDITIONALLY SHOW FETCH SECTION
                            if (!widget.hideFetchSection) ...[
                              _buildFetchCard(),
                              _divider(),
                            ],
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
                          const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
                          const SizedBox(width: 8),
                          Text(
                            _fetchedUser != null
                                ? "Fetched: ${_fetchedUser!.name} • ${_fetchedUser!.mobile}"
                                : widget.hideFetchSection
                                ? "Update vendor information below."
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
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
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

  // @override
  // Widget build(BuildContext context) {
  //
  //   final titleText = isEdit ? "Update Vendor" : "Register Vendor";
  //   final primaryText = isEdit ? "Update" : "Save";
  //
  //   return Dialog(
  //     backgroundColor: Colors.white,
  //     insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  //     child: ConstrainedBox(
  //       constraints: const BoxConstraints(maxWidth: 1060),
  //       child: ClipRRect(
  //         borderRadius: BorderRadius.circular(18),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Container(
  //               padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
  //               decoration: const BoxDecoration(color: _navy),
  //               child: Row(
  //                 children: [
  //                   Container(
  //                     width: 36,
  //                     height: 36,
  //                     decoration: BoxDecoration(
  //                       color: _cyan.withOpacity(.18),
  //                       borderRadius: BorderRadius.circular(12),
  //                     ),
  //                     child: const Icon(Icons.apartment_rounded, color: _cyan, size: 20),
  //                   ),
  //                   const SizedBox(width: 12),
  //                   Expanded(
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           titleText,
  //                           style: const TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 16.5,
  //                             fontWeight: FontWeight.w900,
  //                             letterSpacing: .2,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 2),
  //                         Text(
  //                           "Vendor • Manufacturing • Shipping • Bank",
  //                           style: TextStyle(
  //                             color: Colors.white.withOpacity(.75),
  //                             fontSize: 11.5,
  //                             fontWeight: FontWeight.w700,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   IconButton(
  //                     onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
  //                     icon: const Icon(Icons.close_rounded, color: Colors.white),
  //                     tooltip: "Close",
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             // ---------------- BODY ----------------
  //             Flexible(
  //               child: SingleChildScrollView(
  //                 padding: const EdgeInsets.all(18),
  //                 child: Form(
  //                   key: _formKey,
  //                   child: LayoutBuilder(
  //                     builder: (ctx, c) {
  //                       final twoCol = c.maxWidth >= 860;
  //
  //                       return Column(
  //                         crossAxisAlignment: CrossAxisAlignment.stretch,
  //                         children: [
  //                           _buildFetchCard(),
  //                           _divider(),
  //                           if (twoCol)
  //                             Row(
  //                               crossAxisAlignment: CrossAxisAlignment.start,
  //                               children: [
  //                                 Expanded(child: _leftColumn()),
  //                                 const SizedBox(width: 16),
  //                                 Expanded(child: _rightColumn()),
  //                               ],
  //                             )
  //                           else ...[
  //                             _leftColumn(),
  //                             const SizedBox(height: 16),
  //                             _rightColumn(),
  //                           ],
  //
  //                           const SizedBox(height: 12),
  //                         ],
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ),
  //
  //             Container(
  //               padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
  //               decoration: const BoxDecoration(
  //                 color: Colors.white,
  //                 border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
  //               ),
  //               child: Row(
  //                 children: [
  //                   Expanded(
  //                     child: Row(
  //                       children: [
  //                         const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
  //                         const SizedBox(width: 8),
  //                         Text(
  //                           _fetchedUser != null
  //                               ? "Fetched: ${_fetchedUser!.name} • ${_fetchedUser!.mobile}"
  //                               : "Tip: Fetch by mobile to auto-fill name & email.",
  //                           style: const TextStyle(
  //                             fontWeight: FontWeight.w700,
  //                             color: Color(0xFF64748B),
  //                             fontSize: 11.5,
  //                           ),
  //                           overflow: TextOverflow.ellipsis,
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   const SizedBox(width: 10),
  //                   TextButton(
  //                     onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
  //                     child: const Text("Cancel", style: TextStyle(color: Colors.black)),
  //                   ),
  //                   const SizedBox(width: 10),
  //                   FilledButton.icon(
  //                     onPressed: _isSubmitting ? null : _submit,
  //                     icon: _isSubmitting
  //                         ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
  //                         : const Icon(Icons.save_rounded, size: 18),
  //                     label: Text(_isSubmitting ? "Saving..." : primaryText),
  //                     style: FilledButton.styleFrom(
  //                       backgroundColor: _cyan,
  //                       foregroundColor: Colors.white,
  //                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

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
                  controller: mobileController,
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
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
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
                const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 18),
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
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _leftColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              _buildImageSection(MediaQuery.of(context).size),
              const SizedBox(height: 16),
              _sectionTitle("Vendor Basic"),
              const SizedBox(height: 10),
              _field(
                controller: _nameController,
                label: "Vendor Name",
                hint: "Rax Tech International",
                validator: (v) => _validateNotEmpty(v, "Vendor Name"),
              ),
              const SizedBox(height: 12),
              _field(
                controller: _mobileController,
                label: "Mobile Number",
                hint: "9626170864",
                validator: _validateMobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _emailController,
                label: "Email Address",
                hint: "admin@raxtech.com",
                validator: _validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _field(
                controller: _codeController,
                label: "Vendor Code",
                hint: "VND001",
                validator: (v) => _validateNotEmpty(v, "Vendor Code"),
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
                      controller: _pincodeController,
                      label: "Pincode",
                      hint: "600001",
                      validator: (v) => _validateNotEmpty(v, "Pincode"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _gstController,
                label: "GST Number",
                hint: "33ABCDE1234F1Z5",
                validator: (v) => _validateNotEmpty(v, "GST Number"),
              ),
              const SizedBox(height: 12),
              _field(
                controller: _addressController,
                label: "Vendor Address",
                hint: "No.123, Street Name, Chennai",
                validator: (v) => _validateNotEmpty(v, "Vendor Address"),
                maxLines: 2,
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
        _softCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle("Manufacturing"),
              const SizedBox(height: 10),
              _field(
                controller: _mfgNameController,
                label: "Manufacturing Name",
                hint: "Manufacturing Unit Name",
                validator: (v) => _validateNotEmpty(v, "Manufacturing Name"),
              ),
              const SizedBox(height: 12),
              _field(
                controller: _mfgPhoneController,
                label: "Manufacturing Phone",
                hint: "9000000000",
                validator: _validateMobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _mfgAddressController,
                label: "Manufacturing Address",
                hint: "Factory Address",
                validator: (v) => _validateNotEmpty(v, "Manufacturing Address"),
                maxLines: 2,
              ),

              _divider(),

              _sectionTitle("Shipping"),
              const SizedBox(height: 10),
              _field(
                controller: _shipNameController,
                label: "Shipping Contact Name",
                hint: "Shipping Contact",
                validator: (v) => _validateNotEmpty(v, "Shipping Contact Name"),
              ),
              const SizedBox(height: 12),
              _field(
                controller: _shipPhoneController,
                label: "Shipping Phone",
                hint: "9888888888",
                validator: _validateMobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _shipAddressController,
                label: "Shipping Address",
                hint: "Warehouse Address",
                validator: (v) => _validateNotEmpty(v, "Shipping Address"),
                maxLines: 2,
              ),

              _divider(),

              _sectionTitle("Bank"),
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
                      label: "Branch Name",
                      hint: "Tambaram",
                      validator: (v) => _validateNotEmpty(v, "Branch Name"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _ifscController,
                      label: "IFSC Code",
                      hint: "HDFC0001234",
                      validator: (v) => _validateNotEmpty(v, "IFSC Code"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _accountNoController,
                      label: "Account Number",
                      hint: "1234567890",
                      validator: (v) => _validateNotEmpty(v, "Account Number"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _accountTypeController,
                      label: "Account Type",
                      hint: "Current / Savings",
                      validator: (v) => _validateNotEmpty(v, "Account Type"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _upiController,
                label: "UPI ID",
                hint: "raxtech@hdfcbank",
              ),
            ],
          ),
        ),
      ],
    );
  }

  void refresh() async {
    // keep same logic
    ref.refresh(getAllVendorsById(int.parse(Helper.Engineerid)));
  }

  void refresh1() async {
    // keep same logic
    ref.refresh(getUserRole(Helper.currentMobileNo));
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
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(smallDetail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontSize: 12)),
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
