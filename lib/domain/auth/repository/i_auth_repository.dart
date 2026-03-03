import 'package:my_travel_box/core/types/result.dart';

abstract interface class IAuthRepository {
  Future<Result<void>> signInEmail(String email, String password);

  Future<Result<void>> signUpEmail(String name, String email, String password);

  Future<Result<void>> signInGoogle();

  Future<Result<void>> signInApple();

  Future<Result<void>> signOut();
}
