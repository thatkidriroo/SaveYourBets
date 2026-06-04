import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bet_provider.dart';
import '../theme/app_theme.dart';

class StatsBar extends StatelessWidget {
  const StatsBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BetProvider>(
      builder: (context, provider, _) {
        final total = provider.totalBets;
        final won = provider.totalWon;
        final lost = provider.totalLost;
        final pl = provider.overallPL;
        final winRate = provider.winRate;
        final plSign = pl >= 0 ? '+' : '';
        final plColor = pl >= 0 ? AppTheme.winGreen : AppTheme.lossRed;

        if (total == 0) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                _StatItem(label: 'Total', value: '$total', color: AppTheme.textPrimary),
                _divider(),
                _StatItem(label: 'Won', value: '$won', color: AppTheme.winGreen),
                _divider(),
                _StatItem(label: 'Lost', value: '$lost', color: AppTheme.lossRed),
                _divider(),
                _StatItem(
                  label: 'P&L',
                  value: '$plSign${pl.toStringAsFixed(0)}',
                  color: plColor,
                ),
                _divider(),
                _StatItem(
                  label: 'Win Rate',
                  value: '${winRate.toStringAsFixed(1)}%',
                  color: AppTheme.accent,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 32,
      color: AppTheme.border,
      margin: const EdgeInsets.symmetric(horizontal: 10),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
