import 'dart:convert';

class League {
  final int id;
  final String name;
  final String logo;

  League({required this.id, required this.name, required this.logo});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'logo': logo};

  factory League.fromJson(Map<String, dynamic> json) => League(
    id: json['id'] as int,
    name: json['name'] as String,
    logo: json['logo'] as String? ?? '',
  );
}

class Team {
  final int id;
  final String name;
  final String logo;

  Team({required this.id, required this.name, required this.logo});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'logo': logo};

  factory Team.fromJson(Map<String, dynamic> json) => Team(
    id: json['id'] as int,
    name: json['name'] as String,
    logo: json['logo'] as String? ?? '',
  );
}

class Fixture {
  final int id;
  final String date;
  final String status;
  final int? homeGoals;
  final int? awayGoals;
  final int? elapsed;

  Fixture({
    required this.id,
    required this.date,
    required this.status,
    this.homeGoals,
    this.awayGoals,
    this.elapsed,
  });

  DateTime get dateTime => DateTime.parse(date).toLocal();

  factory Fixture.fromJson(Map<String, dynamic> json) => Fixture(
    id: json['id'] as int,
    date: json['date'] as String,
    status: json['status']?['short'] as String? ?? 'TBD',
    homeGoals: json['goals']?['home'] as int?,
    awayGoals: json['goals']?['away'] as int?,
    elapsed: json['status']?['elapsed'] as int?,
  );
}

class Match {
  final Fixture fixture;
  final League league;
  final Team homeTeam;
  final Team awayTeam;

  Match({
    required this.fixture,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
  });

  factory Match.fromJson(Map<String, dynamic> json) => Match(
    fixture: Fixture.fromJson(json['fixture'] as Map<String, dynamic>),
    league: League.fromJson(json['league'] as Map<String, dynamic>),
    homeTeam: Team.fromJson(json['teams']?['home'] as Map<String, dynamic>),
    awayTeam: Team.fromJson(json['teams']?['away'] as Map<String, dynamic>),
  );

  static List<Match> fromJsonList(List<dynamic> list) =>
      list.map((e) => Match.fromJson(e as Map<String, dynamic>)).toList();

  static String encodeList(List<Match> matches) =>
      jsonEncode(matches.map((m) => {
        'fixture': {
          'id': m.fixture.id,
          'date': m.fixture.date,
          'status': {'short': m.fixture.status},
          'goals': {'home': m.fixture.homeGoals, 'away': m.fixture.awayGoals},
        },
        'league': m.league.toJson(),
        'teams': {
          'home': m.homeTeam.toJson(),
          'away': m.awayTeam.toJson(),
        },
      }).toList());

  static List<Match> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list.map((e) => Match.fromJson(e as Map<String, dynamic>)).toList();
  }
}

class HeadToHead {
  final List<Match> matches;
  final int homeWins;
  final int awayWins;
  final int draws;

  HeadToHead({
    required this.matches,
    required this.homeWins,
    required this.awayWins,
    required this.draws,
  });
}

class TeamForm {
  final String form; // "WWDLW" etc
  final List<Match> last5;

  TeamForm({required this.form, required this.last5});
}
