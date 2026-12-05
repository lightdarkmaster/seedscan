import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App version shown in the settings screen. Keep in sync with pubspec.yaml.
const String kAppVersion = '1.0.0';
const String kAppBuildNumber = '1';

/// Persistent, app-wide preferences for SeedScan.
///
/// Values are cached in memory so widgets can read them synchronously, while
/// every change is written back to [SharedPreferences] on a best-effort basis.
class AppSettings extends ChangeNotifier {
  static const String _themeModeKey = 'settings.themeMode';
  static const String _hapticsKey = 'settings.haptics';
  static const String _reduceMotionKey = 'settings.reduceMotion';
  static const String _startTabKey = 'settings.startTab';
  static const String _confidenceKey = 'settings.confidence';
  static const String _scanDurationKey = 'settings.scanDuration';
  static const String _appLockKey = 'settings.appLock';

  static const ThemeMode defaultThemeMode = ThemeMode.system;
  static const bool defaultHapticsEnabled = true;
  static const bool defaultReduceMotion = false;
  static const int defaultStartTab = 0;
  static const double defaultConfidenceThreshold = 0.55;
  static const int defaultScanDurationSeconds = 8;
  static const bool defaultAppLockEnabled = true;

  static const double minConfidence = 0.3;
  static const double maxConfidence = 0.8;
  static const int minScanDurationSeconds = 5;
  static const int maxScanDurationSeconds = 20;

  ThemeMode _themeMode = defaultThemeMode;
  bool _hapticsEnabled = defaultHapticsEnabled;
  bool _reduceMotion = defaultReduceMotion;
  int _startTab = defaultStartTab;
  double _confidenceThreshold = defaultConfidenceThreshold;
  int _scanDurationSeconds = defaultScanDurationSeconds;
  bool _appLockEnabled = defaultAppLockEnabled;

  ThemeMode get themeMode => _themeMode;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get reduceMotion => _reduceMotion;
  int get startTab => _startTab;
  double get confidenceThreshold => _confidenceThreshold;
  int get scanDurationSeconds => _scanDurationSeconds;
  bool get appLockEnabled => _appLockEnabled;

  /// Reads the persisted values. Missing or invalid values fall back to the
  /// defaults above.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedTheme = prefs.getString(_themeModeKey);
      if (storedTheme != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.name == storedTheme,
          orElse: () => defaultThemeMode,
        );
      }
      _hapticsEnabled = prefs.getBool(_hapticsKey) ?? defaultHapticsEnabled;
      _reduceMotion = prefs.getBool(_reduceMotionKey) ?? defaultReduceMotion;
      _startTab = (prefs.getInt(_startTabKey) ?? defaultStartTab)
          .clamp(0, 4)
          .toInt();
      _confidenceThreshold =
          (prefs.getDouble(_confidenceKey) ?? defaultConfidenceThreshold)
              .clamp(minConfidence, maxConfidence)
              .toDouble();
      _scanDurationSeconds =
          (prefs.getInt(_scanDurationKey) ?? defaultScanDurationSeconds)
              .clamp(minScanDurationSeconds, maxScanDurationSeconds)
              .toInt();
      _appLockEnabled = prefs.getBool(_appLockKey) ?? defaultAppLockEnabled;
      notifyListeners();
    } catch (_) {
      // Keep defaults when preferences are unavailable on this platform.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setString(_themeModeKey, mode.name);
    });
  }

  Future<void> toggleTheme(Brightness currentBrightness) {
    return setThemeMode(
      currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    if (_hapticsEnabled == enabled) return;
    _hapticsEnabled = enabled;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setBool(_hapticsKey, enabled);
    });
  }

  Future<void> setReduceMotion(bool enabled) async {
    if (_reduceMotion == enabled) return;
    _reduceMotion = enabled;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setBool(_reduceMotionKey, enabled);
    });
  }

  Future<void> setStartTab(int index) async {
    final next = index.clamp(0, 4).toInt();
    if (_startTab == next) return;
    _startTab = next;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setInt(_startTabKey, next);
    });
  }

  Future<void> setConfidenceThreshold(double value) async {
    final next = value.clamp(minConfidence, maxConfidence).toDouble();
    if ((_confidenceThreshold - next).abs() < 0.0001) return;
    _confidenceThreshold = next;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setDouble(_confidenceKey, next);
    });
  }

  Future<void> setScanDurationSeconds(int seconds) async {
    final next = seconds
        .clamp(minScanDurationSeconds, maxScanDurationSeconds)
        .toInt();
    if (_scanDurationSeconds == next) return;
    _scanDurationSeconds = next;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setInt(_scanDurationKey, next);
    });
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    if (_appLockEnabled == enabled) return;
    _appLockEnabled = enabled;
    notifyListeners();
    await _write((prefs) async {
      await prefs.setBool(_appLockKey, enabled);
    });
  }

  /// Restores every preference to its default. Scan history is untouched.
  Future<void> resetToDefaults() async {
    _themeMode = defaultThemeMode;
    _hapticsEnabled = defaultHapticsEnabled;
    _reduceMotion = defaultReduceMotion;
    _startTab = defaultStartTab;
    _confidenceThreshold = defaultConfidenceThreshold;
    _scanDurationSeconds = defaultScanDurationSeconds;
    _appLockEnabled = defaultAppLockEnabled;
    notifyListeners();
    await _write((prefs) async {
      await prefs.remove(_themeModeKey);
      await prefs.remove(_hapticsKey);
      await prefs.remove(_reduceMotionKey);
      await prefs.remove(_startTabKey);
      await prefs.remove(_confidenceKey);
      await prefs.remove(_scanDurationKey);
      await prefs.remove(_appLockKey);
    });
  }

  Future<void> _write(
    Future<void> Function(SharedPreferences prefs) action,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await action(prefs);
    } catch (_) {
      // Persisting is best-effort; the in-memory value still applies for this
      // session even if the platform store is unavailable.
    }
  }
}
