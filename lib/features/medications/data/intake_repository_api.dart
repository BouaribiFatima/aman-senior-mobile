import '../domain/intake.dart';
import '../domain/intake_repository.dart';

class IntakeRepositoryApi implements IntakeRepository {
  static const _todo = 'Disponible à l’étape 10 (couche réseau).';

  @override
  Future<List<Intake>> getIntakes(
    String seniorId,
    DateTime from,
    DateTime to,
  ) => throw UnimplementedError(_todo);

  @override
  Future<Intake> confirm(String intakeId) => throw UnimplementedError(_todo);

  @override
  Future<Intake> postpone(String intakeId) => throw UnimplementedError(_todo);
}
