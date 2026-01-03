import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fiotplatform_web/Models/Engineer/vendors/vendor_Device_Register_Model.dart';
import 'package:fiotplatform_web/Models/Vendor/get_Vendor_Device_Model.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

const Color kBtn = Color(0xFF6B7280);
const Color kViewMode = Color(0xFF0EA5E9);
const Color kEditMode = Color(0xFFF59E0B);
const Color kDeleteColor = Color(0xFFDC2626);

/// Shows a dialog to VIEW or EDIT a vendor device registration
/// 
/// Parameters:
/// - [context]: BuildContext
/// - [deviceData]: DeviceApprovalData from the list (view mode)
/// - [isViewMode]: true = read-only view, false = edit mode (default: true)
Future<bool?> showVendorDeviceViewEditDialog(
  BuildContext context, {
  required DeviceApprovalData deviceData,
  bool isViewMode = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _VendorDeviceViewEditDialog(
      deviceData: deviceData,
      initialViewMode: isViewMode,
    ),
  );
}

class _VendorDeviceViewEditDialog extends ConsumerStatefulWidget {
  const _VendorDeviceViewEditDialog({
    required this.deviceData,
    required this.initialViewMode,
  });

  final DeviceApprovalData deviceData;
  final bool initialViewMode;

  @override
  ConsumerState<_VendorDeviceViewEditDialog> createState() =>
      _VendorDeviceViewEditDialogState();
}

