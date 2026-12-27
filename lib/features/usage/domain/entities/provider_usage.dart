enum UsageProvider { codex, claude, antigravity }

enum UsageLimitType { session, weekly, fableWeekly, opusWeekly, sonnetWeekly }

enum UsageConnectionIssue {
  /// No provider CLI and no other credential source was found.
  cliNotFound,

  /// The CLI is installed (or a credential store exists) but holds no valid
  /// sign-in, or the provider rejected the stored token permanently.
  notSignedIn,

  /// A claude.ai browser session was available but the provider rejected it;
  /// the user must sign in to claude.ai again (or paste a new session key).
  browserSessionExpired,

  /// claude.ai answered with a Cloudflare challenge (typically VPN or
  /// datacenter networks). Signing in again does not help.
  browserBlocked,

  /// The provider's desktop app must be running to read usage and is not;
  /// the last successful snapshot is kept when present.
  appNotRunning,

  /// A temporary failure; the last successful snapshot is kept when present.
  unavailable,
}

/// Where a provider's usage was read from, when it has more than one way.
enum UsageSource { desktopApp, ide, commandLine }

class UsageLimit {
  const UsageLimit({
    required this.type,
    required this.remainingPercent,
    this.resetsAt,
    this.groupId,
    this.groupLabel,
  });

  final UsageLimitType type;
  final int remainingPercent;
  final DateTime? resetsAt;

  /// Set when a provider reports the same [type] for several model groups
  /// (Antigravity's Gemini and Claude/GPT pools). [type] and [groupId]
  /// together identify a limit within its provider.
  final String? groupId;

  /// The provider's own name for the group, shown above its limits.
  final String? groupLabel;

  bool isSameLimitAs(UsageLimit other) =>
      type == other.type && groupId == other.groupId;
}

class ProviderUsage {
  const ProviderUsage({
    required this.provider,
    required this.limits,
    required this.isConnected,
    required this.isInstalled,
    required this.fetchedAt,
    this.isStale = false,
    this.connectionIssue,
    this.source,
  });

  /// Antigravity's own model group, shown in the status shortcut until the
  /// user chooses another one.
  static const defaultStatusGroupId = 'gemini';

  final UsageProvider provider;
  final List<UsageLimit> limits;
  final bool isConnected;
  final bool isInstalled;
  final DateTime fetchedAt;
  final bool isStale;
  final UsageConnectionIssue? connectionIssue;

  /// Set only by providers with several sources, so the card can say which
  /// one answered.
  final UsageSource? source;

  int? remainingFor(UsageLimitType type) {
    for (final limit in limits) {
      if (limit.type == type) {
        return limit.remainingPercent;
      }
    }
    return null;
  }

  /// The model group the status shortcut shows: [preferred] when it was
  /// reported, otherwise Gemini. `null` when neither was reported.
  String? statusGroupId(String? preferred) {
    for (final groupId in [preferred, defaultStatusGroupId]) {
      if (groupId != null && limits.any((limit) => limit.groupId == groupId)) {
        return groupId;
      }
    }
    return null;
  }

  /// The lowest remaining percentage, within [groupId] when it is given.
  int? mostUrgentRemaining({String? groupId}) {
    final candidates = limits.where(
      (limit) => groupId == null || limit.groupId == groupId,
    );
    if (candidates.isEmpty) {
      return null;
    }

    return candidates
        .map((limit) => limit.remainingPercent)
        .reduce((current, next) => current < next ? current : next);
  }
}
