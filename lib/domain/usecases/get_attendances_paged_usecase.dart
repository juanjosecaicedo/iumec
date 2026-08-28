import 'package:injectable/injectable.dart';
import '../entities/attendance_page.dart';
import '../repositories/attendance_repository.dart';

class GetAttendancesPagedParams {
  final int memberId;
  final int page;
  final int perPage;

  const GetAttendancesPagedParams({
    required this.memberId,
    this.page = 1,
    this.perPage = 15,
  });
}

@lazySingleton
class GetAttendancesPagedUseCase {
  final AttendanceRepository _repository;
  const GetAttendancesPagedUseCase(this._repository);

  Future<AttendancePage> call(GetAttendancesPagedParams params) =>
      _repository.getAttendances(
        memberId: params.memberId,
        page: params.page,
        perPage: params.perPage,
      );
}
