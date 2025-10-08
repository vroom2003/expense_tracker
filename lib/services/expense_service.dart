import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class ExpenseService {
  static const String _expensesKey = 'expenses';

  Future<List<Expense>> getExpenses(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesJson = prefs.getStringList(_expensesKey) ?? [];

      print('📥 Loading expenses from storage: ${expensesJson.length} items');

      List<Expense> expenses = [];
      for (String jsonString in expensesJson) {
        try {
          final expense = _parseExpenseFromString(jsonString);
          if (expense != null && expense.userId == userId) {
            expenses.add(expense);
            print('✅ Loaded expense: ${expense.title} - \$${expense.amount}');
          }
        } catch (e) {
          print('❌ Error parsing expense: $e');
          print('❌ Problematic JSON: $jsonString');
        }
      }

      // Sort by date (newest first)
      expenses.sort((a, b) => b.date.compareTo(a.date));
      print('🎯 Total loaded: ${expenses.length} expenses for user $userId');
      return expenses;
    } catch (e) {
      print('❌ Error loading expenses: $e');
      return [];
    }
  }

  Future<bool> saveExpense(Expense expense) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesJson = prefs.getStringList(_expensesKey) ?? [];

      // Convert expense to JSON string
      final expenseJson = _convertExpenseToString(expense);
      expensesJson.add(expenseJson);

      final success = await prefs.setStringList(_expensesKey, expensesJson);
      print(
          '💾 Saving expense: ${expense.title} - \$${expense.amount} - Success: $success');
      print('📊 Total expenses in storage: ${expensesJson.length}');
      return success;
    } catch (e) {
      print('❌ Error saving expense: $e');
      return false;
    }
  }

  Future<bool> updateExpense(Expense updatedExpense) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> expensesJson = prefs.getStringList(_expensesKey) ?? [];

      bool found = false;
      for (int i = 0; i < expensesJson.length; i++) {
        try {
          final expense = _parseExpenseFromString(expensesJson[i]);
          if (expense != null && expense.id == updatedExpense.id) {
            expensesJson[i] = _convertExpenseToString(updatedExpense);
            found = true;
            break;
          }
        } catch (e) {
          continue;
        }
      }

      if (found) {
        final success = await prefs.setStringList(_expensesKey, expensesJson);
        print('✏️ Updated expense: ${updatedExpense.title}');
        return success;
      }
      return false;
    } catch (e) {
      print('❌ Error updating expense: $e');
      return false;
    }
  }

  Future<bool> deleteExpense(String expenseId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> expensesJson = prefs.getStringList(_expensesKey) ?? [];

      final initialLength = expensesJson.length;
      expensesJson.removeWhere((jsonString) {
        try {
          final expense = _parseExpenseFromString(jsonString);
          return expense?.id == expenseId;
        } catch (e) {
          return false;
        }
      });

      final success = await prefs.setStringList(_expensesKey, expensesJson);
      print(
          '🗑️ Deleted expense: $expenseId - Removed ${initialLength - expensesJson.length} items');
      return success;
    } catch (e) {
      print('❌ Error deleting expense: $e');
      return false;
    }
  }

  // Helper method to parse expense from JSON string
  Expense? _parseExpenseFromString(String jsonString) {
    try {
      // Clean the JSON string
      String cleaned = jsonString.trim();
      if (!cleaned.startsWith('{')) cleaned = '{$cleaned';
      if (!cleaned.endsWith('}')) cleaned = '$cleaned}';

      // Remove outer curly braces and split by commas
      cleaned = cleaned.replaceFirst('{', '').replaceFirst('}', '');
      List<String> pairs = cleaned.split(',');

      Map<String, dynamic> result = {};

      for (String pair in pairs) {
        List<String> keyValue = pair.split(':');
        if (keyValue.length >= 2) {
          String key = keyValue[0]
              .trim()
              .replaceAll('"', '')
              .replaceAll("'", "")
              .replaceAll(' ', '');
          String value = keyValue
              .sublist(1)
              .join(':')
              .trim()
              .replaceAll('"', '')
              .replaceAll("'", "");

          // Handle different data types with null safety
          if (key == 'amount') {
            result[key] = double.tryParse(value) ?? 0.0;
          } else if (key == 'date') {
            try {
              result[key] = value;
            } catch (e) {
              result[key] = DateTime.now().toIso8601String();
            }
          } else {
            result[key] = value.isEmpty ? 'Unknown' : value;
          }
        }
      }

      // Ensure all required fields exist with default values
      result['id'] ??= DateTime.now().millisecondsSinceEpoch.toString();
      result['title'] ??= 'Unknown Expense';
      result['amount'] ??= 0.0;
      result['date'] ??= DateTime.now().toIso8601String();
      result['category'] ??= 'Other';
      result['userId'] ??= 'unknown';

      return Expense.fromJson(result);
    } catch (e) {
      print('❌ Critical error parsing expense: $e');
      print('❌ Problematic JSON string: $jsonString');
      return null;
    }
  }

  // Helper method to convert expense to JSON string
  String _convertExpenseToString(Expense expense) {
    final jsonMap = expense.toJson();

    // Convert the map to a JSON string manually
    String result = '{';
    jsonMap.forEach((key, value) {
      if (value is String) {
        result += '"$key":"$value",';
      } else {
        result += '"$key":$value,';
      }
    });
    result = '${result.substring(0, result.length - 1)}}';

    print('🔧 Converted expense to JSON: $result');
    return result;
  }

  List<Expense> searchExpenses(List<Expense> expenses, String query) {
    if (query.isEmpty) return expenses;

    return expenses.where((expense) {
      return expense.title.toLowerCase().contains(query.toLowerCase()) ||
          expense.category.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Expense> filterExpensesByCategory(
      List<Expense> expenses, String category) {
    if (category == 'All') return expenses;
    return expenses.where((expense) => expense.category == category).toList();
  }

  List<Expense> filterExpensesByDateRange(
      List<Expense> expenses, DateTime start, DateTime end) {
    return expenses.where((expense) {
      return expense.date.isAfter(start.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Map<String, double> getCategoryTotals(List<Expense> expenses) {
    Map<String, double> totals = {};

    for (var expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    return totals;
  }
}
