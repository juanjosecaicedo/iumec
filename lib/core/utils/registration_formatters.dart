String? validateRequiredField(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Requerido' : null;

String formatRegistrationDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String? validateRegistrationEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'El correo es requerido';
  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
    return 'Correo inválido';
  }
  return null;
}

String? validateRegistrationPhone(String? v) {
  if (v == null || v.trim().isEmpty) return 'El teléfono es requerido';
  final digits = v.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 7) return 'Teléfono inválido';
  return null;
}
