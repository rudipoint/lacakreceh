
import 'dart:convert';
import 'package:crypto/crypto.dart';

class BuildProvenance {
  static const String appName = 'Lacak Receh';
  static const String ownerName = String.fromEnvironment(
    'APP_OWNER',
    defaultValue: 'Rudi (rudipoint)',
  );
  static const String copyrightYear = String.fromEnvironment(
    'COPYRIGHT_YEAR',
    defaultValue: '2026',
  );
  static const String expectedPackageId = String.fromEnvironment(
    'EXPECTED_PACKAGE_ID',
    defaultValue: 'com.rudipoint.lacakreceh',
  );
  static const String buildChannel = String.fromEnvironment(
    'BUILD_CHANNEL',
    defaultValue: 'play-release',
  );
  static const String releaseCommit = String.fromEnvironment(
    'GIT_COMMIT',
    defaultValue: 'local-dev',
  );

  // Bukan DRM keras; fingerprint deterministik untuk audit build.
  static String get provenanceFingerprint {
    final payload = '$appName|$ownerName|$expectedPackageId|$buildChannel|$releaseCommit';
    return sha256.convert(utf8.encode(payload)).toString().substring(0, 16);
  }

  static String get copyrightLine =>
      '© $copyrightYear $ownerName. Hak cipta dilindungi.';
}
