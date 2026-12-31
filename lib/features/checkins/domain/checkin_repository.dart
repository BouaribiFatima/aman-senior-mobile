import 'checkin.dart';

abstract class CheckinRepository {
  /// POST /checkins (senior).
  Future<CheckinResult> confirmToday();

  /// GET /seniors/{id}/checkins?from=&to= (dates yyyy-MM-dd, bornes incluses).
  Future<List<Checkin>> getCheckins(
    String seniorId,
    DateTime from,
    DateTime to,
  );
}
