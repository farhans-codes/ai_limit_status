import 'dart:async';

import 'package:get/get.dart';
import 'package:ai_limit_status/core/constants/app_strings.dart';
import 'package:ai_limit_status/core/diagnostics/app_log.dart';
import 'package:ai_limit_status/features/usage/data/datasources/claude_usage_reader.dart';
import 'package:ai_limit_status/core/platform/tray_service.dart';
import 'package:ai_limit_status/features/settings/domain/entities/desktop_settings.dart';
import 'package:ai_limit_status/features/settings/domain/repositories/desktop_settings_repository.dart';
import 'package:ai_limit_status/features/usage/domain/entities/provider_setup_result.dart';
import 'package:ai_limit_status/features/usage/domain/entities/provider_usage.dart';
import 'package:ai_limit_status/features/usage/domain/entities/usage_warning.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/evaluate_usage_warnings.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/get_usage_summary.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/install_provider.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/open_provider_setup_guide.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/show_usage_warning.dart';
import 'package:ai_limit_status/features/usage/domain/usecases/sign_in_provider.dart';
import 'package:ai_limit_status/features/usage/presentation/provider_definition.dart';

class UsageController extends GetxController {
  UsageController(
    this._getUsageSummary,
    this._trayService,
    this._installProvider,
    this._signInProvider,
    this._openProviderSetupGuide,
    this._evaluateUsageWarnings,
    this._showUsageWarning,
    this._settingsRepository,
  );

  static const refreshInterval = Duration(minutes: 2);

  final GetUsageSummary _getUsageSummary;
  final TrayService _trayService;
  final InstallProvider _installProvider;
  final SignInProvider _signInProvider;
  final OpenProviderSetupGuide _openProviderSetupGuide;
  final EvaluateUsageWarnings _evaluateUsageWarnings;
  final ShowUsageWarning _showUsageWarning;
  final DesktopSettingsRepository _settingsRepository;

  final usages = <ProviderUsage>[].obs;
  final isLoading = true.obs;
  final hasError = false.obs;
  final setupProviders = <UsageProvider>{}.obs;

  /// Providers currently shown in the menu bar or taskbar status.
  final statusBarProviders = <UsageProvider>{}.obs;

  /// The Antigravity model group the user chose for the status shortcut, or
  /// `null` until they choose one.
  final antigravityStatusGroupId = RxnString();

  Timer? _refreshTimer;
  final Map<UsageProvider, Timer> _connectionPollingTimers = {};
  StreamSubscription<ClaudeStatusLimitPreference>?
  _claudeStatusLimitSubscription;
  ClaudeStatusLimitPreference _claudeStatusLimitPreference =
      ClaudeStatusLimitPreference.weekly;
  bool _isRefreshing = false;

  bool get supportsAutomaticInstall => _installProvider.isSupported;

  /// Whether another provider can be added to the status shortcut.
  bool get statusBarHasRoom =>
      statusBarProviders.length < DesktopSettings.maxStatusBarProviders;

  Future<void> setInStatusBar(UsageProvider provider, bool shown) async {
    if (shown && !statusBarHasRoom) {
      return;
    }
    final result = await _settingsRepository.setProviderInStatusBar(
      provider,
      shown,
    );
    if (result == DesktopSettingUpdateResult.succeeded) {
      await _updateTray();
    }
  }

  Future<void> setAntigravityStatusGroup(String groupId) async {
    final result = await _settingsRepository.setAntigravityStatusGroupId(
      groupId,
    );
    if (result == DesktopSettingUpdateResult.succeeded) {
      antigravityStatusGroupId.value = groupId;
      await _updateTray();
    }
  }

  bool isSettingUp(UsageProvider provider) {
    return setupProviders.contains(provider);
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    final l10n = AppStrings.instance;
    _claudeStatusLimitSubscription = _settingsRepository
        .claudeStatusLimitChanges
        .listen((preference) {
          _claudeStatusLimitPreference = preference;
          unawaited(_updateTray());
        });
    _claudeStatusLimitPreference = await _settingsRepository
        .loadClaudeStatusLimitPreference();
    antigravityStatusGroupId.value = await _settingsRepository
        .loadAntigravityStatusGroupId();
    await _trayService.initialize(
      copy: TrayMenuCopy(
        openDashboard: l10n.openDashboard,
        refresh: l10n.refresh,
        quit: l10n.quit,
        initialTooltip: l10n.appTitle,
      ),
      providerIcons: {
        for (final provider in UsageProvider.values)
          provider.name: provider.definition.iconAsset,
      },
      onRefresh: () => refreshUsage(userInitiated: true),
    );
    await _showUsageWarning.initialize(l10n.appTitle);
    await refreshUsage();
    _refreshTimer = Timer.periodic(refreshInterval, (_) => refreshUsage());
  }

