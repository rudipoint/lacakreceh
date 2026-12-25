import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'bloc/transaction_bloc.dart';
import 'bloc/transaction_event.dart';
import 'pages/dashboard_page.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'utils/build_provenance.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final storage = StorageService();
  final dark = await storage.loadDarkMode();
  runApp(FinanceApp(storage: storage, initialDark: dark));
}

class FinanceApp extends StatefulWidget {
  final StorageService storage;
  final bool initialDark;
  const FinanceApp({super.key, required this.storage, required this.initialDark});

  @override
  State<FinanceApp> createState() => _FinanceAppState();
}

class _FinanceAppState extends State<FinanceApp> {
  late bool _dark = widget.initialDark;

  void _toggleDark(bool val) {
    setState(() => _dark = val);
    widget.storage.saveDarkMode(val);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransactionBloc(api: ApiService(), storage: widget.storage)
        ..add(LoadTransactions()),
      child: MaterialApp(
        title: BuildProvenance.appName,
        debugShowCheckedModeBanner: false,
        themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        // Bridge sementara jika ada plugin pihak ketiga yang masih memakai package:flutter/material.dart
        builder: (context, child) {
          // ignore: deprecated_member_use
          return MaterialUiCompatibilityBridge(child: child!);
        },
        home: DashboardPage(isDark: _dark, onToggleDark: _toggleDark),
      ),
    );
  }
}
