import 'dart:convert';
import 'package:hive/hive.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  static const _settingsBox = 'app_settings';

  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(_settingsBox);
    await Hive.openBox('api_cache');
  }

  // --- Profile ---
  String? getProfileImage() => _box.get('profile_image');
  Future<void> setProfileImage(String path) => _box.put('profile_image', path);

  String getDisplayName() => _box.get('display_name') ?? 'Bettor';
  Future<void> setDisplayName(String name) => _box.put('display_name', name);

  String getUsername() => _box.get('username') ?? '@bettor';
  Future<void> setUsername(String username) => _box.put('username', username);

  // --- League Preferences ---
  List<int> getSelectedLeagues() {
    final data = _box.get('selected_leagues');
    if (data == null) return [39, 140, 135, 78, 61];
    final list = jsonDecode(data as String) as List<dynamic>;
    return list.cast<int>();
  }

  Future<void> setSelectedLeagues(List<int> leagues) =>
      _box.put('selected_leagues', jsonEncode(leagues));
}
