import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Tangent;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'curriculum.dart';
import 'localization.dart';
import 'progress.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NumerideApp());
}

class _AppAudio {
  static final AudioPlayer _music = AudioPlayer();
  static final AudioPlayer _effects = AudioPlayer();
  static final AudioPlayer _navigation = AudioPlayer();
  static final AudioPlayer _busEngine = AudioPlayer();
  static final AudioPlayer _busExhaust = AudioPlayer();
  static var musicOn = true;
  static var effectsOn = true;
  static var musicVolume = 0.65;
  static var effectsVolume = 0.75;
  static var _playingVideos = 0;
  static var _busTripToken = 0;
  static var _musicStartPending = false;
  static var _mobileEffectsContextReady = false;

  static bool get _isAndroidOrIOS =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> start() async {
    if (!musicOn ||
        _playingVideos > 0 ||
        _music.state == PlayerState.playing ||
        _musicStartPending) {
      return;
    }
    _musicStartPending = true;
    try {
      await _configureMobileEffectsContext();
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(musicVolume);
      if (_music.state == PlayerState.paused) {
        await _music.resume();
      } else {
        await _music.play(
          AssetSource('audio/backgroundmusic.mp3'),
          volume: musicVolume,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Background music failed to start: $error\n$stackTrace');
    } finally {
      _musicStartPending = false;
    }
  }

  static Future<void> _configureMobileEffectsContext() async {
    if (!_isAndroidOrIOS || _mobileEffectsContextReady) return;
    final effectContext = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
    ).build();
    await Future.wait([
      _effects.setAudioContext(effectContext),
      _navigation.setAudioContext(effectContext),
      _busEngine.setAudioContext(effectContext),
      _busExhaust.setAudioContext(effectContext),
    ]);
    _mobileEffectsContextReady = true;
  }

  static void configure(AppProgress progress) {
    musicOn = progress.musicEnabled;
    musicVolume = progress.musicVolume;
    effectsOn = progress.effectsEnabled;
    effectsVolume = progress.effectsVolume;
    unawaited(_music.setVolume(musicVolume));
    if (musicOn && _playingVideos == 0) {
      unawaited(start());
    } else {
      unawaited(_music.pause());
    }
  }

  static Future<void> playNavigation() async {
    if (!effectsOn || effectsVolume <= 0) return;
    try {
      await _configureMobileEffectsContext();
      await _navigation.play(
        AssetSource('audio/navigation.wav'),
        volume: effectsVolume * 0.45,
      );
    } catch (error, stackTrace) {
      debugPrint('Navigation sound failed to play: $error\\n$stackTrace');
    }
  }

  static void handleUserGesture() {
    if (!_isAndroidOrIOS &&
        musicOn &&
        _playingVideos == 0 &&
        _music.state != PlayerState.playing) {
      // Start directly from this pointer event for browser autoplay policies.
      unawaited(
        _music.play(
          AssetSource('audio/backgroundmusic.mp3'),
          volume: musicVolume,
        ),
      );
    }
    unawaited(playNavigation());
  }

  static Future<void> toggleMusic() async {
    // Web browsers may block the automatic start until the user taps. In that
    // case the first tap must start music, rather than toggling the preference
    // off while the player is still stopped.
    if (!musicOn) {
      musicOn = true;
      if (_playingVideos == 0) await start();
    } else if (_music.state != PlayerState.playing) {
      if (_playingVideos == 0) await start();
    } else {
      musicOn = false;
      await _music.pause();
    }
  }

  static Future<void> setMusicEnabled(bool enabled) async {
    musicOn = enabled;
    if (enabled && _playingVideos == 0) {
      await start();
    } else {
      await _music.pause();
    }
  }

  static Future<void> setMusicVolume(double volume) async {
    musicVolume = volume.clamp(0, 1).toDouble();
    await _music.setVolume(musicVolume);
  }

  static void setEffectsEnabled(bool enabled) => effectsOn = enabled;

  static void setEffectsVolume(double volume) =>
      effectsVolume = volume.clamp(0, 1).toDouble();

  static Future<void> startBusTrip() async {
    if (!effectsOn || effectsVolume <= 0) return;
    final tripToken = ++_busTripToken;
    try {
      await _configureMobileEffectsContext();
      await _busEngine.setReleaseMode(ReleaseMode.loop);
      if (tripToken != _busTripToken) return;
      await _busEngine.setVolume(effectsVolume * 0.55);
      if (tripToken != _busTripToken) return;
      await _busEngine.play(
        AssetSource('audio/bus_engine.wav'),
        volume: effectsVolume * 0.55,
      );
      if (tripToken != _busTripToken) {
        await _busEngine.stop();
        return;
      }
      await _busExhaust.play(
        AssetSource('audio/bus_exhaust.wav'),
        volume: effectsVolume * 0.7,
      );
    } catch (error, stackTrace) {
      debugPrint('Bus travel sound failed to play: $error\n$stackTrace');
    }
  }

  static Future<void> stopBusTrip() async {
    _busTripToken++;
    try {
      await _busEngine.stop();
      await _busExhaust.stop();
    } catch (error, stackTrace) {
      debugPrint('Bus travel sound failed to stop: $error\n$stackTrace');
    }
  }

  static void videoStarted() {
    _playingVideos++;
    if (_playingVideos == 1) unawaited(_music.pause());
  }

  static void videoStopped() {
    if (_playingVideos > 0) _playingVideos--;
    if (_playingVideos == 0 && musicOn) unawaited(start());
  }

  static Future<void> playAnswer(bool correct) async {
    if (!effectsOn || effectsVolume <= 0) return;
    try {
      await _configureMobileEffectsContext();
      await _effects.play(
        AssetSource(correct ? 'audio/correct.wav' : 'audio/wrong.wav'),
        volume: effectsVolume,
      );
    } catch (error, stackTrace) {
      debugPrint('Answer sound effect failed to play: $error\n$stackTrace');
    }
  }
}

class NumerideApp extends StatefulWidget {
  const NumerideApp({super.key});

  @override
  State<NumerideApp> createState() => _NumerideAppState();
}

class _NumerideAppState extends State<NumerideApp> {
  var _audioConfigured = false;
  late final Future<ProgressController> _progress = ProgressController.load();
  late final Future<CurriculumRepository> _curriculum =
      CurriculumRepository.load();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Numeride',
    debugShowCheckedModeBanner: false,
    theme: _theme,
    builder: (context, child) => Listener(
      onPointerDown: (_) => _AppAudio.handleUserGesture(),
      child: child!,
    ),
    home: ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, language, _) => FutureBuilder<List<Object>>(
        future: Future.wait<Object>([_progress, _curriculum]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              backgroundColor: AppColors.paper,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.navy),
              ),
            );
          }
          final progress = snapshot.data![0] as ProgressController;
          final curriculum = snapshot.data![1] as CurriculumRepository;
          if (!_audioConfigured) {
            _AppAudio.configure(progress.value);
            _audioConfigured = true;
          }
          if ((progress.value.language == 'ceb') !=
              (appLanguage.value == AppLanguage.bisaya)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              appLanguage.value = progress.value.language == 'ceb'
                  ? AppLanguage.bisaya
                  : AppLanguage.english;
            });
          }
          return MainJourney(progress: progress, curriculum: curriculum);
        },
      ),
    ),
  );

  ThemeData get _theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.mint,
      surface: Colors.white,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _NumeridePageTransitionsBuilder(),
        TargetPlatform.iOS: _NumeridePageTransitionsBuilder(),
        TargetPlatform.linux: _NumeridePageTransitionsBuilder(),
        TargetPlatform.macOS: _NumeridePageTransitionsBuilder(),
        TargetPlatform.windows: _NumeridePageTransitionsBuilder(),
        TargetPlatform.fuchsia: _NumeridePageTransitionsBuilder(),
      },
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
        height: 1.08,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
        height: 1.12,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: AppColors.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: AppColors.ink,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.navy,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
      iconTheme: IconThemeData(color: AppColors.navy),
      toolbarHeight: 68,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sun,
        foregroundColor: AppColors.navy,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.navy, width: 3),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.navy, width: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.navy, width: 2),
      ),
    ),
  );
}

class _NumeridePageTransitionsBuilder extends PageTransitionsBuilder {
  const _NumeridePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T>? route,
    BuildContext? context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final eased = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    final reduced = context == null || MediaQuery.disableAnimationsOf(context);
    final content = reduced
        ? child
        : SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(.025, 0),
              end: Offset.zero,
            ).animate(eased),
            child: child,
          );
    return FadeTransition(opacity: eased, child: content);
  }
}

Widget _softSwitcherTransition(
  BuildContext context,
  Widget child,
  Animation<double> animation,
) {
  final eased = CurvedAnimation(
    parent: animation,
    curve: Curves.easeInOutCubic,
    reverseCurve: Curves.easeInOutCubic,
  );
  final content = MediaQuery.disableAnimationsOf(context)
      ? child
      : SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .025),
            end: Offset.zero,
          ).animate(eased),
          child: child,
        );
  return FadeTransition(opacity: eased, child: content);
}

class AppColors {
  static const navy = Color(0xFF1B2A5C);
  static const ink = Color(0xFF1B2A5C);
  static const paper = Color(0xFF39B8F1);
  static const card = Color(0xFFFFE58A);
  static const cream = Color(0xFFFFD96A);
  static const sun = Color(0xFFFFC629);
  static const coral = Color(0xFFFF3F78);
  static const aqua = Color(0xFF18C5D9);
  static const mint = Color(0xFF31D477);
  static const lilac = Color(0xFF9559F5);
  static const muted = Color(0xFF58698F);
  static const line = Color(0xFFA7B8D4);
  static const greenMap = Color(0xFFA6E56A);
  static const road = Color(0xFF3B4266);
  static const backdrop = Color(0xFF41BDEB);
}

const _sceneAssets = <int>[2, 3, 4, 7, 5, 8, 1, 6];

String _sceneAssetFor(int destinationIndex) =>
    'assets/reference/destination-${_sceneAssets[destinationIndex]}.svg';

class MainJourney extends StatefulWidget {
  const MainJourney({
    super.key,
    required this.progress,
    required this.curriculum,
  });

  final ProgressController progress;
  final CurriculumRepository curriculum;

  @override
  State<MainJourney> createState() => _MainJourneyState();
}

class _MainJourneyState extends State<MainJourney> {
  var _hasEnteredMap = false;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.progress,
    builder: (context, _) {
      final hasName = widget.progress.value.studentName.trim().isNotEmpty;
      final page = !hasName || !_hasEnteredMap
          ? PlayerSetupScreen(
              key: const ValueKey('player-setup'),
              progress: widget.progress,
              onRegistrationStarted: () =>
                  setState(() => _hasEnteredMap = true),
              onRegisteredEnter: hasName
                  ? () => setState(() => _hasEnteredMap = true)
                  : null,
            )
          : JourneyMapScreen(
              key: const ValueKey('journey-map'),
              progress: widget.progress,
              curriculum: widget.curriculum,
            );
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) =>
            _softSwitcherTransition(context, child, animation),
        child: page,
      );
    },
  );
}

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({
    super.key,
    required this.progress,
    required this.onRegistrationStarted,
    this.onRegisteredEnter,
  });

  final ProgressController progress;
  final VoidCallback onRegistrationStarted;
  final VoidCallback? onRegisteredEnter;

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final _name = TextEditingController();
  bool _welcomeOpen = false;
  bool _soundOn = true;

  Future<void> _toggleMusic() async {
    await _AppAudio.toggleMusic();
    await widget.progress.setAudioSettings(musicEnabled: _AppAudio.musicOn);
    if (mounted) setState(() {});
  }

  void _toggleSound() => setState(() => _soundOn = !_soundOn);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Type your name to board the train.'))),
      );
      return;
    }
    widget.onRegistrationStarted();
    await widget.progress.setStudentName(name);
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 220),
    transitionBuilder: (child, animation) =>
        _softSwitcherTransition(context, child, animation),
    child: _welcomeOpen
        ? _NameEntryScreen(
            key: const ValueKey('name-entry'),
            nameController: _name,
            onBack: () => setState(() => _welcomeOpen = false),
            onStart: _start,
            onSettings: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(progress: widget.progress),
              ),
            ),
            onMusicToggle: _toggleMusic,
            onSoundToggle: _toggleSound,
          )
        : _LandingScreen(
            key: const ValueKey('landing'),
            onEnter: widget.onRegisteredEnter == null
                ? () => setState(() => _welcomeOpen = true)
                : widget.onRegisteredEnter!,
            musicOn: _AppAudio.musicOn,
            onMusicToggle: _toggleMusic,
            onSettings: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(progress: widget.progress),
              ),
            ),
          ),
  );
}

