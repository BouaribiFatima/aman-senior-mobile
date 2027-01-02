import '../../../core/clock.dart';
import '../../links/domain/care_link.dart';
import '../domain/assistance_repository.dart';
import '../domain/assistance_request.dart';

class AssistanceRepositoryMock implements AssistanceRepository {
  AssistanceRepositoryMock({
    required this.now,
    this.delay = const Duration(milliseconds: 450),
  }) {
    final n = now().toUtc();
    DateTime ago(int minutes) => n.subtract(Duration(minutes: minutes));
    const youssef = LinkPerson(id: 'u-youssef', fullName: 'Youssef Alaoui');
    AssistanceRequest req(
      String id,
      RequestType type,
      String? message,
      RequestStatus status,
      int createdMin, {
      LinkPerson? by,
    }) => AssistanceRequest(
      id: id,
      seniorId: 'u-khadija',
      seniorName: 'Khadija Alaoui',
      type: type,
      message: message,
      status: status,
      handledBy: by,
      createdAt: ago(createdMin),
      updatedAt: ago(createdMin ~/ 2),
    );
    // Guide, section 8 : une demande dans chaque statut.
    _bySenior['u-khadija'] = [
      req(
        'rq-1',
        RequestType.groceries,
        'Il me faut du pain et du lait',
        RequestStatus.sent,
        30,
      ),
      req(
        'rq-2',
        RequestType.call,
        'Pouvez-vous m’appeler ce soir ?',
        RequestStatus.seen,
        180,
      ),
      req(
        'rq-3',
        RequestType.visit,
        null,
        RequestStatus.accepted,
        1440,
        by: youssef,
      ),
      req(
        'rq-4',
        RequestType.transport,
        'Pour aller chez le médecin',
        RequestStatus.done,
        4320,
        by: youssef,
      ),
    ];
  }

  final Now now;
  final Duration delay;
  final Map<String, List<AssistanceRequest>> _bySenior = {};

  @override
  Future<List<AssistanceRequest>> getRequests(String seniorId) async {
    await Future.delayed(delay);
    return List.of(_bySenior[seniorId] ?? [])
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
