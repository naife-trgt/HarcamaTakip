import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harcama_takip/expense.dart';

void main() {
  group('Expense.fromMap', () {
    test('converts numeric amounts and Firestore timestamps', () {
      final date = DateTime(2026, 11, 27, 12);
      final timestamp = Timestamp.fromDate(date);

      for (final amount in <Object>[16, 16.5, '16', '16,5']) {
        final expense = Expense.fromMap({
          'title': 'Test',
          'amount': amount,
          'date': timestamp,
          'category': 'Market',
        });

        final expectedAmount = switch (amount) {
          num value => value.toDouble(),
          String value => double.parse(value.replaceAll(',', '.')),
          _ => fail('Unexpected test amount type'),
        };
        expect(expense.amount, expectedAmount);
        expect(expense.date, date);
      }
    });
  });

  group('monthly expense totals', () {
    final expenses = [
      Expense(
        title: 'Market',
        amount: 10,
        date: DateTime(2026, 11, 1),
        category: 'Market',
      ),
      Expense(
        title: 'Lunch',
        amount: 6,
        date: DateTime(2026, 11, 30, 23, 59, 59, 999),
        category: 'Yeme & İçme',
      ),
      Expense(
        title: 'October',
        amount: 100,
        date: DateTime(2026, 10, 31, 23, 59, 59),
        category: 'Market',
      ),
      Expense(
        title: 'December',
        amount: 200,
        date: DateTime(2026, 12, 1),
        category: 'Market',
      ),
      Expense(
        title: 'Previous year November',
        amount: 300,
        date: DateTime(2025, 11, 30),
        category: 'Market',
      ),
    ];
    final selectedMonth = DateTime(2026, 11, 15);

    test('includes only expenses from selected month and year', () {
      final selectedExpenses = expensesForMonth(expenses, selectedMonth);

      expect(selectedExpenses.length, 2);
      expect(sumExpenses(selectedExpenses), 16);
    });

    test('calculates category totals from that same monthly selection', () {
      final selectedExpenses = expensesForMonth(expenses, selectedMonth);

      expect(
        sumExpenses(
          selectedExpenses.where((expense) => expense.category == 'Market'),
        ),
        10,
      );
      expect(
        sumExpenses(
          selectedExpenses.where(
            (expense) => expense.category == 'Yeme & İçme',
          ),
        ),
        6,
      );
    });
  });
}
