import 'user_model.dart';

class LoginResponseModel {
  final String token;
  final String tokenType;
  final UserModel user;

  const LoginResponseModel({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: json['token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? 'Bearer',
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
