import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _api = ApiService();
  final _now = DateTime.now();
  late Future<List<Budget>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Budget>> _load() =>
      _api.getBudgets(month: _now.month, year: _now.year);

  void _refresh() {
    setState(() => _future = _load());
  }

  Future<void> _showCreateDialog() async {
    final category = TextEditingController();
    final limit = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: Text('New budget', style: AppText.display(16)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: category,
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: limit,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Monthly limit', prefixText: 'Rs '),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final value = double.tryParse(limit.text.trim());
              if (category.text.trim().isEmpty || value == null || value <= 0)
                return;
              await _api.createBudget(
                  category: category.text.trim(), limit: value);
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    category.dispose();
    limit.dispose();
    if (created == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => _refresh(),
        color: AppColors.blue,
        backgroundColor: AppColors.bgCard,
        child: CustomScrollView(slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Text('Budgets', style: AppText.display(22)),
                const Spacer(),
                IconButton(
                  onPressed: _showCreateDialog,
                  color: AppColors.blue,
                  icon: const Icon(Icons.add_rounded),
                ),
              ]),
            ),
          ),
          FutureBuilder<List<Budget>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.list(
                    children: List.generate(
                      4,
                      (_) => const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: ShimmerBox(height: 96),
                      ),
                    ),
                  ),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                      child: Text(snapshot.error.toString(),
                          style: AppText.body(14))),
                );
              }
              final budgets = snapshot.data ?? [];
              if (budgets.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                      child: Text('No budgets yet', style: AppText.body(14))),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList.builder(
                  itemCount: budgets.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BudgetProgressCard(budget: budgets[i]),
                  ),
                ),
              );
            },
          ),
        ]),
      ),
    );
  }
}
