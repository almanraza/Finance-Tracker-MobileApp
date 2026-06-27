class User {
  final int id;
  final String email;
  final String fullName;
  final bool isActive;

  const User({required this.id, required this.email,
      required this.fullName, required this.isActive});

  factory User.fromJson(Map<String, dynamic> j) => User(
      id: j['id'], email: j['email'],
      fullName: j['full_name'], isActive: j['is_active']);
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User user;

  const AuthResponse({required this.accessToken,
      required this.refreshToken, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
      accessToken: j['access_token'],
      refreshToken: j['refresh_token'],
      user: User.fromJson(j['user']));
}

class Expense {
  static const incomePrefix = '[INCOME] ';

  final int id;
  final double amount;
  final String description;
  final String? category;
  final double? categoryConfidence;
  final String? notes;
  final DateTime expenseDate;
  final DateTime createdAt;
  final bool isIncome;

  const Expense({
    required this.id, required this.amount, required this.description,
    this.category, this.categoryConfidence, this.notes,
    required this.expenseDate, required this.createdAt,
    this.isIncome = false,
  });

  factory Expense.fromJson(Map<String, dynamic> j) {
    final description = j['description'] as String;
    final category = j['category'] as String?;
    final isIncome = j['is_income'] == true ||
        description.startsWith(incomePrefix) ||
        category == 'Income';

    return Expense(
        id: j['id'],
        amount: (j['amount'] as num).toDouble(),
        description: description,
        category: category,
        categoryConfidence: j['category_confidence'] != null
            ? (j['category_confidence'] as num).toDouble() : null,
        notes: j['notes'],
        expenseDate: DateTime.parse(j['expense_date']),
        createdAt: DateTime.parse(j['created_at']),
        isIncome: isIncome);
  }
}

class ExpenseSummary {
  final double total;
  final double income;
  final double expenses;
  final Map<String, double> byCategory;
  final int expenseCount;
  final int month;
  final int year;

  const ExpenseSummary({
    required this.total, this.income = 0, this.expenses = 0,
    required this.byCategory, required this.expenseCount,
    required this.month, required this.year,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> j) => ExpenseSummary(
      total: (j['total'] as num).toDouble(),
      income: (j['income'] as num?)?.toDouble() ?? 0,
      expenses: (j['expenses'] as num?)?.toDouble() ?? 0,
      byCategory: Map<String, double>.from(
          (j['by_category'] as Map).map(
              (k, v) => MapEntry(k as String, (v as num).toDouble()))),
      expenseCount: j['expense_count'],
      month: j['month'],
      year: j['year']);

  factory ExpenseSummary.fromExpenses({
    required List<Expense> expenses,
    required int month,
    required int year,
  }) {
    var income = 0.0;
    var spending = 0.0;
    final byCategory = <String, double>{};

    for (final expense in expenses) {
      if (expense.isIncome) {
        income += expense.amount;
      } else {
        spending += expense.amount;
        final category = expense.category ?? 'Other';
        byCategory[category] = (byCategory[category] ?? 0) + expense.amount;
      }
    }

    return ExpenseSummary(
      total: spending,
      income: income,
      expenses: spending,
      byCategory: byCategory,
      expenseCount: expenses.length,
      month: month,
      year: year,
    );
  }
}

class Budget {
  final int id;
  final String category;
  final double monthlyLimit;
  final double spent;
  final double? remaining;

  const Budget({required this.id, required this.category,
      required this.monthlyLimit, required this.spent, this.remaining});

  double get percentage => monthlyLimit > 0 ? (spent / monthlyLimit).clamp(0, 1) : 0;
  bool get isOverBudget => spent > monthlyLimit;

  factory Budget.fromJson(Map<String, dynamic> j) => Budget(
      id: j['id'], category: j['category'],
      monthlyLimit: (j['monthly_limit'] as num).toDouble(),
      spent: (j['spent'] as num?)?.toDouble() ?? 0,
      remaining: j['remaining'] != null
          ? (j['remaining'] as num).toDouble() : null);
}

// Savings goal (local model, not in backend yet)
class SavingsGoal {
  final String name;
  final String icon;
  final double target;
  final double saved;
  final String color;

  const SavingsGoal({required this.name, required this.icon,
      required this.target, required this.saved, required this.color});

  double get percentage => (saved / target).clamp(0, 1);
}
