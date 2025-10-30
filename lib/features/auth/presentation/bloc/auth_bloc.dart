import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:mytravaly/core/utils/token_storage.dart';
import 'package:mytravaly/features/auth/data/repositories/register_device_repository.dart';
import 'package:mytravaly/features/auth/domain/repositories/auth_repository.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_event.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final RegisterDeviceRepository _deviceRepo = RegisterDeviceRepository();

  AuthBloc(this.authRepository) : super(AuthInitial()) {
    on<GoogleSignInPressed>(_onGoogleSignInPressed);
  }

  Future<void> _onGoogleSignInPressed(
    GoogleSignInPressed event,
    Emitter<AuthState> emit,
  ) async {
    //------------loading state first
    emit(AuthLoading());



    //-----------------allow login
    try {
      final user = await authRepository.signInWithGoogle();

  
      final token = await _deviceRepo.registerDevice();
      await TokenStorage.saveVisitorToken(token ?? "");
    
      emit(AuthSuccess(user!));
    } catch (e) {
      log("AuthBloc Error: $e");
      emit(AuthFailure("Sign-In Failed.Please try again."));
    }
  }
}
