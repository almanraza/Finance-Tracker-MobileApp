import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'add_transaction_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final _api = ApiService();
  final _now = DateTime.now();
  List<Expense> _expenses = [];
  bool _loading = true;
  String? _selectedCategory;

  final List<String?> _categories = [
    null, 'Food & Dining', 'Transport', 'Shopping',
    'Bills & Utilities', 'Health', 'Entertainment',
    'Education', 'Travel', 'Personal Care', 'Other',
  ];

  @override
  void initState() {
    super.initState();
    _api.transactionsChanged.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _api.transactionsChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final data = await _api.getExpenses(
        month: _now.month, year: _now.year,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() { _expenses = data; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(children: [
            Text('Transactions',
                style: AppText.display(20, w: FontWeight.w700)),
            const Spacer(),
            Text('${_expenses.length} items',
                style: AppText.body(13)),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const AddTransactionScreen()));
                _load();
              },
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  gradient: AppGradients.fab,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),

        // Category filter chips
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final selected = cat == _selectedCategory;
              return FilterChip(
                label: Text(cat ?? 'All'),
                selected: selected,
                onSelected: (_) {
                  setState(() => _selectedCategory = cat);
                  _load();
                },
                backgroundColor: AppColors.bgCard,
                selectedColor: AppColors.blue.withOpacity(0.2),
                checkmarkColor: AppColors.blue,
                labelStyle: TextStyle(
                  color: selected ? AppColors.blue : AppColors.t2,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: selected
                      ? AppColors.blue.withOpacity(0.5)
                      : AppColors.border2,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 8),
        const Divider(color: AppColors.border, height: 1),

        Expanded(
          child: _loading
              ? Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (i) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: ShimmerBox(height: 68),
                  )),
                ))
              : _expenses.isEmpty
                  ? Center(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 48, color: AppColors.t3),
                        const SizedBox(height: 12),
                        Text('No transactions found',
                            style: AppText.body(14)),
                        const SizedBox(height: 4),
                        Text('Tap + to add one',
                            style: AppText.label()),
                      ],
                    ))
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.blue,
                      backgroundColor: AppColors.bgCard,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        itemCount: _expenses.length,
                        itemBuilder: (_, i) => TransactionTile(
                          expense: _expenses[i],
                          onDelete: () async {
                            await _api.deleteExpense(_expenses[i].id);
                            _load();
                          },
                        ).animate().fadeIn(
                            delay: Duration(milliseconds: 40 * i)),
                      ),
                    ),
        ),
      ]),
    );
  }
}
