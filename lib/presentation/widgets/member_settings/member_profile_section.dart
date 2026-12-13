/// The parts of "Mi perfil", in the order they are shown.
enum MemberProfileSection {
  data('Datos'),
  preferences('Preferencias'),
  family('Familia');

  /// Untranslated label; pass it through `context.tr`.
  final String label;
  const MemberProfileSection(this.label);
}
