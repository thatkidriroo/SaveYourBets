import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MonthlySummaryCard extends StatelessWidget {
  final Map<String, dynamic> summary;

  const MonthlySummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final bets = summary['bets'] as int;
    final wins = summary['wins'] as int;
    final losses = summary['losses'] as int;
    final pl = summary['pl'] as double;
    final bestDay = summary['bestDay'] as double;
    final worstDay = summary['worstDay'] as double;
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final monthName = months[DateTime.now().month - 1];
    final plColor = pl >= 0 ? AppTheme.winGreen : AppTheme.lossRed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month, color: AppTheme.accent, size: 18),
              const SizedBox(width: 8),
              Text('$monthName Summary', style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              )),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat('Bets', '$bets', AppTheme.textPrimary),
              _stat('Won', '$wins', AppTheme.winGreen),
              _stat('Lost', '$losses', AppTheme.lossRed),
              _stat('P&L', AppTheme.formatTZS(pl, showCurrency: true), plColor),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: AppTheme.border, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              _stat('Best Day', AppTheme.formatTZS(bestDay, showCurrency: true), AppTheme.winGreen),
              _stat('Worst Day', AppTheme.formatTZS(worstDay, showCurrency: true), AppTheme.lossRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(
            color: color, fontWeight: FontWeight.w900, fontSize: 18,
          )),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(
            color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600,
          )),
        ],
      ),
    );
  }
}
