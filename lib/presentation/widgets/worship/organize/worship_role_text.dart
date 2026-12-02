import '../../../../domain/entities/worship_organizer.dart';

/// Spanish texts of each organizer role (the keys of the English map).
String worshipRoleLabel(WorshipOrganizerRole role) => switch (role) {
  WorshipOrganizerRole.administrativeDirector => 'Dirección administrativa',
  WorshipOrganizerRole.musicDirector => 'Dirección musical',
  WorshipOrganizerRole.scheduler => 'Programador',
  WorshipOrganizerRole.songEditor => 'Encargado de canciones',
};

String worshipRoleDescription(WorshipOrganizerRole role) => switch (role) {
  WorshipOrganizerRole.administrativeDirector =>
    'Todo: grupos, posiciones, organizadores y programación.',
  WorshipOrganizerRole.musicDirector =>
    'Canciones y el setlist de cualquier servicio.',
  WorshipOrganizerRole.scheduler =>
    'Programa a las personas, incluidas las que dirigen cada servicio.',
  WorshipOrganizerRole.songEditor => 'Crea y edita canciones de la biblioteca.',
};
