import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fiotplatform_web/Models/Engineer/vendors/vendor_Device_Register_Model.dart';
import 'package:fiotplatform_web/Models/Vendor/get_Vendor_Device_Model.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../Helper/helper.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../../Services/api_service.dart';

/// Vendor Device Details View with working Edit, Delete, and Download/Preview
class VendorDeviceDetailsView extends ConsumerStatefulWidget {
  const VendorDeviceDetailsView({
    super.key,
    required this.deviceData,
  });

  final DeviceApprovalData deviceData;

  @override
  ConsumerState<VendorDeviceDetailsView> createState() =>
      _VendorDeviceDetailsViewState();
}

class _VendorDeviceDetailsViewState
    extends ConsumerState<VendorDeviceDetailsView> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.deviceData;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 1024;

    // Status color
    Color statusColor;
    switch (d.status.toLowerCase()) {
      case 'approved':
        statusColor = const Color(0xFF10B981);
        break;
      case 'rejected':
        statusColor = const Color(0xFFEF4444);
        break;
      case 'pending':
        statusColor = const Color(0xFFF59E0B);
        break;
      default:
        statusColor = const Color(0xFF6B7280);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF2D3748),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.devices_other_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Vendor Device Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Text(
                  'Device ID: VD-${d.deviceId}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        d.status,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                if (d.status == 'Pending') ...[
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _showEditDialog(d),
                    icon: const Icon(Icons.edit_rounded),
                    color: Colors.white,
                    tooltip: 'Edit Device',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isDeleting ? null : () => _confirmDelete(),
                  icon: _isDeleting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.delete_rounded),
                  color: Colors.white,
                  tooltip: 'Delete Device',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: isMobile
                  ? Column(
                children: [
                  _buildLeftColumn(d),
                  const SizedBox(height: 24),
                  _buildRightColumn(d),
                ],
              )
                  : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: _buildLeftColumn(d)),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: _buildRightColumn(d)),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _downloadAll(d),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Download All'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _print(d),
                  icon: const Icon(Icons.print_rounded, size: 18),
                  label: const Text('Print'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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

  Widget _buildLeftColumn(DeviceApprovalData d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Device Title
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${d.deviceName} — ${d.model}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                d.manufacturer,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
              ),
              // const SizedBox(height: 16),
              // Row(
              //   children: [
              //     _infoChip(
              //       icon: Icons.fingerprint_rounded,
              //       label: 'Device ID: VD-${d.deviceId}',
              //     ),
              //     const SizedBox(width: 12),
              //     _infoChip(
              //       icon: Icons.settings_suggest_rounded,
              //       label: d.version,
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Basic Information
        _buildCard(
          title: 'Basic Information',
          child: Column(
            children: [
              _infoRow('Device Name', d.deviceName),
              _infoRow('Model', d.model),
              _infoRow('Manufacturer', d.manufacturer),
              _infoRow('Version', d.version),
              if (d.remarks.isNotEmpty) _infoRow('Remarks', d.remarks),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Verification & Approval
        _buildCard(
          title: 'Verification & Approval',
          child: Column(
            children: [
              _infoRow('Requested On', _formatDate(d.requestedDate)),
              if (d.reviewedBy.isNotEmpty)
                _infoRow(
                  'Reviewed By',
                  '${d.reviewedBy} ${d.reviewedDate != null ? '(${_formatDate(d.reviewedDate.toString())})' : ''}',
                ),
              if (d.approvedBy.isNotEmpty)
                _infoRow('Approved By', d.approvedBy),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn(DeviceApprovalData d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Datasheet & Attachments
        _buildCard(
          title: 'Datasheet & Attachments',
          child: d.datasheetURL.isNotEmpty
              ? _buildFileItem(
            icon: Icons.description_rounded,
            iconColor: const Color(0xFF3B82F6),
            fileName: d.datasheetURL.split('/').last,
            fileSize: '1.2 MB',
            uploadedDate: _formatDate(d.requestedDate),
            fileUrl: d.datasheetURL,
          )
              : _emptyState('No datasheet uploaded'),
        ),
        const SizedBox(height: 24),

        // Other Attachments
        _buildCard(
          title: 'Other Attachments',
          child: d.attachements != null && d.attachements!.fileURL.isNotEmpty
              ? _buildAttachmentItem(
            fileName: d.attachements!.fileName,
            fileUrl: d.attachements!.fileURL,
          )
              : _emptyState('No other attachments'),
        ),
        const SizedBox(height: 24),

        // Bacit & Approval
        _buildCard(
          title: 'Bacit & Approval',
          child: Column(
            children: [
              _infoRow('Requested On', _formatDate(d.requestedDate)),
              if (d.reviewedBy.isNotEmpty)
                _infoRow(
                  'Reviewed By',
                  '${d.reviewedBy} ${d.reviewedDate != null ? '(${_formatDate(d.reviewedDate.toString())})' : ''}',
                ),
              if (d.approvedDate != null)
                _infoRow('Approved On', _formatDate(d.approvedDate.toString())),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileItem({
    required IconData icon,
    required Color iconColor,
    required String fileName,
    required String fileSize,
    required String uploadedDate,
    required String fileUrl,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fileName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'Size: $fileSize  •  Uploaded: $uploadedDate',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => _downloadFile(fileUrl, fileName),
          icon: const Icon(Icons.download_rounded, size: 16),
          label: const Text('Download'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF2563EB),
            side: const BorderSide(color: Color(0xFF2563EB)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () => _previewFile(fileUrl),
          icon: const Icon(Icons.visibility_rounded, size: 16),
          label: const Text('Preview'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF6B7280),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentItem({
    required String fileName,
    required String fileUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.insert_drive_file_rounded, size: 28, color: Color(0xFF6B7280)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName.isEmpty ? fileUrl.split('/').last : fileName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'File/et/cen',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _previewFile(fileUrl),
            icon: const Icon(Icons.visibility_rounded, size: 20),
            tooltip: 'View',
            color: const Color(0xFF6B7280),
          ),
          IconButton(
            onPressed: () => _downloadFile(fileUrl, fileName),
            icon: const Icon(Icons.download_rounded, size: 20),
            tooltip: 'Download',
            color: const Color(0xFF6B7280),
          ),
        ],
      ),
    );
  }

  Widget _infoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF6B7280)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.folder_open_rounded,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String date) {
    if (date.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  // ✅ WORKING: Download file
  void _downloadFile(String url, String fileName) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Downloading: $fileName')),
          );
        }
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error downloading file: $e')),
        );
      }
    }
  }

  // ✅ WORKING: Preview file
  void _previewFile(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening preview: $e')),
        );
      }
    }
  }

  void _downloadAll(DeviceApprovalData d) async {
    // Download datasheet
    if (d.datasheetURL.isNotEmpty) {
      _downloadFile(d.datasheetURL, d.datasheetURL.split('/').last);
    }

    // Download attachments
    if (d.attachements != null && d.attachements!.fileURL.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      _downloadFile(d.attachements!.fileURL, d.attachements!.fileName);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloading all files...')),
      );
    }
  }

  void _print(DeviceApprovalData d) {
    // Implement print functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Print functionality - coming soon')),
    );
  }

  // ✅ WORKING: Show edit dialog
  void _showEditDialog(DeviceApprovalData d) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EditDeviceDialog(deviceData: d),
    );

    if (result == true && mounted) {
      // Refresh and go back
      Navigator.pop(context, true);
    }
  }

  // ✅ WORKING: Confirm delete
  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Delete Device Registration?',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.deviceData.deviceName}"? This will mark the device as inactive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteDevice();
    }
  }

  // ✅ WORKING: Delete device
  Future<void> _deleteDevice() async {
    setState(() => _isDeleting = true);

    try {
      final d = widget.deviceData;
      final cfgNotifier = ref.read(VendorNotifier.notifier);
      final raw = await cfgNotifier.DeleteVendorDeviceRegis(d.deviceId, false);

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

      if (!mounted) return;

      String _asString(dynamic v) => v?.toString() ?? '';
      final dynamic data = response?['Data'];
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      if (msg.toLowerCase().contains('success')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device deleted successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.isEmpty ? 'Delete failed' : msg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }
}

// ✅ Edit Device Dialog
class _EditDeviceDialog extends ConsumerStatefulWidget {
  const _EditDeviceDialog({required this.deviceData});

  final DeviceApprovalData deviceData;

  @override
  ConsumerState<_EditDeviceDialog> createState() => _EditDeviceDialogState();
}

class _EditDeviceDialogState extends ConsumerState<_EditDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _deviceNameCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _manufacturerCtrl;
  late final TextEditingController _versionCtrl;
  late final TextEditingController _remarksCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.deviceData;
    _deviceNameCtrl = TextEditingController(text: d.deviceName);
    _modelCtrl = TextEditingController(text: d.model);
    _manufacturerCtrl = TextEditingController(text: d.manufacturer);
    _versionCtrl = TextEditingController(text: d.version);
    _remarksCtrl = TextEditingController(text: d.remarks);
  }

  @override
  void dispose() {
    _deviceNameCtrl.dispose();
    _modelCtrl.dispose();
    _manufacturerCtrl.dispose();
    _versionCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF59E0B),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_rounded, color: Colors.white),
                  const SizedBox(width: 12),
                  const Text(
                    'Edit Device Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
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
                    children: [
                      _buildTextField('Device Name', _deviceNameCtrl, required: true),
                      const SizedBox(height: 16),
                      _buildTextField('Model', _modelCtrl, required: true),
                      const SizedBox(height: 16),
                      _buildTextField('Manufacturer', _manufacturerCtrl, required: true),
                      const SizedBox(height: 16),
                      _buildTextField('Version', _versionCtrl),
                      const SizedBox(height: 16),
                      _buildTextField('Remarks', _remarksCtrl, maxLines: 3),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _saving ? null : _onSave,
                    icon: _saving
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.save_rounded, size: 18),
                    label: Text(_saving ? 'Saving...' : 'Save Changes'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        bool required = false,
        int maxLines = 1,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(12),
          ),
          validator: required
              ? (v) => v?.trim().isEmpty ?? true ? 'This field is required' : null
              : null,
        ),
      ],
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final d = widget.deviceData;

      // Create update request
      final updateData = VendorDeviceRegistration(
        deviceId: d.deviceId,
        deviceName: _deviceNameCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        manufacturer: _manufacturerCtrl.text.trim(),
        version: _versionCtrl.text.trim(),
        datasheetURL: d.datasheetURL,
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
        attachements: d.attachements != null
            ? Attachments(
          fileName: d.attachements!.fileName,
          fileURL: d.attachements!.fileURL,
        )
            : null,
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

      if (!mounted) return;

      String _asString(dynamic v) => v?.toString() ?? '';
      final dynamic data = response?['Data'];
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      if (msg.toLowerCase().contains('success')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device updated successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.isEmpty ? 'Update failed' : msg)),
        );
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
}