import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Centralized utility for fetching and decoding Base64 / image data
/// Supports:
/// - Direct image bytes
/// - Base64 string / data URI
/// - JSON with nested base64
/// - On-disk caching by ID
class Base64ImageHelper {
  //─────────────────────── Cleaning & Decoding ───────────────────────//

  /// Strip data URI prefix, normalize padding & URL-safe chars.
  static String cleanBase64(String s) {
    var v = s.trim();

    if (v.startsWith('data:')) {
      final ix = v.indexOf('base64,');
      if (ix != -1) {
        v = v.substring(ix + 'base64,'.length);
      } else {
        final lastComma = v.lastIndexOf(',');
        if (lastComma != -1) v = v.substring(lastComma + 1);
      }
    }

    v = v.replaceAll(RegExp(r'\s+'), '');
    v = v.replaceAll('-', '+').replaceAll('_', '/');
    final rem = v.length % 4;
    if (rem > 0) v = v.padRight(v.length + (4 - rem), '=');
    return v;
  }

  static Uint8List? decodeBase64Flexible(String input) {
    try {
      final cleaned = cleanBase64(input);
      return base64Decode(cleaned);
    } catch (_) {
      return null;
    }
  }

  //─────────────────────── Recursive JSON Parsing ───────────────────────//

  static String? extractBase64FromJson(dynamic obj) {
    if (obj == null) return null;

    if (obj is String) return obj;

    if (obj is Map) {
      for (final k in obj.keys) {
        final key = k.toString().toLowerCase();
        final val = obj[k];
        if (val is String) {
          if (key.contains('base64') ||
              key == 'data' ||
              key == 'img' ||
              key == 'image' ||
              key == 'value' ||
              key == 'payload') {
            return val;
          }
        }
        if (val is Map || val is List || val is String) {
          final nested = extractBase64FromJson(val);
          if (nested != null) return nested;
        }
      }
    } else if (obj is List) {
      for (final it in obj) {
        final nested = extractBase64FromJson(it);
        if (nested != null) return nested;
      }
    }
    return null;
  }

  /// Attempts to decode base64 from JSON, data URI, or raw base64.
  static Uint8List? tryDecodeBase64(dynamic data) {
    if (data == null) return null;
    final s = data.toString().trim();

    if ((s.startsWith('{') && s.endsWith('}')) ||
        (s.startsWith('[') && s.endsWith(']'))) {
      try {
        final obj = json.decode(s);
        final raw = extractBase64FromJson(obj);
        if (raw != null && raw.isNotEmpty) return decodeBase64Flexible(raw);
      } catch (_) {}
    }
    return decodeBase64Flexible(s);
  }

  //─────────────────────── Disk Cache Helpers ───────────────────────//

  static Future<File> _profileCacheFile(String id) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/profile_$id.imgbin');
  }

  static Future<void> saveToDisk(String id, Uint8List bytes) async {
    try {
      final f = await _profileCacheFile(id);
      await f.writeAsBytes(bytes, flush: true);
    } catch (_) {}
  }

  static Future<Uint8List?> loadFromDisk(String id) async {
    try {
      final f = await _profileCacheFile(id);
      if (await f.exists()) {
        final b = await f.readAsBytes();
        if (b.isNotEmpty) return b;
      }
    } catch (_) {}
    return null;
  }

  //─────────────────────── Network Fetch ───────────────────────//

  /// Fetch user or image by ID (handles image/*, text/plain, JSON)
  static Future<Uint8List?> fetchImageBytesById(String id,
      {String endpoint =
      'https://platform.fiot.app/FIOT_Gateway/User/GetBase64'}) async {
    final cached = await loadFromDisk(id);
    if (cached != null) return cached;

    try {
      final uri = Uri.parse("$endpoint?Id=$id");
      final resp = await http
          .get(uri, headers: {'Accept': 'application/json,image/*,text/plain'});

      print("response ===> $resp");
      print("response ===> ${resp.statusCode}");

      if (resp.statusCode != 200 || resp.bodyBytes.isEmpty) return null;

      final ctype = (resp.headers['content-type'] ?? '').toLowerCase();

      if (ctype.startsWith('image/')) {
        await saveToDisk(id, resp.bodyBytes);
        return resp.bodyBytes;
      }

      final bodyStr = utf8.decode(resp.bodyBytes, allowMalformed: true).trim();

      if (ctype.startsWith('text/')) {
        final bytes = tryDecodeBase64(bodyStr);
        if (bytes != null) {
          await saveToDisk(id, bytes);
          return bytes;
        }
      }

      if (ctype.contains('json') ||
          bodyStr.startsWith('{') ||
          bodyStr.startsWith('[')) {
        try {
          final obj = json.decode(bodyStr);
          final raw = extractBase64FromJson(obj);
          if (raw != null && raw.isNotEmpty) {
            final bytes = decodeBase64Flexible(raw);
            if (bytes != null) {
              await saveToDisk(id, bytes);
              return bytes;
            }
          }
        } catch (e) {
          print('fetchImageBytesById: $e');

        }
      }

      final fallback = decodeBase64Flexible(bodyStr);
      if (fallback != null) {
        await saveToDisk(id, fallback);
        return fallback;
      }
    } catch (e) {
      print('fetchImageBytesById: $e');
    }

    return null;
  }
}
