import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class AddTransactionScreen extends StatefulWidget {
  final bool isIncome;
  const AddTransactionScreen({super.key, this.isIncome = false});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _loading = false;
  bool _isIncome = false;
  Expense? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isIncome = widget.isIncome;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; _result = null; });
    try {
      final expense = await ApiService().createExpense(
        amount: double.parse(_amountCtrl.text.replaceAll(',', '')),
        description: _isIncome
            ? '${Expense.incomePrefix}${_descCtrl.text.trim()}'
            : _descCtrl.text.trim(),
        date: _date,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      setState(() { _result = expense; _loading = false; });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.blue, surface: AppColors.bgCard,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _isIncome ? AppColors.green : AppColors.red;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Income / Expense toggle ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(4),
              decoration: AppDecorations.card(),
              child: Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => setState(() => _isIncome = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: !_isIncome ? AppColors.red : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.arrow_upward_rounded, size: 16,
                          color: !_isIncome ? Colors.white : AppColors.t2),
                      const SizedBox(width: 6),
                      Text('Expense', style: TextStyle(
                          color: !_isIncome ? Colors.white : AppColors.t2,
                          fontWeight: FontWeight.w600, fontSize: 14,
                          fontFamily: 'Inter')),
                    ]),
                  ),
                )),
                Expanded(child: GestureDetector(
                  onTap: () => setState(() => _isIncome = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _isIncome ? AppColors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.arrow_downward_rounded, size: 16,
                          color: _isIncome ? Colors.white : AppColors.t2),
                      const SizedBox(width: 6),
                      Text('Income', style: TextStyle(
                          color: _isIncome ? Colors.white : AppColors.t2,
                          fontWeight: FontWeight.w600, fontSize: 14,
                          fontFamily: 'Inter')),
                    ]),
                  ),
                )),
              ]),
            ).animate().fadeIn(),

            const SizedBox(height: 20),

            if (!_isIncome)
              PillBadge(
                text: 'AI will categorize automatically',
                color: AppColors.green,
                icon: Icons.auto_awesome_rounded,
              ).animate().fadeIn(delay: 80.ms),

            const SizedBox(height: 20),

            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.red.withOpacity(0.25)),
                ),
                child: Text(_error!, style: AppText.body(13, color: AppColors.red)),
              ).animate().shake(),

            if (_result != null)
              _SuccessCard(expense: _result!, isIncome: _isIncome)
                  .animate().fadeIn().slideY(begin: -0.2),

            if (_result == null)
              Form(
                key: _formKey,
                child: Column(children: [
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: AppText.display(26, w: FontWeight.w700, color: typeColor),
                    decoration: InputDecoration(
                      labelText: 'Amount (Rs)',
                      prefixIcon: Icon(Icons.payments_outlined, color: typeColor),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter amount';
                      if (double.tryParse(v.replaceAll(',', '')) == null)
                        return 'Enter a valid number';
                      if (double.parse(v.replaceAll(',', '')) <= 0)
                        return 'Amount must be positive';
                      return null;
                    },
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _descCtrl,
                    style: AppText.body(14, color: AppColors.t1),
                    decoration: InputDecoration(
                      labelText: _isIncome
                          ? 'Source (e.g. Salary, Freelance)'
                          : 'Description',
                      hintText: _isIncome
                          ? 'e.g. Monthly salary, Freelance payment'
                          : 'e.g. Lunch at Kolachi, Uber ride',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      helperText: _isIncome
                          ? null
                          : 'Be descriptive — AI reads this to categorize',
                      helperStyle: AppText.label(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter a description' : null,
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: 14),

                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: AppDecorations.card(radius: 14),
                      child: Row(children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 20, color: AppColors.t3),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('Date', style: AppText.label()),
                          const SizedBox(height: 2),
                          Text(DateFormat('EEEE, MMM d yyyy').format(_date),
                              style: AppText.body(14, color: AppColors.t1)),
                        ]),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.t3),
                      ]),
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    style: AppText.body(14, color: AppColors.t1),
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ).animate().fadeIn(delay: 250.ms),

                  const SizedBox(height: 24),

                  GradientButton(
                    label: _loading
                        ? (_isIncome ? 'Saving...' : 'AI is categorizing...')
                        : (_isIncome ? 'Save income' : 'Save expense'),
                    loading: _loading,
                    onTap: _submit,
                  ).animate().fadeIn(delay: 300.ms),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  final Expense expense;
  final bool isIncome;
  const _SuccessCard({required this.expense, required this.isIncome});

  @override
  Widget build(BuildContext context) {
    final color = isIncome ? AppColors.green : AppColors.cat(expense.category);
    final confidence = expense.categoryConfidence ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.green.withOpacity(0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.green, size: 20),
          const SizedBox(width: 8),
          Text('Saved!',
              style: AppText.body(14, w: FontWeight.w600,
                  color: AppColors.green)),
        ]),
        const SizedBox(height: 16),
        if (!isIncome) ...[
          Row(children: [
            PillBadge(text: expense.category ?? 'Other', color: color),
            const SizedBox(width: 10),
            if (confidence > 0) ...[
              const Icon(Icons.auto_awesome_rounded,
                  size: 12, color: AppColors.t3),
              const SizedBox(width: 4),
              Text('${(confidence * 100).round()}% confidence',
                  style: AppText.label()),
            ],
          ]),
          const SizedBox(height: 10),
        ],
        Text(expense.description.replaceAll('[INCOME] ', ''),
            style: AppText.body(14)),
        const SizedBox(height: 4),
        Text(
          '${isIncome ? '+' : '-'}Rs ${NumberFormat('#,##0').format(expense.amount)}',
          style: AppText.display(22, w: FontWeight.w700, color: color),
        ),
      ]),
    );
  }
}
