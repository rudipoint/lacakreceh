
import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String? id;
  final String title;
  final double amount;
  final String type; // 'expense' | 'income'
  final String category;
  final String date;
  final bool isRecurring;

  const TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.isRecurring = false,
  });

  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0;

    return TransactionModel(
      id: json['id']?.toString(),
      title: json['title'] ?? '',
      amount: parsedAmount,
      type: json['type'] ?? 'expense',
      category: json['category'] ?? 'Lainnya',
      date: json['date'] ?? DateTime.now().toIso8601String(),
      isRecurring: json['isRecurring'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'amount': amount,
    'type': type,
    'category': category,
    'date': date,
    'isRecurring': isRecurring,
  };

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    String? date,
    bool? isRecurring,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }

  @override
  List<Object?> get props => [id, title, amount, type, category, date, isRecurring];
}
