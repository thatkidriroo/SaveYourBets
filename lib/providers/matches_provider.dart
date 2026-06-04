import 'package:flutter/foundation.dart';
import '../models/match.dart';
import '../services/football_api_service.dart';
import '../services/hive_service.dart';

class MatchesProvider extends ChangeNotifier {
  final FootballApiService _api = FootballApiService();
  final HiveService _hive = HiveService.instance;

  List<Match> _todayFixtures = [];
  List<Match> _weeklyFixtures = [];
  int? _selectedLeagueId;
  bool _loadingToday = false;
  bool _loadingWeekly = false;
  String? _error;

  List<Match> get todayFixtures => _todayFixtures;
  List<Match> get weeklyFixtures => _weeklyFixtures;
  int? get selectedLeagueId => _selectedLeagueId;
  bool get loadingToday => _loadingToday;
  bool get loadingWeekly => _loadingWeekly;
  String? get error => _error;

  Future<void> loadTodayFixtures() async {
    _loadingToday = true;
    _error = null;
    notifyListeners();
    try {
      _todayFixtures = await _api.getTodayFixtures();
    } catch (e) {
      _error = e.toString();
    }
    _loadingToday = false;
    notifyListeners();
  }

  Future<void> loadWeeklyFixtures({int? leagueId}) async {
    _loadingWeekly = true;
    _error = null;
    _selectedLeagueId = leagueId;
    notifyListeners();
    try {
      _weeklyFixtures = await _api.getWeeklyFixtures(leagueId: leagueId);
    } catch (e) {
      _error = e.toString();
    }
    _loadingWeekly = false;
    notifyListeners();
  }

  Future<HeadToHead> getHeadToHead(int fixtureId) async {
    final matches = await _api.getHeadToHead(fixtureId);
    int homeWins = 0, awayWins = 0, draws = 0;
    for (final m in matches) {
      if (m.fixture.homeGoals == null || m.fixture.awayGoals == null) continue;
      if (m.fixture.homeGoals! > m.fixture.awayGoals!) homeWins++;
      else if (m.fixture.homeGoals! < m.fixture.awayGoals!) awayWins++;
      else draws++;
    }
    return HeadToHead(matches: matches, homeWins: homeWins, awayWins: awayWins, draws: draws);
  }

  Future<TeamForm> getTeamForm(int teamId) => _api.getTeamForm(teamId);

  List<int> getPreferredLeagues() => _hive.getSelectedLeagues();
}
