import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/clock.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session.dart';
import '../data/links_repository_api.dart';
import '../data/links_repository_mock.dart';
import '../domain/care_link.dart';
import '../domain/links_repository.dart';

final linksRepositoryProvider = Provider<LinksRepository>((ref) {
  return AppConfig.useMock
      ? LinksRepositoryMock(
          now: ref.read(clockProvider),
          currentUser: () => ref.read(sessionProvider)?.user,
        )
      : LinksRepositoryApi();
});

class LinksNotifier extends AsyncNotifier<List<CareLink>> {
  LinksRepository get _repo => ref.read(linksRepositoryProvider);

  @override
  Future<List<CareLink>> build() async {
    // Se remet à zéro à chaque connexion ou déconnexion.
    if (ref.watch(sessionProvider) == null) return [];
    return _repo.getLinks();
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(() => _repo.getLinks());
  }

  Future<Invitation> invite() async {
    final invitation = await _repo.createInvitation();
    await reload();
    return invitation;
  }

  Future<AcceptCodeResult> acceptCode(String code) async {
    final result = await _repo.acceptCode(code);
    await reload();
    return result;
  }

  Future<void> accept(String linkId, List<Permission> permissions) async {
    await _repo.acceptLink(linkId, permissions);
    await reload();
  }

  Future<void> updatePermissions(
    String linkId,
    List<Permission> permissions,
  ) async {
    await _repo.updatePermissions(linkId, permissions);
    await reload();
  }

  Future<void> revoke(String linkId) async {
    await _repo.deleteLink(linkId);
    await reload();
  }
}

final linksProvider = AsyncNotifierProvider<LinksNotifier, List<CareLink>>(
  LinksNotifier.new,
);
