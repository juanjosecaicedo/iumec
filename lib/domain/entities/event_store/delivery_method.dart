/// A place where the church hands items over, or a way to send them.
class DeliveryMethod {
  final int id;
  final bool isShipping;
  final String name;
  final String? address;
  final String? instructions;
  final double cost;

  const DeliveryMethod({
    required this.id,
    required this.name,
    this.isShipping = false,
    this.address,
    this.instructions,
    this.cost = 0,
  });
}
