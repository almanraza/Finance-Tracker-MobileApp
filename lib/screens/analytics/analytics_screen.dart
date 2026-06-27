import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _api = ApiService();
  final _now = DateTime.now();
  late Future<ExpenseSummary> _future;

  @override
  void initState() {
    super.initState();
    _api.transactionsChanged.addListener(_reload);
    _future = _summaryFuture();
  }

  @override
  void dispose() {
    _api.transactionsChanged.removeListener(_reload);
    super.dispose();
  }

  Future<ExpenseSummary> _summaryFuture() =>
      _api.getSummary(month: _now.month, year: _now.year);

  void _reload() {
    if (mounted) {
      setState(() => _future = _summaryFuture());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<ExpenseSummary>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: ShimmerBox(height: 280, radius: 18),
            );
          }
          if (snapshot.hasError) {
            return Center(
                child:
                    Text(snapshot.error.toString(), style: AppText.body(14)));
          }
          final summary = snapshot.data;
          final entries = summary?.byCategory.entries.toList() ?? [];
          final total = entries.fold(0.0, (sum, item) => sum + item.value);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text('Analytics', style: AppText.display(22)),
              const SizedBox(height: 4),
              Text(DateFormat('MMMM yyyy').format(_now),
                  style: AppText.body(13)),
              const SizedBox(height: 18),
              Row(children: [
                StatChip(
                  label: 'Income',
                  value:
                      'Rs ${NumberFormat('#,##0').format(summary?.income ?? 0)}',
                  color: AppColors.green,
                  icon: Icons.arrow_downward_rounded,
                ),
                const SizedBox(width: 10),
                StatChip(
                  label: 'Expenses',
                  value:
                      'Rs ${NumberFormat('#,##0').format(summary?.expenses ?? 0)}',
                  color: AppColors.red,
                  icon: Icons.arrow_upward_rounded,
                ),
              ]),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: AppDecorations.card(),
                child: entries.isEmpty
                    ? SizedBox(
                        height: 220,
                        child: Center(
                            child: Text('No spending data yet',
                                style: AppText.body(14))),
                      )
                    : Column(children: [
                        SizedBox(
                          height: 220,
                          child: PieChart(PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 52,
                            sections: entries.map((entry) {
                              return PieChartSectionData(
                                value: entry.value,
                                color: AppColors.cat(entry.key),
                                title: '',
                                radius: 72,
                              );
                            }).toList(),
                          )),
                        ),
                        const SizedBox(height: 12),
                        ...entries.map((entry) {
                          final percent = total == 0
                              ? 0
                              : (entry.value / total * 100).round();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.cat(entry.key),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                  child:
                                      Text(entry.key, style: AppText.body(13))),
                              Text('$percent%',
                                  style: AppText.body(13, color: AppColors.t1)),
                            ]),
                          );
                        }),
                      ]),
              ),
            ],
          );
        },
      ),
    );
  }
}
