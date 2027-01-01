import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'member_api_client.dart';

typedef Json = Map<String, dynamic>;

/// What events sell in the app and what each member set aside.
@lazySingleton
class EventStoreRemoteDataSource {
  final MemberApiClient _api;
  EventStoreRemoteDataSource(http.Client client) : _api = MemberApiClient(client);

  static const _path = '/event-orders';

  Future<Json> store(int eventId, int? memberId) =>
      _api.getPublic('events/$eventId/store${memberId == null ? '' : '?member_id=$memberId'}');

  Future<Json> purchases(int memberId) => _api.get(_path, query: {'member_id': '$memberId'});

  Future<Json> create(Json order) => _api.post(_path, order);

  Future<Json> cancel(int memberId, int orderId) => _api.delete('$_path/$orderId?member_id=$memberId');
}
