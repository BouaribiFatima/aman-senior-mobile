import '../domain/checkin.dart';
import '../domain/checkin_repository.dart';

class CheckinRepositoryApi implements CheckinRepository {
  static const _todo = 'Disponible à l’étape 10 (couche réseau).';

  @override
  Future<CheckinResult> confirmToday() => throw UnimplementedError(_todo);

  @override
  Future<List<Checkin>> getCheckins(
    String seniorId,
    DateTime from,
    DateTime to,
  ) => throw UnimplementedError(_todo);
}
