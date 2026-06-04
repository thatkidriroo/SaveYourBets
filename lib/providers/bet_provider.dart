import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/bet.dart';
import '../services/storage_service.dart';

class BetProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  List<Bet> _bets = [];
  DateTime _selectedDate = DateTime.now();
  DateTime _viewMonth = DateTime(DateTime.now().year, DateTime.now().month);

  List<Bet> get bets => List.unmodifiable(_bets);

  DateTime get selectedDate => _selectedDate;

  DateTime get viewMonth => _viewMonth;

  List<Bet> get betsForSelectedDay {
    final dayKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    return _bets.where((b) {
      return DateFormat('yyyy-MM-dd').format(b.date) == dayKey;
    }).toList();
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

  double dailyPL(DateTime date) {
    final dayKey = DateFormat('yyyy-MM-dd').format(date);
    return _bets
        .where((b) => DateFormat('yyyy-MM-dd').format(b.date) == dayKey)
        .fold(0.0, (sum, b) => sum + b.profitLoss);
  }

  int dailyBetCount(DateTime date) {
    final dayKey = DateFormat('yyyy-MM-dd').format(date);
    return _bets
        .where((b) => DateFormat('yyyy-MM-dd').format(b.date) == dayKey)
        .length;
  }

  Future<void> loadBets() async {
    _bets = await _storage.loadBets();
    notifyListeners();
  }

  Future<void> addBet(Bet bet) async {
    _bets.add(bet);
    await _storage.saveBets(_bets);
    notifyListeners();
  }

  Future<void> deleteBet(String id) async {
    _bets.removeWhere((b) => b.id == id);
    await _storage.saveBets(_bets);
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void previousMonth() {
    _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
    notifyListeners();
  }

  void goToMonth(DateTime date) {
    _viewMonth = DateTime(date.year, date.month);
    notifyListeners();
  }
}
