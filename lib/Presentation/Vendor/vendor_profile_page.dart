// ============================================
// VENDOR PROFILE PAGE - WITH RIVERPOD
// Create file: lib/Presentation/Vendor/vendor_profile_page.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Models/Vendor/vendor_model.dart';
import '../../Riverpod/vendor_profile_riverpad.dart';
import '../Engineer/Vendor/vendor_Registration.dart';

  class VendorProfilePage extends ConsumerStatefulWidget {
    final int vendorId;

    const VendorProfilePage({
      Key? key,
      this.vendorId = 2, // Default vendor ID
    }) : super(key: key);

    @override
    ConsumerState<VendorProfilePage> createState() => _VendorProfilePageState();
  }

  class _VendorProfilePageState extends ConsumerState<VendorProfilePage> {
    @override
    void initState() {
      super.initState();
      // Fetch vendor data on page load
      Future.microtask(
            () => ref.read(vendorProfileProvider.notifier).fetchVendorProfile(widget.vendorId),
      );
    }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final vendorState = ref.watch(vendorProfileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: vendorState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vendorState.error != null
          ? _buildErrorView(size)
          : vendorState.data == null
          ? const Center(child: Text('No data available'))
          : Row(
        children: [
          // _buildMainContent(),
          Expanded(
            child: _buildMainContent(context, size, vendorState.data!),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(Size size) {
    final error = ref.watch(vendorProfileProvider).error;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.02),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: size.width * 0.05, color: Colors.red),
            SizedBox(height: size.height * 0.02),
            Text(
              'Error loading vendor profile',
              style: TextStyle(
                fontSize: size.width * 0.012,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              error ?? 'Unknown error',
              style: TextStyle(fontSize: size.width * 0.01),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: size.height * 0.02),
            ElevatedButton.icon(
              onPressed: () => ref
                  .read(vendorProfileProvider.notifier)
                  .fetchVendorProfile(widget.vendorId),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.02,
                  vertical: size.height * 0.015,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildMainContent(BuildContext context, Size size, VendorProfileData vendor) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildHeader(context, size, vendor),
          _buildProfileHeader(context, size, vendor),
          Padding(
            padding: EdgeInsets.all(size.width * 0.02),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildGeneralInfoCard(size, vendor),
                      SizedBox(height: size.height * 0.02),
                      _buildAddressCard(size, vendor),
                    ],
                  ),
                ),
                SizedBox(width: size.width * 0.02),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildManufacturerCard(size, vendor),
                      SizedBox(height: size.height * 0.02),
                      _buildShippingCard(size, vendor),
                      SizedBox(height: size.height * 0.02),
                      _buildBankDetailsCard(size, vendor),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



    Widget _buildProfileHeader(BuildContext context, Size size, VendorProfileData vendor) {
      return Container(
        padding: EdgeInsets.all(size.width * 0.02),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8EAF6), Color(0xFFC5CAE9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: size.width * 0.04,
              backgroundColor: Colors.white,
              child: Text(
                vendor.vendorName.substring(0, 2).toUpperCase(),
                style: TextStyle(
                  fontSize: size.width * 0.025,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF5B7FBD),
                ),
              ),
            ),
            SizedBox(width: size.width * 0.02),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      vendor.vendorName,
                      style: TextStyle(
                        fontSize: size.width * 0.018,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(width: size.width * 0.008),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.008,
                        vertical: size.height * 0.004,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(size.width * 0.008),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: size.width * 0.01,
                            color: Colors.green[700],
                          ),
                          SizedBox(width: size.width * 0.003),
                          Text(
                            'Active',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontSize: size.width * 0.008,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.004),
                Text(
                  'Vendor - ${vendor.vendorCode}',
                  style: TextStyle(
                    fontSize: size.width * 0.012,
                    color: const Color(0xFF546E7A),
                  ),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () async {
                // Convert VendorProfileData to Map for the dialog
                final vendorMap = {
                  'VendorId': vendor.vendorId,
                  'VendorCode': vendor.vendorCode,
                  'VendorName': vendor.vendorName,
                  'Address': vendor.address,
                  'Country': vendor.country,
                  'PinCode': vendor.pinCode,
                  'GSTNo': vendor.gstNo,
                  'MobileNo': vendor.mobileNo,
                  'EmailId': vendor.emailId,
                  'RoleName': vendor.roleName,
                  'Password': '', // Password is not returned from API
                  'IsActive': vendor.isActive,
                  'MfgName': vendor.manufacturer.name,
                  'MfgAddress': vendor.manufacturer.address,
                  'MfgPhoneNo': vendor.manufacturer.phoneNo,
                  'ShipName': vendor.shipping.name,
                  'ShipAddress': vendor.shipping.address,
                  'ShipPhoneNo': vendor.shipping.phoneNo,
                  'BankName': vendor.bankDetails.bankName,
                  'Branch': vendor.bankDetails.branch,
                  'IFSC_Code': vendor.bankDetails.ifscCode,
                  'AccountNo': vendor.bankDetails.accountNo,
                  'AccountType': vendor.bankDetails.accountType,
                  'UPI_ID': vendor.bankDetails.upiId,
                  'ImageUrl': vendor.imageUrl,
                };

                final result = await showVendorRegisterDialog(
                  context,
                  initialData: vendorMap,
                  hideFetchSection: true, // Hide the fetch section
                );

                // Refresh the vendor profile if the update was successful
                if (result == true) {
                  ref.read(vendorProfileProvider.notifier).fetchVendorProfile(widget.vendorId);
                }
              },
              icon: Icon(Icons.edit, size: size.width * 0.012),
              label: Text('Edit', style: TextStyle(fontSize: size.width * 0.01)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF5B7FBD),
                elevation: 0,
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.015,
                  vertical: size.height * 0.012,
                ),
              ),
            ),
          ],
        ),
      );
    }

  // Widget _buildProfileHeader(BuildContext context, Size size, VendorProfileData vendor) {
  //   return Container(
  //     padding: EdgeInsets.all(size.width * 0.02),
  //     decoration: const BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [Color(0xFFE8EAF6), Color(0xFFC5CAE9)],
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //       ),
  //     ),
  //     child: Row(
  //       children: [
  //         CircleAvatar(
  //           radius: size.width * 0.04,
  //           backgroundColor: Colors.white,
  //           child: Text(
  //             vendor.vendorName.substring(0, 2).toUpperCase(),
  //             style: TextStyle(
  //               fontSize: size.width * 0.025,
  //               fontWeight: FontWeight.bold,
  //               color: const Color(0xFF5B7FBD),
  //             ),
  //           ),
  //         ),
  //         SizedBox(width: size.width * 0.02),
  //         Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               children: [
  //                 Text(
  //                   vendor.vendorName,
  //                   style: TextStyle(
  //                     fontSize: size.width * 0.018,
  //                     fontWeight: FontWeight.bold,
  //                     color: const Color(0xFF2C3E50),
  //                   ),
  //                 ),
  //                 SizedBox(width: size.width * 0.008),
  //                 Container(
  //                   padding: EdgeInsets.symmetric(
  //                     horizontal: size.width * 0.008,
  //                     vertical: size.height * 0.004,
  //                   ),
  //                   decoration: BoxDecoration(
  //                     color: const Color(0xFFE8F5E9),
  //                     borderRadius: BorderRadius.circular(size.width * 0.008),
  //                   ),
  //                   child: Row(
  //                     children: [
  //                       Icon(
  //                         Icons.check_circle,
  //                         size: size.width * 0.01,
  //                         color: Colors.green[700],
  //                       ),
  //                       SizedBox(width: size.width * 0.003),
  //                       Text(
  //                         'Active',
  //                         style: TextStyle(
  //                           color: Colors.green[700],
  //                           fontSize: size.width * 0.008,
  //                           fontWeight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             SizedBox(height: size.height * 0.004),
  //             Text(
  //               'Vendor - ${vendor.vendorCode}',
  //               style: TextStyle(
  //                 fontSize: size.width * 0.012,
  //                 color: const Color(0xFF546E7A),
  //               ),
  //             ),
  //           ],
  //         ),
  //         const Spacer(),
  //         ElevatedButton.icon(
  //           onPressed: () {},
  //           icon: Icon(Icons.edit, size: size.width * 0.012),
  //           label: Text('Edit', style: TextStyle(fontSize: size.width * 0.01)),
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.white,
  //             foregroundColor: const Color(0xFF5B7FBD),
  //             elevation: 0,
  //             padding: EdgeInsets.symmetric(
  //               horizontal: size.width * 0.015,
  //               vertical: size.height * 0.012,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildGeneralInfoCard(Size size, VendorProfileData vendor) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.008),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey[600], size: size.width * 0.012),
              SizedBox(width: size.width * 0.005),
              Text(
                'General Information',
                style: TextStyle(
                  fontSize: size.width * 0.012,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Divider(height: size.height * 0.024),
          _buildInfoRow('Vendor ID', vendor.vendorCode, size),
          _buildInfoRow('Vendor Code', vendor.mobileNo, size),
          _buildInfoRow('Email', vendor.emailId, size),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Size size, VendorProfileData vendor) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.008),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: Colors.grey[600], size: size.width * 0.012),
              SizedBox(width: size.width * 0.005),
              Text(
                'Address',
                style: TextStyle(
                  fontSize: size.width * 0.012,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Divider(height: size.height * 0.024),
          _buildInfoRow('Address', vendor.address, size),
          _buildInfoRow('Pin Code', vendor.pinCode, size),
          _buildInfoRow('Country', vendor.country, size),
          _buildInfoRow('Role', vendor.roleName, size),
          _buildInfoRow('Date Joined', vendor.createdDate.isNotEmpty ? vendor.createdDate : '23 Dec 2025', size),
        ],
      ),
    );
  }

  Widget _buildManufacturerCard(Size size, VendorProfileData vendor) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.008),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.factory_outlined, color: Colors.grey[600], size: size.width * 0.012),
              SizedBox(width: size.width * 0.005),
              Text(
                'Manufacturer',
                style: TextStyle(
                  fontSize: size.width * 0.012,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Divider(height: size.height * 0.024),
          _buildInfoRow('Manufacturer Name', vendor.manufacturer.name, size),
          _buildInfoRow('Address', vendor.manufacturer.address, size),
          _buildInfoRow('Phone No', vendor.manufacturer.phoneNo, size),
        ],
      ),
    );
  }

  Widget _buildShippingCard(Size size, VendorProfileData vendor) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.008),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.local_shipping_outlined, color: Colors.grey[600], size: size.width * 0.012),
                  SizedBox(width: size.width * 0.005),
                  Text(
                    'Shipping',
                    style: TextStyle(
                      fontSize: size.width * 0.012,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: Text('View All >', style: TextStyle(fontSize: size.width * 0.009)),
              ),
            ],
          ),
          Divider(height: size.height * 0.024),
          _buildInfoRow('Shipping Company', vendor.shipping.name, size),
          _buildInfoRow('Address', vendor.shipping.address, size),
          _buildInfoRow('Phone No', vendor.shipping.phoneNo, size),
        ],
      ),
    );
  }

  Widget _buildBankDetailsCard(Size size, VendorProfileData vendor) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.008),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance, color: Colors.grey[600], size: size.width * 0.012),
                  SizedBox(width: size.width * 0.005),
                  Text(
                    'Bank Details',
                    style: TextStyle(
                      fontSize: size.width * 0.012,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: Text('View All >', style: TextStyle(fontSize: size.width * 0.009)),
              ),
            ],
          ),
          Divider(height: size.height * 0.024),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                children: [
                  _buildTableHeader('Bank Name', size),
                  _buildTableHeader('Branch', size),
                  _buildTableHeader('Account Type', size),
                  _buildTableHeader('IFSC Code', size),
                ],
              ),
              TableRow(
                children: [
                  _buildTableCell(vendor.bankDetails.bankName, size),
                  _buildTableCell(vendor.bankDetails.branch, size),
                  _buildTableCell(vendor.bankDetails.accountType, size),
                  _buildTableCell(vendor.bankDetails.ifscCode, size),
                ],
              ),
            ],
          ),
          SizedBox(height: size.height * 0.016),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(2),
            },
            children: [
              TableRow(
                children: [
                  _buildTableHeader('IFSC Code', size),
                  _buildTableHeader('UPI', size),
                  const SizedBox(),
                ],
              ),
              TableRow(
                children: [
                  _buildTableCell(vendor.bankDetails.accountNo, size),
                  _buildTableCell(vendor.bankDetails.upiId, size),
                  Padding(
                    padding: EdgeInsets.all(size.width * 0.005),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700], size: size.width * 0.01),
                        SizedBox(width: size.width * 0.003),
                        Text(
                          'Verified',
                          style: TextStyle(fontSize: size.width * 0.008),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Size size) {
    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.016),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: size.width * 0.12,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: size.width * 0.01,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: size.width * 0.01,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text, Size size) {
    return Padding(
      padding: EdgeInsets.all(size.width * 0.005),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: size.width * 0.009,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, Size size) {
    return Padding(
      padding: EdgeInsets.all(size.width * 0.005),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size.width * 0.009,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}