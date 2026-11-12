String formatAppointmentDate(DateTime d) {
  const months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${d.day} de ${months[d.month - 1]} de ${d.year}';
}
