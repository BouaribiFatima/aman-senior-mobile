import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/domain/app_user.dart';
import 'user_role.dart';

export 'user_role.dart';

class Session {
  const Session({required this.user});
  final AppUser user;
  UserRole get role => user.role;
}

class SessionNotifier extends Notifier<Session?> {
  @override
  Session? build() => null;
  void setSession(Session session) => state = session;
  void clear() => state = null;
}

final sessionProvider = NotifierProvider<SessionNotifier, Session?>(
  SessionNotifier.new,
);
