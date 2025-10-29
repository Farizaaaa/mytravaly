import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocConsumer, ReadContext;
import 'package:mytravaly/features/auth/domain/entities/user_entity.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_event.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_state.dart';
import 'package:mytravaly/features/auth/presentation/widgets/common_button.dart';
import 'package:mytravaly/features/hotel/presentation/pages/home_page.dart';

class SignInPage extends StatelessWidget {
const SignInPage({super.key});



  //---------------------------------button press handler
  void toggleSignIn(BuildContext context) {
    context.read<AuthBloc>().add(GoogleSignInPressed());
  }

  //---------------------------------navigation to pop up page
  void goToPopUpPage(BuildContext context, UserEntity user) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage(user: user)),
    );
  }

  //---------------------------------loading progress indicator
  Widget showLoadingProgress() {
    return const Center(child: CircularProgressIndicator());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {


          //---------------------------------butoon press
          if (state is AuthSuccess) {
            goToPopUpPage(context, state.user);
          }
        },


        builder: (context, state) {


          //-------------------------------------loading
          if (state is AuthLoading) {
            showLoadingProgress();
          }


          //---------------------------------default contenttext: text, onPressed
          return Center(
            child: Padding(
              padding: EdgeInsetsGeometry.symmetric(horizontal: 32.0),
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/background.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    //-------------------------welcome text
                    Text(
                      "Welcome!",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 40),


                    //------------------------google sign in button
                    CommonButton(
                      text: "Sign in with Google",
                      onPressed: () => toggleSignIn(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
