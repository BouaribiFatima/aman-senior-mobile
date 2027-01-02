import 'care_link.dart';

abstract class LinksRepository {
  /// POST /links/invitations (senior)
  Future<Invitation> createInvitation();

  /// POST /links/accept-code (proche) : 400 code invalide, 410 code expiré.
  Future<AcceptCodeResult> acceptCode(String code);

  /// GET /links : le senior voit ses proches, le proche voit ses seniors.
  Future<List<CareLink>> getLinks();

  /// PUT /links/{id}/accept (senior)
  Future<CareLink> acceptLink(String linkId, List<Permission> permissions);

  /// PUT /links/{id}/permissions (senior)
  Future<CareLink> updatePermissions(
    String linkId,
    List<Permission> permissions,
  );

  /// DELETE /links/{id} (senior) : refus ou révocation.
  Future<void> deleteLink(String linkId);
}
