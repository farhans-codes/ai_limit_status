import 'package:ai_limit_status/features/usage/domain/entities/provider_usage.dart';

class ProviderUsageModel extends ProviderUsage {
  const ProviderUsageModel({
    required super.provider,
    required super.limits,
    required super.isConnected,
    required super.isInstalled,
    required super.fetchedAt,
    super.isStale,
    super.connectionIssue,
    super.source,
  });

  ProviderUsageModel asStale() {
    return ProviderUsageModel(
      provider: provider,
      limits: limits,
      isConnected: isConnected,
      isInstalled: isInstalled,
      fetchedAt: fetchedAt,
      isStale: true,
      connectionIssue: connectionIssue,
      source: source,
    );
  }

  factory ProviderUsageModel.disconnected({
    required UsageProvider provider,
    required UsageConnectionIssue issue,
  }) {
    return ProviderUsageModel(
      provider: provider,
      limits: const [],
      isConnected: false,
      // `isInstalled` is informational only; disconnected providers are
      // shown with an actionable card instead of being dropped from the UI.
      isInstalled: issue != UsageConnectionIssue.cliNotFound,
      fetchedAt: DateTime.now(),
      connectionIssue: issue,
    );
  }
}
