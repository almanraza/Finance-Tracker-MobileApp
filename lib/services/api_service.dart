import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/env.dart';
import '../models/models.dart';

class ApiService {
  static final ApiService _i = ApiService._();
  factory ApiService() => _i;

  late final Dio _dio;
  final transactionsChanged = ValueNotifier<int>(0);
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  ApiService._() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ));

    // ── JWT injector + auto-refresh on 401 ────────────────────────────────
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (opts, handler) async {
        final token = await _storage.read(key: 'access_token');
        if (token != null) opts.headers['Authorization'] = 'Bearer $token';
        handler.next(opts);
      },
      onError: (err, handler) async {
        if (err.response?.statusCode == 401) {
          if (await _refresh()) {
            final token = await _storage.read(key: 'access_token');
            err.requestOptions.headers['Authorization'] = 'Bearer $token';
            final res = await _dio.fetch(err.requestOptions);
            return handler.resolve(res);
          }
        }
        handler.next(err);
      },
    ));
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<AuthResponse> register({
    required String email,
    required String fullName,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/auth/register', data: {
        'email': email,
        'full_name': fullName,
        'password': password,
      });
      final auth = AuthResponse.fromJson(res.data);
      await _save(auth.accessToken, auth.refreshToken);
      await _saveUser(auth.user);
      return auth;
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/auth/login',
          data: {'email': email, 'password': password});
      final auth = AuthResponse.fromJson(res.data);
      await _save(auth.accessToken, auth.refreshToken);
      await _saveUser(auth.user);
      return auth;
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<void> logout() => _storage.deleteAll();

  Future<User?> getStoredUser() async {
    final id = await _storage.read(key: 'user_id');
    final email = await _storage.read(key: 'user_email');
    final fullName = await _storage.read(key: 'user_full_name');
    final isActive = await _storage.read(key: 'user_is_active');

    if (id == null || email == null || fullName == null) return null;
    return User(
      id: int.tryParse(id) ?? 0,
      email: email,
      fullName: fullName,
      isActive: isActive != 'false',
    );
  }

  Future<bool> isLoggedIn() async =>
      (await _storage.read(key: 'access_token')) != null;

  Future<bool> _refresh() async {
    try {
      final rt = await _storage.read(key: 'refresh_token');
      if (rt == null) return false;
      final res = await Dio().post(
        '${AppConfig.baseUrl}/auth/refresh',
        data: {'refresh_token': rt},
      );
      await _save(res.data['access_token'], res.data['refresh_token']);
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> _save(String a, String r) async {
    await _storage.write(key: 'access_token', value: a);
    await _storage.write(key: 'refresh_token', value: r);
  }

  Future<void> _saveUser(User user) async {
    await _storage.write(key: 'user_id', value: user.id.toString());
    await _storage.write(key: 'user_email', value: user.email);
    await _storage.write(key: 'user_full_name', value: user.fullName);
    await _storage.write(key: 'user_is_active', value: user.isActive.toString());
  }

  // ── Expenses ──────────────────────────────────────────────────────────────

  Future<Expense> createExpense({
    required double amount,
    required String description,
    required DateTime date,
    String? notes,
  }) async {
    try {
      final res = await _dio.post('/expenses/', data: {
        'amount': amount,
        'description': description,
        'expense_date': date.toIso8601String(),
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
      final expense = Expense.fromJson(res.data);
      transactionsChanged.value++;
      return expense;
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<List<Expense>> getExpenses({
    int? month,
    int? year,
    String? category,
    int page = 1,
    int pageSize = 30,
  }) async {
    try {
      final res = await _dio.get('/expenses/', queryParameters: {
        if (month != null) 'month': month,
        if (year != null) 'year': year,
        if (category != null) 'category': category,
        'page': page,
        'page_size': pageSize,
      });
      return (res.data as List).map((e) => Expense.fromJson(e)).toList();
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<ExpenseSummary> getSummary({
    required int month,
    required int year,
  }) async {
    try {
      final expenses = await getExpenses(month: month, year: year, pageSize: 100);
      return ExpenseSummary.fromExpenses(
        expenses: expenses,
        month: month,
        year: year,
      );
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _dio.delete('/expenses/$id');
      transactionsChanged.value++;
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  // ── Budgets ───────────────────────────────────────────────────────────────

  Future<Budget> createBudget({
    required String category,
    required double limit,
  }) async {
    try {
      final res = await _dio.post('/expenses/budgets/', data: {
        'category': category,
        'monthly_limit': limit,
      });
      return Budget.fromJson(res.data);
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<List<Budget>> getBudgets({
    required int month,
    required int year,
  }) async {
    try {
      final res = await _dio.get('/expenses/budgets/',
          queryParameters: {'month': month, 'year': year});
      return (res.data as List).map((e) => Budget.fromJson(e)).toList();
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  // ── Error Parser ──────────────────────────────────────────────────────────

  String _parseError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet or server.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Cannot reach server. Make sure the backend is running.';
    }
    final detail = e.response?.data?['detail'];
    if (detail != null) return detail.toString();
    return 'Something went wrong. Please try again.';
  }
}
