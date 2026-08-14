import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';

class LanguageNotifier extends Notifier<bool> {
  static const _key = 'is_english';

  @override
  bool build() {
    _load();
    return false; // 기본값: 한국어
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }

  Future<void> setEnglish(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, bool>(LanguageNotifier.new);

/// 현재 언어의 문자열 세트를 반환하는 파생 Provider
final stringsProvider = Provider<AppStrings>((ref) {
  final isEnglish = ref.watch(languageProvider);
  return AppStrings(isEnglish: isEnglish);
});
