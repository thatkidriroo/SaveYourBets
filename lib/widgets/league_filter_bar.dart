import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class League {
  final int id;
  final String name;
  final String shortName;

  const League({required this.id, required this.name, required this.shortName});
}

const leagues = [
  League(id: 39, name: 'Premier League', shortName: 'Premier'),
  League(id: 140, name: 'La Liga', shortName: 'La Liga'),
  League(id: 135, name: 'Serie A', shortName: 'Serie A'),
  League(id: 78, name: 'Bundesliga', shortName: 'Bundesliga'),
  League(id: 61, name: 'Ligue 1', shortName: 'Ligue 1'),
  League(id: 1, name: 'World Cup', shortName: 'World Cup'),
  League(id: 10, name: 'Friendlies', shortName: 'Friendlies'),
];

class LeagueFilterBar extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  const LeagueFilterBar({super.key, required this.selectedId, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip(null, 'All', selectedId == null),
          ...leagues.map((l) => _chip(l.id, l.shortName, selectedId == l.id)),
        ],
      ),
    );
  }

  Widget _chip(int? id, String label, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(
          color: selected ? Colors.black : AppTheme.textSecondary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        )),
        selected: selected,
        selectedColor: AppTheme.winGreen,
        backgroundColor: AppTheme.surfaceLight,
        side: BorderSide(color: selected ? AppTheme.winGreen : AppTheme.border),
        onSelected: (_) => onChanged(id),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
