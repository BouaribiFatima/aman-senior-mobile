import '../domain/assistance_repository.dart';
import '../domain/assistance_request.dart';

class AssistanceRepositoryApi implements AssistanceRepository {
  @override
  Future<List<AssistanceRequest>> getRequests(String seniorId) =>
      throw UnimplementedError('Disponible à l’étape 10 (couche réseau).');
}
