import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dashboard_stats_model.dart';
import '../services/dashboard_service.dart';


final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService();
});

final dashboardStatsProvider =
    AsyncNotifierProvider.autoDispose<DashboardStatsNotifier, DashboardStats>(
  DashboardStatsNotifier.new,
);

class DashboardStatsNotifier extends AutoDisposeAsyncNotifier<DashboardStats> {
  @override
  Future<DashboardStats> build() async {
    final service = ref.watch(dashboardServiceProvider);
    return service.getStats();
  }

  Future<void> refresh() async {
    final service = ref.read(dashboardServiceProvider);
    state = const AsyncLoading<DashboardStats>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => service.getStats());
  }
}