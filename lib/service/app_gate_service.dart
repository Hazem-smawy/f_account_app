import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Quiet remote switch.
///
/// Firestore layout (edit `closed`, `requiredRefresh`, `message`, and
/// `whatsapp` in the Firebase console):
///
/// `control/status`: `{ requiredRefresh, message, whatsapp }`
/// `devices/{deviceId}`: `{ closed, message, whatsapp, platform, model, lastSeen }`
///
/// The app writes only `platform`, `model`, and `lastSeen`.
/// A failed or offline read leaves the app as it is.
class AppGateController extends GetxController with WidgetsBindingObserver {
  static const _deviceIdKey = 'gate_device_id';
  static const _fallbackWhatsapp = '775426836';
  static const _defaultMessage =
      'هذا الجهاز مغلق. حدّث التطبيق أو تواصل معنا لفتحه.';

  final blocked = false.obs;
  final message = _defaultMessage.obs;
  final whatsapp = _fallbackWhatsapp.obs;
  final deviceId = ''.obs;

  bool _running = false;
  bool _again = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      check();
    }
  }

  Future<void> check() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        await _checkOnce();
      } while (_again);
    } finally {
      _running = false;
    }
  }

  Future<void> _checkOnce() async {
    try {
      final identity = await _identity();
      deviceId.value = identity.id;
      final db = FirebaseFirestore.instance;
      const fromServer = GetOptions(source: Source.server);

      final controlSnap = await db
          .collection('control')
          .doc('status')
          .get(fromServer)
          .timeout(const Duration(seconds: 12));
      final deviceSnap = await db
          .collection('devices')
          .doc(identity.id)
          .get(fromServer)
          .timeout(const Duration(seconds: 12));

      final control = controlSnap.data() ?? const <String, dynamic>{};
      final device = deviceSnap.data() ?? const <String, dynamic>{};
      final deviceClosed = device['closed'] == true;
      final refreshRequired = control['requiredRefresh'] == true;

      if (deviceClosed || refreshRequired) {
        message.value = _pickText(
          preferFirst: deviceClosed,
          first: device['message'],
          second: control['message'],
          fallback: _defaultMessage,
        );
        whatsapp.value = _pickText(
          preferFirst: deviceClosed,
          first: device['whatsapp'],
          second: control['whatsapp'],
          fallback: _fallbackWhatsapp,
        );
        blocked.value = true;
      } else {
        blocked.value = false;
      }

      await _touchDevice(identity);
    } catch (e) {
      debugPrint('App gate check skipped: $e');
    }
  }

  Future<void> _touchDevice(_DeviceIdentity identity) async {
    try {
      await FirebaseFirestore.instance
          .collection('devices')
          .doc(identity.id)
          .set(
        {
          'platform': identity.platform,
          'model': identity.model,
          'lastSeen': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('App gate device update skipped: $e');
    }
  }

  String _pickText({
    required bool preferFirst,
    required dynamic first,
    required dynamic second,
    required String fallback,
  }) {
    final primary = preferFirst ? _text(first) : '';
    if (primary.isNotEmpty) return primary;
    final secondary = _text(second);
    if (secondary.isNotEmpty) return secondary;
    final other = _text(first);
    if (other.isNotEmpty) return other;
    return fallback;
  }

  String _text(dynamic value) => value is String ? value.trim() : '';

  Future<_DeviceIdentity> _identity() async {
    final plugin = DeviceInfoPlugin();
    var platformName = 'other';
    var model = '';
    var platformId = '';

    if (Platform.isAndroid) {
      final info = await plugin.androidInfo;
      platformName = 'android';
      platformId = info.id;
      model = '${info.manufacturer} ${info.model}'.trim();
    } else if (Platform.isIOS) {
      final info = await plugin.iosInfo;
      platformName = 'ios';
      platformId = info.identifierForVendor ?? '';
      final machine = info.utsname.machine;
      model = machine.isNotEmpty ? machine : info.model;
    }

    final prefs = await SharedPreferences.getInstance();
    var id = _docId(platformId);
    if (id.isEmpty) {
      id = _docId(prefs.getString(_deviceIdKey) ?? '');
    }
    if (id.isEmpty) {
      final random = Random.secure();
      id = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    }
    await prefs.setString(_deviceIdKey, id);

    if (model.length > 80) {
      model = model.substring(0, 80);
    }
    if (model.isEmpty) {
      model = platformName;
    }

    return _DeviceIdentity(id: id, platform: platformName, model: model);
  }

  String _docId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    if (cleaned.isEmpty) return '';
    return cleaned.length > 120 ? cleaned.substring(0, 120) : cleaned;
  }
}

class _DeviceIdentity {
  const _DeviceIdentity({
    required this.id,
    required this.platform,
    required this.model,
  });

  final String id;
  final String platform;
  final String model;
}