class _VendorDeviceViewEditDialogState
    extends ConsumerState<_VendorDeviceViewEditDialog> {
  final _formKey = GlobalKey<FormState>();

  // Editable fields
  late final TextEditingController _deviceNameCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _manufacturerCtrl;
  late final TextEditingController _versionCtrl;
  late final TextEditingController _remarksCtrl;
  late final TextEditingController _datasheetUrlCtrl;
  late final TextEditingController _attachmentNameCtrl;
  late final TextEditingController _attachmentUrlCtrl;

  bool _isViewMode = true;
  bool _saving = false;
  bool _deleting = false;
  bool _uploadingDatasheet = false;
  bool _uploadingAttachment = false;

  @override
  void initState() {
    super.initState();
    _isViewMode = widget.initialViewMode;

    final d = widget.deviceData;
    _deviceNameCtrl = TextEditingController(text: d.deviceName);
    _modelCtrl = TextEditingController(text: d.model);
    _manufacturerCtrl = TextEditingController(text: d.manufacturer);
    _versionCtrl = TextEditingController(text: d.version);
    _remarksCtrl = TextEditingController(text: d.remarks);
    _datasheetUrlCtrl = TextEditingController(text: d.datasheetURL);

    _attachmentNameCtrl = TextEditingController(
      text: d.attachements?.fileName ?? '',
    );
    _attachmentUrlCtrl = TextEditingController(
      text: d.attachements?.fileURL ?? '',
    );
  }

  @override
  void dispose() {
    _deviceNameCtrl.dispose();
    _modelCtrl.dispose();
    _manufacturerCtrl.dispose();
    _versionCtrl.dispose();
    _remarksCtrl.dispose();
    _datasheetUrlCtrl.dispose();
    _attachmentNameCtrl.dispose();
    _attachmentUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.deviceData;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: isMobile ? width * 0.95 : 900,
        constraints: const BoxConstraints(maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: _isViewMode ? kViewMode.withOpacity(0.1) : kEditMode.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: _isViewMode ? kViewMode : kEditMode,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _isViewMode ? kViewMode : kEditMode,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _isViewMode ? Icons.visibility_rounded : Icons.edit_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isViewMode ? 'View Device Details' : 'Edit Device Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: _isViewMode ? kViewMode : kEditMode,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Device ID: ${d.deviceId}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      _buildStatusSection(d),
                      const SizedBox(height: 20),

                      // Device Information Section
                      _sectionHeader(
                        title: 'Device Information',
                        subtitle: _isViewMode
                            ? 'View device details'
                            : 'Edit device basic information',
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        label: 'Device Name',
                        controller: _deviceNameCtrl,
                        enabled: !_isViewMode,
                        validator: (v) =>
                            v?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Model',
                              controller: _modelCtrl,
                              enabled: !_isViewMode,
                              validator: (v) =>
                                  v?.trim().isEmpty ?? true ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Version',
                              controller: _versionCtrl,
                              enabled: !_isViewMode,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        label: 'Manufacturer',
                        controller: _manufacturerCtrl,
                        enabled: !_isViewMode,
                        validator: (v) =>
                            v?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 20),

                      // Datasheet Section
                      _sectionHeader(
                        title: 'Datasheet',
                        subtitle: _isViewMode
                            ? 'Datasheet document'
                            : 'Upload or update datasheet',
                      ),
                      const SizedBox(height: 12),

                      _buildDatasheetField(),
                      const SizedBox(height: 20),

                      // Attachments Section
                      _sectionHeader(
                        title: 'Attachments',
                        subtitle: _isViewMode
                            ? 'Additional attachments'
                            : 'Upload or update attachments',
                      ),
                      const SizedBox(height: 12),

                      _buildAttachmentField(),
                      const SizedBox(height: 20),

                      // Remarks Section
                      _sectionHeader(
                        title: 'Remarks',
                        subtitle: 'Additional notes',
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        label: 'Remarks',
                        controller: _remarksCtrl,
                        enabled: !_isViewMode,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 20),

                      // Read-only fields (timestamps)
                      if (!_isViewMode) ...[
                        _sectionHeader(
                          title: 'System Information',
                          subtitle: 'Read-only fields',
                        ),
                        const SizedBox(height: 12),
                      ],

                      _buildReadOnlyInfo(d),
                    ],
                  ),
                ),
              ),
            ),

            // Footer with Edit, Delete, and Update buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF7FAFC),
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  if (_isViewMode)
                    Expanded(
                      child: Text(
                        'Status: ${d.status} • ${d.isActive ? "Active" : "Inactive"}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    )
                  else
                    const Expanded(
                      child: Text(
                        'Update editable fields only',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  const SizedBox(width: 12),
                  
                  // View Mode: Edit and Delete buttons
                  if (_isViewMode) ...[
                    // Edit Button (only for Pending status)
                    if (d.status == 'Pending')
                      OutlinedButton.icon(
                        onPressed: _saving || _deleting
                            ? null
                            : () {
                                setState(() {
                                  _isViewMode = false;
                                });
                              },
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kEditMode,
                          side: const BorderSide(color: kEditMode),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    
                    // Delete Button
                    OutlinedButton.icon(
                      onPressed: _saving || _deleting ? null : () => _confirmDelete(d),
                      icon: _deleting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_rounded, size: 18),
                      label: Text(_deleting ? 'Deleting...' : 'Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kDeleteColor,
                        side: const BorderSide(color: kDeleteColor),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],

                  // Edit Mode: View and Update buttons
                  if (!_isViewMode) ...[
                    OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () {
                              setState(() {
                                _isViewMode = true;
                              });
                            },
                      icon: const Icon(Icons.visibility_rounded, size: 18),
                      label: const Text('View'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kViewMode,
                        side: const BorderSide(color: kViewMode),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _saving ? null : _onUpdate,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_saving ? 'Updating...' : 'Update'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kEditMode,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _saving || _deleting ? null : () => Navigator.pop(context),
                    style: TextButton.styleFrom(foregroundColor: Colors.black),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection(DeviceApprovalData d) {
    Color statusColor;
    IconData statusIcon;

    switch (d.status.toLowerCase()) {
      case 'approved':
        statusColor = const Color(0xFF16A34A);
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'rejected':
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.cancel_rounded;
        break;
      case 'pending':
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.pending_rounded;
        break;
      default:
        statusColor = const Color(0xFF64748B);
        statusIcon = Icons.info_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status: ${d.status}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
                if (d.requestedDate.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Requested: ${d.requestedDate}',
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor.withOpacity(0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: d.isActive ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              d.isActive ? 'Active' : 'Inactive',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    String? subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: Color(0xFF111827),
          ),
        ),
        if (subtitle != null && subtitle.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 13,
            color: enabled ? Colors.black : const Color(0xFF64748B),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled ? Colors.white : const Color(0xFFF1F5F9),
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDatasheetField() {
    final hasDatasheet = _datasheetUrlCtrl.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            hasDatasheet ? Icons.description_rounded : Icons.upload_file_rounded,
            color: hasDatasheet ? const Color(0xFF0EA5E9) : const Color(0xFF9CA3AF),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasDatasheet ? 'Datasheet Uploaded' : 'No Datasheet',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                if (hasDatasheet) ...[
                  const SizedBox(height: 4),
                  Text(
                    _datasheetUrlCtrl.text.split('/').last,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (!_isViewMode) ...[
            if (_uploadingDatasheet)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                onPressed: _pickDatasheet,
                icon: const Icon(Icons.upload_rounded),
                tooltip: 'Upload Datasheet',
                color: const Color(0xFF0EA5E9),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachmentField() {
    final hasAttachment = _attachmentUrlCtrl.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            hasAttachment ? Icons.attach_file_rounded : Icons.add_link_rounded,
            color: hasAttachment ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasAttachment ? 'Attachment Added' : 'No Attachment',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                if (hasAttachment) ...[
                  const SizedBox(height: 4),
                  Text(
                    _attachmentNameCtrl.text.isEmpty
                        ? _attachmentUrlCtrl.text.split('/').last
                        : _attachmentNameCtrl.text,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (!_isViewMode) ...[
            if (_uploadingAttachment)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                onPressed: _pickAttachment,
                icon: const Icon(Icons.upload_rounded),
                tooltip: 'Upload Attachment',
                color: const Color(0xFF16A34A),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadOnlyInfo(DeviceApprovalData d) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _readOnlyRow('Requested Date', d.requestedDate),
          if (d.reviewedDate != null) _readOnlyRow('Reviewed Date', d.reviewedDate.toString()),
          if (d.approvedDate != null) _readOnlyRow('Approved Date', d.approvedDate.toString()),
          if (d.verifiedDate != null) _readOnlyRow('Verified Date', d.verifiedDate.toString()),
          _readOnlyRow('Flag', d.flag.toString()),
        ],
      ),
    );
  }

  Widget _readOnlyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDatasheet() async {
    setState(() => _uploadingDatasheet = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _datasheetUrlCtrl.text = file.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    } finally {
      setState(() => _uploadingDatasheet = false);
    }
  }

  Future<void> _pickAttachment() async {
    setState(() => _uploadingAttachment = true);
    try {
      final result = await FilePicker.platform.pickFiles();

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _attachmentNameCtrl.text = file.name;
          _attachmentUrlCtrl.text = file.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    } finally {
      setState(() => _uploadingAttachment = false);
    }
  }

  Future<void> _confirmDelete(DeviceApprovalData d) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: kDeleteColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_rounded,
                color: kDeleteColor,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Delete Device Registration?',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to delete "${d.deviceName}"? This will mark the device as inactive.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: kDeleteColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await _onDelete(d);
    }
  }

  Future<void> _onDelete(DeviceApprovalData d) async {
    setState(() => _deleting = true);

    try {
      final cfgNotifier = ref.read(VendorNotifier.notifier);
      final raw = await cfgNotifier.DeleteVendorDeviceRegis(
        d.deviceId,
        false, // Set isActive to false (soft delete)
      );

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return jsonDecode(s) as Map<String, dynamic>;
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
        Helper.showOverlayErrorMessage(context, 'Invalid response');
        return;
      }

      String _asString(dynamic v) => v?.toString() ?? '';

      final dynamic data = response['Data'];
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      if (!mounted) return;

      if (msg.toLowerCase().contains('success')) {
        await _showSuccessDialog('Deleted Successfully', 'Device has been marked as inactive');
        // Refresh the list
        ref.invalidate(getAllVendorDevicesRegister);
        if (mounted) Navigator.pop(context, true);
      } else {
        Helper.showOverlayErrorMessage(context, msg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _onUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final d = widget.deviceData;

      // Create VendorDeviceRegistration object for update
      final updateData = VendorDeviceRegistration(
        deviceId: d.deviceId,
        deviceName: _deviceNameCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        manufacturer: _manufacturerCtrl.text.trim(),
        version: _versionCtrl.text.trim(),
        datasheetURL: _datasheetUrlCtrl.text.trim(),
        requestBy: int.tryParse(Helper.userId) ?? 0,
        requestedDate: d.requestedDate,
        reviewedDate: d.reviewedDate?.toIso8601String() ?? '',
        reviewedBy: d.reviewedBy,
        approvedDate: d.approvedDate?.toIso8601String() ?? '',
        approvedBy: d.approvedBy,
        approvedKey: d.approvedKey,
        verifiedDate: d.verifiedDate?.toIso8601String() ?? '',
        verifiedBy: d.verifiedBy,
        verifiedKey: d.verifiedKey,
        flag: d.flag,
        status: d.status,
        rejectedDate: d.rejectedDate,
        rejectedBy: d.rejectedBy,
        readytoUse: d.readyToUse != null
            ? ReadyToUse(
                date: d.readyToUse!.date ?? '',
                flag: d.readyToUse!.flag ?? 0,
              )
            : null,
        remarks: _remarksCtrl.text.trim(),
        isActive: d.isActive,
        attachements: Attachments(
          fileName: _attachmentNameCtrl.text.trim(),
          fileURL: _attachmentUrlCtrl.text.trim(),
        ),
      );

      final cfgNotifier = ref.read(VendorNotifier.notifier);
      final raw = await cfgNotifier.UpdateVendorDeviceRegis(updateData);

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return jsonDecode(s) as Map<String, dynamic>;
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
        Helper.showOverlayErrorMessage(context, 'Invalid response');
        return;
      }

      String _asString(dynamic v) => v?.toString() ?? '';

      final dynamic data = response['Data'];
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      if (!mounted) return;

      if (msg.toLowerCase().contains('success')) {
        await _showSuccessDialog('Updated Successfully', 'Device details have been updated');
        // Refresh the list
        ref.invalidate(getAllVendorDevicesRegister);
        if (mounted) Navigator.pop(context, true);
      } else {
        Helper.showOverlayErrorMessage(context, msg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSuccessDialog(String title, String message) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFEFFAF1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF16A34A),
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
