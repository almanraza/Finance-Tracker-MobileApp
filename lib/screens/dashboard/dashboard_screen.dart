import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transaction_list_screen.dart';
import '../analytics/analytics_screen.dart';
import '../budget/budget_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeTab(),
      const TransactionListScreen(),
      const AnalyticsScreen(),
      const BudgetScreen(),
    ];
    final pageIndex = _tab > 2 ? _tab - 1 : _tab;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: IndexedStack(index: pageIndex, children: pages),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onTab: (i) {
          if (i == 2) {
            _openAddTx();
            return;
          }
          setState(() => _tab = i);
        },
      ),
    );
  }

  void _openAddTx() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
    if (mounted) setState(() {});
  }
}

// ── Home Tab ──────────────────────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _api = ApiService();
  final _now = DateTime.now();
  ExpenseSummary? _summary;
  List<Expense> _recent = [];
  List<Budget> _budgets = [];
  User? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _api.transactionsChanged.addListener(_load);
    _loadUser();
    _load();
  }

  @override
  void dispose() {
    _api.transactionsChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await _api.getStoredUser();
    if (!mounted) return;
    setState(() => _user = user);
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final expenses = await _api.getExpenses(
        month: _now.month,
        year: _now.year,
        pageSize: 100,
      );
      if (!mounted) return;
      setState(() {
        _summary = ExpenseSummary.fromExpenses(
          expenses: expenses,
          month: _now.month,
          year: _now.year,
        );
        _recent = expenses.take(5).toList();
        _loading = false;
      });
      _loadBudgets();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadBudgets() async {
    try {
      final budgets = await _api.getBudgets(month: _now.month, year: _now.year);
      if (!mounted) return;
      setState(() => _budgets = budgets.take(4).toList());
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _firstName(_user?.fullName);
    final initials = _initials(_user?.fullName ?? _user?.email);
    final hasAlerts = _budgets.any((budget) => budget.isOverBudget);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.blue,
        backgroundColor: AppColors.bgCard,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Greeting bar ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(DateFormat('EEEE, MMM d').format(_now),
                            style: AppText.body(12)),
                        const SizedBox(height: 2),
                        Text('Good ${_greeting()}, $displayName',
                            style: AppText.display(17, w: FontWeight.w700)),
                      ]),
                  const Spacer(),
                  Stack(children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border2),
                      ),
                      child: const Icon(Icons.notifications_outlined,
                          size: 20, color: AppColors.t2),
                    ),
                    if (hasAlerts)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.bgBase, width: 1.5),
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(width: 10),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: AppGradients.fab,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                        child: Text(initials,
                            style: AppText.display(13,
                                w: FontWeight.w700, color: Colors.white))),
                  ),
                ]).animate().fadeIn(),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverList(
                  delegate: SliverChildListDelegate([
                if (_loading)
                  _loadingState()
                else ...[
                  // ── Balance card ────────────────────────────────────────────
                  _BalanceCard(summary: _summary)
                      .animate()
                      .fadeIn()
                      .slideY(begin: 0.15),

                  const SizedBox(height: 14),

                  // ── Stats row ───────────────────────────────────────────────
                  Row(children: [
                    StatChip(
                      label: 'Income',
                      value:
                          'Rs ${NumberFormat('#,##0').format(_summary?.income ?? 0)}',
                      color: AppColors.green,
                      icon: Icons.arrow_downward_rounded,
                    ),
                    const SizedBox(width: 10),
                    StatChip(
                      label: 'Expenses',
                      value:
                          'Rs ${NumberFormat('#,##0').format(_summary?.expenses ?? 0)}',
                      color: AppColors.red,
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ]).animate().fadeIn(delay: 80.ms),

                  const SizedBox(height: 18),

                  // ── Quick actions ───────────────────────────────────────────
                  _QuickActions(
                    onAddExpense: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddTransactionScreen()));
                      _load();
                    },
                  ).animate().fadeIn(delay: 120.ms),

                  const SizedBox(height: 20),

                  // ── Budget rings ────────────────────────────────────────────
                  if (_budgets.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Budget overview',
                      action: 'See all',
                      onAction: () {},
                    ),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _budgets.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) => _BudgetRing(budget: _budgets[i])
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 60 * i)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Spend chart ─────────────────────────────────────────────
                  if (_summary != null && _summary!.byCategory.isNotEmpty) ...[
                    SectionHeader(title: 'Spending breakdown'),
                    _SpendChart(byCategory: _summary!.byCategory)
                        .animate()
                        .fadeIn(delay: 160.ms),
                    const SizedBox(height: 20),
                  ],

                  // ── Recent transactions ─────────────────────────────────────
                  SectionHeader(
                    title: 'Recent transactions',
                    action: 'View all',
                    onAction: () {},
                  ),
                  if (_recent.isEmpty)
                    _EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: 'No transactions yet',
                      sub: 'Tap + to add your first transaction',
                    )
                  else
                    ..._recent.asMap().entries.map((e) =>
                        TransactionTile(expense: e.value)
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 60 * e.key))),

                  const SizedBox(height: 100),
                ],
              ])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingState() => Column(children: [
        const ShimmerBox(height: 160, radius: 20),
        const SizedBox(height: 14),
        Row(children: const [
          Expanded(child: ShimmerBox(height: 80)),
          SizedBox(width: 10),
          Expanded(child: ShimmerBox(height: 80)),
        ]),
        const SizedBox(height: 14),
        const ShimmerBox(height: 80),
        const SizedBox(height: 20),
        ...List.generate(
            4,
            (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: const ShimmerBox(height: 68),
                )),
      ]);

  String _greeting() {
    final h = _now.hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  String _firstName(String? name) {
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _initials(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return '?';
    final name = trimmed.contains('@') ? trimmed.split('@').first : trimmed;
    final parts = name
        .split(RegExp(r'[\s._-]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  final ExpenseSummary? summary;
  const _BalanceCard({this.summary});

  @override
  Widget build(BuildContext context) {
    final income = summary?.income ?? 0.0;
    final expenses = summary?.expenses ?? 0.0;
    final balance = income - expenses;
    final isPositive = balance >= 0;
    final pct = income == 0 ? 0.0 : (balance / income * 100);
    final fmt = NumberFormat('#,##0');

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: AppDecorations.gradientCard(radius: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Total balance',
              style: AppText.body(12, color: Colors.white.withOpacity(0.5))),
          const Spacer(),
          PillBadge(
            text: '${isPositive ? '+' : ''}${pct.toStringAsFixed(1)}%',
            color: isPositive ? AppColors.green : AppColors.red,
          ),
        ]),
        const SizedBox(height: 8),
        Text('Rs ${fmt.format(balance.abs())}',
            style:
                AppText.display(34, w: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 4),
        Text(DateFormat('MMMM yyyy').format(DateTime.now()),
            style: AppText.body(13, color: Colors.white.withOpacity(0.45))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Income',
                      style: AppText.body(11,
                          color: Colors.white.withOpacity(0.45))),
                  const SizedBox(height: 4),
                  Text('Rs ${fmt.format(income)}',
                      style: AppText.display(16,
                          w: FontWeight.w700, color: AppColors.green)),
                ])),
            Container(
                width: 1, height: 36, color: Colors.white.withOpacity(0.1)),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expenses',
                        style: AppText.body(11,
                            color: Colors.white.withOpacity(0.45))),
                    const SizedBox(height: 4),
                    Text('Rs ${fmt.format(expenses)}',
                        style: AppText.display(16,
                            w: FontWeight.w700,
                            color: const Color(0xFFf87171))),
                  ]),
            )),
          ]),
        ),
      ]),
    );
  }
}

