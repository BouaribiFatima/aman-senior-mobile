import '../domain/care_link.dart';
import '../domain/links_repository.dart';

class LinksRepositoryApi implements LinksRepository {
  static const _todo = 'Disponible à l’étape 10 (couche réseau).';

  @override
  Future<Invitation> createInvitation() => throw UnimplementedError(_todo);

  @override
  Future<AcceptCodeResult> acceptCode(String code) =>
      throw UnimplementedError(_todo);

  @override
  Future<List<CareLink>> getLinks() => throw UnimplementedError(_todo);

  @override
  Future<CareLink> acceptLink(String linkId, List<Permission> permissions) =>
      throw UnimplementedError(_todo);

  @override
  Future<CareLink> updatePermissions(
    String linkId,
    List<Permission> permissions,
  ) => throw UnimplementedError(_todo);

  @override
  Future<void> deleteLink(String linkId) => throw UnimplementedError(_todo);
}
