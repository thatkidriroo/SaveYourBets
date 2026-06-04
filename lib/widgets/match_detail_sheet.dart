import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/match.dart';
import '../providers/matches_provider.dart';
import '../theme/app_theme.dart';
import 'match_card.dart';

class MatchDetailSheet extends StatefulWidget {
  final Match match;

  const MatchDetailSheet({super.key, required this.match});

  @override
  State<MatchDetailSheet> createState() => _MatchDetailSheetState();
}

class _MatchDetailSheetState extends State<MatchDetailSheet> {
  HeadToHead? _h2h;
  TeamForm? _homeForm;
  TeamForm? _awayForm;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<MatchesProvider>();
    try {
      final results = await Future.wait([
        provider.getHeadToHead(widget.match.fixture.id),
        provider.getTeamForm(widget.match.homeTeam.id),
        provider.getTeamForm(widget.match.awayTeam.id),
      ]);
      if (mounted) setState(() {
        _h2h = results[0] as HeadToHead;
        _homeForm = results[1] as TeamForm;
        _awayForm = results[2] as TeamForm;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Match Details', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${widget.match.league.name}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          MatchCard(match: widget.match),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: AppTheme.accent),
            ))
          else ...[
            if (_h2h != null) _buildH2H(),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _buildForm(widget.match.homeTeam.name, _homeForm)),
              const SizedBox(width: 12),
              Expanded(child: _buildForm(widget.match.awayTeam.name, _awayForm)),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildH2H() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const Text('Head to Head', style: TextStyle(
            color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 13,
          )),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat('${_h2h!.homeWins}', _h2h!.homeWins > _h2h!.awayWins ? AppTheme.winGreen : AppTheme.textSecondary, widget.match.homeTeam.name.split(' ').last),
              _stat('${_h2h!.draws}', AppTheme.pendingYellow, 'Draws'),
              _stat('${_h2h!.awayWins}', _h2h!.awayWins > _h2h!.homeWins ? AppTheme.winGreen : AppTheme.textSecondary, widget.match.awayTeam.name.split(' ').last),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, Color color, String label) {
    return Column(
      children: [
        Text(value, style: TextStyle(
          color: color, fontWeight: FontWeight.w900, fontSize: 22,
        )),
        Text(label, style: const TextStyle(
          color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600,
        )),
      ],
    );
  }

  Widget _buildForm(String teamName, TeamForm? form) {
    if (form == null) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(teamName, style: const TextStyle(
            color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 12,
          ), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: form.form.split('').map((c) {
              Color color;
              if (c == 'W') color = AppTheme.winGreen;
              else if (c == 'L') color = AppTheme.lossRed;
              else color = AppTheme.pendingYellow;
              return Container(
                width: 22, height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(child: Text(c, style: TextStyle(
                  color: color, fontWeight: FontWeight.w800, fontSize: 11,
                ))),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