class _LandingScreen extends StatefulWidget {
  const _LandingScreen({
    super.key,
    required this.onEnter,
    required this.onSettings,
    required this.musicOn,
    required this.onMusicToggle,
  });
  final VoidCallback onEnter;
  final VoidCallback onSettings;
  final bool musicOn;
  final VoidCallback onMusicToggle;

  @override
  State<_LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<_LandingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sceneController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );

  @override
  void initState() {
    super.initState();
    _sceneController.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sceneController.stop();
      _sceneController.value = .5;
    } else if (!_sceneController.isAnimating) {
      _sceneController.repeat();
    }
  }

  @override
  void dispose() {
    _sceneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.paper,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final width = bounds.maxWidth;
          final height = bounds.maxHeight;
          final roadHeight = (height * .24).clamp(130.0, 220.0).toDouble();
          final busWidth = width > 720
              ? math.min(460.0, width * .44)
              : math.min(260.0, width * .56);
          final busForwardOffset = width > 720
              ? 0.0
              : (height * .055).clamp(28.0, 46.0).toDouble();
          final busBottom =
              math.max(0.0, roadHeight * .5 - busWidth * (108 / 232) * .5) +
              busForwardOffset;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: _SiteBackdrop(
                  roadHeight: roadHeight,
                  animation: _sceneController,
                ),
              ),
              Positioned(
                top: height * (width > 720 ? .075 : .28),
                left: 16,
                right: 16,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _sceneController,
                    builder: (context, child) {
                      final reduced = MediaQuery.disableAnimationsOf(context);
                      final bob = reduced
                          ? 0.0
                          : math.sin(_sceneController.value * math.pi * 2) * 5;
                      return Transform.translate(
                        offset: Offset(0, bob),
                        child: child,
                      );
                    },
                    child: Transform.rotate(
                      angle: -.025,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'NUMERIDE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: width > 720 ? 76 : 54,
                              fontWeight: FontWeight.w700,
                              height: 1.05,
                              letterSpacing: 1.5,
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 13
                                ..strokeJoin = StrokeJoin.round
                                ..color = AppColors.navy,
                              shadows: const [
                                Shadow(
                                  color: AppColors.navy,
                                  offset: Offset(0, 6),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'NUMERIDE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: width > 720 ? 76 : 54,
                              fontWeight: FontWeight.w700,
                              height: 1.05,
                              letterSpacing: 1.5,
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 7
                                ..strokeJoin = StrokeJoin.round
                                ..color = Colors.white,
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                for (final entry in [
                                  ('N', Color(0xFFFF4968)),
                                  ('U', Color(0xFFFF982E)),
                                  ('M', Color(0xFFFFD83D)),
                                  ('E', Color(0xFF42C879)),
                                  ('R', Color(0xFF26A9E8)),
                                  ('I', Color(0xFF6374E8)),
                                  ('D', Color(0xFF9B62DF)),
                                  ('E', Color(0xFFE9509B)),
                                ])
                                  TextSpan(
                                    text: entry.$1,
                                    style: TextStyle(color: entry.$2),
                                  ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: width > 720 ? 76 : 54,
                              fontWeight: FontWeight.w700,
                              height: 1.05,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  children: [
                    _HeaderButton(
                      label: '',
                      icon: widget.musicOn
                          ? Icons.music_note_rounded
                          : Icons.music_off_rounded,
                      onPressed: widget.onMusicToggle,
                    ),
                    const SizedBox(width: 6),
                    _HeaderButton(
                      label: tr('Settings'),
                      icon: Icons.settings_rounded,
                      onPressed: widget.onSettings,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: roadHeight - 2,
                height: math.min(
                  height * (width > 720 ? .64 : .56),
                  width > 720 ? 410 : width * 1.04,
                ),
                child: _MovingCityStrip(
                  animation: _sceneController,
                  wide: width > 720,
                ),
              ),
              Positioned(
                left: width / 2 - busWidth / 2,
                bottom: busBottom,
                child: AnimatedBuilder(
                  animation: _sceneController,
                  builder: (context, child) {
                    final reduced = MediaQuery.disableAnimationsOf(context);
                    final bob = reduced
                        ? 0.0
                        : math.sin(_sceneController.value * math.pi * 80) * .6;
                    return Transform.translate(
                      offset: Offset(0, bob),
                      child: child,
                    );
                  },
                  child: _DrivingBus(
                    width: busWidth,
                    animation: _sceneController,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Center(
                  child: _PulsingEnterButton(
                    animation: _sceneController,
                    onPressed: widget.onEnter,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _MovingCityStrip extends StatelessWidget {
  const _MovingCityStrip({required this.animation, required this.wide});

  final Animation<double> animation;
  final bool wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      const scenes = [2, 3, 4, 7, 5, 8, 1, 6];
      final tileWidth = wide
          ? math.min(bounds.maxWidth * .48, 450.0)
          : bounds.maxWidth * .46;
      final trackWidth = tileWidth * scenes.length;
      Widget sceneTile(int scene) => SizedBox(
        width: tileWidth,
        height: tileWidth * 5 / 6 + 34,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              width: tileWidth,
              height: tileWidth * 5 / 6,
              child: SvgPicture.asset(
                'assets/reference/destination-$scene.svg',
                fit: BoxFit.fill,
              ),
            ),
            Positioned(
              top: tileWidth * .38,
              child: _CityLabel(
                text: destinations[_sceneAssets.indexOf(scene)].name,
              ),
            ),
          ],
        ),
      );
      final stripHeight = tileWidth * 5 / 6 + 34;
      final strip = SizedBox(
        width: trackWidth * 2,
        height: stripHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var repeat = 0; repeat < 2; repeat++)
              for (final scene in scenes) sceneTile(scene),
          ],
        ),
      );

      return ClipRect(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Transform.translate(
            offset: Offset(-trackWidth * animation.value, 0),
            child: child,
          ),
          child: OverflowBox(
            alignment: Alignment.bottomLeft,
            minWidth: trackWidth * 2,
            maxWidth: trackWidth * 2,
            minHeight: stripHeight,
            maxHeight: stripHeight,
            child: strip,
          ),
        ),
      );
    },
  );
}

class _DrivingBus extends StatelessWidget {
  const _DrivingBus({required this.width, required this.animation});

  final double width;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    const viewWidth = 232.0;
    const viewHeight = 108.0;
    final height = width * viewHeight / viewWidth;
    final wheelSize = width * 34 / viewWidth;

    Widget wheel(double centerX) => Positioned(
      left: width * centerX / viewWidth - wheelSize / 2,
      top: width * 84 / viewWidth - wheelSize / 2,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Transform.rotate(
          angle: animation.value * math.pi * 42,
          child: _RollingWheel(size: wheelSize),
        ),
      ),
    );

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/reference/school-bus.svg',
              fit: BoxFit.fill,
            ),
          ),
          wheel(52),
          wheel(166),
        ],
      ),
    );
  }
}

class _RollingWheel extends StatelessWidget {
  const _RollingWheel({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.navy,
      shape: BoxShape.circle,
    ),
    child: Container(
      width: size * 16 / 34,
      height: size * 16 / 34,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFD8DEF5),
        shape: BoxShape.circle,
      ),
      child: CustomPaint(
        size: Size.square(size * 16 / 34),
        painter: _WheelSpokesPainter(),
      ),
    ),
  );
}

class _WheelSpokesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width / 2, size.height / 2);
    for (var index = 0; index < 4; index++) {
      final angle = index * math.pi / 4;
      final delta = Offset(math.cos(angle), math.sin(angle)) * size.width * .34;
      canvas.drawLine(center - delta, center + delta, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WheelSpokesPainter oldDelegate) => false;
}

class _NameEntryScreen extends StatelessWidget {
  const _NameEntryScreen({
    super.key,
    required this.nameController,
    required this.onBack,
    required this.onStart,
    required this.onSettings,
    required this.onMusicToggle,
    required this.onSoundToggle,
  });
  final TextEditingController nameController;
  final VoidCallback onBack;
  final VoidCallback onStart;
  final VoidCallback onSettings;
  final VoidCallback onMusicToggle;
  final VoidCallback onSoundToggle;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.paper,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final isWide = bounds.maxWidth > 720;
          return Stack(
            children: [
              const Positioned.fill(child: _SiteBackdrop(roadHeight: 112)),
              Positioned(
                left: 10,
                right: 10,
                top: 2,
                child: Column(
                  children: [
                    Row(
                      children: [
                        _HeaderButton(
                          label: tr('Back'),
                          icon: Icons.arrow_back_rounded,
                          onPressed: onBack,
                        ),
                        const Spacer(),
                        _HeaderButton(
                          label: '',
                          icon: Icons.settings_rounded,
                          onPressed: onSettings,
                        ),
                        const SizedBox(width: 6),
                        _HeaderButton(
                          label: '',
                          icon: Icons.music_note_rounded,
                          onPressed: onMusicToggle,
                        ),
                        const SizedBox(width: 6),
                        _HeaderButton(
                          label: '',
                          icon: Icons.volume_up_rounded,
                          onPressed: onSoundToggle,
                        ),
                        const SizedBox(width: 6),
                        _HeaderButton(
                          label: tr('Exit'),
                          icon: Icons.logout_rounded,
                          onPressed: onBack,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.navy, width: 2),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('BUS ROUTE'),
                                  style: TextStyle(
                                    color: Color(0xFF8FA0FF),
                                    fontSize: 10,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  tr('8 cities'),
                                  style: TextStyle(
                                    color: AppColors.sun,
                                    fontFamily: 'Fredoka',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (var i = 0; i < 8; i++) ...[
                            if (i > 0) const SizedBox(width: 5),
                            Container(
                              width: 18,
                              height: 18,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == 0
                                    ? AppColors.sun
                                    : Colors.transparent,
                                border: Border.all(
                                  color: i == 0
                                      ? AppColors.sun
                                      : const Color(0xFF6A7BC0),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: i == 0
                                      ? AppColors.navy
                                      : const Color(0xFFAAB7F1),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: 126,
                bottom: 42,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .82),
                        borderRadius: BorderRadius.circular(21),
                        border: Border.all(color: AppColors.navy, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.navy,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: .2,
                              child: SvgPicture.asset(
                                'assets/reference/destination-2.svg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.navy,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          LayoutBuilder(
                            builder: (context, panel) {
                              final intro = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.cream,
                                      border: Border.all(
                                        color: AppColors.navy,
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/reference/school-bus.svg',
                                          width: 28,
                                          height: 16,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          tr('Driver: Good day, passenger!'),
                                          style: TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    tr('Welcome to NUMERIDE!'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    tr(
                                      'We will ride to 8 destinations. Each stop has a new math skill, a discussion, guided examples, and two activities.',
                                    ),
                                    style: TextStyle(
                                      fontSize: isWide ? 17 : 22,
                                      height: 1.3,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              );
                              final form = Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    tr('What is your name?'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: nameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => onStart(),
                                    decoration: _inputDecoration('Your name'),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    height: 58,
                                    child: FilledButton(
                                      onPressed: onStart,
                                      child: Text(tr('Start the Bus!')),
                                    ),
                                  ),
                                ],
                              );
                              return SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  isWide ? 30 : 42,
                                  isWide ? 30 : 56,
                                  isWide ? 30 : 42,
                                  isWide ? 30 : 42,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight:
                                        panel.maxHeight - (isWide ? 68 : 98),
                                  ),
                                  child: isWide
                                      ? Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(child: intro),
                                            const SizedBox(width: 28),
                                            Expanded(child: form),
                                          ],
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            intro,
                                            const SizedBox(height: 12),
                                            form,
                                          ],
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(13),
      side: const BorderSide(color: AppColors.navy, width: 3),
    ),
    elevation: 2,
    shadowColor: AppColors.navy,
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(11),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: label == 'Settings' ? 10 : 12,
          vertical: 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.navy),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  color: AppColors.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _CityLabel extends StatelessWidget {
  const _CityLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 210),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.navy, width: 2.5),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    ),
  );
}

class _PulsingEnterButton extends StatelessWidget {
  const _PulsingEnterButton({required this.animation, required this.onPressed});
  final Animation<double> animation;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final reduced = MediaQuery.disableAnimationsOf(context);
      final wave = reduced ? 0.0 : math.sin(animation.value * math.pi * 40);
      return Transform.scale(
        scale: 1 + wave * .012,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            boxShadow: [
              BoxShadow(
                color: AppColors.mint.withValues(alpha: .08 + (wave + 1) * .07),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
          ),
          child: _BigGreenButton(onPressed: onPressed),
        ),
      );
    },
  );
}

class _BigGreenButton extends StatelessWidget {
  const _BigGreenButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.mint,
    elevation: 4,
    shadowColor: AppColors.navy,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(19),
      side: const BorderSide(color: AppColors.navy, width: 4),
    ),
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 27,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            SvgPicture.asset(
              'assets/reference/school-bus.svg',
              width: 32,
              height: 22,
            ),
          ],
        ),
      ),
    ),
  );
}

