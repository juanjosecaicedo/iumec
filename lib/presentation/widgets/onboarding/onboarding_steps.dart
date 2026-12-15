import 'package:material_ui/material_ui.dart';
import 'onboarding_attendance_art.dart';
import 'onboarding_challenge_art.dart';
import 'onboarding_community_art.dart';
import 'onboarding_done_art.dart';
import 'onboarding_permissions_art.dart';
import 'onboarding_welcome_art.dart';

/// How the person leaves the onboarding from its last step.
enum OnboardingExit { identify, register, explore }

/// The onboarding's six steps: name (for the side list on wide screens),
/// title and text. Keys are Spanish and go through `context.tr`.
const onboardingSteps = [
  ('Bienvenida', 'Bienvenido a IUMEC',
      'Tu iglesia contigo toda la semana: la Palabra, tu sede y tu comunidad en un solo lugar.'),
  ('Retos y sopa bíblica', 'Aprende jugando',
      'Responde el reto bíblico de cada día, suma puntos y racha, y avanza en la sopa bíblica nivel a nivel.'),
  ('Sedes y asistencia', 'Llegas y listo',
      'Encuentra la sede más cercana y deja que tu asistencia se registre sola al llegar.'),
  ('Citas y comunidad', 'Cerca de tu comunidad',
      'Agenda una cita con un pastor, mira quién cumple años y sigue tus pasos de fe.'),
  ('Notificaciones y ubicación', 'Que nada se te pase',
      'Activa solo lo que quieras. Puedes cambiarlo cuando quieras en Ajustes.'),
  ('Empezar', '¿Cómo quieres empezar?',
      'Con tu cédula desbloqueas los retos, tu asistencia y tus citas.'),
];

/// The illustration of [step]; step 5 needs the permission switches.
Widget onboardingArt({
  required int step,
  required bool notifications,
  required bool location,
  required ValueChanged<bool> onNotifications,
  required ValueChanged<bool> onLocation,
}) =>
    switch (step) {
      0 => const OnboardingWelcomeArt(),
      1 => const OnboardingChallengeArt(),
      2 => const OnboardingAttendanceArt(),
      3 => const OnboardingCommunityArt(),
      4 => OnboardingPermissionsArt(
          notifications: notifications,
          location: location,
          onNotifications: onNotifications,
          onLocation: onLocation,
        ),
      _ => const OnboardingDoneArt(),
    };
