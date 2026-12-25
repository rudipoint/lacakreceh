import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../utils/build_provenance.dart';
import '../utils/formatters.dart';
import '../widgets/summary_header.dart';
import '../widgets/transaction_tile.dart';
import 'about_copyright_page.dart';
import 'transaction_form_page.dart';

class DashboardPage extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onToggleDark;
  const DashboardPage({
    super.key,
    required this.isDark,
    required this.onToggleDark,
  });

  String _timeFilterLabel(TimeFilter filter) {
    switch (filter) {
      case TimeFilter.day:
        return 'Hari';
      case TimeFilter.week:
        return 'Minggu';
      case TimeFilter.month:
        return 'Bulan';
      case TimeFilter.year:
        return 'Tahun';
      case TimeFilter.custom:
        return 'Rentang';
    }
  }

  Future<void> _pickCustomRange(
      BuildContext context,
      TransactionLoaded loaded,
      ) async {
    final bloc = context.read<TransactionBloc>();
    if (bloc.isClosed) return;

    final now = DateTime.now();
    final initialRange = DateTimeRange(
      start: loaded.customStart ?? now.subtract(const Duration(days: 7)),
      end: loaded.customEnd ?? now,
    );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: initialRange,
    );

    if (picked == null || bloc.isClosed) return;
    bloc.add(ChangeCustomRange(start: picked.start, end: picked.end));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        final activeTab = state is TransactionLoaded ? state.tab : 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text(BuildProvenance.appName),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline),
                tooltip: 'Tentang & Hak Cipta',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutCopyrightPage()),
                ),
              ),
              IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => onToggleDark(!isDark),
              ),
            ],
          ),
          body: _buildBody(context, state),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransactionFormPage()),
            ),
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: activeTab,
            onDestinationSelected: (i) {
              final bloc = context.read<TransactionBloc>();
              if (!bloc.isClosed) bloc.add(ChangeTab(i));
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Semua'),
              NavigationDestination(icon: Icon(Icons.trending_up), label: 'Masuk'),
              NavigationDestination(icon: Icon(Icons.trending_down), label: 'Keluar'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, TransactionState state) {
    if (state is TransactionLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is TransactionError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final bloc = context.read<TransactionBloc>();
                if (!bloc.isClosed) bloc.add(LoadTransactions());
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final loaded = state as TransactionLoaded;
    final filtered = loaded.filteredItems;

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<TransactionBloc>();
        if (!bloc.isClosed) bloc.add(LoadTransactions());
      },
      child: ListView(
        children: [
          if (loaded.fromCache)
            const MaterialBanner(
              content: Text('Menampilkan cache lokal (offline)'),
              actions: [SizedBox.shrink()],
            ),
          SummaryHeader(
            balance: loaded.periodBalance,
            income: loaded.periodIncome,
            expense: loaded.periodExpense,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari transaksi atau kategori...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) {
                final bloc = context.read<TransactionBloc>();
                if (!bloc.isClosed) bloc.add(ChangeSearchQuery(v));
              },
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: TimeFilter.values.map((filter) {
                final selected = loaded.timeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_timeFilterLabel(filter)),
                    selected: selected,
                    onSelected: (_) {
                      if (filter == TimeFilter.custom) {
                        _pickCustomRange(context, loaded);
                      } else {
                        final bloc = context.read<TransactionBloc>();
                        if (!bloc.isClosed) bloc.add(ChangeTimeFilter(filter));
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          if (loaded.timeFilter == TimeFilter.custom &&
              loaded.customStart != null &&
              loaded.customEnd != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Periode: ${AppFormatters.shortDate(loaded.customStart!.toIso8601String())} '
                          '– ${AppFormatters.shortDate(loaded.customEnd!.toIso8601String())}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _pickCustomRange(context, loaded),
                    child: const Text('Ubah'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'Belum ada transaksi untuk ${_timeFilterLabel(loaded.timeFilter).toLowerCase()} ini',
                ),
              ),
            )
          else
            ...filtered.map(
                  (item) => TransactionTile(
                item: item,
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TransactionFormPage(initial: item),
                  ),
                ),
                onDelete: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus transaksi?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () {
                          final id = item.id;
                          final bloc = context.read<TransactionBloc>();
                          if (id != null && id.isNotEmpty && !bloc.isClosed) {
                            bloc.add(RemoveTransaction(id));
                          }
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Terhapus')),
                          );
                        },
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
