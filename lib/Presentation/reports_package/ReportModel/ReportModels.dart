// ReportModels.dart - Complete Data Models for All Reports

import 'dart:convert';
import 'package:flutter/material.dart'; // For Color in LiveDeviceItem

// ==================== DEVICE REGISTRATION STATUS REPORT ====================
class DeviceRegistrationReportResponse {
  final String jsonId;
  final String userId;
  final DeviceRegistrationStatusReport data;

  DeviceRegistrationReportResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceRegistrationReportResponse.fromJson(Map<String, dynamic> json) {
    return DeviceRegistrationReportResponse(
      jsonId: json['JsonId'] ?? json['jsonId'] ?? '',
      userId: json['UserId'] ?? json['userId'] ?? '',
      data: DeviceRegistrationStatusReport.fromJson(json['Data'] ?? json['data'] ?? {}),
    );
  }
}

class DeviceRegistrationStatusReport {
  final int vendorId;
  final int total;
  final List<DeviceStatusGroup> groups;

  DeviceRegistrationStatusReport({
    required this.vendorId,
    required this.total,
    required this.groups,
  });

  factory DeviceRegistrationStatusReport.fromJson(Map<String, dynamic> json) {
    return DeviceRegistrationStatusReport(
      vendorId: json['vendorId'] ?? 0,
      total: json['total'] ?? 0,
      groups: (json['groups'] as List?)?.map((e) => DeviceStatusGroup.fromJson(e)).toList() ?? [],
    );
  }
}

class DeviceStatusGroup {
  final String status;
  final int count;
  final List<RegistrationDevice> items;

  DeviceStatusGroup({
    required this.status,
    required this.count,
    required this.items,
  });

  factory DeviceStatusGroup.fromJson(Map<String, dynamic> json) {
    return DeviceStatusGroup(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
      items: (json['items'] as List?)?.map((e) => RegistrationDevice.fromJson(e)).toList() ?? [],
    );
  }
}

class RegistrationDevice {
  final int deviceId;
  final String deviceName;
  final String model;
  final String manufacturer;
  final String version;
  final String datasheetURL;
  final int requestBy;
  final String requestedDate;
  final String reviewedDate;
  final String reviewedBy;
  final String approvedDate;
  final String approvedBy;
  final String approvedKey;
  final String verifiedDate;
  final String verifiedBy;
  final String verifiedKey;
  final int flag;
  final String status;
  final String rejectedDate;
  final String rejectedBy;
  final ReadyToUseInfo readytoUse;
  final String remarks;
  final bool isActive;
  final Attachments? attachements;

  RegistrationDevice({
    required this.deviceId,
    required this.deviceName,
    required this.model,
    required this.manufacturer,
    required this.version,
    required this.datasheetURL,
    required this.requestBy,
    required this.requestedDate,
    required this.reviewedDate,
    required this.reviewedBy,
    required this.approvedDate,
    required this.approvedBy,
    required this.approvedKey,
    required this.verifiedDate,
    required this.verifiedBy,
    required this.verifiedKey,
    required this.flag,
    required this.status,
    required this.rejectedDate,
    required this.rejectedBy,
    required this.readytoUse,
    required this.remarks,
    required this.isActive,
    this.attachements,
  });

  factory RegistrationDevice.fromJson(Map<String, dynamic> json) {
    return RegistrationDevice(
      deviceId: json['DeviceId'] ?? json['deviceId'] ?? 0,
      deviceName: json['DeviceName'] ?? json['deviceName'] ?? '',
      model: json['Model'] ?? json['model'] ?? '',
      manufacturer: json['Manufacturer'] ?? json['manufacturer'] ?? '',
      version: json['Version'] ?? json['version'] ?? '',
      datasheetURL: json['DatasheetURL'] ?? json['datasheetURL'] ?? '',
      requestBy: json['RequestBy'] ?? json['requestBy'] ?? 0,
      requestedDate: json['RequestedDate'] ?? json['requestedDate'] ?? '',
      reviewedDate: json['ReviewedDate'] ?? json['reviewedDate'] ?? '',
      reviewedBy: json['ReviewedBy'] ?? json['reviewedBy'] ?? '',
      approvedDate: json['ApprovedDate'] ?? json['approvedDate'] ?? '',
      approvedBy: json['ApprovedBy'] ?? json['approvedBy'] ?? '',
      approvedKey: json['ApprovedKey'] ?? json['approvedKey'] ?? '',
      verifiedDate: json['VerifiedDate'] ?? json['verifiedDate'] ?? '',
      verifiedBy: json['VerifiedBy'] ?? json['verifiedBy'] ?? '',
      verifiedKey: json['VerifiedKey'] ?? json['verifiedKey'] ?? '',
      flag: json['Flag'] ?? json['flag'] ?? 0,
      status: json['Status'] ?? json['status'] ?? '',
      rejectedDate: json['RejectedDate'] ?? json['rejectedDate'] ?? '',
      rejectedBy: json['RejectedBy'] ?? json['rejectedBy'] ?? '',
      readytoUse: ReadyToUseInfo.fromJson(json['ReadytoUse'] ?? json['readytoUse'] ?? {}),
      remarks: json['Remarks'] ?? json['remarks'] ?? '',
      isActive: json['IsActive'] ?? json['isActive'] ?? true,
      attachements: json['Attachements'] != null || json['attachements'] != null
          ? Attachments.fromJson(json['Attachements'] ?? json['attachements'])
          : null,
    );
  }
}