class _SiteBackdrop extends StatelessWidget {
  const _SiteBackdrop({this.roadHeight = 0, this.animation});
  final double roadHeight;
  final Animation<double>? animation;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width = bounds.maxWidth;
      final height = bounds.maxHeight;
      final hasRoad = roadHeight > 0;
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF22A9ED),
                    Color(0xFF54D1F0),
                    Color(0xFFFFCF55),
                  ],
                  stops: [0, .68, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: height * .11,
            right: width * .07,
            child: _PulsingSun(
              size: width > 700 ? 96 : 76,
              animation: animation,
            ),
          ),
          if (animation != null)
            Positioned.fill(child: _MathDoodleField(animation: animation!)),
          if (animation == null)
            Positioned(
              left: width * .12,
              top: height * .22,
              child: _MathDoodle(
                text: '×',
                color: AppColors.mint,
                size: width > 700 ? 46 : 34,
              ),
            ),
          if (animation == null)
            Positioned(
              left: width * .08,
              top: height * .43,
              child: _MathDoodle(text: '−', color: Color(0x6650AFFF), size: 30),
            ),
          if (animation == null)
            Positioned(
              right: width * .09,
              top: height * .34,
              child: _MathDoodle(
                text: '25',
                color: AppColors.mint,
                size: width > 700 ? 38 : 28,
              ),
            ),
          if (animation == null)
            Positioned(
              left: width * .56,
              top: height * .30,
              child: _MathDoodle(text: '5', color: AppColors.sun, size: 26),
            ),
          if (animation == null)
            Positioned(
              left: width * .16,
              top: height * .16,
              child: const SizedBox(
                width: 72,
                height: 36,
                child: CustomPaint(painter: _CloudPainter()),
              ),
            )
          else ...[
            _animatedCloud(animation!, width * .16, height * .16, 72, 36, .1),
            _animatedCloud(animation!, width * .68, height * .24, 64, 32, .48),
            _animatedCloud(animation!, width * .40, height * .32, 54, 28, .76),
          ],
          if (hasRoad)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: roadHeight,
              child: const CustomPaint(painter: _RoadPainter()),
            ),
        ],
      );
    },
  );

  Widget _animatedCloud(
    Animation<double> animation,
    double left,
    double top,
    double width,
    double height,
    double phase,
  ) => Positioned(
    left: left,
    top: top,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final drift = MediaQuery.disableAnimationsOf(context)
            ? 0.0
            : math.sin((animation.value + phase) * math.pi * 2) * 24;
        return Transform.translate(offset: Offset(drift, 0), child: child);
      },
      child: SizedBox(
        width: width,
        height: height,
        child: const CustomPaint(painter: _CloudPainter()),
      ),
    ),
  );
}

class _PulsingSun extends StatelessWidget {
  const _PulsingSun({required this.size, required this.animation});
  final double size;
  final Animation<double>? animation;

  @override
  Widget build(BuildContext context) {
    final sun = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0x55FFFFFF),
      ),
      padding: const EdgeInsets.all(10),
      child: const DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.sun),
      ),
    );
    if (animation == null) return sun;
    return AnimatedBuilder(
      animation: animation!,
      builder: (context, child) {
        final pulse = MediaQuery.disableAnimationsOf(context)
            ? 1.0
            : 1 + math.sin(animation!.value * math.pi * 20) * .025;
        return Transform.scale(scale: pulse, child: child);
      },
      child: sun,
    );
  }
}

class _MathDoodleField extends StatelessWidget {
  const _MathDoodleField({required this.animation});
  final Animation<double> animation;

  static const _symbols = <_MathDoodleSpec>[
    _MathDoodleSpec('1', Color(0xFFFF74B2), .14, .02),
    _MathDoodleSpec('2', Color(0xFFFF8E9F), .36, .12),
    _MathDoodleSpec('3', Color(0xFF54B4FF), .46, .22),
    _MathDoodleSpec('4', Color(0xFF5BE08F), .58, .32),
    _MathDoodleSpec('5', Color(0xFFFFBF1F), .54, .42),
    _MathDoodleSpec('7', Color(0xFF9B75F5), .70, .52),
    _MathDoodleSpec('9', Color(0xFFFF74B2), .79, .62),
    _MathDoodleSpec('25', Color(0xFF5BE08F), .83, .72),
    _MathDoodleSpec('+', Color(0xFF9B75F5), .10, .82),
    _MathDoodleSpec('×', Color(0xFF5BE08F), .12, .92),
    _MathDoodleSpec('−', Color(0xFF50AFFF), .08, .17),
    _MathDoodleSpec('÷', Color(0xFFFFBF1F), .90, .37),
    _MathDoodleSpec('=', Color(0xFFFF74B2), .27, .57),
    _MathDoodleSpec('10', Color(0xFFFFBF1F), .85, .07),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final reduced = MediaQuery.disableAnimationsOf(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final symbol in _symbols)
              _buildSymbol(symbol, bounds.maxWidth, bounds.maxHeight, reduced),
          ],
        );
      },
    ),
  );

  Widget _buildSymbol(
    _MathDoodleSpec symbol,
    double width,
    double height,
    bool reduced,
  ) {
    final phase = reduced ? .5 : (animation.value + symbol.offset) % 1;
    final y = reduced
        ? height * symbol.restingY
        : height * (1.08 - phase * 1.24);
    final opacity = reduced
        ? 1.0
        : math
              .min(
                (phase / .07).clamp(0.0, 1.0),
                ((1 - phase) / .06).clamp(0.0, 1.0),
              )
              .toDouble();
    final pop = (phase / .055).clamp(0.0, 1.0).toDouble();
    final scale = reduced ? 1.0 : .9 + .1 * Curves.easeOutBack.transform(pop);
    final sway = reduced ? 0.0 : math.sin(phase * math.pi * 2) * 8;
    final size = width > 700 ? symbol.size * 1.22 : symbol.size;

    return Positioned(
      left: width * symbol.x,
      top: y,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(sway, 0),
          child: Transform.rotate(
            angle: reduced ? 0 : math.sin(phase * math.pi * 2) * .07,
            child: Transform.scale(
              scale: scale,
              child: _MathDoodle(
                text: symbol.text,
                color: symbol.color,
                size: size,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MathDoodleSpec {
  const _MathDoodleSpec(this.text, this.color, this.x, this.offset);

  final String text;
  final Color color;
  final double x;
  final double offset;
  double get size =>
      text.length > 1 ? 38 : (int.tryParse(text) != null ? 34 : 32);
  double get restingY => .5;
}

class _MathDoodle extends StatelessWidget {
  const _MathDoodle({
    required this.text,
    required this.color,
    required this.size,
  });
  final String text;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color.withValues(alpha: .7),
    ),
  );
}

class _CloudPainter extends CustomPainter {
  const _CloudPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 17, size.width - 8, 15),
        const Radius.circular(9),
      ),
      paint,
    );
    canvas.drawCircle(Offset(21, 19), 12, paint);
    canvas.drawCircle(Offset(36, 13), 17, paint);
    canvas.drawCircle(Offset(53, 20), 11, paint);
  }

  @override
  bool shouldRepaint(covariant _CloudPainter oldDelegate) => false;
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()..color = AppColors.road;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), road);
    final line = Paint()
      ..color = const Color(0xFFFFE27A)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square;
    const dash = 26.0;
    for (var x = -10.0; x < size.width; x += 60) {
      canvas.drawLine(
        Offset(x, size.height * .53),
        Offset(x + dash, size.height * .53),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) => false;
}

class JourneyMapScreen extends StatefulWidget {
  const JourneyMapScreen({
    super.key,
    required this.progress,
    required this.curriculum,
  });

  final ProgressController progress;
  final CurriculumRepository curriculum;

  @override
  State<JourneyMapScreen> createState() => _JourneyMapScreenState();
}

