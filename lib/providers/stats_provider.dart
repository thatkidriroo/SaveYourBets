import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/bet.dart';

class StatsProvider extends ChangeNotifier {
  List<Bet> _bets = [];

  void updateBets(List<Bet> bets) {
    _bets = bets;
    notifyListeners();
  }

  int get totalBets => _bets.length;
  int get totalWon => _bets.where((b) => b.result == BetResult.win).length;
  int get totalLost => _bets.where((b) => b.result == BetResult.loss).length;
  int get totalPending => _bets.where((b) => b.result == BetResult.pending).length;

  double get overallPL => _bets.fold(0.0, (sum, b) => sum + b.profitLoss);

  double get winRate {
    final resolved = totalWon + totalLost;
    if (resolved == 0) return 0;
    return (totalWon / resolved) * 100;
  }

  double get biggestWin {
    if (_bets.isEmpty) return 0;
    return _bets
        .where((b) => b.result == BetResult.win)
        .fold(0.0, (max, b) => b.profitLoss > max ? b.profitLoss : max);
  }

  double get worstLoss {
    if (_bets.isEmpty) return 0;
    return _bets
        .where((b) => b.result == BetResult.loss)
        .fold(0.0, (min, b) => b.profitLoss < min ? b.profitLoss : min);
  }

  // Win streak (consecutive win results only)
  int get currentWinStreak {
    int streak = 0;
    final reversed = _bets.reversed.toList();
    for (final b in reversed) {
      if (b.result == BetResult.win) streak++;
      else if (b.result == BetResult.loss) break;
    }
    return streak;
  }

  int get longestWinStreak {
    int current = 0, longest = 0;
    for (final b in _bets) {
      if (b.result == BetResult.win) {
        current++;
        if (current > longest) longest = current;
      } else if (b.result == BetResult.loss) {
        current = 0;
      }
    }
    return longest;
  }

  // Monthly summary
  Map<String, dynamic> get monthlySummary {
    final now = DateTime.now();
    final monthBets = _bets.where((b) =>
        b.date.year == now.year && b.date.month == now.month).toList();
    final wins = monthBets.where((b) => b.result == BetResult.win).length;
    final losses = monthBets.where((b) => b.result == BetResult.loss).length;
    final pl = monthBets.fold(0.0, (s, b) => s + b.profitLoss);

    double bestDay = 0, worstDay = 0;
    final dailyPL = <String, double>{};
    final dayKey = DateFormat('yyyy-MM-dd');
    for (final b in monthBets) {
      final key = dayKey.format(b.date);
      dailyPL[key] = (dailyPL[key] ?? 0) + b.profitLoss;
    }
    for (final v in dailyPL.values) {
      if (v > bestDay) bestDay = v;
      if (v < worstDay) worstDay = v;
    }

    return {
      'bets': monthBets.length,
      'wins': wins,
      'losses': losses,
      'pl': pl,
      'bestDay': bestDay,
      'worstDay': worstDay,
    };
  }

  // P&L over last 30 days
  List<Map<String, dynamic>> get last30DaysPL {
    final days = <Map<String, dynamic>>[];
    final now = DateTime.now();
    final dayKey = DateFormat('yyyy-MM-dd');

    final dailyPL = <String, double>{};
    for (final b in _bets) {
      final diff = now.difference(b.date).inDays;
      if (diff > 30) continue;
      final key = dayKey.format(b.date);
      dailyPL[key] = (dailyPL[key] ?? 0) + b.profitLoss;
    }

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = dayKey.format(date);
      days.add({'date': date, 'pl': dailyPL[key] ?? 0});
    }
    return days;
  }
}