class ReadyToUseInfo {
  final String date;
  final int flag;

  ReadyToUseInfo({required this.date, required this.flag});

  factory ReadyToUseInfo.fromJson(Map<String, dynamic> json) {
    return ReadyToUseInfo(
      date: json['Date'] ?? json['date'] ?? '',
      flag: json['Flag'] ?? json['flag'] ?? 0,
    );
  }
}

class Attachments {
  final String fileName;
  final String fileURL;

  Attachments({required this.fileName, required this.fileURL});

  factory Attachments.fromJson(Map<String, dynamic> json) {
    return Attachments(
      fileName: json['FileName'] ?? json['fileName'] ?? '',
      fileURL: json['FileURL'] ?? json['fileURL'] ?? '',
    );
  }
}

// ==================== ORDER STATUS REPORT ====================
class OrderStatusReportResponse {
  final String jsonId;
  final String userId;
  final OrderStatusReport data;

  OrderStatusReportResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory OrderStatusReportResponse.fromJson(Map<String, dynamic> json) {
    return OrderStatusReportResponse(
      jsonId: json['JsonId'] ?? json['jsonId'] ?? '',
      userId: json['UserId'] ?? json['userId'] ?? '',
      data: OrderStatusReport.fromJson(json['Data'] ?? json['data'] ?? {}),
    );
  }
}

class OrderStatusReport {
  final int vendorId;
  final int totalOrders;
  final List<OrderStatusGroup> groups;

  OrderStatusReport({
    required this.vendorId,
    required this.totalOrders,
    required this.groups,
  });

  factory OrderStatusReport.fromJson(Map<String, dynamic> json) {
    return OrderStatusReport(
      vendorId: json['vendorId'] ?? 0,
      totalOrders: json['totalOrders'] ?? 0,
      groups: (json['groups'] as List?)?.map((e) => OrderStatusGroup.fromJson(e)).toList() ?? [],
    );
  }
}

class OrderStatusGroup {
  final String orderStatus;
  final int count;
  final List<OrderItem> orders;

  OrderStatusGroup({
    required this.orderStatus,
    required this.count,
    required this.orders,
  });

  factory OrderStatusGroup.fromJson(Map<String, dynamic> json) {
    return OrderStatusGroup(
      orderStatus: json['orderStatus'] ?? '',
      count: json['count'] ?? 0,
      orders: (json['orders'] as List?)?.map((e) => OrderItem.fromJson(e)).toList() ?? [],
    );
  }
}

class OrderItem {
  final int ekartId;
  final int userId;
  final String orderId;
  final num price;
  final num shipping;
  final num totalTax;
  final num platformFee;
  final num totalPrice;
  final num discount;
  final String paymentStatus;
  final String orderStatus;
  final String orderPlacedOn;
  final String address;
  final String? pincode;
  final String? country;
  final List<DeviceItem> deviceList;
  final bool isActive;
  final int shippingDays;

