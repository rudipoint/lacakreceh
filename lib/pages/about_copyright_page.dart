import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/integrity_service.dart';
import '../utils/build_provenance.dart';

class AboutCopyrightPage extends StatefulWidget {
  const AboutCopyrightPage({super.key});

  @override
  State<AboutCopyrightPage> createState() => _AboutCopyrightPageState();
}

class _AboutCopyrightPageState extends State<AboutCopyrightPage> {
  final _integrityService = IntegrityService();
  late final Future<IntegrityReport> _reportFuture = _integrityService.inspect();

  Future<void> _copyFingerprint(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fingerprint build disalin ke clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fingerprint = BuildProvenance.provenanceFingerprint;

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang & Hak Cipta')),
      body: FutureBuilder<IntegrityReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          final report = snapshot.data;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BuildProvenance.appName,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(BuildProvenance.copyrightLine),
                      const SizedBox(height: 8),
                      Text(
                        'Pemilik: ${BuildProvenance.ownerName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined),
                      title: const Text('Status Package ID'),
                      subtitle: Text(
                        report == null
                            ? 'Memeriksa...'
                            : report.isPackageMatched
                            ? 'Cocok (${report.actualPackageName})'
                            : 'Tidak cocok: ${report.actualPackageName} '
                            '(diharapkan: ${BuildProvenance.expectedPackageId})',
                      ),
                      trailing: report == null
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Icon(
                        report.isPackageMatched
                            ? Icons.check_circle
                            : Icons.warning_amber_rounded,
                        color: report.isPackageMatched
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.tag),
                      title: const Text('Versi & Build'),
                      subtitle: Text(report?.version ?? '-'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.commit),
                      title: const Text('Channel & Commit'),
                      subtitle: Text(
                        '${BuildProvenance.buildChannel} • ${BuildProvenance.releaseCommit}',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.fingerprint),
                      title: const Text('Provenance Fingerprint'),
                      subtitle: Text(fingerprint),
                      trailing: IconButton(
                        icon: const Icon(Icons.copy),
                        tooltip: 'Salin fingerprint',
                        onPressed: () => _copyFingerprint(fingerprint),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Catatan: Fingerprint dan pengecekan package ID bersifat audit '
                        'ringan di sisi klien. Bukti kepemilikan utama tetap berasal dari '
                        'riwayat Git, keystore/signing key rilis, dan akun Play Console.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
