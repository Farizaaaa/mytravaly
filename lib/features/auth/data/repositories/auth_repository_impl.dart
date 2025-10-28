import 'package:mytravaly/features/auth/data/datasources/google_auth_service.dart';
import 'package:mytravaly/features/auth/domain/entities/user_entity.dart';
import 'package:mytravaly/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final GoogleAuthService googleAuthService;

  AuthRepositoryImpl(this.googleAuthService);

  @override
  Future<UserEntity?> signInWithGoogle() async {
    //-------------make a networktype delay
    await Future.delayed(Duration(seconds: 1));
    return const UserEntity(name: "Test User", email: "testuser@gmail.com");
  }

  @override
  Future<void> signOut() async {}
}
