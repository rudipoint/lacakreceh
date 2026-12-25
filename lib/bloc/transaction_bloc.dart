import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final ApiService api;
  final StorageService storage;

  TransactionBloc({required this.api, required this.storage})
      : super(TransactionLoading()) {
    on<LoadTransactions>(_onLoad);
    on<CreateTransaction>(_onCreate);
    on<EditTransaction>(_onEdit);
    on<RemoveTransaction>(_onRemove);
    on<ChangeTimeFilter>(_onChangeTimeFilter);
    on<ChangeCustomRange>(_onChangeCustomRange);
    on<ChangeTab>(_onChangeTab);
    on<ChangeSearchQuery>(_onChangeSearchQuery);
  }

  Future<void> _onLoad(
      LoadTransactions event,
      Emitter<TransactionState> emit,
      ) async {
    final prev = state is TransactionLoaded ? state as TransactionLoaded : null;
    final filter = prev?.timeFilter ?? TimeFilter.month;
    final start = prev?.customStart;
    final end = prev?.customEnd;
    final tab = prev?.tab ?? 0;
    final query = prev?.query ?? '';

    if (prev == null) {
      emit(TransactionLoading());
    }

    try {
      final items = await api.fetchAll();
      await storage.saveTransactions(items);
      if (isClosed) return;
      emit(
        TransactionLoaded(
          items,
          fromCache: false,
          timeFilter: filter,
          customStart: start,
          customEnd: end,
          tab: tab,
          query: query,
        ),
      );
    } catch (_) {
      final cached = await storage.loadTransactions();
      if (isClosed) return;
      if (cached.isNotEmpty) {
        emit(
          TransactionLoaded(
            cached,
            fromCache: true,
            timeFilter: filter,
            customStart: start,
            customEnd: end,
            tab: tab,
            query: query,
          ),
        );
      } else {
        emit(const TransactionError('Tidak dapat memuat data transaksi.'));
      }
    }
  }

  Future<void> _onCreate(
      CreateTransaction event,
      Emitter<TransactionState> emit,
      ) async {
    try {
      await api.create(event.item);
      if (!isClosed) add(LoadTransactions());
    } catch (e) {
      if (!isClosed) emit(TransactionError('Gagal menambah transaksi: $e'));
    }
  }

  Future<void> _onEdit(
      EditTransaction event,
      Emitter<TransactionState> emit,
      ) async {
    try {
      await api.update(event.item);
      if (!isClosed) add(LoadTransactions());
    } catch (e) {
      if (!isClosed) emit(TransactionError('Gagal memperbarui transaksi: $e'));
    }
  }

  Future<void> _onRemove(
      RemoveTransaction event,
      Emitter<TransactionState> emit,
      ) async {
    try {
      await api.delete(event.id);
      if (!isClosed) add(LoadTransactions());
    } catch (e) {
      if (!isClosed) emit(TransactionError('Gagal menghapus transaksi: $e'));
    }
  }

  void _onChangeTimeFilter(
      ChangeTimeFilter event,
      Emitter<TransactionState> emit,
      ) {
    final s = state;
    if (s is TransactionLoaded && !isClosed) {
      emit(s.copyWith(timeFilter: event.filter));
    }
  }

  void _onChangeCustomRange(
      ChangeCustomRange event,
      Emitter<TransactionState> emit,
      ) {
    final s = state;
    if (s is TransactionLoaded && !isClosed) {
      emit(
        s.copyWith(
          timeFilter: TimeFilter.custom,
          customStart: event.start,
          customEnd: event.end,
        ),
      );
    }
  }

  void _onChangeTab(
      ChangeTab event,
      Emitter<TransactionState> emit,
      ) {
    final s = state;
    if (s is TransactionLoaded && !isClosed) {
      emit(s.copyWith(tab: event.tab));
    }
  }

  void _onChangeSearchQuery(
      ChangeSearchQuery event,
      Emitter<TransactionState> emit,
      ) {
    final s = state;
    if (s is TransactionLoaded && !isClosed) {
      emit(s.copyWith(query: event.query));
    }
  }
}
