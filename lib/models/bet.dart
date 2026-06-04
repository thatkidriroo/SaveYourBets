import 'dart:convert';

enum BetResult {
  win,
  loss,
  pending;

  String get label {
    switch (this) {
      case BetResult.win:
        return 'Win';
      case BetResult.loss:
        return 'Loss';
      case BetResult.pending:
        return 'Pending';
    }
  }

  String toJson() => name;

  static BetResult fromJson(String json) {
    return BetResult.values.firstWhere((e) => e.name == json);
  }
}

class Bet {
  final String id;
  final DateTime date;
  final String sport;
  final String description;
  final double stake;
  final double odds;
  final BetResult result;
  final double payout;

  Bet({
    required this.id,
    required this.date,
    required this.sport,
    required this.description,
    required this.stake,
    required this.odds,
    required this.result,
    required this.payout,
  });

  double get profitLoss {
    if (result == BetResult.win) return payout - stake;
    if (result == BetResult.loss) return -stake;
    return 0;
  }

  Bet copyWith({
    String? id,
    DateTime? date,
    String? sport,
    String? description,
    double? stake,
    double? odds,
    BetResult? result,
    double? payout,
  }) {
    return Bet(
      id: id ?? this.id,
      date: date ?? this.date,
      sport: sport ?? this.sport,
      description: description ?? this.description,
      stake: stake ?? this.stake,
      odds: odds ?? this.odds,
      result: result ?? this.result,
      payout: payout ?? this.payout,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String().substring(0, 10),
        'sport': sport,
        'description': description,
        'stake': stake,
        'odds': odds,
        'result': result.toJson(),
        'payout': payout,
      };

  factory Bet.fromJson(Map<String, dynamic> json) {
    return Bet(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      sport: json['sport'] as String,
      description: json['description'] as String,
      stake: (json['stake'] as num).toDouble(),
      odds: (json['odds'] as num).toDouble(),
      result: BetResult.fromJson(json['result'] as String),
      payout: (json['payout'] as num).toDouble(),
    );
  }

  static String encodeList(List<Bet> bets) =>
      jsonEncode(bets.map((b) => b.toJson()).toList());

  static List<Bet> decodeList(String json) {
    final list = jsonDecode(json) as List<dynamic>;
    return list.map((e) => Bet.fromJson(e as Map<String, dynamic>)).toList();
  }
}
