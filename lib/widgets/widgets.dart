import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// ─── Gradient Button ──────────────────────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final Widget? icon;

  const GradientButton({super.key, required this.label,
      this.onTap, this.loading = false, this.icon});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    child: AnimatedContainer(
      duration: 150.ms,
      height: 52,
      decoration: BoxDecoration(
        gradient: loading ? null : AppGradients.primaryBtn,
        color: loading ? AppColors.bgCard2 : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: loading ? [] : [
          BoxShadow(color: AppColors.blue.withOpacity(0.3),
              blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Center(
        child: loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                Text(label, style: AppText.display(15, w: FontWeight.w600,
                    color: Colors.white)),
              ]),
      ),
    ),
  );
}

// ─── Glass Card ───────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final double radius;

  const GlassCard({super.key, required this.child, this.padding,
      this.onTap, this.radius = 16});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: AppDecorations.glass(radius: radius),
      child: child,
    ),
  );
}

// ─── Stat Chip ────────────────────────────────────────────────────────────────
class StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const StatChip({super.key, required this.label,
      required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: AppDecorations.card(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32, height: 32,
          decoration: AppDecorations.icon(color, radius: 8),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 10),
        Text(value,
            style: AppText.display(18, color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppText.label()),
      ]),
    ),
  );
}

// ─── Pill Badge ───────────────────────────────────────────────────────────────
class PillBadge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const PillBadge({super.key, required this.text,
      required this.color, this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 11, color: color),
          const SizedBox(width: 4)],
      Text(text, style: TextStyle(
          color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ─── Section Header ───────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title,
      this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Text(title, style: AppText.display(15, w: FontWeight.w600)),
      const Spacer(),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(action!, style: AppText.body(13,
              w: FontWeight.w500, color: AppColors.blue)),
        ),
    ]),
  );
}

// ─── Transaction Tile ─────────────────────────────────────────────────────────
class TransactionTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onDelete;
  final bool showDate;

  const TransactionTile({super.key, required this.expense,
      this.onDelete, this.showDate = true});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.cat(expense.category);
    final fmt = NumberFormat('#,##0');
    final isIncome = expense.isIncome;

    return Dismissible(
      key: Key('tx_${expense.id}'),
      direction: onDelete != null
          ? DismissDirection.endToStart : DismissDirection.none,
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.red.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
      ),
      confirmDismiss: (_) async => await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          title: Text('Delete transaction',
              style: AppText.display(16)),
          content: Text('This action cannot be undone.',
              style: AppText.body(14)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete',
                    style: TextStyle(color: AppColors.red))),
          ],
        ),
      ) ?? false,
      onDismissed: (_) => onDelete?.call(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: AppDecorations.card(radius: 14),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: AppDecorations.icon(color, radius: 13),
            child: Icon(_catIcon(expense.category),
                color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(expense.description,
                  style: AppText.display(14, w: FontWeight.w500),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                PillBadge(
                    text: expense.category ?? 'Other',
                    color: color),
                if (expense.categoryConfidence != null &&
                    expense.categoryConfidence! > 0) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.auto_awesome_rounded,
                      size: 10, color: AppColors.t3),
                  const SizedBox(width: 2),
                  Text(
                      '${((expense.categoryConfidence ?? 0) * 100).round()}%',
                      style: AppText.label()),
                ],
              ]),
            ],
          )),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              '${isIncome ? '+' : '-'}Rs ${fmt.format(expense.amount)}',
              style: AppText.display(14, w: FontWeight.w600,
                  color: isIncome ? AppColors.green : AppColors.t1),
            ),
            if (showDate)
              Text(DateFormat('MMM d').format(expense.expenseDate),
                  style: AppText.label()),
          ]),
        ]),
      ),
    );
  }

  IconData _catIcon(String? cat) => switch (cat) {
    'Food & Dining' => Icons.restaurant_rounded,
    'Transport' => Icons.directions_car_rounded,
    'Shopping' => Icons.shopping_bag_rounded,
    'Bills & Utilities' => Icons.receipt_long_rounded,
    'Health' => Icons.favorite_rounded,
    'Entertainment' => Icons.movie_rounded,
    'Education' => Icons.school_rounded,
    'Travel' => Icons.flight_rounded,
    'Personal Care' => Icons.spa_rounded,
    'Income' => Icons.account_balance_wallet_rounded,
    _ => Icons.payments_rounded,
  };
}

// ─── Budget Progress Card ─────────────────────────────────────────────────────
class BudgetProgressCard extends StatelessWidget {
  final Budget budget;

  const BudgetProgressCard({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.cat(budget.category);
    final isOver = budget.isOverBudget;
    final barColor = isOver ? AppColors.red : color;
    final fmt = NumberFormat('#,##0');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOver ? AppColors.red.withOpacity(0.3) : AppColors.border,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: AppDecorations.icon(color, radius: 10),
            child: Icon(_catIcon(budget.category), color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(budget.category, style: AppText.display(13, w: FontWeight.w500)),
              Text('Rs ${fmt.format(budget.spent)} of Rs ${fmt.format(budget.monthlyLimit)}',
                  style: AppText.label()),
            ],
          )),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${(budget.percentage * 100).round()}%',
                style: AppText.display(14, w: FontWeight.w600,
                    color: isOver ? AppColors.red : color)),
            if (isOver)
              PillBadge(text: 'Over', color: AppColors.red),
          ]),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: budget.percentage,
            backgroundColor: AppColors.bgCard2,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isOver
              ? 'Rs ${fmt.format(budget.spent - budget.monthlyLimit)} over budget'
              : 'Rs ${fmt.format(budget.remaining ?? 0)} remaining',
          style: AppText.label(color: isOver ? AppColors.red : AppColors.t3),
        ),
      ]),
    );
  }

  IconData _catIcon(String cat) => switch (cat) {
    'Food & Dining' => Icons.restaurant_rounded,
    'Transport' => Icons.directions_car_rounded,
    'Shopping' => Icons.shopping_bag_rounded,
    'Bills & Utilities' => Icons.receipt_long_rounded,
    'Health' => Icons.favorite_rounded,
    'Entertainment' => Icons.movie_rounded,
    'Education' => Icons.school_rounded,
    'Travel' => Icons.flight_rounded,
    'Personal Care' => Icons.spa_rounded,
    _ => Icons.payments_rounded,
  };
}

// ─── Shimmer Loading ──────────────────────────────────────────────────────────
class ShimmerBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const ShimmerBox({super.key, required this.height,
      this.width, this.radius = 10});

  @override
  Widget build(BuildContext context) => Container(
    height: height, width: width,
    decoration: BoxDecoration(
      color: AppColors.bgCard2,
      borderRadius: BorderRadius.circular(radius),
    ),
  ).animate(onPlay: (c) => c.repeat())
    .shimmer(duration: 1200.ms, color: AppColors.border2.withOpacity(0.8));
}
