import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';

enum SubscriptionFilter { all, active, paused, cancelled, expired }

int _statusRank(SubscriptionStatus status) => switch (status) {
      SubscriptionStatus.active => 0,
      SubscriptionStatus.paused => 1,
      SubscriptionStatus.cancelled => 2,
      SubscriptionStatus.expired => 3,
    };

/// Filters by status and by name (case-insensitive), then sorts: active first
/// by next renewal date, then paused, cancelled and expired.
List<Subscription> filterSubscriptions(
  List<Subscription> all, {
  required SubscriptionFilter filter,
  String query = '',
}) {
  final needle = query.trim().toLowerCase();
  final result = all.where((s) {
    if (s.deletedAt != null) return false;
    final statusMatches = switch (filter) {
      SubscriptionFilter.all => true,
      SubscriptionFilter.active => s.status == SubscriptionStatus.active,
      SubscriptionFilter.paused => s.status == SubscriptionStatus.paused,
      SubscriptionFilter.cancelled => s.status == SubscriptionStatus.cancelled,
      SubscriptionFilter.expired => s.status == SubscriptionStatus.expired,
    };
    return statusMatches &&
        (needle.isEmpty || s.serviceName.toLowerCase().contains(needle));
  }).toList()
    ..sort((a, b) {
      final byStatus = _statusRank(a.status).compareTo(_statusRank(b.status));
      if (byStatus != 0) return byStatus;
      final byDate = a.nextRenewalDate.compareTo(b.nextRenewalDate);
      if (byDate != 0) return byDate;
      return a.serviceName.toLowerCase().compareTo(b.serviceName.toLowerCase());
    });
  return result;
}
