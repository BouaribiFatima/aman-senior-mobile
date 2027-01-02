import 'package:flutter/material.dart';
import '../../../core/format.dart';
import '../domain/intake.dart';

/// Icône, texte et couleur d'une prise (le texte et l'icône portent l'information,
/// jamais la couleur seule).
({IconData icon, String text, Color color}) intakeStatusView(
  Intake intake,
  ColorScheme scheme, {
  required bool dueNow,
}) {
  switch (intake.status) {
    case IntakeStatus.taken:
      return (
        icon: Icons.check_circle,
        text: 'Pris à ${formatTime(intake.confirmedAt ?? intake.scheduledAt)}',
        color: scheme.primary,
      );
    case IntakeStatus.missed:
      return (
        icon: Icons.cancel,
        text: 'Manquée : cette prise est terminée',
        color: scheme.error,
      );
    case IntakeStatus.postponed:
      return (
        icon: Icons.schedule,
        text: 'Reportée (${intake.postponedCount} sur ${Intake.maxPostpones})',
        color: scheme.onSurface,
      );
    case IntakeStatus.pending:
      return dueNow
          ? (
              icon: Icons.notifications_active,
              text: 'À prendre maintenant',
              color: scheme.primary,
            )
          : (
              icon: Icons.schedule,
              text: 'À prendre à ${formatTime(intake.scheduledAt)}',
              color: scheme.onSurface,
            );
  }
}
