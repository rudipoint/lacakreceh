
import 'package:package_info_plus/package_info_plus.dart';
import '../utils/build_provenance.dart';

class IntegrityReport {
  final String actualPackageName;
  final String version;
  final bool isPackageMatched;

  const IntegrityReport({
    required this.actualPackageName,
    required this.version,
    required this.isPackageMatched,
  });
}

class IntegrityService {
  Future<IntegrityReport> inspect() async {
    final info = await PackageInfo.fromPlatform();
    return IntegrityReport(
      actualPackageName: info.packageName,
      version: '${info.version}+${info.buildNumber}',
      isPackageMatched: info.packageName == BuildProvenance.expectedPackageId,
    );
  }
}