  OrderItem({
    required this.ekartId,
    required this.userId,
    required this.orderId,
    required this.price,
    required this.shipping,
    required this.totalTax,
    required this.platformFee,
    required this.totalPrice,
    required this.discount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.orderPlacedOn,
    required this.address,
    this.pincode,
    this.country,
    required this.deviceList,
    required this.isActive,
    required this.shippingDays,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      ekartId: json['EkartId'] ?? json['ekartId'] ?? 0,
      userId: json['UserId'] ?? json['userId'] ?? 0,
      orderId: json['OrderId'] ?? json['orderId'] ?? '',
      price: json['Price'] ?? json['price'] ?? 0,
      shipping: json['Shipping'] ?? json['shipping'] ?? 0,
      totalTax: json['TotalTax'] ?? json['totalTax'] ?? 0,
      platformFee: json['PlatformFee'] ?? json['platformFee'] ?? 0,
      totalPrice: json['TotalPrice'] ?? json['totalPrice'] ?? 0,
      discount: json['Discount'] ?? json['discount'] ?? 0,
      paymentStatus: json['PaymentStatus'] ?? json['paymentStatus'] ?? '',
      orderStatus: json['OrderStatus'] ?? json['orderStatus'] ?? '',
      orderPlacedOn: json['OrderPlacedOn'] ?? json['orderPlacedOn'] ?? '',
      address: json['Address'] ?? json['address'] ?? '',
      pincode: json['Pincode'] ?? json['pincode'],
      country: json['Country'] ?? json['country'],
      deviceList: (json['DeviceList'] as List?)?.map((e) => DeviceItem.fromJson(e)).toList() ?? [],
      isActive: json['IsActive'] ?? json['isActive'] ?? true,
      shippingDays: json['ShippingDays'] ?? json['shippingDays'] ?? 0,
    );
  }
}

class DeviceItem {
  final int edgeId;
  final String productName;
  final num price;
  final int quantity;
  final String manufacturer;
  final String? productImg;

  DeviceItem({
    required this.edgeId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.manufacturer,
    this.productImg,
  });

  factory DeviceItem.fromJson(Map<String, dynamic> json) {
    return DeviceItem(
      edgeId: json['EdgeId'] ?? json['edgeId'] ?? 0,
      productName: json['ProductName'] ?? json['productName'] ?? '',
      price: json['Price'] ?? json['price'] ?? 0,
      quantity: json['Quantity'] ?? json['quantity'] ?? 0,
      manufacturer: json['Manufacturer'] ?? json['manufacturer'] ?? '',
      productImg: json['ProductImg'] ?? json['productImg'],
    );
  }
}

// ==================== SUBSCRIPTION REPORT ====================
class SubscriptionReportResponse {
  final String jsonId;
  final String userId;
  final SubscriptionStatusReport data;

  SubscriptionReportResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory SubscriptionReportResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionReportResponse(
      jsonId: json['JsonId'] ?? json['jsonId'] ?? '',
      userId: json['UserId'] ?? json['userId'] ?? '',
      data: SubscriptionStatusReport.fromJson(json['Data'] ?? json['data'] ?? {}),
    );
  }
}

class SubscriptionStatusReport {
  final int vendorId;
  final int total;
  final List<SubscriptionStatusGroup> groups;

  SubscriptionStatusReport({
    required this.vendorId,
    required this.total,
    required this.groups,
  });

  factory SubscriptionStatusReport.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatusReport(
      vendorId: json['vendorId'] ?? 0,
      total: json['total'] ?? 0,
      groups: (json['groups'] as List?)?.map((e) => SubscriptionStatusGroup.fromJson(e)).toList() ?? [],
    );
  }
}

class SubscriptionStatusGroup {
  final String status;
  final int count;
  final List<SubscriptionItem> items;

  SubscriptionStatusGroup({
    required this.status,
    required this.count,
    required this.items,
  });

  factory SubscriptionStatusGroup.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatusGroup(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
      items: (json['items'] as List?)?.map((e) => SubscriptionItem.fromJson(e)).toList() ?? [],
    );
  }
}

class SubscriptionItem {
  final String id;
  final int userId;
  final int edgeId;
  final String orderId;
  final int subscriptionId;
  final String deviceName;
  final String macAddress;
  final int totalDataSize;
  final int totalDataCount;
  final String totalStorageSize;
  final String deviceInterval;
  final String subscriptionDate;
  final String subscriptionEndDate;
  final num subscriptionPrice;
  final String subscriptionStatus;
  final num consumingPrice;
  final bool isTrial;
  final bool isLastMonth;
  final String folderURL;
  final bool isActive;
  final String? img;
  final int? deviceId;

  SubscriptionItem({
    required this.id,
    required this.userId,
    required this.edgeId,
    required this.orderId,
    required this.subscriptionId,
    required this.deviceName,
    required this.macAddress,
    required this.totalDataSize,
    required this.totalDataCount,
    required this.totalStorageSize,
    required this.deviceInterval,
    required this.subscriptionDate,
    required this.subscriptionEndDate,
    required this.subscriptionPrice,
    required this.subscriptionStatus,
    required this.consumingPrice,
    required this.isTrial,
    required this.isLastMonth,
    required this.folderURL,
    required this.isActive,
    this.img,
    this.deviceId,
  });

