import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bet_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/monthly_summary_card.dart';
import '../widgets/pl_chart.dart';
import '../widgets/win_streak_tracker.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final betProvider = context.read<BetProvider>();
    context.read<StatsProvider>().updateBets(betProvider.bets);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SafeArea(
        child: Consumer2<BetProvider, StatsProvider>(
          builder: (context, betProvider, statsProvider, _) {
            statsProvider.updateBets(betProvider.bets);
            final summary = statsProvider.monthlySummary;
            final chartData = statsProvider.last30DaysPL;

            if (betProvider.totalBets == 0) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bar_chart, size: 64, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    const Text('No bets logged yet', style: TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 4),
                    const Text('Start tracking to see your stats', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top stats row
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        Row(children: [
                          _statCard('Total', '${statsProvider.totalBets}', AppTheme.accent, Icons.sports),
                          const SizedBox(width: 8),
                          _statCard('Won', '${statsProvider.totalWon}', AppTheme.winGreen, Icons.arrow_upward),
                          const SizedBox(width: 8),
                          _statCard('Lost', '${statsProvider.totalLost}', AppTheme.lossRed, Icons.arrow_downward),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          _statCard('Win Rate', '${statsProvider.winRate.toStringAsFixed(1)}%', AppTheme.accent, Icons.pie_chart),
                          const SizedBox(width: 8),
                          _statCard('Biggest Win', AppTheme.formatTZS(statsProvider.biggestWin, showCurrency: true), AppTheme.winGreen, Icons.emoji_events),
                          const SizedBox(width: 8),
                          _statCard('Worst Loss', AppTheme.formatTZS(statsProvider.worstLoss, showCurrency: true), AppTheme.lossRed, Icons.warning_amber),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Win streak
                  WinStreakTracker(
                    currentStreak: statsProvider.currentWinStreak,
                    longestStreak: statsProvider.longestWinStreak,
                  ),
                  const SizedBox(height: 12),

                  // Monthly summary
                  MonthlySummaryCard(summary: summary),
                  const SizedBox(height: 12),

                  // P&L over time label
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.trending_up, color: AppTheme.accent, size: 18),
                        const SizedBox(width: 8),
                        Text('P&L Over 30 Days', style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),

                  // Chart container
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: PLChart(data: chartData),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(
              color: color, fontWeight: FontWeight.w900, fontSize: 15,
            )),
            Text(label, style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600,
            )),
          ],
        ),
      ),
    );
  }
}