class _JourneyMapScreenState extends State<JourneyMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _driveController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  late final Animation<double> _driveProgress = CurvedAnimation(
    parent: _driveController,
    curve: Curves.easeInOutCubic,
  );
  var _isDriving = false;
  var _driveFrom = 0;
  var _driveTo = 1;

  ProgressController get progress => widget.progress;
  CurriculumRepository get curriculum => widget.curriculum;

  @override
  void dispose() {
    unawaited(_AppAudio.stopBusTrip());
    _driveController.dispose();
    super.dispose();
  }

  Future<void> _driveToStation(int station) async {
    if (_isDriving || station == progress.value.trainAt) return;
    final from = progress.value.trainAt;
    setState(() {
      _driveFrom = from;
      _driveTo = station;
      _isDriving = true;
    });
    unawaited(_AppAudio.startBusTrip());
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        _driveController.value = 1;
      } else {
        await _driveController.forward(from: 0);
      }
      await progress.setTrainAt(station);
    } finally {
      await _AppAudio.stopBusTrip();
    }
    if (!mounted) return;
    setState(() => _isDriving = false);
    final arrival = station == destinations.length + 1
        ? 'You have arrived back at School Station!'
        : 'You have arrived at ${destinations[station - 1].name}!';
    final isDestination = station >= 1 && station <= destinations.length;
    // Speech completion is awaited so the discussion does not start over the
    // arrival announcement.
    await ProgressController.speak(tr(arrival));
    if (!mounted) return;
    if (isDestination) {
      final destination = destinations[station - 1];
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DayFlowScreen(
            destination: destination,
            day: 1,
            content: curriculum.contentFor(destination),
            progress: progress,
          ),
        ),
      );
      return;
    }
    _showArrival(context, arrival);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) {
      final state = progress.value;
      final stationName = state.trainAt == 0 || state.trainAt == 9
          ? 'School Station'
          : destinations[state.trainAt - 1].name;
      final nextName = state.trainAt < destinations.length
          ? destinations[state.trainAt].name
          : 'School Station';
      final canReturn =
          state.trainAt == destinations.length &&
          state.destinationComplete(destinations.last);
      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('TRIP MAP'),
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Color(0xFF6B79A7),
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                tr(state.trainAt == 0 ? 'To $nextName' : 'At $stationName'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  color: AppColors.sun,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: tr('Settings'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(progress: progress),
                ),
              ),
              icon: const Icon(Icons.settings_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              const Positioned.fill(child: _SiteBackdrop()),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Column(
                  children: [
                    _MapSummary(
                      name: state.studentName,
                      trainAt: state.trainAt,
                      stars: state.totalStars,
                      coins: state.totalCoins,
                      stationName: stationName,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _SurfaceCard(
                        color: AppColors.greenMap,
                        padding: const EdgeInsets.all(0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(19),
                          child: _RouteMap(
                            trainAt: state.trainAt,
                            canReturn: canReturn,
                            progress: state,
                            isDriving: _isDriving,
                            driveFrom: _driveFrom,
                            driveTo: _driveTo,
                            driveProgress: _driveProgress,
                            onTravel: _driveToStation,
                            onOpen: (index) => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DestinationScreen(
                                  destination: destinations[index],
                                  destinationIndex: index,
                                  progress: progress,
                                  curriculum: curriculum,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MapPrimaryAction(
                      state: state,
                      canReturn: canReturn,
                      progress: progress,
                      curriculum: curriculum,
                      isDriving: _isDriving,
                      onTravel: _driveToStation,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MapSummary extends StatelessWidget {
  const _MapSummary({
    required this.name,
    required this.trainAt,
    required this.stars,
    required this.coins,
    required this.stationName,
  });
  final String name;
  final int trainAt;
  final int stars;
  final int coins;
  final String stationName;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    color: AppColors.card,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.aqua,
            border: Border.all(color: AppColors.navy, width: 2),
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset('assets/reference/school-bus.svg'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Hi, $name!'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                tr('Train at $stationName  ·  3 days per stop'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
        _Badge(icon: '⭐', text: '$stars'),
        const SizedBox(width: 8),
        _Badge(icon: '🪙', text: '$coins'),
      ],
    ),
  );
}

class _MapPrimaryAction extends StatelessWidget {
  const _MapPrimaryAction({
    required this.state,
    required this.canReturn,
    required this.progress,
    required this.curriculum,
    required this.isDriving,
    required this.onTravel,
  });
  final AppProgress state;
  final bool canReturn;
  final ProgressController progress;
  final CurriculumRepository curriculum;
  final bool isDriving;
  final Future<void> Function(int station) onTravel;

  @override
  Widget build(BuildContext context) {
    if (state.trainAt == 0) {
      final first = destinations.first;
      return SizedBox(
        width: double.infinity,
        child: _TravelButton(
          label: tr('Drive to ${first.name}'),
          onPressed: isDriving ? null : () => onTravel(1),
        ),
      );
    }
    if (state.trainAt >= 1 && state.trainAt <= destinations.length) {
      final current = destinations[state.trainAt - 1];
      if (!state.destinationComplete(current)) {
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isDriving
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DestinationScreen(
                        destination: current,
                        destinationIndex: state.trainAt - 1,
                        progress: progress,
                        curriculum: curriculum,
                      ),
                    ),
                  ),
            icon: const Icon(Icons.explore_rounded),
            label: Text(tr('Open ${current.name}')),
          ),
        );
      }
      if (state.trainAt == destinations.length && canReturn) {
        return SizedBox(
          width: double.infinity,
          child: _TravelButton(
            label: tr('Return to School Station'),
            onPressed: isDriving
                ? null
                : () => onTravel(destinations.length + 1),
          ),
        );
      }
      final next = destinations[state.trainAt];
      return SizedBox(
        width: double.infinity,
        child: _TravelButton(
          label: tr('Drive to ${next.name}'),
          onPressed: isDriving ? null : () => onTravel(state.trainAt + 1),
        ),
      );
    }
    return _Pill(text: tr('JOURNEY COMPLETE'), color: AppColors.mint);
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({
    required this.trainAt,
    required this.canReturn,
    required this.progress,
    required this.isDriving,
    required this.driveFrom,
    required this.driveTo,
    required this.driveProgress,
    required this.onTravel,
    required this.onOpen,
  });
  final int trainAt;
  final bool canReturn;
  final AppProgress progress;
  final bool isDriving;
  final int driveFrom;
  final int driveTo;
  final Animation<double> driveProgress;
  final Future<void> Function(int station) onTravel;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth > 650;
      final height = wide
          ? math.min(330.0, bounds.maxHeight)
          : math.min(510.0, bounds.maxHeight);
      final size = Size(bounds.maxWidth, height);
      final points = _routePoints(size, wide);
      final nodes = <Widget>[];
      nodes.add(
        _RouteNode(
          label: tr('School'),
          icon: Image.asset(
            'icons/school.png',
            fit: BoxFit.contain,
            semanticLabel: tr('School Station'),
          ),
          color: AppColors.sun,
          current: trainAt == 0,
          enabled: false,
        ),
      );
      for (var i = 0; i < destinations.length; i++) {
        final destination = destinations[i];
        final station = i + 1;
        final unlocked = progress.destinationUnlocked(i);
        final current = trainAt == station;
        final isNext = trainAt == i && unlocked;
        nodes.add(
          _RouteNode(
            label: tr(destination.name),
            icon: _DestinationIcon(index: i, width: 68, height: 83),
            color: _destinationColor(i),
            current: current,
            enabled: unlocked,
            complete: progress.destinationComplete(destination),
            target: isNext,
            onTap: () async {
              if (isNext && !isDriving) {
                await onTravel(station);
              } else if (!isDriving &&
                  unlocked &&
                  (current || progress.destinationComplete(destination))) {
                onOpen(i);
              }
            },
          ),
        );
      }
      nodes.add(
        _RouteNode(
          label: tr('School'),
          icon: Image.asset(
            'icons/school.png',
            fit: BoxFit.contain,
            semanticLabel: tr('School Station'),
          ),
          color: AppColors.sun,
          current: trainAt == destinations.length + 1,
          enabled: canReturn,
          target: trainAt == destinations.length && canReturn,
          onTap: canReturn ? () => onTravel(destinations.length + 1) : null,
        ),
      );
      return SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _MapGroundPainter()),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _RoutePainter(points: points)),
            ),
            const Positioned.fill(child: _MapLife()),
            for (var i = 0; i < points.length; i++)
              Positioned(
                left: points[i].dx - 48,
                top: points[i].dy - 90,
                width: 96,
                height: 132,
                child: nodes[i],
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: driveProgress,
                  builder: (context, _) {
                    final reducedMotion = MediaQuery.disableAnimationsOf(
                      context,
                    );
                    var center = points[trainAt.clamp(0, points.length - 1)];
                    var angle = 0.0;
                    var direction = const Offset(1, 0);
                    if (isDriving) {
                      final segment = _routeSegmentPath(
                        points,
                        driveFrom,
                        driveTo,
                      );
                      final metric = segment.computeMetrics().first;
                      final tangent =
                          metric.getTangentForOffset(
                            metric.length * driveProgress.value,
                          ) ??
                          Tangent(points[driveFrom], const Offset(1, 0));
                      center = tangent.position;
                      direction = tangent.vector / tangent.vector.distance;
                      angle = math.atan2(direction.dy, direction.dx);
                    }
                    const busWidth = 50.0;
                    const busHeight = 24.0;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (isDriving && !reducedMotion)
                          for (var i = 0; i < 3; i++)
                            _ExhaustPuff(
                              center:
                                  center -
                                  direction *
                                      (busWidth * .48 +
                                          5 +
                                          (((driveProgress.value * 7 + i / 3) %
                                                  1) *
                                              24)),
                              age: (driveProgress.value * 7 + i / 3) % 1,
                            ),
                        Positioned(
                          left: center.dx - busWidth / 2,
                          top: center.dy - busHeight / 2 + 2,
                          child: Transform.rotate(
                            angle: reducedMotion ? 0 : angle,
                            child: SvgPicture.asset(
                              'assets/reference/school-bus.svg',
                              width: busWidth,
                              height: busHeight,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _RouteNode extends StatelessWidget {
  const _RouteNode({
    required this.label,
    required this.icon,
    required this.color,
    required this.current,
    required this.enabled,
    this.complete = false,
    this.target = false,
    this.onTap,
  });
  final String label;
  final Widget icon;
  final Color color;
  final bool current;
  final bool enabled;
  final bool complete;
  final bool target;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label:
        '$label${current ? ', current stop' : ''}${complete
            ? ', complete'
            : enabled
            ? ''
            : ', locked'}',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          if (target)
            Positioned(
              top: 79,
              child: Container(
                width: 72,
                height: 26,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.coral, width: 3),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
          Positioned(
            top: 0,
            child: SizedBox(width: 68, height: 83, child: icon),
          ),
          Positioned(
            top: 73,
            child: Container(
              width: 62,
              height: 22,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.navy, width: 2.5),
              ),
            ),
          ),
          if (target) const Positioned(top: 1, child: _MapPointer()),
          if (complete)
            const Positioned(
              top: 5,
              right: 7,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Color(0xFF2FBF71),
                child: Icon(Icons.check, size: 14, color: Colors.white),
              ),
            ),
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Container(
              height: 23,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.navy, width: 2),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 11,
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

const _destinationIconFiles = <String>[
  'icons/Ice Cream Land.png',
  'icons/zoo.png',
  'icons/Fruit Market.png',
  'icons/rainbowrailroad.png',
  'icons/carnival.png',
  'icons/clockcity.png',
  'icons/leyte pacific.png',
  'icons/Toy Land.png',
];

class _DestinationIcon extends StatelessWidget {
  const _DestinationIcon({
    required this.index,
    required this.width,
    required this.height,
  });

  final int index;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    _destinationIconFiles[index],
    width: width,
    height: height,
    fit: BoxFit.contain,
    semanticLabel: destinations[index].name,
  );
}

class _ExhaustPuff extends StatelessWidget {
  const _ExhaustPuff({required this.center, required this.age});

  final Offset center;
  final double age;

  @override
  Widget build(BuildContext context) {
    final diameter = 6 + age * 8;
    return Positioned(
      left: center.dx - diameter / 2,
      top: center.dy - diameter / 2,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          color: Color.fromRGBO(125, 132, 148, .55 * (1 - age)),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _MapPointer extends StatelessWidget {
  const _MapPointer();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(22, 18), painter: _PointerPainter());
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 2)
      ..lineTo(size.width - 2, 2)
      ..lineTo(size.width / 2, size.height - 1)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.coral);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) => false;
}

List<Offset> _routePoints(Size size, bool wide) {
  if (wide) {
    final pad = math.max(56.0, size.width * .06);
    return List<Offset>.generate(10, (i) {
      final t = i / 9;
      return Offset(
        pad + t * (size.width - 2 * pad),
        size.height * .5 - 4 + math.sin(i * 1.15 + .5) * size.height * .2,
      );
    });
  }
  final xs = [size.width * .22, size.width * .5, size.width * .78];
  final step = (size.height - 140) / 3;
  final ys = [
    size.height - 64,
    size.height - 64 - step,
    size.height - 64 - 2 * step,
    size.height - 64 - 3 * step,
  ];
  return List<Offset>.generate(10, (i) {
    final row = i ~/ 3;
    final column = i % 3;
    final position = row.isOdd ? 2 - column : column;
    return Offset(xs[position], ys[row]);
  });
}

Path _routeSegmentPath(List<Offset> points, int from, int to) {
  final direction = to >= from ? 1 : -1;
  final p0 = points[(from - direction).clamp(0, points.length - 1)];
  final p1 = points[from];
  final p2 = points[to];
  final p3 = points[(to + direction).clamp(0, points.length - 1)];
  return Path()
    ..moveTo(p1.dx, p1.dy)
    ..cubicTo(
      p1.dx + (p2.dx - p0.dx) / 6,
      p1.dy + (p2.dy - p0.dy) / 6,
      p2.dx - (p3.dx - p1.dx) / 6,
      p2.dy - (p3.dy - p1.dy) / 6,
      p2.dx,
      p2.dy,
    );
}

class _MapGroundPainter extends CustomPainter {
  const _MapGroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFC8F0B8),
    );
    final upperHill = Path()
      ..moveTo(0, size.height * .12)
      ..cubicTo(
        size.width * .2,
        size.height * .32,
        size.width * .28,
        -size.height * .04,
        size.width * .52,
        size.height * .14,
      )
      ..cubicTo(
        size.width * .76,
        size.height * .34,
        size.width * .82,
        size.height * .02,
        size.width,
        size.height * .16,
      )
      ..lineTo(size.width, size.height * .42)
      ..cubicTo(
        size.width * .7,
        size.height * .32,
        size.width * .32,
        size.height * .48,
        0,
        size.height * .36,
      )
      ..close();
    canvas.drawPath(
      upperHill,
      Paint()..color = const Color(0xFFB5E8A5).withValues(alpha: .72),
    );

    final lowerHill = Path()
      ..moveTo(0, size.height * .72)
      ..cubicTo(
        size.width * .22,
        size.height * .56,
        size.width * .36,
        size.height * .9,
        size.width * .62,
        size.height * .72,
      )
      ..cubicTo(
        size.width * .8,
        size.height * .58,
        size.width * .9,
        size.height * .68,
        size.width,
        size.height * .58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      lowerHill,
      Paint()..color = const Color(0xFFA6DF96).withValues(alpha: .64),
    );

    final pond = Path()
      ..moveTo(size.width * .77, size.height * .08)
      ..cubicTo(
        size.width * .88,
        size.height * .02,
        size.width * .98,
        size.height * .1,
        size.width * .94,
        size.height * .2,
      )
      ..cubicTo(
        size.width * .9,
        size.height * .28,
        size.width * .78,
        size.height * .24,
        size.width * .77,
        size.height * .08,
      )
      ..close();
    canvas.drawPath(
      pond,
      Paint()..color = const Color(0xFF85DDF0).withValues(alpha: .72),
    );

    final flowers = [
      Offset(size.width * .18, size.height * .48),
      Offset(size.width * .9, size.height * .43),
      Offset(size.width * .12, size.height * .88),
      Offset(size.width * .72, size.height * .9),
    ];
    for (final center in flowers) {
      canvas.drawCircle(center, 4, Paint()..color = const Color(0xFFFFF5C2));
      canvas.drawCircle(center, 1.5, Paint()..color = AppColors.sun);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGroundPainter oldDelegate) => false;
}

class _MapLife extends StatefulWidget {
  const _MapLife();

  @override
  State<_MapLife> createState() => _MapLifeState();
}

class _MapLifeState extends State<_MapLife>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void initState() {
    super.initState();
    _animation.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.stop();
      _animation.value = .5;
    } else if (!_animation.isAnimating) {
      _animation.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  Widget _animal({
    required String emoji,
    required String name,
    required double left,
    required double top,
    required double size,
  }) => Positioned(
    left: left,
    top: top,
    child: AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final reduced = MediaQuery.disableAnimationsOf(context);
        final bob = reduced ? 0.0 : math.sin(_animation.value * math.pi) * 4;
        return Transform.translate(offset: Offset(0, -bob), child: child);
      },
      child: Tooltip(
        message: tr('Tap the $name'),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  tr('$name says hello! Keep exploring the route.'),
                ),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(emoji, style: TextStyle(fontSize: size, height: 1)),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth > 650;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (wide) ...[
            _animal(
              emoji: '\u{1F431}',
              name: 'cat',
              left: bounds.maxWidth * .14,
              top: 4,
              size: 30,
            ),
            _animal(
              emoji: '\u{1F436}',
              name: 'dog',
              left: bounds.maxWidth * .72,
              top: 5,
              size: 32,
            ),
            _animal(
              emoji: '\u{1F426}',
              name: 'bird',
              left: bounds.maxWidth * .47,
              top: bounds.maxHeight - 42,
              size: 27,
            ),
          ] else ...[
            _animal(
              emoji: '\u{1F431}',
              name: 'cat',
              left: 2,
              top: bounds.maxHeight * .22,
              size: 27,
            ),
            _animal(
              emoji: '\u{1F436}',
              name: 'dog',
              left: bounds.maxWidth - 36,
              top: bounds.maxHeight * .48,
              size: 28,
            ),
            _animal(
              emoji: '\u{1F426}',
              name: 'bird',
              left: 3,
              top: bounds.maxHeight * .73,
              size: 25,
            ),
          ],
        ],
      );
    },
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.points});
  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPath = _smoothPath(points);
    final treePositions = size.width > 650
        ? [
            Offset(size.width * .13, size.height * .13),
            Offset(size.width * .38, size.height * .12),
            Offset(size.width * .69, size.height * .12),
            Offset(size.width * .88, size.height * .83),
            Offset(size.width * .31, size.height * .86),
            Offset(size.width * .61, size.height * .88),
          ]
        : [
            Offset(size.width * .04, size.height * .18),
            Offset(size.width * .96, size.height * .3),
            Offset(size.width * .04, size.height * .55),
            Offset(size.width * .96, size.height * .72),
            Offset(size.width * .04, size.height * .84),
            Offset(size.width * .96, size.height * .12),
          ];
    for (final p in treePositions) {
      if (points.every((node) => (node - p).distance > 54)) {
        _drawTree(canvas, p);
      }
    }
    canvas.drawPath(
      roadPath,
      Paint()
        ..color = AppColors.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 37
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      roadPath,
      Paint()
        ..color = AppColors.road
        ..style = PaintingStyle.stroke
        ..strokeWidth = 29
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final dashes = Path();
    for (final metric in roadPath.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 40) {
        dashes.addPath(
          metric.extractPath(distance, math.min(distance + 20, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = const Color(0xFFFFE27A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[math.max(0, i - 1)];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = points[math.min(points.length - 1, i + 2)];
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    return path;
  }

  void _drawTree(Canvas canvas, Offset ground) {
    final trunk = Paint()..color = const Color(0xFF9A6B3F);
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(Rect.fromLTWH(ground.dx - 3, ground.dy - 18, 6, 18), trunk);
    for (final leaf in [
      Offset(ground.dx, ground.dy - 28),
      Offset(ground.dx - 7, ground.dy - 22),
    ]) {
      canvas.drawCircle(
        leaf,
        leaf.dx == ground.dx ? 13 : 9,
        Paint()
          ..color = leaf.dx == ground.dx
              ? const Color(0xFF52C58F)
              : const Color(0xFF6FD8A2),
      );
      canvas.drawCircle(leaf, leaf.dx == ground.dx ? 13 : 9, outline);
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.points != points;
}

Color _destinationColor(int index) => [
  AppColors.coral,
  AppColors.mint,
  AppColors.sun,
  AppColors.aqua,
  AppColors.lilac,
][index % 5];
void _showArrival(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(tr(message)),
        duration: const Duration(seconds: 2),
      ),
    );
}

class _TravelButton extends StatelessWidget {
  const _TravelButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/reference/school-bus.svg',
          width: 40,
          height: 20,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}

class DestinationScreen extends StatelessWidget {
  const DestinationScreen({
    super.key,
    required this.destination,
    required this.destinationIndex,
    required this.progress,
    required this.curriculum,
  });

  final DestinationSpec destination;
  final int destinationIndex;
  final ProgressController progress;
  final CurriculumRepository curriculum;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) {
      final state = progress.value;
      final lesson = curriculum.contentFor(destination);
      return Scaffold(
        appBar: AppBar(title: Text(tr(destination.name))),
        body: Stack(
          children: [
            const Positioned.fill(child: _SiteBackdrop()),
            ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _DestinationHero(
                  destination: destination,
                  index: destinationIndex,
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: _Badge(
                        icon: '⭐',
                        text: tr('${state.totalStars} stars'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _Badge(
                        icon: '📘',
                        text: tr('${lesson.examples.length} examples'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 21),
                Text(
                  tr('Choose a learning day'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 11),
                for (var day = 1; day <= 3; day++) ...[
                  _DayCard(
                    destination: destination,
                    day: day,
                    complete: state.dayComplete(destination, day),
                    unlocked: state.dayUnlocked(destination, day),
                    activitiesComplete: [1, 2]
                        .where(
                          (activity) => state.activityComplete(
                            AppProgress.activityId(destination, day, activity),
                          ),
                        )
                        .length,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DayFlowScreen(
                          destination: destination,
                          day: day,
                          content: lesson,
                          progress: progress,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (state.destinationComplete(destination))
                  _SurfaceCard(
                    color: AppColors.mint,
                    child: Row(
                      children: [
                        Text('🏆', style: TextStyle(fontSize: 28)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tr(
                              'All three days complete. Your next stop is ready when you are.',
                            ),
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 22),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _DestinationHero extends StatelessWidget {
  const _DestinationHero({required this.destination, required this.index});
  final DestinationSpec destination;
  final int index;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    color: AppColors.card,
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: .48,
              child: SvgPicture.asset(_sceneAssetFor(index), fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.white.withValues(alpha: .68)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 220),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 128,
                        height: 145,
                        child: SvgPicture.asset(
                          'assets/reference/landmark-${index + 1}.svg',
                        ),
                      ),
                      const Spacer(),
                      _Pill(
                        text: '${tr('WEEK')} ${destination.week}',
                        color: AppColors.cream,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tr(destination.topic),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    tr(destination.intro),
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.destination,
    required this.day,
    required this.complete,
    required this.unlocked,
    required this.activitiesComplete,
    required this.onTap,
  });
  final DestinationSpec destination;
  final int day;
  final bool complete;
  final bool unlocked;
  final int activitiesComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: unlocked ? 1 : .6,
    child: InkWell(
      onTap: unlocked ? onTap : null,
      borderRadius: BorderRadius.circular(22),
      child: _SurfaceCard(
        color: AppColors.card,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: complete ? AppColors.mint : AppColors.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.navy, width: 1.5),
              ),
              child: Text(
                '$day',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: AppColors.navy,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Day $day'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Discussion · Examples · 2 activities',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  if (unlocked)
                    Text(
                      complete
                          ? tr('Complete')
                          : tr('$activitiesComplete of 2 activities done'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              complete
                  ? Icons.check_circle_rounded
                  : unlocked
                  ? Icons.chevron_right_rounded
                  : Icons.lock_outline_rounded,
              color: AppColors.navy,
            ),
          ],
        ),
      ),
    ),
  );
}

class DayFlowScreen extends StatefulWidget {
  const DayFlowScreen({
    super.key,
    required this.destination,
    required this.day,
    required this.content,
    required this.progress,
  });
  final DestinationSpec destination;
  final int day;
  final DestinationContent content;
  final ProgressController progress;

  @override
  State<DayFlowScreen> createState() => _DayFlowScreenState();
}

class _DayFlowScreenState extends State<DayFlowScreen> {
  int _stage = 0;

  String get _activityKey =>
      AppProgress.activityId(widget.destination, widget.day, _stage - 1);

  @override
  Widget build(BuildContext context) {
    final stageNames = [
      tr('Discussion'),
      tr('Guided examples'),
      tr('Activity 1'),
      tr('Activity 2'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${tr(widget.destination.name)} · ${tr('Day')} ${widget.day}',
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              scrollDirection: Axis.horizontal,
              itemCount: stageNames.length,
              separatorBuilder: (context, index) => const SizedBox(width: 7),
              itemBuilder: (context, index) => _Pill(
                text: '${index + 1} · ${stageNames[index]}',
                color: index == _stage
                    ? AppColors.sun
                    : Colors.white.withValues(alpha: .18),
                textColor: index == _stage ? AppColors.navy : Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: _SiteBackdrop()),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) =>
                _softSwitcherTransition(context, child, animation),
            child: switch (_stage) {
              0 => DiscussionStage(
                key: const ValueKey('discussion'),
                destination: widget.destination,
                onContinue: () => setState(() => _stage = 1),
              ),
              1 => ExamplesStage(
                key: const ValueKey('examples'),
                destination: widget.destination,
                day: widget.day,
                examples: widget.content.examplesForDay(widget.day),
                onContinue: () => setState(() => _stage = 2),
              ),
              2 || 3 => ActivityStage(
                key: ValueKey(_activityKey),
                destination: widget.destination,
                day: widget.day,
                activityNumber: _stage - 1,
                content: widget.content.activity(widget.day, _stage - 1),
                progress: widget.progress,
                onComplete: () => setState(() => _stage = _stage == 2 ? 3 : 4),
              ),
              _ => DayCompleteStage(
                destination: widget.destination,
                day: widget.day,
              ),
            },
          ),
        ],
      ),
    );
  }
}

class DiscussionStage extends StatelessWidget {
  const DiscussionStage({
    super.key,
    required this.destination,
    required this.onContinue,
  });
  final DestinationSpec destination;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      children: [
        Expanded(
          child: _videoForDestination(destination) == null
              ? DiscussionPlayer(destination: destination, compact: true)
              : VideoDiscussionPlayer(destination: destination, compact: true),
        ),
        const SizedBox(height: 13),
        _CaptionNote(
          text: tr(
            _videoForDestination(destination) == null
                ? 'Animated discussion with captions and optional narration'
                : 'Topic video discussion · play, pause, and replay anytime',
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onContinue,
            child: Text(tr('Continue to guided examples')),
          ),
        ),
      ],
    ),
  );
}

String? _videoForDestination(DestinationSpec destination) =>
    switch (destination.id) {
      'ice_cream_land' => 'assets/videos/week-1-fractions.mp4',
      'zoo' => 'assets/videos/week-2-mass.mp4',
      'fruit_market' => 'assets/videos/week-3-addition.mp4',
      'rainbow_railroad' => 'assets/videos/week-3-patterns.mp4',
      'carnival' => 'assets/videos/week-4-multiplication.mp4',
      'clock_city' => 'assets/videos/week-4-subtraction.mp4',
      'leyte_pacific' => 'assets/videos/week-5-division.mp4',
      _ => null,
    };

class VideoDiscussionPlayer extends StatefulWidget {
  const VideoDiscussionPlayer({
    super.key,
    required this.destination,
    this.compact = false,
  });

  final DestinationSpec destination;
  final bool compact;

  @override
  State<VideoDiscussionPlayer> createState() => _VideoDiscussionPlayerState();
}

class _VideoDiscussionPlayerState extends State<VideoDiscussionPlayer> {
  late final VideoPlayerController _controller;
  var _showControls = true;
  var _lastShownSecond = -1;
  var _lastShownDuration = Duration.zero;
  var _lastShownPlaying = false;
  int? _pendingSeekMilliseconds;

  Duration get _duration {
    final reported = _controller.value.duration;
    if (reported > Duration.zero) return reported;
    return switch (widget.destination.id) {
      'ice_cream_land' => const Duration(milliseconds: 159559),
      'zoo' => const Duration(milliseconds: 83933),
      'fruit_market' => const Duration(milliseconds: 69500),
      'rainbow_railroad' => const Duration(milliseconds: 134300),
      _ => Duration.zero,
    };
  }

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      _videoForDestination(widget.destination)!,
    );
    _controller.addListener(_onControllerChanged);
    _controller.initialize().then((_) {
      if (!mounted) return;
      _controller.setLooping(false);
      _controller.play();
      _onControllerChanged();
    });
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final value = _controller.value;
    final second = value.position.inSeconds;
    if (value.isPlaying != _lastShownPlaying) {
      if (value.isPlaying) {
        _AppAudio.videoStarted();
      } else {
        _AppAudio.videoStopped();
      }
    }
    if (second == _lastShownSecond &&
        _duration == _lastShownDuration &&
        value.isPlaying == _lastShownPlaying) {
      return;
    }
    _lastShownSecond = second;
    _lastShownDuration = _duration;
    _lastShownPlaying = value.isPlaying;
    setState(() {});
  }

  @override
  void dispose() {
    if (_lastShownPlaying) _AppAudio.videoStopped();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (!_controller.value.isInitialized) return;
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      if (_controller.value.position >= _controller.value.duration) {
        await _controller.seekTo(Duration.zero);
      }
      await _controller.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _replay() async {
    await _controller.seekTo(Duration.zero);
    await _controller.play();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    color: AppColors.navy,
    padding: EdgeInsets.all(widget.compact ? 13 : 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.ondemand_video_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${tr(widget.destination.name).toUpperCase()} ${tr('Discussion').toUpperCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .8,
                ),
              ),
            ),
            IconButton(
              tooltip: tr('Full screen'),
              onPressed: widget.compact
                  ? () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: AppBar(
                            title: Text(
                              '${widget.destination.name} discussion',
                            ),
                          ),
                          body: SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: VideoDiscussionPlayer(
                                destination: widget.destination,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : null,
              icon: const Icon(Icons.fullscreen_rounded, color: Colors.white),
            ),
          ],
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: ColoredBox(
              color: Colors.black,
              child: _controller.value.isInitialized
                  ? GestureDetector(
                      onTap: () =>
                          setState(() => _showControls = !_showControls),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: AspectRatio(
                              aspectRatio: _controller.value.aspectRatio,
                              child: VideoPlayer(_controller),
                            ),
                          ),
                          if (_showControls)
                            IconButton.filled(
                              onPressed: _togglePlayback,
                              iconSize: 36,
                              icon: Icon(
                                _controller.value.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                            ),
                        ],
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(color: AppColors.sun),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 5,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: _controller.value.isInitialized
                ? _duration.inMilliseconds <= 0
                      ? 0
                      : ((_pendingSeekMilliseconds ??
                                    _controller.value.position.inMilliseconds) /
                                _duration.inMilliseconds)
                            .clamp(0.0, 1.0)
                : 0,
            min: 0,
            max: 1,
            onChanged:
                !_controller.value.isInitialized ||
                    _duration.inMilliseconds <= 0
                ? null
                : (value) => setState(
                    () => _pendingSeekMilliseconds =
                        (_duration.inMilliseconds * value).round(),
                  ),
            onChangeEnd: (value) {
              final target =
                  _pendingSeekMilliseconds ??
                  (_duration.inMilliseconds * value).round();
              _pendingSeekMilliseconds = null;
              unawaited(_controller.seekTo(Duration(milliseconds: target)));
            },
          ),
        ),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: tr('Play or pause'),
              onPressed: _togglePlayback,
              icon: Icon(
                _controller.value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
            IconButton.filledTonal(
              tooltip: tr('Replay video'),
              onPressed: _replay,
              icon: const Icon(Icons.replay_rounded),
            ),
            const Spacer(),
            if (_controller.value.isInitialized)
              Text(
                '${_formatVideoTime(_controller.value.position)} / ${_formatVideoTime(_duration)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
          ],
        ),
      ],
    ),
  );
}

String _formatVideoTime(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

class DiscussionPlayer extends StatefulWidget {
  const DiscussionPlayer({
    super.key,
    required this.destination,
    this.compact = false,
  });
  final DestinationSpec destination;
  final bool compact;

  @override
  State<DiscussionPlayer> createState() => _DiscussionPlayerState();
}

class _DiscussionPlayerState extends State<DiscussionPlayer> {
  Timer? _timer;
  int _slide = 0;
  double _fraction = 0;
  bool _playing = true;
  bool _narrationEnabled = false;
  static const _secondsPerSlide = 7;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_narrationEnabled) unawaited(ProgressController.stopSpeech());
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_playing) return;
      String? narration;
      setState(() {
        _fraction += 1 / _secondsPerSlide;
        if (_fraction >= 1) {
          _fraction = 0;
          if (_slide < widget.destination.discussion.length - 1) {
            _slide++;
            narration = widget.destination.discussion[_slide].caption;
          } else {
            _playing = false;
            _timer?.cancel();
          }
        }
      });
      if (narration != null && _narrationEnabled) unawaited(_speak(narration!));
    });
  }

  Future<bool> _speak(String text) => ProgressController.speak(text);

  Future<void> _toggleNarration() async {
    if (_narrationEnabled) {
      await ProgressController.stopSpeech();
      if (mounted) setState(() => _narrationEnabled = false);
      return;
    }
    final slide = widget.destination.discussion[_slide];
    final available = await _speak('${slide.title}. ${slide.caption}');
    if (!mounted) return;
    if (available) {
      setState(() => _narrationEnabled = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No offline English voice is installed. Captions are still available.',
          ),
        ),
      );
    }
  }

  Future<void> _togglePlayback() async {
    if (_playing) {
      await ProgressController.stopSpeech();
      if (mounted) setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    if (_narrationEnabled) {
      final slide = widget.destination.discussion[_slide];
      if (!await _speak('${slide.title}. ${slide.caption}') && mounted) {
        setState(() => _narrationEnabled = false);
      }
    }
  }

  void _seek(double value) {
    setState(() {
      final bounded = value.clamp(
        0,
        widget.destination.discussion.length.toDouble() - .001,
      );
      _slide = bounded.floor();
      _fraction = (bounded - _slide).toDouble();
      _playing = false;
    });
    unawaited(ProgressController.stopSpeech());
  }

  void _replay() {
    setState(() {
      _slide = 0;
      _fraction = 0;
      _playing = true;
    });
    if (_narrationEnabled) {
      unawaited(
        _speak(
          '${widget.destination.discussion.first.title}. ${widget.destination.discussion.first.caption}',
        ),
      );
    }
    _startTimer();
  }

  void _skipMovie() {
    setState(() {
      _slide = widget.destination.discussion.length - 1;
      _fraction = 0;
      _playing = false;
    });
    unawaited(ProgressController.stopSpeech());
  }

  @override
  Widget build(BuildContext context) {
    final slide = widget.destination.discussion[_slide];
    final value = _slide + _fraction;
    final last =
        _slide == widget.destination.discussion.length - 1 && !_playing;
    return _SurfaceCard(
      color: AppColors.navy,
      padding: EdgeInsets.all(widget.compact ? 17 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.movie_creation_outlined, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('Discussion').toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Text(
                '${_slide + 1} / ${widget.destination.discussion.length}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                tooltip: tr(
                  _narrationEnabled
                      ? 'Turn narration off'
                      : 'Read captions aloud',
                ),
                onPressed: _toggleNarration,
                icon: Icon(
                  _narrationEnabled
                      ? Icons.record_voice_over_rounded
                      : Icons.volume_up_rounded,
                  color: _narrationEnabled ? AppColors.sun : Colors.white,
                ),
              ),
              IconButton(
                tooltip: 'Full screen',
                onPressed: widget.compact
                    ? () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              title: Text(
                                '${tr(widget.destination.name)} ${tr('Discussion').toLowerCase()}',
                              ),
                            ),
                            body: SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: DiscussionPlayer(
                                  destination: widget.destination,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : null,
                icon: const Icon(Icons.fullscreen_rounded, color: Colors.white),
              ),
              FilledButton(
                onPressed: _skipMovie,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sun,
                  foregroundColor: AppColors.navy,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tr('Skip movie '),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    Icon(Icons.skip_next_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  _softSwitcherTransition(context, child, animation),
              child: Container(
                key: ValueKey(_slide),
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slide.visual,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: slide.visual.length > 28 ? 31 : 42,
                        color: AppColors.navy,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr(slide.title),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w900,
                        fontSize: 21,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      tr(slide.caption),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 15,
                        height: 1.42,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: value.clamp(
                0,
                widget.destination.discussion.length.toDouble(),
              ),
              min: 0,
              max: widget.destination.discussion.length.toDouble(),
              onChanged: _seek,
            ),
          ),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: last ? _replay : _togglePlayback,
                icon: Icon(
                  last
                      ? Icons.replay_rounded
                      : _playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                last
                    ? tr('Replay discussion')
                    : _playing
                    ? tr('Playing lesson')
                    : tr('Paused'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _replay,
                child: Text(
                  tr('Replay'),
                  style: TextStyle(
                    color: AppColors.sun,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExamplesStage extends StatelessWidget {
  const ExamplesStage({
    super.key,
    required this.destination,
    required this.day,
    required this.examples,
    required this.onContinue,
  });
  final DestinationSpec destination;
  final int day;
  final List<ExampleContent> examples;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Text(
        '${tr('Day')} $day ${tr('guided examples')}',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 7),
      Text(
        '${tr('Follow the examples from the')} ${tr(destination.topic)} ${tr('worksheet.')}',
      ),
      const SizedBox(height: 15),
      if (examples.isEmpty)
        const _SurfaceCard(
          color: AppColors.cream,
          child: Text(
            'The source worksheet has no separate guided example assigned to this day. The discussion above covers the topic before you continue.',
          ),
        )
      else
        for (final example in examples) ...[
          _ExampleCard(example: example, destination: destination),
          const SizedBox(height: 11),
        ],
      const SizedBox(height: 5),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onContinue,
          child: Text(tr('Start Activity 1')),
        ),
      ),
    ],
  );
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.example, required this.destination});
  final ExampleContent example;
  final DestinationSpec destination;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    color: AppColors.card,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _DestinationIcon(
              index: destinations.indexOf(destination),
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 9),
            Text(
              tr(example.title),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 11),
        for (final line in example.lines) ...[
          if (RegExp(r'^[A-D]\.').hasMatch(line))
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text(tr(line)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(tr(line), style: const TextStyle(height: 1.38)),
            ),
        ],
      ],
    ),
  );
}

