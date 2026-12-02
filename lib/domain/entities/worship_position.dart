class WorshipPosition {
  final int id;
  final String name;
  final bool leadsWorship;

  /// Section of the team (Voz, Banda...), null when it has none.
  final String? groupName;
  final int sortOrder;

  const WorshipPosition({
    required this.id,
    required this.name,
    this.leadsWorship = false,
    this.groupName,
    this.sortOrder = 0,
  });
}
