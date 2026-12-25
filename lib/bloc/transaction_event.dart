import 'package:equatable/equatable.dart';
import '../models/transaction_model.dart';

enum TimeFilter { day, week, month, year, custom }

sealed class TransactionEvent extends Equatable {
  const TransactionEvent();
  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {}

class CreateTransaction extends TransactionEvent {
  final TransactionModel item;
  const CreateTransaction(this.item);
  @override
  List<Object?> get props => [item];
}

class EditTransaction extends TransactionEvent {
  final TransactionModel item;
  const EditTransaction(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveTransaction extends TransactionEvent {
  final String id;
  const RemoveTransaction(this.id);
  @override
  List<Object?> get props => [id];
}

class ChangeTimeFilter extends TransactionEvent {
  final TimeFilter filter;
  const ChangeTimeFilter(this.filter);
  @override
  List<Object?> get props => [filter];
}

class ChangeCustomRange extends TransactionEvent {
  final DateTime start;
  final DateTime end;
  const ChangeCustomRange({required this.start, required this.end});
  @override
  List<Object?> get props => [start, end];
}

class ChangeTab extends TransactionEvent {
  final int tab;
  const ChangeTab(this.tab);
  @override
  List<Object?> get props => [tab];
}

class ChangeSearchQuery extends TransactionEvent {
  final String query;
  const ChangeSearchQuery(this.query);
  @override
  List<Object?> get props => [query];
}
