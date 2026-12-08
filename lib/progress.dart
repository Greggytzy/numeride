import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'curriculum.dart';

class AppProgress {
  const AppProgress({
    this.studentName = '',
    this.language = 'en',
    this.musicEnabled = true,
    this.musicVolume = 0.65,
    this.effectsEnabled = true,
    this.effectsVolume = 0.75,
    this.trainAt = 0,
    this.completedActivities = const {},
    this.activityAnswers = const {},
    this.activityScores = const {},
    this.activityCoins = const {},
  });

  final String studentName;
  final String language;
  final bool musicEnabled;
  final double musicVolume;
  final bool effectsEnabled;
  final double effectsVolume;
  // 0 is School Station; 1–8 are the learning destinations; 9 is the return.
  final int trainAt;
  final Set<String> completedActivities;
  final Map<String, List<String>> activityAnswers;
  final Map<String, int> activityScores;
  final Map<String, int> activityCoins;

  bool activityComplete(String id) => completedActivities.contains(id);

  bool dayComplete(DestinationSpec destination, int day) =>
      activityComplete(activityId(destination, day, 1)) &&
      activityComplete(activityId(destination, day, 2));

  bool destinationComplete(DestinationSpec destination) =>
      dayComplete(destination, 1) &&
      dayComplete(destination, 2) &&
      dayComplete(destination, 3);

  bool dayUnlocked(DestinationSpec destination, int day) =>
      day == 1 || dayComplete(destination, day - 1);

  bool destinationUnlocked(int destinationIndex) =>
      destinationIndex == 0 ||
      (destinationIndex > 0 &&
          destinationComplete(destinations[destinationIndex - 1]));

  int get totalStars =>
      activityScores.values.fold(0, (sum, score) => sum + score);

  int get totalCoins =>
      activityCoins.values.fold(0, (sum, coins) => sum + coins);

  static String activityId(
    DestinationSpec destination,
    int day,
    int activity,
  ) => '${destination.id}_day${day}_activity$activity';

  AppProgress copyWith({
    String? studentName,
    String? language,
    bool? musicEnabled,
    double? musicVolume,
    bool? effectsEnabled,
    double? effectsVolume,
    int? trainAt,
    Set<String>? completedActivities,
    Map<String, List<String>>? activityAnswers,
    Map<String, int>? activityScores,
    Map<String, int>? activityCoins,
  }) => AppProgress(
    studentName: studentName ?? this.studentName,
    language: language ?? this.language,
    musicEnabled: musicEnabled ?? this.musicEnabled,
    musicVolume: musicVolume ?? this.musicVolume,
    effectsEnabled: effectsEnabled ?? this.effectsEnabled,
    effectsVolume: effectsVolume ?? this.effectsVolume,
    trainAt: trainAt ?? this.trainAt,
    completedActivities: completedActivities ?? this.completedActivities,
    activityAnswers: activityAnswers ?? this.activityAnswers,
    activityScores: activityScores ?? this.activityScores,
    activityCoins: activityCoins ?? this.activityCoins,
  );

  Map<String, Object?> toJson() => {
    'studentName': studentName,
    'language': language,
    'musicEnabled': musicEnabled,
    'musicVolume': musicVolume,
    'effectsEnabled': effectsEnabled,
    'effectsVolume': effectsVolume,
    'trainAt': trainAt,
    'completedActivities': completedActivities.toList(),
    'activityAnswers': activityAnswers,
    'activityScores': activityScores,
    'activityCoins': activityCoins,
  };

  factory AppProgress.fromJson(Map<String, dynamic> json) {
    final answers = <String, List<String>>{};
    final rawAnswers = json['activityAnswers'];
    if (rawAnswers is Map) {
      for (final entry in rawAnswers.entries) {
        if (entry.value is List) {
          answers[entry.key.toString()] = (entry.value as List)
              .map((value) => value.toString())
              .toList();
        }
      }
    }
    final scores = <String, int>{};
    final rawScores = json['activityScores'];
    if (rawScores is Map) {
      for (final entry in rawScores.entries) {
        final score = entry.value;
        if (score is num) scores[entry.key.toString()] = score.toInt();
      }
    }
    final coins = <String, int>{};
    final rawCoins = json['activityCoins'];
    if (rawCoins is Map) {
      for (final entry in rawCoins.entries) {
        final coin = entry.value;
        if (coin is num) coins[entry.key.toString()] = coin.toInt();
      }
    }
    final completed = json['completedActivities'] is List
        ? (json['completedActivities'] as List)
              .map((value) => value.toString())
              .toSet()
        : <String>{};
    final trainAt = json['trainAt'] is num
        ? (json['trainAt'] as num).toInt()
        : 0;
    return AppProgress(
      studentName: json['studentName']?.toString() ?? '',
      language: json['language']?.toString() == 'ceb' ? 'ceb' : 'en',
      musicEnabled: json['musicEnabled'] is bool
          ? json['musicEnabled'] as bool
          : true,
      musicVolume:
          (json['musicVolume'] as num?)?.toDouble().clamp(0, 1) ?? 0.65,
      effectsEnabled: json['effectsEnabled'] is bool
          ? json['effectsEnabled'] as bool
          : true,
      effectsVolume:
          (json['effectsVolume'] as num?)?.toDouble().clamp(0, 1) ?? 0.75,
      trainAt: trainAt.clamp(0, destinations.length + 1),
      completedActivities: completed,
      activityAnswers: answers,
      activityScores: scores,
      activityCoins: coins,
    );
  }