  factory SubscriptionItem.fromJson(Map<String, dynamic> json) {
    return SubscriptionItem(
      id: json['id'] ?? '',
      userId: json['userId'] ?? 0,
      edgeId: json['edgeId'] ?? 0,
      orderId: json['orderId'] ?? '',
      subscriptionId: json['subscriptionId'] ?? 0,
      deviceName: json['deviceName'] ?? '',
      macAddress: json['macAddress'] ?? '',
      totalDataSize: json['totalDataSize'] ?? 0,
      totalDataCount: json['totalDataCount'] ?? 0,
      totalStorageSize: json['totalStorageSize'] ?? '',
      deviceInterval: json['deviceInterval'] ?? '',
      subscriptionDate: json['subscriptionDate'] ?? '',
      subscriptionEndDate: json['subscriptionEndDate'] ?? '',
      subscriptionPrice: json['subscriptionPrice'] ?? 0,
      subscriptionStatus: json['subscriptionStatus'] ?? '',
      consumingPrice: json['consumingPrice'] ?? 0,
      isTrial: json['isTrial'] ?? false,
      isLastMonth: json['isLastMonth'] ?? false,
      folderURL: json['folderURL'] ?? '',
      isActive: json['isActive'] ?? true,
      img: json['img'],
      deviceId: json['deviceId'],
    );
  }
}

// ==================== STOCK REPORT ====================
class StockReportResponse {
  final String jsonId;
  final String userId;
  final StockReport data;

  StockReportResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory StockReportResponse.fromJson(Map<String, dynamic> json) {
    return StockReportResponse(
      jsonId: json['JsonId'] ?? json['jsonId'] ?? '',
      userId: json['UserId'] ?? json['userId'] ?? '',
      data: StockReport.fromJson(json['Data'] ?? json['data'] ?? {}),
    );
  }
}

class StockReport {
  final int edgeId;
  final StockSummary summary;
  final List<StockItem> availableStock;
  final List<StockItem> lowStock;
  final List<StockItem> outOfStock;
  final List<StockItem> allStock;

  StockReport({
    required this.edgeId,
    required this.summary,
    required this.availableStock,
    required this.lowStock,
    required this.outOfStock,
    required this.allStock,
  });

  factory StockReport.fromJson(Map<String, dynamic> json) {
    return StockReport(
      edgeId: json['edgeId'] ?? 0,
      summary: StockSummary.fromJson(json['summary'] ?? {}),
      availableStock: (json['availableStock'] as List?)?.map((e) => StockItem.fromJson(e)).toList() ?? [],
      lowStock: (json['lowStock'] as List?)?.map((e) => StockItem.fromJson(e)).toList() ?? [],
      outOfStock: (json['outOfStock'] as List?)?.map((e) => StockItem.fromJson(e)).toList() ?? [],
      allStock: (json['allStock'] as List?)?.map((e) => StockItem.fromJson(e)).toList() ?? [],
    );
  }
}

class StockSummary {
  final int totalProducts;
  final int availableStockCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalQuantity;
  final int totalLowStockQuantity;

  StockSummary({
    required this.totalProducts,
    required this.availableStockCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalQuantity,
    required this.totalLowStockQuantity,
  });

  factory StockSummary.fromJson(Map<String, dynamic> json) {
    return StockSummary(
      totalProducts: json['totalProducts'] ?? 0,
      availableStockCount: json['availableStockCount'] ?? 0,
      lowStockCount: json['lowStockCount'] ?? 0,
      outOfStockCount: json['outOfStockCount'] ?? 0,
      totalQuantity: json['totalQuantity'] ?? 0,
      totalLowStockQuantity: json['totalLowStockQuantity'] ?? 0,
    );
  }
}

class StockItem {
  final int edgeId;
  final int productId;
  final String productGroupName;
  final String productName;
  final String partNo;
  final String productCode;
  final String manufacturer;
  final int quantity;
  final int minStockQuantity;
  final bool isLowStock;
  final bool isAvailable;

  StockItem({
    required this.edgeId,
    required this.productId,
    required this.productGroupName,
    required this.productName,
    required this.partNo,
    required this.productCode,
    required this.manufacturer,
    required this.quantity,
    required this.minStockQuantity,
    required this.isLowStock,
    required this.isAvailable,
  });

