import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/matches_provider.dart';
import '../theme/app_theme.dart';
import 'match_card.dart';
import 'match_detail_sheet.dart';

class TodayMatches extends StatefulWidget {
  const TodayMatches({super.key});

  @override
  State<TodayMatches> createState() => _TodayMatchesState();
}

class _TodayMatchesState extends State<TodayMatches> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MatchesProvider>().loadTodayFixtures();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MatchesProvider>(
      builder: (context, provider, _) {
        final matches = provider.todayFixtures;
        final loading = provider.loadingToday;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sports_soccer, color: AppTheme.accent, size: 20),
                const SizedBox(width: 8),
                Text("Today's Matches", style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                if (!loading && matches.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${matches.length}', style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w700,
                    )),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (loading)
              ...List.generate(3, (_) => _shimmerCard())
            else if (provider.error != null)
              _errorCard(provider.error!)
            else if (matches.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                alignment: Alignment.center,
                child: const Text(
                  'No matches scheduled for today',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              )
            else
              ...matches.take(5).map((m) => MatchCard(
                match: m,
                onTap: () => _showDetail(context, m),
              )),
          ],
        );
      },
    );
  }

  void _showDetail(BuildContext context, match) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MatchDetailSheet(match: match),
    );
  }

  Widget _shimmerCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Shimmer.fromColors(
        baseColor: AppTheme.surfaceLight,
        highlightColor: AppTheme.surface,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _errorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.lossRed, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(error, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12))),
          TextButton(
            onPressed: () => context.read<MatchesProvider>().loadTodayFixtures(),
            child: const Text('Retry', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
