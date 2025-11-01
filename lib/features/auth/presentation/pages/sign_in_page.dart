import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocConsumer, ReadContext;
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/features/auth/domain/entities/user_entity.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_event.dart';
import 'package:mytravaly/features/auth/presentation/bloc/auth_state.dart';
import 'package:mytravaly/features/auth/presentation/widgets/common_button.dart';
import 'package:mytravaly/features/hotel/presentation/pages/popular_stays_page.dart';

class SignInPage extends StatelessWidget {
const SignInPage({super.key});



  //---------------------------------button press handler
  void toggleSignIn(BuildContext context) {
    context.read<AuthBloc>().add(GoogleSignInPressed());
  }

  //---------------------------------navigation to pop up page
  void goToPopUpPage(BuildContext context, UserEntity user) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
      
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PopularStaysPage()),
    );
  }

  //---------------------------------loading progress indicator
  void showLoadingProgress(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Logging in..."),
        duration: Duration(seconds: 2),
      ),
    );
  }


  //---------------------------------failure snackbar
  void showFailureSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

 
 

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,

      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {


          //---------------------------------butoon press
          if (state is AuthSuccess) {
            goToPopUpPage(context, state.user);
          }

          //--------------------------------------failure
          if (state is AuthFailure) {
            showFailureSnackBar(context, state.message);
          }

          //-------------------------------------loading
          if (state is AuthLoading) {
            showLoadingProgress(context);
          }
        },

        builder: (context, state) {
          //-------------------------------------loading
          if (state is AuthLoading) {
            return Stack(
              children: [
                _buildMainContent(size, context),
                // const Center(child: CircularProgressIndicator()),
                Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
              ],
            );
          }

          //---------------------------------default contenttext: text, onPressed
          return _buildMainContent(size, context);
        },
      ),
    );
  }

  Center _buildMainContent(Size size, BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 0.0),
        child: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/sign_in_background.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            children: [

              //-------------------------welcome text
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Voyago",
                    style: GoogleFonts.robotoMono(
                      textStyle: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                  SizedBox(height: 40),
                  Text(
                    "Travel Made Simple, Adventures Made Extraordinary",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.robotoMono(
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.4),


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
  }
}
