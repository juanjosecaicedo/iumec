/// The contact data a member can change with a confirmation code.
enum MemberContactField {
  email('email'),
  phone('phone');

  final String apiValue;
  const MemberContactField(this.apiValue);
}
