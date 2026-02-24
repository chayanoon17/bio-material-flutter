import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';

class BioAuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// ตรวจสอบว่าอุปกรณ์รองรับ Biometric หรือไม่
  static Future<bool> isDeviceSupported() async {
    return await _auth.isDeviceSupported();
  }

  /// ดึงรายการ Biometric ที่มีในเครื่อง
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// ตรวจว่าอุปกรณ์รองรับ Face Recognition หรือไม่
  static Future<bool> hasFaceAuth() async {
    final available = await getAvailableBiometrics();
    return available.contains(BiometricType.face) ||
        available.contains(BiometricType.strong);
  }

  /// ตรวจว่าอุปกรณ์รองรับ Fingerprint หรือไม่
  static Future<bool> hasFingerprint() async {
    final available = await getAvailableBiometrics();
    return available.contains(BiometricType.fingerprint) ||
        available.contains(BiometricType.strong);
  }

  /// ยืนยันตัวตนด้วย Face Recognition
  /// ถ้าเครื่องไม่รองรับใบหน้า จะ fallback ใช้ fingerprint หรือ PIN แทน
  static Future<AuthResult> authenticateWithFace() async {
    final hasFace = await hasFaceAuth();
    return authenticate(
      reason: hasFace
          ? 'กรุณามองกล้องเพื่อยืนยันตัวตนด้วยใบหน้า'
          : 'กรุณายืนยันตัวตนด้วยลายนิ้วมือหรือ PIN',
      biometricOnly: false, // fallback fingerprint/PIN ได้เมื่อไม่มี Face
    );
  }

  /// ยืนยันตัวตนด้วย Biometric (รองรับทั้ง face, fingerprint, PIN fallback)
  static Future<AuthResult> authenticate({
    String reason = 'กรุณายืนยันตัวตนเพื่อเข้าสู่ระบบ',
    bool biometricOnly = false,
  }) async {
    try {
      final bool isSupported = await isDeviceSupported();
      if (!isSupported) {
        return const AuthResult(
          success: false,
          error: 'อุปกรณ์นี้ไม่รองรับการยืนยันตัวตนด้วยไบโอเมตริก',
        );
      }

      final bool canCheck = await _auth.canCheckBiometrics;
      if (!canCheck && biometricOnly) {
        return const AuthResult(
          success: false,
          error:
              'ยังไม่ได้ลงทะเบียนข้อมูลไบโอเมตริก\nกรุณาตั้งค่า Face ID หรือลายนิ้วมือในอุปกรณ์ก่อน',
        );
      }

      final bool authenticated = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );

      return AuthResult(success: authenticated);
    } on PlatformException catch (e) {
      return _handleException(e);
    } catch (e) {
      return AuthResult(success: false, error: 'เกิดข้อผิดพลาด: $e');
    }
  }

  static AuthResult _handleException(PlatformException e) {
    switch (e.code) {
      case 'NotAvailable':
        return const AuthResult(
          success: false,
          error: 'ไบโอเมตริกไม่พร้อมใช้งาน',
        );
      case 'NotEnrolled':
        return const AuthResult(
          success: false,
          error: 'ยังไม่ได้ลงทะเบียน Face ID หรือลายนิ้วมือ',
        );
      case 'LockedOut':
        return const AuthResult(
          success: false,
          error: 'ถูกล็อกชั่วคราว กรุณารอสักครู่แล้วลองใหม่',
        );
      case 'PermanentlyLockedOut':
        return const AuthResult(
          success: false,
          error: 'ถูกล็อกถาวร กรุณาปลดล็อกอุปกรณ์ก่อน',
        );
      default:
        return AuthResult(
          success: false,
          error: e.message ?? 'เกิดข้อผิดพลาดที่ไม่รู้จัก (${e.code})',
        );
    }
  }
}

/// ผลลัพธ์การยืนยันตัวตน
class AuthResult {
  final bool success;
  final String? error;

  const AuthResult({required this.success, this.error});
}
