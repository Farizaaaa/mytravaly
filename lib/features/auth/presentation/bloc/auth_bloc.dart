import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:mytravaly/features/auth/domain/repositories/auth_repository.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_event.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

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
      emit(AuthSuccess(user!));
    } catch (e) {
      log("AuthBloc Error: $e");
      emit(AuthFailure("Sign-In Failed.Please try again."));
    }
  }
}
