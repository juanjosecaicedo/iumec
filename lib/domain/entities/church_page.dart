import 'church.dart';

class ChurchPage {
  final List<Church> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const ChurchPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
