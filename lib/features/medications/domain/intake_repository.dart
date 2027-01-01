import 'intake.dart';

abstract class IntakeRepository {
  /// GET /seniors/{id}/intakes?from=&to=
  /// [from] inclus et [to] exclu, en instants UTC (proposition à confirmer par Imane).
  Future<List<Intake>> getIntakes(String seniorId, DateTime from, DateTime to);

  /// POST /intakes/{id}/confirm : 409 si déjà traitée ou manquée.
  Future<Intake> confirm(String intakeId);

  /// POST /intakes/{id}/postpone : 409 si déjà reportée 2 fois.
  Future<Intake> postpone(String intakeId);
}