class ActivityStage extends StatefulWidget {
  const ActivityStage({
    super.key,
    required this.destination,
    required this.day,
    required this.activityNumber,
    required this.content,
    required this.progress,
    required this.onComplete,
  });
  final DestinationSpec destination;
  final int day;
  final int activityNumber;
  final ActivityContent content;
  final ProgressController progress;
  final VoidCallback onComplete;

  @override
  State<ActivityStage> createState() => _ActivityStageState();
}

class _ActivityStageState extends State<ActivityStage> {
  int _index = 0;
  String? _selected;
  String _writtenAnswer = '';
  bool _submitted = false;
  Timer? _autoAdvanceTimer;
  final _answerController = TextEditingController();
  final List<String> _answers = [];
  int _score = 0;
  int _gradedQuestions = 0;
  int _comboStreak = 0;
  int _comboBonus = 0;

  @override
  void initState() {
    super.initState();
    final id = AppProgress.activityId(
      widget.destination,
      widget.day,
      widget.activityNumber,
    );
    if (widget.progress.value.activityComplete(id)) return;
    final saved = widget.progress.value.activityAnswers[id] ?? const <String>[];
    final count = widget.content.questions.length;
    if (saved.isEmpty || count == 0) return;
    _answers.addAll(saved.take(count));
    for (var i = 0; i < _answers.length; i++) {
      final question = widget.content.questions[i];
      if (question.isGraded) {
        _gradedQuestions++;
        if (_answers[i].toUpperCase() ==
            question.correctLetter!.toUpperCase()) {
          _score++;
        }
      }
    }
    if (_answers.length < count) {
      _index = _answers.length;
    } else {
      _index = count - 1;
      _selected =
          widget.content.questions[_index].options.containsKey(_answers.last)
          ? _answers.last
          : null;
      _writtenAnswer = _answers.last;
      _answerController.text = _selected == null ? _writtenAnswer : '';
      _submitted = true;
      _scheduleAutoAdvance();
    }
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _answerController.dispose();
    super.dispose();
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1250), () {
      if (mounted && _submitted) _next();
    });
  }

  Future<void> _submit({String? optionKey}) async {
    if (_submitted) return;
    final question = widget.content.questions[_index];
    if (question.options.isNotEmpty && optionKey == null) return;
    if (question.options.isEmpty && _answerController.text.trim().isEmpty) {
      return;
    }
    final answer = optionKey ?? _answerController.text.trim();
    final correct = question.isGraded ? question.correctLetter : null;
    if (correct != null) {
      _gradedQuestions++;
      final isCorrect = answer.toUpperCase() == correct.toUpperCase();
      unawaited(_AppAudio.playAnswer(isCorrect));
      if (isCorrect) {
        _score++;
        _comboStreak++;
        if (_comboStreak >= 3) {
          _comboBonus += _comboStreak - 2;
        }
      } else {
        _comboStreak = 0;
      }
    }
    _answers.add(answer);
    setState(() {
      _selected = optionKey;
      _writtenAnswer = answer;
      _submitted = true;
    });
    final id = AppProgress.activityId(
      widget.destination,
      widget.day,
      widget.activityNumber,
    );
    await widget.progress.saveActivityDraft(id: id, answers: _answers);
    if (!mounted) return;
    _scheduleAutoAdvance();
  }

  Future<void> _next() async {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
    if (_index < widget.content.questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _writtenAnswer = '';
        _submitted = false;
        _answerController.clear();
      });
      return;
    }
    final id = AppProgress.activityId(
      widget.destination,
      widget.day,
      widget.activityNumber,
    );
    await widget.progress.saveActivity(
      id: id,
      answers: _answers,
      score: _gradedQuestions == 0 ? -1 : _score,
      coins: _gradedQuestions == 0 ? -1 : _score + _comboBonus,
    );
    if (!mounted) return;
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.content.questions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: _SurfaceCard(
          color: AppColors.cream,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr(
                  'These questions could not be read from the source document.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Activity ${widget.activityNumber} has not been marked complete. Please check the lesson file.',
                ),
              ),
            ],
          ),
        ),
      );
    }
    final question = widget.content.questions[_index];
    final responseLetter = question.isGraded ? question.correctLetter : null;
    final isCorrect =
        responseLetter != null &&
        _selected?.toUpperCase() == responseLetter.toUpperCase();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                tr('Activity ${widget.activityNumber}'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            _Badge(
              icon: '📝',
              text: '${_index + 1} / ${widget.content.questions.length}',
            ),
          ],
        ),
        if (widget.content.sourceTitle.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            tr(widget.content.sourceTitle),
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 11),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value:
                (_index + (_submitted ? 1 : 0)) /
                widget.content.questions.length,
            minHeight: 8,
            color: AppColors.coral,
            backgroundColor: AppColors.line,
          ),
        ),
        const SizedBox(height: 14),
        _SurfaceCard(
          color: AppColors.card,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _DestinationIcon(
                    index: destinations.indexOf(widget.destination),
                    width: 38,
                    height: 38,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    tr('Question ${question.number}'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _QuestionVisual(
                destination: widget.destination,
                question: question,
              ),
              const SizedBox(height: 13),
              SelectableText(
                tr(question.prompt),
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.4,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 15),
              if (question.options.isNotEmpty)
                for (final key in const ['A', 'B', 'C', 'D'])
                  if (question.options.containsKey(key)) ...[
                    _AnswerOption(
                      label: '$key.',
                      text: tr(question.options[key]!),
                      selected: _selected == key,
                      correct: _submitted && responseLetter == key,
                      wrong:
                          _submitted &&
                          _selected == key &&
                          responseLetter != null &&
                          responseLetter != key,
                      onTap: _submitted ? null : () => _submit(optionKey: key),
                    ),
                    const SizedBox(height: 8),
                  ] else
                    TextField(
                      controller: _answerController,
                      enabled: !_submitted,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      onChanged: (value) =>
                          setState(() => _writtenAnswer = value),
                      decoration: _inputDecoration('Your answer'),
                    ),
              if (question.sourceIssue != null) ...[
                const SizedBox(height: 11),
                _CaptionNote(text: tr(question.sourceIssue!)),
              ],
              if (_submitted) ...[
                const SizedBox(height: 12),
                _FeedbackCard(
                  correct: responseLetter == null ? null : isCorrect,
                  answer: tr(
                    responseLetter == null
                        ? _writtenAnswer
                        : question.options[responseLetter] ?? responseLetter,
                  ),
                  explanation: question.explanation == null
                      ? null
                      : tr(question.explanation!),
                  ungradedReason: question.sourceIssue == null
                      ? null
                      : tr(question.sourceIssue!),
                ),
                if (_comboStreak >= 3) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '🔥 Combo x$_comboStreak!',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: AppColors.coral,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    _index == widget.content.questions.length - 1
                        ? 'Saving activity…'
                        : 'Next question…',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              if (question.options.isEmpty && !_submitted) ...[
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _answerController.text.trim().isEmpty
                        ? null
                        : () => _submit(),
                    child: Text(tr('Submit answer')),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!question.isGraded &&
            question.sourceIssue == null &&
            !_submitted) ...[
          const SizedBox(height: 11),
          _CaptionNote(
            text: tr(
              'This worksheet does not provide an answer key. This activity will be saved without a score.',
            ),
          ),
        ],
      ],
    );
  }
}