  String encode() => jsonEncode(toJson());

  static AppProgress decode(String value) =>
      AppProgress.fromJson(jsonDecode(value) as Map<String, dynamic>);
}

String activityId(DestinationSpec destination, int day, int activity) =>
    AppProgress.activityId(destination, day, activity);

class ProgressController extends ChangeNotifier {
  ProgressController(this._progress);

  static const _channel = MethodChannel('numeride/progress');
  static final FlutterTts _speech = FlutterTts();
  static Future<void>? _speechSetup;
  AppProgress _progress;
  AppProgress get value => _progress;

  static Future<bool> speak(String text) async {
    try {
      _speechSetup ??= _configureSpeech();
      await _speechSetup!.timeout(const Duration(seconds: 5));
      await _speech.stop();
      await _speech.speak(text).timeout(const Duration(seconds: 8));
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  static Future<void> _configureSpeech() async {
    await _speech.awaitSpeakCompletion(true);
    await _speech.setLanguage('en-US');
    await _speech.setSpeechRate(0.48);
    await _speech.setVolume(1);
  }

  static Future<void> stopSpeech() async {
    try {
      await _speech.stop();
    } on PlatformException {
      // Captions remain available if the device voice is unavailable.
    } on MissingPluginException {
      // Captions remain available in unsupported previews.
    }
  }

  static Future<ProgressController> load() async {
    try {
      final saved = await _channel.invokeMethod<String>('getProgress');
      if (saved != null && saved.isNotEmpty) {
        return ProgressController(AppProgress.decode(saved));
      }
    } on PlatformException {
      // Keep the learning journey usable in preview environments without native storage.
    } on MissingPluginException {
      // The supported Android and iOS runners provide the local storage channel.
    } on FormatException {
      // A damaged save starts a fresh ride instead of blocking the app.
    }
    return ProgressController(const AppProgress());
  }

  Future<void> setStudentName(String name) =>
      _update(_progress.copyWith(studentName: name));

  Future<void> setLanguage(String language) =>
      _update(_progress.copyWith(language: language == 'ceb' ? 'ceb' : 'en'));

  Future<void> setAudioSettings({
    bool? musicEnabled,
    double? musicVolume,
    bool? effectsEnabled,
    double? effectsVolume,
  }) => _update(
    _progress.copyWith(
      musicEnabled: musicEnabled,
      musicVolume: musicVolume,
      effectsEnabled: effectsEnabled,
      effectsVolume: effectsVolume,
    ),
  );

  Future<void> setTrainAt(int station) => _update(
    _progress.copyWith(trainAt: station.clamp(0, destinations.length + 1)),
  );

  Future<void> saveActivity({
    required String id,
    required List<String> answers,
    required int score,
    required int coins,
  }) {
    final allAnswers = Map<String, List<String>>.from(_progress.activityAnswers)
      ..[id] = List.unmodifiable(answers);
    final allScores = Map<String, int>.from(_progress.activityScores)
      ..[id] = score;
    final allCoins = Map<String, int>.from(_progress.activityCoins)
      ..[id] = coins;
    final completed = Set<String>.from(_progress.completedActivities)..add(id);
    return _update(
      _progress.copyWith(
        completedActivities: completed,
        activityAnswers: allAnswers,
        activityScores: allScores,
        activityCoins: allCoins,
      ),
    );
  }

  Future<void> saveActivityDraft({
    required String id,
    required List<String> answers,
  }) {
    final allAnswers = Map<String, List<String>>.from(_progress.activityAnswers)
      ..[id] = List.unmodifiable(answers);
    return _update(_progress.copyWith(activityAnswers: allAnswers));
  }

  Future<void> reset() => _update(const AppProgress());

  Future<void> _update(AppProgress next) async {
    _progress = next;
    notifyListeners();
    try {
      await _channel.invokeMethod<void>('saveProgress', next.encode());
    } on PlatformException {
      // Current-run state remains usable if native storage is temporarily unavailable.
    } on MissingPluginException {
      // Current-run state remains usable in unsupported previews.
    }
  }
}