  factory StockItem.fromJson(Map<String, dynamic> json) {
    return StockItem(
      edgeId: json['edgeId'] ?? 0,
      productId: json['productId'] ?? 0,
      productGroupName: json['productGroupName'] ?? '',
      productName: json['productName'] ?? '',
      partNo: json['partNo'] ?? '',
      productCode: json['productCode'] ?? '',
      manufacturer: json['manufacturer'] ?? '',
      quantity: json['quantity'] ?? 0,
      minStockQuantity: json['minStockQuantity'] ?? 0,
      isLowStock: json['isLowStock'] ?? false,
      isAvailable: json['isAvailable'] ?? true,
    );
  }
}

// ==================== DEVICE LIVE REPORT ====================
class DeviceLiveReportResponse {
  final String jsonId;
  final String userId;
  final DeviceLiveReport data;

  DeviceLiveReportResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceLiveReportResponse.fromJson(Map<String, dynamic> json) {
    return DeviceLiveReportResponse(
      jsonId: json['JsonId'] ?? json['jsonId'] ?? '',
      userId: json['UserId'] ?? json['userId'] ?? '',
      data: DeviceLiveReport.fromJson(json['Data'] ?? json['data'] ?? {}),
    );
  }
}

class DeviceLiveReport {
  final int total;
  final int liveCount;
  final int offlineCount;
  final List<LiveDeviceItem> liveDevices;
  final List<LiveDeviceItem> offlineDevices;

  DeviceLiveReport({
    required this.total,
    required this.liveCount,
    required this.offlineCount,
    required this.liveDevices,
    required this.offlineDevices,
  });

  factory DeviceLiveReport.fromJson(Map<String, dynamic> json) {
    return DeviceLiveReport(
      total: json['total'] ?? 0,
      liveCount: json['liveCount'] ?? 0,
      offlineCount: json['offlineCount'] ?? 0,
      liveDevices: (json['liveDevices'] as List?)?.map((e) => LiveDeviceItem.fromJson(e)).toList() ?? [],
      offlineDevices: (json['offlineDevices'] as List?)?.map((e) => LiveDeviceItem.fromJson(e)).toList() ?? [],
    );
  }
}

class LiveDeviceItem {
  final int deviceId;
  final String deviceName;
  final String edgeId;
  final String productName;
  final String productCode;
  final String macId;
  final String ipAddress;
  final bool isLive;
  final String lastCommunicationOn;

  LiveDeviceItem({
    required this.deviceId,
    required this.deviceName,
    required this.edgeId,
    required this.productName,
    required this.productCode,
    required this.macId,
    required this.ipAddress,
    required this.isLive,
    required this.lastCommunicationOn,
  });

  factory LiveDeviceItem.fromJson(Map<String, dynamic> json) {
    return LiveDeviceItem(
      deviceId: json['deviceId'] ?? 0,
      deviceName: json['deviceName'] ?? '',
      edgeId: json['edgeId']?.toString() ?? '',
      productName: json['productName'] ?? '',
      productCode: json['productCode'] ?? '',
      macId: json['macId'] ?? '',
      ipAddress: json['ipAddress'] ?? '',
      isLive: json['isLive'] ?? false,
      lastCommunicationOn: json['lastCommunicationOn'] ?? '',
    );
  }

  // ==================== COMPUTED PROPERTIES FOR UI ====================
  
  /// Alias for isLive to match UI expectations
  bool get isOnline => isLive;
  
  /// Alias for lastCommunicationOn to match UI expectations
  String? get lastSeen => lastCommunicationOn.isNotEmpty ? lastCommunicationOn : null;
  
  /// Location derived from productName or use as placeholder
  String? get location => productName.isNotEmpty ? productName : null;
  
  /// Uptime calculation (placeholder - requires actual uptime data from backend)
  String? get uptime {
    if (lastCommunicationOn.isEmpty || !isLive) return null;
    try {
      final dt = DateTime.parse(lastCommunicationOn);
      final now = DateTime.now();
      final diff = now.difference(dt);
      
      if (diff.inDays > 0) return '${diff.inDays}d';
      if (diff.inHours > 0) return '${diff.inHours}h';
      if (diff.inMinutes > 0) return '${diff.inMinutes}m';
      return 'Just now';
    } catch (e) {
      return null;
    }
  }
  
  /// Status color based on isLive
  Color get statusColor {
    return isLive ? const Color(0xFF10B981) : const Color(0xFFEF4444);
  }
  
  /// Status display text
  String get statusDisplay {
    return isLive ? 'Online' : 'Offline';
  }
}