class _QuestionVisual extends StatelessWidget {
  const _QuestionVisual({required this.destination, required this.question});

  final DestinationSpec destination;
  final ActivityQuestion question;

  @override
  Widget build(BuildContext context) {
    final id = destination.id;
    final content = switch (id) {
      'ice_cream_land' => _FractionPicture(
        model: question.sourceIssue == null
            ? _fractionModel(question.prompt)
            : null,
      ),
      'zoo' => const _UnitPicture(),
      'fruit_market' => _NumberPicture(
        operator: '+',
        values: _questionNumbers(question.prompt),
      ),
      'rainbow_railroad' => const _PatternPicture(),
      'carnival' => const _ArrayPicture(),
      'clock_city' => _NumberPicture(operator: '−', values: const []),
      'leyte_pacific' => const _SharingPicture(),
      'toy_land' => const _ShapePicture(),
      _ => _NumberPicture(
        operator: '+',
        values: _questionNumbers(question.prompt),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: SizedBox(height: 72, child: Center(child: content)),
    );
  }
}

({int numerator, int denominator})? _fractionModel(String prompt) {
  final fraction = RegExp(r'\b(\d+)\s*/\s*(\d+)\b').firstMatch(prompt);
  if (fraction != null) {
    final numerator = int.parse(fraction.group(1)!);
    final denominator = int.parse(fraction.group(2)!);
    if (denominator > 0 && denominator <= 12 && numerator <= denominator) {
      return (numerator: numerator, denominator: denominator);
    }
  }

  final whole = RegExp(
    r'(\d+)\s+equal(?:\s+[\w-]+){0,2}\s+(?:pieces|parts|slices|sections|scoops|popsicles|cones)',
    caseSensitive: false,
  ).firstMatch(prompt);
  if (whole == null) return null;
  final denominator = int.parse(whole.group(1)!);
  if (denominator <= 0 || denominator > 12) return null;

  const numberWords = {
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    '1': 1,
    '2': 2,
    '3': 3,
    '4': 4,
    '5': 5,
    '6': 6,
    '7': 7,
    '8': 8,
    '9': 9,
    '10': 10,
  };
  final suffix = prompt.substring(whole.end).toLowerCase();
  final amount = RegExp(
    r'\b(one|two|three|four|five|six|seven|eight|nine|ten|\d+)\b',
  ).firstMatch(suffix);
  if (amount == null) return null;
  final numerator = numberWords[amount.group(1)!];
  if (numerator == null || numerator > denominator) return null;
  return (numerator: numerator, denominator: denominator);
}

List<String> _questionNumbers(String prompt) =>
    RegExp(r'\b\d[\d,]*\b')
        .allMatches(prompt)
        .map((match) => match.group(0)!.replaceAll(',', ''))
        .where((value) => int.tryParse(value) != null)
        .take(2)
        .toList(growable: false);

class _FractionPicture extends StatelessWidget {
  const _FractionPicture({required this.model});
  final ({int numerator, int denominator})? model;