// ── Quick Actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final VoidCallback onAddExpense;
  const _QuickActions({required this.onAddExpense});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: AppDecorations.card(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _action(Icons.add_rounded, 'Expense', AppColors.red, onAddExpense),
            _action(Icons.arrow_downward_rounded, 'Income', AppColors.green,
                () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          const AddTransactionScreen(isIncome: true)));
            }),
            _action(
                Icons.swap_horiz_rounded, 'Transfer', AppColors.purple, () {}),
            _action(Icons.bar_chart_rounded, 'Reports', AppColors.amber, () {}),
          ],
        ),
      );

  Widget _action(
          IconData icon, String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 50,
            height: 50,
            decoration: AppDecorations.icon(color, radius: 14),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppText.label()),
        ]),
      );
}

// ── Budget Ring ───────────────────────────────────────────────────────────────
class _BudgetRing extends StatelessWidget {
  final Budget budget;
  const _BudgetRing({required this.budget});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.cat(budget.category);
    final pct = budget.percentage;
    final r = 28.0;
    final circumference = 2 * 3.14159 * r;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: AppDecorations.card(),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 68,
          height: 68,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Transform.rotate(
                angle: -1.5708,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: pct,
                    color: budget.isOverBudget ? AppColors.red : color,
                    bgColor: AppColors.bgCard2,
                    circumference: circumference,
                    radius: r,
                  ),
                ),
              ),
            ),
            Text('${(pct * 100).round()}%',
                style: AppText.display(13,
                    w: FontWeight.w700,
                    color: budget.isOverBudget ? AppColors.red : color)),
          ]),
        ),
        const SizedBox(height: 5),
        Text(_shortName(budget.category),
            style: AppText.label(), textAlign: TextAlign.center),
      ]),
    );
  }

  String _shortName(String cat) {
    if (cat.contains('&')) return cat.split('&').first.trim();
    if (cat.length > 9) return '${cat.substring(0, 8)}…';
    return cat;
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;
  final double circumference;
  final double radius;

  const _RingPainter(
      {required this.progress,
      required this.color,
      required this.bgColor,
      required this.circumference,
      required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    paint.color = bgColor;
    canvas.drawCircle(Offset(cx, cy), radius, paint);

    paint.color = color;
    paint.strokeWidth = 5;
    final sweepAngle = progress.clamp(0, 1) * 6.28318;
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: radius), 0,
        sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ── Spending Chart (Pie) ──────────────────────────────────────────────────────
class _SpendChart extends StatefulWidget {
  final Map<String, double> byCategory;
  const _SpendChart({required this.byCategory});

  @override
  State<_SpendChart> createState() => _SpendChartState();
}

class _SpendChartState extends State<_SpendChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final entries = widget.byCategory.entries.toList();
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecorations.card(),
      child: Column(children: [
        Row(children: [
          SizedBox(
            width: 120,
            height: 120,
            child: PieChart(PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (_, resp) => setState(() =>
                    _touched = resp?.touchedSection?.touchedSectionIndex ?? -1),
              ),
              sections: entries.asMap().entries.map((e) {
                final touched = e.key == _touched;
                final color = AppColors.cat(e.value.key);
                return PieChartSectionData(
                  value: e.value.value,
                  color: color,
                  radius: touched ? 44 : 36,
                  title: '',
                  borderSide: touched
                      ? const BorderSide(color: Colors.white, width: 1.5)
                      : BorderSide.none,
                );
              }).toList(),
              centerSpaceRadius: 28,
              sectionsSpace: 2,
            )),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: entries.take(5).map((e) {
                  final pct = total > 0 ? (e.value / total * 100).round() : 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.cat(e.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(_shortCat(e.key),
                              style: AppText.body(12),
                              overflow: TextOverflow.ellipsis)),
                      Text('$pct%',
                          style: AppText.body(12,
                              w: FontWeight.w500, color: AppColors.t1)),
                    ]),
                  );
                }).toList()),
          ),
        ]),
      ]),
    );
  }

  String _shortCat(String cat) {
    if (cat.contains('&')) return cat.split('&').first.trim();
    return cat;
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String sub;
  const _EmptyState(
      {required this.icon, required this.message, required this.sub});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(28),
        decoration: AppDecorations.card(),
        child: Column(children: [
          Icon(icon, size: 40, color: AppColors.t3),
          const SizedBox(height: 12),
          Text(message, style: AppText.display(14, w: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(sub, style: AppText.body(12), textAlign: TextAlign.center),
        ]),
      );
}

// ── Bottom Nav ────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final Function(int) onTab;
  const _BottomNav({required this.current, required this.onTab});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _tab(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
                  _tab(1, Icons.receipt_rounded, Icons.receipt_outlined,
                      'History'),
                  // FAB
                  GestureDetector(
                    onTap: () => onTab(2),
                    child: Container(
                      width: 52,
                      height: 52,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        gradient: AppGradients.fab,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.blue.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 26),
                    ),
                  ),
                  _tab(3, Icons.insights_rounded, Icons.insights_outlined,
                      'Analytics'),
                  _tab(4, Icons.savings_rounded, Icons.savings_outlined,
                      'Budget'),
                ]),
          ),
        ),
      );

  Widget _tab(int index, IconData active, IconData inactive, String label) {
    final sel = current == index;
    return GestureDetector(
      onTap: () => onTab(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(sel ? active : inactive,
              color: sel ? AppColors.blue : AppColors.t3, size: 24),
          const SizedBox(height: 3),
          Text(label,
              style: AppText.label(color: sel ? AppColors.blue : AppColors.t3)),
        ]),
      ),
    );
  }
}
