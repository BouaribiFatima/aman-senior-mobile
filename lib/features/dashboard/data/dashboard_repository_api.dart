import '../domain/dashboard.dart';
import '../domain/dashboard_repository.dart';

class DashboardRepositoryApi implements DashboardRepository {
  @override
  Future<Dashboard> getDashboard(String seniorId) =>
      throw UnimplementedError('Disponible à l’étape 10 (couche réseau).');
}
