import '../../../core/clock.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/intake.dart';
import '../domain/intake_repository.dart';

class IntakeRepositoryMock implements IntakeRepository {
  IntakeRepositoryMock({
    required this.now,
    this.delay = const Duration(milliseconds: 450),
  }) {
    _seedKhadija();
  }

  final Now now;
  final Duration delay;
  final Map<String, List<Intake>> _bySenior = {};

  /// Données de Khadija, calculées par rapport à « maintenant » pour que chaque
  /// état (pris, manquée, reportée, à venir) soit toujours visible pendant les tests.
  void _seedKhadija() {
    final n = now().toUtc();
    DateTime at(int minutes) => n.add(Duration(minutes: minutes));
    _bySenior['u-khadija'] = [
      Intake(
        id: 'in-1',
        medicationName: 'Metformine',
        dosageNote: '1 comprimé avec le repas',
        scheduledAt: at(-300),
        status: IntakeStatus.taken,
        confirmedAt: at(-290),
      ),
      Intake(
        id: 'in-2',
        medicationName: 'Amlodipine',
        dosageNote: '1 comprimé avec un verre d’eau',
        scheduledAt: at(-120), // plus de 60 minutes : devient « manquée »
        status: IntakeStatus.pending,
      ),
      Intake(
        id: 'in-3',
        medicationName: 'Atorvastatine',
        dosageNote: '1 comprimé',
        scheduledAt: at(-5),
        status: IntakeStatus.postponed,
        postponedCount: 1,
      ),
      Intake(
        id: 'in-4',
        medicationName: 'Metformine',
        dosageNote: '1 comprimé avec le repas',
        scheduledAt: at(180),
        status: IntakeStatus.pending,
      ),
    ];
  }

  /// Ce que fait le serveur : une prise ouverte depuis plus de 60 minutes est manquée.
  void _applyMissed() {
    final current = now().toUtc();
    for (final list in _bySenior.values) {
      for (var i = 0; i < list.length; i++) {
        final it = list[i];
        final limit = it.scheduledAt.add(
          const Duration(minutes: Intake.missedAfterMinutes),
        );
        if (it.isOpen && !current.isBefore(limit)) {
          list[i] = it.copyWith(status: IntakeStatus.missed);
        }
      }
    }
  }

  @override
  Future<List<Intake>> getIntakes(
    String seniorId,
    DateTime from,
    DateTime to,
  ) async {
    await Future.delayed(delay);
    _applyMissed();
    final start = from.toUtc();
    final end = to.toUtc();
    final list =
        (_bySenior[seniorId] ?? [])
            .where(
              (i) =>
                  !i.scheduledAt.isBefore(start) && i.scheduledAt.isBefore(end),
            )
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return list;
  }

  @override
  Future<Intake> confirm(String intakeId) async {
    await Future.delayed(delay);
    _applyMissed();
    final (list, index) = _locate(intakeId);
    final it = list[index];
    _requireOpen(it);
    final updated = it.copyWith(
      status: IntakeStatus.taken,
      confirmedAt: now().toUtc(),
    );
    list[index] = updated;
    return updated;
  }

  @override
  Future<Intake> postpone(String intakeId) async {
    await Future.delayed(delay);
    _applyMissed();
    final (list, index) = _locate(intakeId);
    final it = list[index];
    _requireOpen(it);
    if (!it.canPostpone) {
      throw const AppException(
        'Vous ne pouvez plus reporter cette prise.',
        statusCode: 409,
      );
    }
    final updated = it.copyWith(
      status: IntakeStatus.postponed,
      postponedCount: it.postponedCount + 1,
      scheduledAt: it.scheduledAt.add(
        const Duration(minutes: Intake.postponeMinutes),
      ),
    );
    list[index] = updated;
    return updated;
  }

  (List<Intake>, int) _locate(String id) {
    for (final list in _bySenior.values) {
      final index = list.indexWhere((i) => i.id == id);
      if (index >= 0) return (list, index);
    }
    throw const AppException('Prise introuvable.', statusCode: 404);
  }

  void _requireOpen(Intake it) {
    if (it.status == IntakeStatus.missed) {
      throw const AppException('Cette prise est terminée.', statusCode: 409);
    }
    if (it.status == IntakeStatus.taken) {
      throw const AppException(
        'Cette prise est déjà confirmée.',
        statusCode: 409,
      );
    }
  }
}
