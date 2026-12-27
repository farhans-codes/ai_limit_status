import 'dart:convert';
import 'dart:io';

import 'package:ai_limit_status/features/settings/domain/entities/desktop_settings.dart';
import 'package:ai_limit_status/features/usage/domain/entities/provider_usage.dart';

class StoredDesktopSettings {
  const StoredDesktopSettings({
    required this.notificationsEnabled,
    required this.notificationPreferenceConfigured,
    required this.onboardingCompleted,
    required this.claudeStatusLimitPreference,
    required this.hiddenProviders,
    this.statusBarHiddenProviders = const {},
    this.antigravityStatusGroupId,
  });

  const StoredDesktopSettings.defaults()
    : notificationsEnabled = false,
      notificationPreferenceConfigured = false,
      onboardingCompleted = false,
      claudeStatusLimitPreference = ClaudeStatusLimitPreference.weekly,
      hiddenProviders = const {},
      statusBarHiddenProviders = const {},
      antigravityStatusGroupId = null;

  final bool notificationsEnabled;
  final bool notificationPreferenceConfigured;
  final bool onboardingCompleted;
  final ClaudeStatusLimitPreference claudeStatusLimitPreference;

  /// Providers the user chose to hide. Stored as the hidden set so every
  /// provider is visible by default, including ones added later.
  final Set<UsageProvider> hiddenProviders;

  /// Providers kept out of the menu bar or taskbar status while still read
  /// and shown in the details window.
  final Set<UsageProvider> statusBarHiddenProviders;

  /// The Antigravity model group shown in the menu bar or taskbar status, or
  /// `null` until the user chooses one.
  final String? antigravityStatusGroupId;

  Set<UsageProvider> get visibleProviders =>
      UsageProvider.values.toSet().difference(hiddenProviders);

  StoredDesktopSettings copyWith({
    bool? notificationsEnabled,
    bool? notificationPreferenceConfigured,
    bool? onboardingCompleted,
    ClaudeStatusLimitPreference? claudeStatusLimitPreference,
    Set<UsageProvider>? hiddenProviders,
    Set<UsageProvider>? statusBarHiddenProviders,
    String? antigravityStatusGroupId,
  }) {
    return StoredDesktopSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationPreferenceConfigured:
          notificationPreferenceConfigured ??
          this.notificationPreferenceConfigured,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      claudeStatusLimitPreference:
          claudeStatusLimitPreference ?? this.claudeStatusLimitPreference,
      hiddenProviders: hiddenProviders ?? this.hiddenProviders,
      statusBarHiddenProviders:
          statusBarHiddenProviders ?? this.statusBarHiddenProviders,
      antigravityStatusGroupId:
          antigravityStatusGroupId ?? this.antigravityStatusGroupId,
    );
  }

  Map<String, Object> toJson() => {
    'notificationsEnabled': notificationsEnabled,
    'notificationPreferenceConfigured': notificationPreferenceConfigured,
    'onboardingCompleted': onboardingCompleted,
    'claudeStatusLimitPreference': claudeStatusLimitPreference.name,
    'hiddenProviders': hiddenProviders.map((provider) => provider.name).toList()
      ..sort(),
    'statusBarHiddenProviders':
        statusBarHiddenProviders.map((provider) => provider.name).toList()
          ..sort(),
    'antigravityStatusGroupId': ?antigravityStatusGroupId,
  };
}

class DesktopSettingsStore {
  Future<StoredDesktopSettings> read() async {
    final file = _settingsFile();
    try {
      if (!await file.exists()) {
        return const StoredDesktopSettings.defaults();
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return const StoredDesktopSettings.defaults();
      }
      return StoredDesktopSettings(
        notificationsEnabled: decoded['notificationsEnabled'] == true,
        notificationPreferenceConfigured:
            decoded['notificationPreferenceConfigured'] == true,
        onboardingCompleted: decoded['onboardingCompleted'] == true,
        claudeStatusLimitPreference: _parseClaudeStatusLimitPreference(
          decoded['claudeStatusLimitPreference'],
        ),
        hiddenProviders: _parseHiddenProviders(decoded['hiddenProviders']),
        statusBarHiddenProviders: _parseHiddenProviders(
          decoded['statusBarHiddenProviders'],
        ),
        antigravityStatusGroupId: switch (decoded['antigravityStatusGroupId']) {
          final String groupId => groupId,
          _ => null,
        },
      );
    } on Object {
      return const StoredDesktopSettings.defaults();
    }
  }

  ClaudeStatusLimitPreference _parseClaudeStatusLimitPreference(Object? value) {
    // The retired `fiveHour` preference and unknown values use the overall
    // weekly allowance. An existing Fable preference is preserved.
    return ClaudeStatusLimitPreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => ClaudeStatusLimitPreference.weekly,
    );
  }

  Set<UsageProvider> _parseHiddenProviders(Object? value) {
    if (value is! List) {
      return const {};
    }
    return {
      for (final name in value)
        for (final provider in UsageProvider.values)
          if (provider.name == name) provider,
    };
  }

  Future<void> write(StoredDesktopSettings settings) async {
    final file = _settingsFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(settings.toJson()), flush: true);
  }

  File _settingsFile() {
    final environment = Platform.environment;
    if (Platform.isWindows) {
      final base = environment['LOCALAPPDATA'] ?? environment['USERPROFILE'];
      if (base != null) {
        return File('$base\\AI Limit Status\\desktop_settings.json');
      }
    }
    final userHome = environment['HOME'];
    if (Platform.isMacOS && userHome != null) {
      return File(
        '$userHome/Library/Application Support/AI Limit Status/desktop_settings.json',
      );
    }
    final dataHome = environment['XDG_DATA_HOME'];
    if (dataHome != null) {
      return File('$dataHome/ai_limit_status/desktop_settings.json');
    }
    if (userHome != null) {
      return File(
        '$userHome/.local/share/ai_limit_status/desktop_settings.json',
      );
    }
    return File(
      '${Directory.systemTemp.path}/ai_limit_status/desktop_settings.json',
    );
  }
}
