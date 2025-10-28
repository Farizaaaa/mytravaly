import 'package:mytravaly/features/auth/domain/entities/user_entity.dart';
import 'package:mytravaly/features/auth/domain/repositories/auth_repository.dart';

class GoogleSignInUseCase{

  final AuthRepository authRepository;

  GoogleSignInUseCase(this.authRepository)  ;

  Future<UserEntity?> call() async{
    return await authRepository.signInWithGoogle();
  }
  
}