  @override
  Widget build(BuildContext context) {
    final denominator = model?.denominator ?? 8;
    final numerator = model?.numerator ?? 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            for (var part = 0; part < denominator; part++)
              Expanded(
                child: Container(
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 1.2),
                  decoration: BoxDecoration(
                    color: part < numerator ? AppColors.coral : Colors.white,
                    border: Border.all(color: AppColors.navy, width: 1.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          model == null
              ? 'One whole split into equal parts'
              : '$numerator of $denominator equal parts',
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _NumberPicture extends StatelessWidget {
  const _NumberPicture({required this.operator, required this.values});
  final String operator;
  final List<String> values;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: _buildEquation());

  Widget _buildEquation() {
    final left = values.isNotEmpty ? values.first : '___';
    final right = values.length > 1 ? values[1] : '___';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _NumberTile(text: left),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            operator,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.coral,
            ),
          ),
        ),
        _NumberTile(text: right),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '=',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
        const _NumberTile(text: '?'),
      ],
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 48),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.navy, width: 1.5),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.navy,
        fontWeight: FontWeight.w900,
        fontSize: 17,
      ),
    ),
  );
}

class _UnitPicture extends StatelessWidget {
  const _UnitPicture();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.monitor_weight_outlined,
          size: 48,
          color: AppColors.navy,
        ),
        const SizedBox(width: 14),
        for (final unit in ['g', 'kg']) ...[
          if (unit == 'kg') const SizedBox(width: 8),
          _NumberTile(text: unit),
        ],
        const SizedBox(width: 12),
        const Text(
          '1000 g = 1 kg',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}

