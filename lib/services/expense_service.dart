import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class ExpenseService extends ChangeNotifier {
  static const String _storageKey = 'expenses';
  List<Expense> _expenses = [];

  List<Expense> get expenses => _expenses;

  // Load expenses from local storage
  Future<void> loadExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? expensesJson = prefs.getString(_storageKey);

      if (expensesJson != null) {
        final List<dynamic> decodedList = jsonDecode(expensesJson);
        _expenses = decodedList.map((json) => Expense.fromJson(json)).toList();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
      _expenses = [];
      notifyListeners();
    }
  }

  // Save expenses to local storage
  Future<void> _saveExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedList = jsonEncode(
        _expenses.map((expense) => expense.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encodedList);
    } catch (e) {
      debugPrint('Error saving expenses: $e');
    }
  }

  // Add a new expense
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    await _saveExpenses();
    notifyListeners();
  }

  // Delete an expense
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((expense) => expense.id == id);
    await _saveExpenses();
    notifyListeners();
  }

  // Get total expenses amount
  double get totalExpenses {
    return _expenses.fold(0, (sum, expense) => sum + expense.amount);
  }
}
