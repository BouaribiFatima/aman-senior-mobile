import 'dashboard.dart';

abstract class DashboardRepository {
  /// GET /seniors/{id}/dashboard (proche) : 403 sans association active.
  Future<Dashboard> getDashboard(String seniorId);
}
