import 'dart:developer';

import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {

  final GoogleSignIn _googleSignIn = GoogleSignIn.(
    scopes: [
      'email',
      'profile',
    ],
  );


  Future<GoogleSignInAccount?> signIn() async{

    try{
      return await _googleSignIn.();

    }catch(e){
      log("Google Sign-In Error: $e");
      return null;
    }
  }


  Future<void> signOut() async{
    await _googleSignIn.signOut();
  }
  
}