  /// [userInitiated] refreshes read Claude again instead of reusing the
  /// result the background poll keeps for a few minutes.
  Future<void> refreshUsage({bool userInitiated = false}) async {
    if (_isRefreshing) {
      return;
    }
    if (userInitiated) {
      ClaudeUsageReader.freshReadRequested = true;
    }

    _isRefreshing = true;
    isLoading.value = true;
    hasError.value = false;

    try {
      final previousUsages = usages.toList(growable: false);
      usages.assignAll(await _getUsageSummary());
      AppLog.log(
        'usage: ${usages.map((usage) => '${usage.provider.name}='
            '${usage.isConnected ? 'connected' : usage.connectionIssue?.name}'
            '${usage.isStale ? '(cached)' : ''}').join(', ')}',
      );
      _stopPollingForConnectedProviders();
      await _updateTray();
      await _notifyForThresholds(previousUsages);
    } on Object catch (error) {
      AppLog.log('usage: refresh failed: $error');
      hasError.value = true;
    } finally {
      isLoading.value = false;
      _isRefreshing = false;
    }
  }

  Future<void> installProvider(UsageProvider provider) async {
    if (isSettingUp(provider)) {
      return;
    }
    _setSetupProgress(provider, true);
    try {
      final result = await _installProvider(provider);
      if (result != ProviderSetupResult.succeeded) {
        _showSetupResult(provider, result);
        await _openProviderSetupGuide(provider);
        return;
      }

      final signInResult = await _signInProvider(provider);
      if (signInResult == ProviderSetupResult.succeeded) {
        _showSignInStarted(provider);
        _startConnectionPolling(provider);
      } else {
        _showSetupResult(provider, signInResult);
        await _openProviderSetupGuide(provider);
      }
      await refreshUsage();
    } finally {
      _setSetupProgress(provider, false);
    }
  }

  Future<void> signInProvider(UsageProvider provider) async {
    if (isSettingUp(provider)) {
      return;
    }
    _setSetupProgress(provider, true);
    try {
      final result = await _signInProvider(provider);
      if (result == ProviderSetupResult.succeeded) {
        // Providers without a CLI are "signed in" by opening their app,
        // which needs no terminal instructions.
        if (provider.definition.hasCliSetup) {
          _showSignInStarted(provider);
        }
        _startConnectionPolling(provider);
      } else {
        _showSetupResult(provider, result);
      }
    } finally {
      _setSetupProgress(provider, false);
    }
  }

  Future<void> openSetupGuide(UsageProvider provider) async {
    if (isSettingUp(provider)) {
      return;
    }
    _setSetupProgress(provider, true);
    try {
      final result = await _openProviderSetupGuide(provider);
      if (result != ProviderSetupResult.succeeded) {
        _showSetupResult(provider, result);
      }
    } finally {
      _setSetupProgress(provider, false);
    }
  }

  void _setSetupProgress(UsageProvider provider, bool inProgress) {
    if (inProgress) {
      setupProviders.add(provider);
    } else {
      setupProviders.remove(provider);
    }
  }

  void _showSignInStarted(UsageProvider provider) {
    final l10n = _localizations;
    Get.snackbar(
      l10n.signInStartedTitle,
      l10n.signInStartedMessage(_providerName(l10n, provider)),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 6),
    );
  }

  void _showSetupResult(UsageProvider provider, ProviderSetupResult result) {
    final l10n = _localizations;
    final message = switch (result) {
      ProviderSetupResult.installerUnavailable => l10n.wingetUnavailable,
      ProviderSetupResult.unsupported => l10n.automaticSetupUnavailable,
      ProviderSetupResult.failed => l10n.providerSetupFailed(
        _providerName(l10n, provider),
      ),
      ProviderSetupResult.succeeded => null,
    };
    if (message == null) {
      return;
    }
    Get.snackbar(
      l10n.setupFailedTitle,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 6),
    );
  }

  void _startConnectionPolling(UsageProvider provider) {
    _connectionPollingTimers.remove(provider)?.cancel();
    var attempts = 0;
    _connectionPollingTimers[provider] = Timer.periodic(
      const Duration(seconds: 10),
      (timer) {
        attempts++;
        if (attempts >= 12) {
          timer.cancel();
          _connectionPollingTimers.remove(provider);
          return;
        }
        unawaited(refreshUsage());
      },
    );
  }

  void _stopPollingForConnectedProviders() {
    for (final usage in usages.where((item) => item.isConnected)) {
      _connectionPollingTimers.remove(usage.provider)?.cancel();
    }
  }

  Future<void> _notifyForThresholds(List<ProviderUsage> previousUsages) async {
    final l10n = _localizations;
    for (final warning in _evaluateUsageWarnings(
      usages,
      previousUsages: previousUsages,
    )) {
      final provider = _providerName(l10n, warning.provider);
      final limitName = _limitName(l10n, warning.limitType);
      final limit = warning.groupLabel == null
          ? limitName
          : l10n.groupedLimit(warning.groupLabel!, limitName);
      final title = switch (warning.kind) {
        UsageWarningKind.remaining => l10n.usageWarningTitle(provider),
        UsageWarningKind.resetSoon => l10n.resetWarningTitle(provider),
        UsageWarningKind.restored => l10n.limitRestoredTitle(provider),
      };
      final body = switch (warning.kind) {
        UsageWarningKind.remaining => _remainingWarningBody(
          l10n,
          limit,
          warning.currentRemainingPercent,
          warning.threshold,
        ),
        UsageWarningKind.resetSoon => _resetWarningBody(
          l10n,
          limit,
          warning.threshold,
        ),
        UsageWarningKind.restored => l10n.limitRestoredBody(limit),
      };
      await _showUsageWarning(
        identifier: warning.identifier,
        title: title,
        body: body,
      );
    }
  }

  String _remainingWarningBody(
    AppStrings l10n,
    String limit,
    int currentRemainingPercent,
    int threshold,
  ) {
    return switch (threshold) {
      50 => l10n.remainingFiftyWarningBody(limit, currentRemainingPercent),
      20 => l10n.remainingTwentyWarningBody(limit, currentRemainingPercent),
      _ => l10n.remainingTenWarningBody(limit, currentRemainingPercent),
    };
  }

  String _resetWarningBody(
    AppStrings l10n,
    String limit,
    int thresholdMinutes,
  ) {
    return switch (thresholdMinutes) {
      1440 => l10n.resetOneDayWarningBody(limit),
      720 => l10n.resetTwelveHoursWarningBody(limit),
      300 => l10n.resetFiveHoursWarningBody(limit),
      60 => l10n.resetOneHourWarningBody(limit),
      30 => l10n.resetThirtyMinutesWarningBody(limit),
      _ => l10n.resetTenMinutesWarningBody(limit),
    };
  }

  AppStrings get _localizations => AppStrings.instance;

  String _providerName(AppStrings l10n, UsageProvider provider) {
    return provider.definition.name;
  }

  String _limitName(AppStrings l10n, UsageLimitType type) {
    return switch (type) {
      UsageLimitType.session => l10n.fiveHourLimit,
      UsageLimitType.weekly => l10n.weeklyLimit,
      UsageLimitType.fableWeekly => l10n.fableWeeklyLimit,
      UsageLimitType.opusWeekly => l10n.opusWeeklyLimit,
      UsageLimitType.sonnetWeekly => l10n.sonnetWeeklyLimit,
    };
  }

  Future<void> _updateTray() async {
    final l10n = AppStrings.instance;
    final hidden = await _settingsRepository.loadStatusBarHiddenProviders();
    final claudeLimitType = switch (_claudeStatusLimitPreference) {
      ClaudeStatusLimitPreference.weekly => UsageLimitType.weekly,
      ClaudeStatusLimitPreference.fableWeekly => UsageLimitType.fableWeekly,
    };
    final items = <({String id, String value})>[];
    final tooltipParts = <String>[];
    for (final usage in usages) {
      if (hidden.contains(usage.provider) ||
          items.length == DesktopSettings.maxStatusBarProviders) {
        continue;
      }
      // Claude shows the limit chosen in Settings and Antigravity the most
      // constrained limit of the model group chosen on its card; other
      // providers show their most constrained limit.
      final isClaude = usage.provider == UsageProvider.claude;
      final groupId = usage.provider == UsageProvider.antigravity
          ? usage.statusGroupId(antigravityStatusGroupId.value)
          : null;
      final value = _compactValue(
        l10n,
        usage,
        preferredType: isClaude ? claudeLimitType : null,
        groupId: groupId,
      );
      items.add((id: usage.provider.name, value: value));
      tooltipParts.add(
        isClaude
            ? l10n.singleClaudeTrayTooltip(
                _limitName(l10n, claudeLimitType),
                value,
              )
            : l10n.singleProviderTrayTooltip(
                _statusName(l10n, usage, groupId),
                value,
              ),
      );
    }
    statusBarProviders.assignAll({
      for (final item in items) UsageProvider.values.byName(item.id),
    });
    await _trayService.updateUsage(
      items: items,
      tooltip: tooltipParts.isEmpty
          ? l10n.noProvidersDetected
          : tooltipParts.join(' · '),
    );
  }

  /// The provider's name, with the model group its percentage belongs to.
  String _statusName(AppStrings l10n, ProviderUsage usage, String? groupId) {
    final name = usage.provider.definition.name;
    if (groupId == null) {
      return name;
    }
    final label = usage.limits
        .firstWhere((limit) => limit.groupId == groupId)
        .groupLabel;
    return label == null ? name : l10n.groupedLimit(name, label);
  }

  String _compactValue(
    AppStrings l10n,
    ProviderUsage usage, {
    UsageLimitType? preferredType,
    String? groupId,
  }) {
    final remaining = preferredType == null
        ? usage.mostUrgentRemaining(groupId: groupId)
        : usage.remainingFor(preferredType);
    return remaining == null
        ? l10n.notAvailableCompact
        : l10n.remainingCompact(remaining);
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    _claudeStatusLimitSubscription?.cancel();
    for (final timer in _connectionPollingTimers.values) {
      timer.cancel();
    }
    _connectionPollingTimers.clear();
    super.onClose();
  }
}
