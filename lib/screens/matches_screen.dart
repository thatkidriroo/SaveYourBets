import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../models/match.dart';
import '../providers/matches_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/league_filter_bar.dart';
import '../widgets/match_card.dart';
import '../widgets/match_detail_sheet.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MatchesProvider>();
      final prefs = provider.getPreferredLeagues();
      provider.loadWeeklyFixtures(leagueId: prefs.isNotEmpty ? prefs.first : null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upcoming Matches'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Consumer<MatchesProvider>(
                builder: (_, provider, __) => LeagueFilterBar(
                  selectedId: provider.selectedLeagueId,
                  onChanged: (id) => provider.loadWeeklyFixtures(leagueId: id),
                ),
              ),
            ),
            Expanded(
              child: Consumer<MatchesProvider>(
                builder: (context, provider, _) {
                  if (provider.loadingWeekly) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 8,
                      itemBuilder: (_, __) => _shimmerCard(),
                    );
                  }
                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: AppTheme.lossRed, size: 48),
                          const SizedBox(height: 12),
                          Text(provider.error!, style: const TextStyle(color: AppTheme.textSecondary)),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => provider.loadWeeklyFixtures(leagueId: provider.selectedLeagueId),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (provider.weeklyFixtures.isEmpty) {
                    return const Center(
                      child: Text('No fixtures found for this period',
                        style: TextStyle(color: AppTheme.textSecondary)),
                    );
                  }
                  // Group by date
                  final grouped = <String, List<Match>>{};
                  for (final m in provider.weeklyFixtures) {
                    final key = _dateKey(m.fixture.dateTime);
                    grouped.putIfAbsent(key, () => []).add(m);
                  }
                  final dates = grouped.keys.toList()..sort();

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: dates.length,
                    itemBuilder: (_, i) {
                      final date = dates[i];
                      final matches = grouped[date]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(date, style: const TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            )),
                          ),
                          ...matches.map((m) => MatchCard(
                            match: m,
                            onTap: () => _showDetail(context, m),
                          )),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateKey(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }

  void _showDetail(BuildContext context, Match match) {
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
}
