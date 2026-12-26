import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_models.dart';

class StorageService {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  AppSettings loadSettings() {
    final map = tryDecodeJsonMap(_prefs?.getString(ArenaConstants.settingsKey));
    if (map == null) return const AppSettings();
    return AppSettings.fromJson(map);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs?.setString(
      ArenaConstants.settingsKey,
      jsonEncode(settings.toJson()),
    );
  }

  ScoreState loadScores() {
    final map = tryDecodeJsonMap(_prefs?.getString(ArenaConstants.scoresKey));
    if (map == null) return const ScoreState();
    return ScoreState.fromJson(map);
  }

  Future<void> saveScores(ScoreState scores) async {
    await _prefs?.setString(
      ArenaConstants.scoresKey,
      jsonEncode(scores.toJson()),
    );
  }

  List<MatchRecord> loadHistory() {
    final list =
        tryDecodeJsonList(_prefs?.getString(ArenaConstants.historyKey));
    if (list == null) return [];
    final records = <MatchRecord>[];
    for (final item in list) {
      final parsed = MatchRecord.fromJson(item);
      if (parsed != null) records.add(parsed);
      if (records.length >= ArenaConstants.maxHistory) break;
    }
    return records;
  }

  Future<void> saveHistory(List<MatchRecord> history) async {
    final trimmed = history.take(ArenaConstants.maxHistory).toList();
    await _prefs?.setString(
      ArenaConstants.historyKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  List<ChatMessage> loadChat() {
    final list = tryDecodeJsonList(_prefs?.getString(ArenaConstants.chatKey));
    if (list == null) return [];
    final msgs = <ChatMessage>[];
    for (final item in list) {
      final parsed = ChatMessage.fromJson(item);
      if (parsed != null) msgs.add(parsed);
    }
    if (msgs.length > ArenaConstants.maxChatMessages) {
      return msgs.sublist(msgs.length - ArenaConstants.maxChatMessages);
    }
    return msgs;
  }

  Future<void> saveChat(List<ChatMessage> messages) async {
    final trimmed = messages.length > ArenaConstants.maxChatMessages
        ? messages.sublist(messages.length - ArenaConstants.maxChatMessages)
        : messages;
    await _prefs?.setString(
      ArenaConstants.chatKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}