class _PatternPicture extends StatelessWidget {
  const _PatternPicture();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final value in ['●', '●●', '●●●', '?']) ...[
        if (value != '●') const SizedBox(width: 10),
        _NumberTile(text: value),
      ],
    ],
  );
}

class _ArrayPicture extends StatelessWidget {
  const _ArrayPicture();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var row = 0; row < 3; row++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var column = 0; column < 4; column++)
                const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.circle, size: 9, color: AppColors.coral),
                ),
            ],
          ),
        ),
      const SizedBox(width: 14),
      const Text('equal rows', style: TextStyle(fontWeight: FontWeight.w900)),
    ],
  );
}

class _SharingPicture extends StatelessWidget {
  const _SharingPicture();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var group = 0; group < 4; group++) ...[
        if (group > 0) const SizedBox(width: 12),
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.navy, width: 2),
          ),
          child: Text(
            '${group + 1}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
          ),
        ),
      ],
      const SizedBox(width: 12),
      const Text('equal groups', style: TextStyle(fontWeight: FontWeight.w900)),
    ],
  );
}

class _ShapePicture extends StatelessWidget {
  const _ShapePicture();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      for (final shape in [
        Icons.circle_outlined,
        Icons.change_history,
        Icons.crop_square,
        Icons.rectangle_outlined,
      ])
        Icon(shape, size: 42, color: AppColors.lilac),
    ],
  );
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.label,
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final String label;
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? AppColors.mint
        : wrong
        ? AppColors.coral
        : selected
        ? AppColors.cream
        : Colors.white;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected || correct || wrong
                  ? AppColors.navy
                  : AppColors.line,
              width: selected || correct || wrong ? 2 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (correct)
                const Icon(Icons.check_circle_rounded, color: AppColors.navy),
              if (wrong)
                const Icon(Icons.cancel_rounded, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.correct,
    required this.answer,
    required this.explanation,
    this.ungradedReason,
  });
  final bool? correct;
  final String answer;
  final String? explanation;
  final String? ungradedReason;

  @override
  Widget build(BuildContext context) {
    final background = correct == null
        ? AppColors.cream
        : correct!
        ? AppColors.mint
        : const Color(0xFFFFE3DD);
    final title = correct == null
        ? tr('Response recorded')
        : correct!
        ? tr('That is correct!')
        : tr('Good try!');
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.navy, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.navy,
            ),
          ),
          if (correct == false)
            Text(
              tr('Correct answer: $answer'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          if (explanation != null && explanation!.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(tr(explanation!), style: const TextStyle(height: 1.35)),
          ],
          if (correct == null)
            Text(
              tr(
                ungradedReason ?? 'The source file has no answer key, so this response is not scored.',
              ),
            ),
        ],
      ),
    );
  }
}

class DayCompleteStage extends StatelessWidget {
  const DayCompleteStage({
    super.key,
    required this.destination,
    required this.day,
  });
  final DestinationSpec destination;
  final int day;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: _SurfaceCard(
        color: AppColors.mint,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 62)),
            const SizedBox(height: 12),
            Text(
              tr('Day $day complete!'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              day < 3
                  ? tr('Day ${day + 1} is now unlocked at ${destination.name}.')
                  : tr(
                      'You completed all three learning days at ${destination.name}.',
                    ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 17),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Return to day overview')),
            ),
          ],
        ),
      ),
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.progress});
  final ProgressController progress;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) => ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, language, _) => Scaffold(
        backgroundColor: AppColors.navy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _SiteBackdrop(),
            ColoredBox(color: AppColors.navy.withValues(alpha: .58)),
            Center(
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: _SurfaceCard(
                      color: AppColors.card,
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            tr('Settings'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 14),
                          const SizedBox(height: 14),
                          Text(
                            tr('Language'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          SegmentedButton<AppLanguage>(
                            segments: [
                              ButtonSegment(
                                value: AppLanguage.english,
                                label: Text(tr('English')),
                              ),
                              ButtonSegment(
                                value: AppLanguage.bisaya,
                                label: Text(tr('Binisaya')),
                              ),
                            ],
                            selected: {language},
                            onSelectionChanged: (selected) async {
                              final value = selected.first;
                              await progress.setLanguage(
                                value == AppLanguage.bisaya ? 'ceb' : 'en',
                              );
                              appLanguage.value = value;
                            },
                          ),
                          const SizedBox(height: 14),
                          Text(
                            tr('Audio'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(tr('Background music')),
                            value: progress.value.musicEnabled,
                            onChanged: (enabled) async {
                              await _AppAudio.setMusicEnabled(enabled);
                              await progress.setAudioSettings(
                                musicEnabled: enabled,
                              );
                            },
                          ),
                          _VolumeSetting(
                            label: tr('Music volume'),
                            value: progress.value.musicVolume,
                            onChanged: (value) {
                              unawaited(_AppAudio.setMusicVolume(value));
                            },
                            onChangeEnd: (value) =>
                                progress.setAudioSettings(musicVolume: value),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(tr('Sound effects')),
                            value: progress.value.effectsEnabled,
                            onChanged: (enabled) async {
                              _AppAudio.setEffectsEnabled(enabled);
                              await progress.setAudioSettings(
                                effectsEnabled: enabled,
                              );
                            },
                          ),
                          _VolumeSetting(
                            label: tr('Sound effects volume'),
                            value: progress.value.effectsVolume,
                            onChanged: _AppAudio.setEffectsVolume,
                            onChangeEnd: (value) =>
                                progress.setAudioSettings(effectsVolume: value),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${tr('Student')}: ${progress.value.studentName}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final shouldReset = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: Text(tr('Start a new ride?')),
                                  content: Text(
                                    tr(
                                      'This clears the saved name and all lesson progress on this device.',
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, false),
                                      child: Text(tr('Keep progress')),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, true),
                                      child: Text(tr('Clear progress')),
                                    ),
                                  ],
                                ),
                              );
                              if (shouldReset == true) {
                                await progress.reset();
                                if (context.mounted) {
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                }
                              }
                            },
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: Text(tr('Reset saved progress')),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(tr('Close')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _VolumeSetting extends StatefulWidget {
  const _VolumeSetting({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  State<_VolumeSetting> createState() => _VolumeSettingState();
}

class _VolumeSettingState extends State<_VolumeSetting> {
  late double _value = widget.value;

  @override
  void didUpdateWidget(covariant _VolumeSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _value = widget.value;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('${widget.label} · ${(_value * 100).round()}%'),
      Slider(
        value: _value,
        min: 0,
        max: 1,
        divisions: 20,
        onChanged: (value) {
          setState(() => _value = value);
          widget.onChanged(value);
        },
        onChangeEnd: widget.onChangeEnd,
      ),
    ],
  );
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.child,
    this.color = AppColors.card,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.navy, width: 3),
      boxShadow: const [
        BoxShadow(color: AppColors.navy, offset: Offset(0, 4), blurRadius: 0),
      ],
    ),
    child: child,
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.color,
    this.textColor = AppColors.navy,
  });
  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: textColor.withValues(alpha: .35)),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10,
        letterSpacing: .5,
        fontWeight: FontWeight.w900,
        color: textColor,
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.navy, width: 2.5),
    ),
    child: Text(
      '$icon  $text',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        color: AppColors.navy,
        fontSize: 12,
      ),
    ),
  );
}

class _CaptionNote extends StatelessWidget {
  const _CaptionNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.line),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: const BorderSide(color: AppColors.navy, width: 2),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: const BorderSide(color: AppColors.navy, width: 2),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: const BorderSide(color: AppColors.coral, width: 3),
  ),
);
