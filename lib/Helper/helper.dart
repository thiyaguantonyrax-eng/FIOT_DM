import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Helper{

  static String userId = "";
  static String SiteId = "1";
  static String userName = "";
  static String userType = "";
  static String siteName = "";
  static String currentMobileNo = "";
  static String sentOTP = "";
  static int roomId = 0;
  static String currentRoomName = "";
  static String manualUserName = "";
  static String Imagecustomerid = "";
  static String profileImage = "";
  static String deviceimage = "";
  static String email = "";
  static int currentDevId = 0;
  static String Edgeid = "";
  static int comID = 1;
  static String currentMacId = "";
  static int currentEdgeDevId = 0;
  static int systemIntegID = 0;
  static String Engineerid = "";
  static String role = "";
  static String ProductName = "";
  static String ProductDescription = "";
  static int EdgeCostId = 0;
  static String orderIdR = "";
  static String oName = "";
  static String oPhoneNo = "";

  static List<String> threeColEdges = [];
  static List<String> altTileEdges = [];

  static void showOverlaySuccessMessage(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) =>
          Positioned(
            bottom: 20, // adjust this to be above the FAB
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                offset: const Offset(0, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.teal, Colors.greenAccent],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  static void showOverlayErrorMessage(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) =>
          Positioned(
            bottom: 20, // adjust this to be above the FAB
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                offset: const Offset(0, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.red, Colors.redAccent],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  static void showOverlayMessage(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) =>
          Positioned(
            bottom: 20, // adjust this to be above the FAB
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                offset: const Offset(0, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.blueGrey, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

}