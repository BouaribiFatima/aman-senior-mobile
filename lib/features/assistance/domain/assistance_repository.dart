import 'assistance_request.dart';

abstract class AssistanceRepository {
  /// Les demandes d'un senior (GET /assistance-requests, filtré côté serveur).
  Future<List<AssistanceRequest>> getRequests(String seniorId);
}
