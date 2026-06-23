class BookedSlot {
  final int appointmentId;
  final int? assigneeId;
  final DateTime scheduledAt;
  final String status;

  const BookedSlot({
    required this.appointmentId,
    required this.scheduledAt,
    required this.status,
    this.assigneeId,
  });
}

class AvailableSlotsResult {
  final String date;
  final List<BookedSlot> booked;

  const AvailableSlotsResult({required this.date, required this.booked});

  bool isSlotBooked(DateTime slot) => booked.any(
        (b) =>
            b.scheduledAt.hour == slot.hour &&
            b.scheduledAt.minute == slot.minute,
      );
}
