/// A service happening today that children can be checked in for.
class KidService {
  final int id;
  final String name;
  final String startTime;

  const KidService({required this.id, required this.name, required this.startTime});
}

class KidsServices {
  final bool allowPrecheckin;
  final List<KidService> services;

  const KidsServices({this.allowPrecheckin = false, this.services = const []});
}
