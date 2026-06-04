import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bet.dart';
import '../providers/bet_provider.dart';
import '../theme/app_theme.dart';

class BetList extends StatelessWidget {
  const BetList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BetProvider>(
      builder: (context, provider, _) {
        final bets = provider.betsForSelectedDay;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.list_alt, color: AppTheme.accent, size: 20),
                const SizedBox(width: 8),
                Text('Bets for Today', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${bets.length} bet${bets.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (bets.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(Icons.sports_esports, size: 48, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
                    const SizedBox(height: 8),
                    const Text(
                      'No bets logged for this day',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ...bets.map((bet) => _BetCard(bet: bet)),
          ],
        );
      },
    );
  }
}

class _BetCard extends StatelessWidget {
  final Bet bet;
  const _BetCard({required this.bet});

  @override
  Widget build(BuildContext context) {
    final resultColor = AppTheme.resultColor(bet.result);
    final pl = bet.profitLoss;
    final plColor = pl >= 0 ? AppTheme.winGreen : AppTheme.lossRed;
    final plSign = pl >= 0 ? '+' : '';
    final plStr = '$plSign${pl.toStringAsFixed(0)} TZS';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bet.sport,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        if (bet.description.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              bet.description,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: resultColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: resultColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      bet.result.label,
                      style: TextStyle(
                        color: resultColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _InfoChip(icon: Icons.attach_money, label: 'Stake: ${bet.stake.toStringAsFixed(0)} TZS'),
                  const SizedBox(width: 12),
                  _InfoChip(icon: Icons.format_list_numbered, label: 'Odds: ${bet.odds.toStringAsFixed(2)}'),
                  const SizedBox(width: 12),
                  _InfoChip(icon: Icons.payments, label: 'Payout: ${bet.payout.toStringAsFixed(0)} TZS'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'P&L: $plStr',
                    style: TextStyle(
                      color: plColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 28,
                    child: TextButton.icon(
                      onPressed: () => _confirmDelete(context),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Delete', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.lossRed,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: const Text('Delete Bet', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Are you sure you want to delete this bet?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<BetProvider>().deleteBet(bet.id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.lossRed)),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}
