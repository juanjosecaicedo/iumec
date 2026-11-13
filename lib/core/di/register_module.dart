import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../network/app_http_client.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  http.Client get httpClient => AppHttpClient();
}
