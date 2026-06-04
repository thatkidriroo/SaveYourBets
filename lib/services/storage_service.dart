import 'package:shared_preferences/shared_preferences.dart';
import '../models/bet.dart';

class StorageService {
  static const _betsKey = 'bets';

  Future<List<Bet>> loadBets() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_betsKey);
    if (json == null || json.isEmpty) return [];
    return Bet.decodeList(json);
  }

  Future<void> saveBets(List<Bet> bets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_betsKey, Bet.encodeList(bets));
  }
}
