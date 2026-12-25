import 'package:equatable/equatable.dart';
import '../models/transaction_model.dart';
import 'transaction_event.dart';

sealed class TransactionState extends Equatable {
  const TransactionState();
  @override
  List<Object?> get props => [];
}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<TransactionModel> allItems;
  final bool fromCache;
  final TimeFilter timeFilter;
  final DateTime? customStart;
  final DateTime? customEnd;
  final int tab; // 0: Semua, 1: Masuk, 2: Keluar
  final String query;

  const TransactionLoaded(
      this.allItems, {
        this.fromCache = false,
        this.timeFilter = TimeFilter.month,
        this.customStart,
        this.customEnd,
        this.tab = 0,
        this.query = '',
      });

  List<TransactionModel> get itemsByPeriod {
    final now = DateTime.now();
    return allItems.where((e) {
      final parsed = DateTime.tryParse(e.date);
      if (parsed == null) return false;
      final date = parsed.toLocal();

      switch (timeFilter) {
        case TimeFilter.day:
          return date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
        case TimeFilter.week:
          final startOfWeek = DateTime(now.year, now.month, now.day)
              .subtract(Duration(days: now.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 7));
          return !date.isBefore(startOfWeek) && date.isBefore(endOfWeek);
        case TimeFilter.month:
          return date.year == now.year && date.month == now.month;
        case TimeFilter.year:
          return date.year == now.year;
        case TimeFilter.custom:
          if (customStart == null || customEnd == null) return true;
          final start = DateTime(
            customStart!.year,
            customStart!.month,
            customStart!.day,
          );
          final end = DateTime(
            customEnd!.year,
            customEnd!.month,
            customEnd!.day,
            23,
            59,
            59,
            999,
          );
          return !date.isBefore(start) && !date.isAfter(end);
      }
    }).toList();
  }

  double get periodIncome => itemsByPeriod
      .where((e) => !e.isExpense)
      .fold(0, (sum, e) => sum + e.amount);

  double get periodExpense => itemsByPeriod
      .where((e) => e.isExpense)
      .fold(0, (sum, e) => sum + e.amount);

  double get periodBalance => periodIncome - periodExpense;

  List<TransactionModel> get filteredItems {
    final q = query.trim().toLowerCase();
    return itemsByPeriod.where((e) {
      final title = e.title.toLowerCase();
      final category = e.category.toLowerCase();
      final matchSearch = q.isEmpty || title.contains(q) || category.contains(q);
      if (tab == 1) return matchSearch && !e.isExpense;
      if (tab == 2) return matchSearch && e.isExpense;
      return matchSearch;
    }).toList();
  }

  TransactionLoaded copyWith({
    List<TransactionModel>? allItems,
    bool? fromCache,
    TimeFilter? timeFilter,
    DateTime? customStart,
    DateTime? customEnd,
    int? tab,
    String? query,
  }) {
    return TransactionLoaded(
      allItems ?? this.allItems,
      fromCache: fromCache ?? this.fromCache,
      timeFilter: timeFilter ?? this.timeFilter,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
      tab: tab ?? this.tab,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [
    allItems,
    fromCache,
    timeFilter,
    customStart,
    customEnd,
    tab,
    query,
  ];
}

class TransactionError extends TransactionState {
  final String message;
  const TransactionError(this.message);
  @override
  List<Object?> get props => [message];
}
