import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../network/app_http_client.dart';
import '../utils/member_token_storage.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  http.Client httpClient(MemberTokenStorage memberTokens) =>
      AppHttpClient(null, memberTokens);
}
