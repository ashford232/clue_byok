import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuth {
  final GoogleSignIn _googleSignIn;

  GoogleAuth({required this._googleSignIn});

  Future<OAuthCredential> signInWithGoogle() async {
    await _googleSignIn.initialize(serverClientId: GoogleConfig.serverClientId);

    final account =
        await _googleSignIn.attemptLightweightAuthentication() ??
        await _googleSignIn.authenticate();

    final googleAuth = account.authentication;

    final clientAuth = await _googleSignIn.authorizationClient
        .authorizationForScopes(['email', 'profile']);

    return GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
      accessToken: clientAuth?.accessToken,
    );
  }
}

abstract final class GoogleConfig {
  static const serverClientId =
      '1013002442431-agjj80l62e5p2hpnt4q06bvesqu9ftp7.apps.googleusercontent.comz';
}
