import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clue_byok/auth/logic/auth_service.dart';
import 'package:clue_byok/auth/logic/google_auth.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((_) => FirebaseFirestore.instance);

final googleSignInProvider = Provider((_) => GoogleSignIn.instance);

final googleAuthProvider = Provider(
  (r) => GoogleAuth(googleSignIn: r.watch(googleSignInProvider)),
);

final authServiceProvider = Provider(
  (r) => AuthService(
    auth: r.watch(firebaseAuthProvider),
    firestore: r.watch(firebaseFirestoreProvider),
    googleAuth: r.watch(googleAuthProvider),
  ),
);

final authUserProvider = StreamProvider<UserModel?>(
  (r) => r.watch(authServiceProvider).watchAuthUser(),
);
