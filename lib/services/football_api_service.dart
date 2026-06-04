import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/match.dart';

class FootballApiService {
  static const _baseUrl = 'https://v3.football.api-sports.io';
  static const _cacheBox = 'api_cache';
  static const _cacheDuration = Duration(minutes: 30);

  String get _apiKey => dotenv.env['API_FOOTBALL_KEY'] ?? '';

  Future<Map<String, String>> _headers() async => {
    'x-apisports-key': _apiKey,
    'Content-Type': 'application/json',
  };

  Future<List<Match>> getTodayFixtures() async {
    final today = DateTime.now();
    final dateStr = '${today.year}-${_pad(today.month)}-${_pad(today.day)}';
    return _fetchMatches('/fixtures?date=$dateStr', 'today_fixtures');
  }

  Future<List<Match>> getWeeklyFixtures({int? leagueId}) async {
    final now = DateTime.now();
    final allMatches = <Match>[];
    final daysToFetch = 7;
    for (int i = 0; i < daysToFetch; i++) {
      final day = now.add(Duration(days: i));
      final dateStr = '${day.year}-${_pad(day.month)}-${_pad(day.day)}';
      final leagueParam = leagueId != null ? '&league=$leagueId' : '';
      final cacheKey = 'weekly_${leagueId ?? "all"}_$dateStr';
      try {
        final matches = await _fetchMatches('/fixtures?date=$dateStr$leagueParam', cacheKey);
        allMatches.addAll(matches);
      } catch (_) {}
    }
    return allMatches;
  }

  Future<List<Match>> getHeadToHead(int fixtureId) async {
    return _fetchMatches('/fixtures?h2h=$fixtureId&last=10', 'h2h_$fixtureId');
  }

  Future<TeamForm> getTeamForm(int teamId) async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month - 2, now.day);
    final fromStr = '${from.year}-${_pad(from.month)}-${_pad(from.day)}';
    final toStr = '${now.year}-${_pad(now.month)}-${_pad(now.day)}';
    final key = 'team_form_$teamId';
    final data = await _fetchRaw('/fixtures?team=$teamId&from=$fromStr&to=$toStr&last=5', key);
    final matches = Match.fromJsonList(data['response'] as List<dynamic>);
    final form = matches.map((m) {
      final isHome = m.homeTeam.id == teamId;
      if (m.fixture.homeGoals == null || m.fixture.awayGoals == null) return '';
      if (isHome) {
        if (m.fixture.homeGoals! > m.fixture.awayGoals!) return 'W';
        if (m.fixture.homeGoals! < m.fixture.awayGoals!) return 'L';
      } else {
        if (m.fixture.awayGoals! > m.fixture.homeGoals!) return 'W';
        if (m.fixture.awayGoals! < m.fixture.homeGoals!) return 'L';
      }
      return 'D';
    }).join();
    return TeamForm(form: form, last5: matches);
  }

  Future<List<Match>> _fetchMatches(String endpoint, String cacheKey) async {
    final data = await _fetchRaw(endpoint, cacheKey);
    if (data['response'] == null) return [];
    return Match.fromJsonList(data['response'] as List<dynamic>);
  }

  Future<Map<String, dynamic>> _fetchRaw(String endpoint, String cacheKey) async {
    final cache = await _getCached(cacheKey);
    if (cache != null) return cache;

    final uri = Uri.parse('$_baseUrl$endpoint');
    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final remaining = int.tryParse(response.headers['x-ratelimit-remaining'] ?? '0') ?? 0;
      if (remaining > 0) {
        await _setCache(cacheKey, data);
      }
      return data;
    }
    throw ApiException('API error: ${response.statusCode}');
  }

  Future<Map<String, dynamic>?> _getCached(String key) async {
    final box = await Hive.openBox(_cacheBox);
    final entry = box.get(key);
    if (entry == null) return null;
    final cached = jsonDecode(entry as String) as Map<String, dynamic>;
    final timestamp = cached['_ts'] as int? ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - timestamp > _cacheDuration.inMilliseconds) {
      await box.delete(key);
      return null;
    }
    return cached['data'] as Map<String, dynamic>?;
  }

  Future<void> _setCache(String key, Map<String, dynamic> data) async {
    final box = await Hive.openBox(_cacheBox);
    await box.put(key, jsonEncode({
      '_ts': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    }));
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
