import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  final String? id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'category': category,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawAmount = map['amount'];
    final double amount;
    if (rawAmount is num) {
      amount = rawAmount.toDouble();
    } else if (rawAmount is String) {
      final parsedAmount = double.tryParse(
        rawAmount.trim().replaceAll(',', '.'),
      );
      if (parsedAmount == null) {
        throw FormatException('Invalid expense amount');
      }
      amount = parsedAmount;
    } else {
      throw FormatException('Invalid expense amount');
    }

    return Expense(
      id: id,
      title: map['title'],
      amount: amount,
      date: (map['date'] as Timestamp).toDate(),
      category: map['category'],
    );
  }
}

Iterable<Expense> expensesForMonth(Iterable<Expense> expenses, DateTime month) {
  return expenses.where(
    (expense) =>
        expense.date.year == month.year && expense.date.month == month.month,
  );
}

double sumExpenses(Iterable<Expense> expenses) {
  return expenses.fold(0.0, (total, expense) => total + expense.amount);
}
