import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole { senior, caregiver }

class Session {
  const Session(this.role);
  final UserRole role;
}

class SessionNotifier extends Notifier<Session?> {
  @override
  Session? build() => null;
  void signIn(UserRole role) => state = Session(role);
  void signOut() => state = null;
}

final sessionProvider = NotifierProvider<SessionNotifier, Session?>(
  SessionNotifier.new,
);
