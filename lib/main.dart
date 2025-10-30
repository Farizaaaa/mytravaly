import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mytravaly/features/auth/domain/repositories/auth_repository.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mytravaly/features/auth/presentation/pages/sign_in_page.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  final AuthRepository _authRepository = AuthRepositoryImpl();
  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTravaly',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        // Optionally apply to AppBar too
        appBarTheme: AppBarTheme(
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (_) => AuthBloc(_authRepository),
        child: SignInPage()
      ),
    );
  }
}
