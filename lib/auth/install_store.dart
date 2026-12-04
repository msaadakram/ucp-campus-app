import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// One-time "first install" gate.
///
/// Fresh installs see the setup screen (university email + a new app
/// password chosen by the user) exactly once before Microsoft sign-in.
/// The flag lives in secure storage so it survives restarts on this
/// device; reinstalling the app wipes it, which is intended — a fresh
/// install registers again (server-side registration is idempotent).
///
/// Installs that predate this gate are grandfathered: any evidence of
/// prior use (saved session, consent choice, cached dashboard or login
/// email) counts as "already registered" and never sees the screen.
class InstallStore {
  static const _kFlag = 'ucp_install_registered_v1';

  /// Evidence of an earlier (pre-gate) install. If any of these exist,
  /// the device has been using the app already and must not be shown
  /// the first-run screen.
  static const _legacyEvidenceKeys = [
    'ucp_horizon_session_id',
    'ucp_horizon_dashboard_json',
    'ucp_consent_v1',
    'ucp_login_email',
  ];

  final FlutterSecureStorage _storage;
  InstallStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> isRegistered() async {
    try {
      // Bounded: an unresponsive keystore must never trap the app on a
      // black screen. On timeout we fail OPEN (see below).
      return await _readRegistered()
          .timeout(const Duration(seconds: 3), onTimeout: () => true);
    } catch (_) {
      // Secure storage unavailable (rare keystore failure, widget tests):
      // fail OPEN so a returning user is never trapped on the gate.
      return true;
    }
  }

  Future<bool> _readRegistered() async {
    if (await _storage.read(key: _kFlag) == 'true') return true;
    for (final key in _legacyEvidenceKeys) {
      final v = await _storage.read(key: key);
      if (v != null && v.isNotEmpty) {
        await markRegistered();
        return true;
      }
    }
    return false;
  }

  Future<void> markRegistered() async {
    try {
      await _storage.write(key: _kFlag, value: 'true');
    } catch (_) {
      // Non-fatal: worst case the gate shows again next launch.
    }
  }
}
