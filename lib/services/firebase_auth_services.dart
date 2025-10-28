import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:yoklama_uygulamasi/model/user_model.dart';

class FirebaseAuthServices {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  UserModel? _userFromFirebase(User? user) {
    // ignore: unnecessary_null_comparison
    if (user == null) return null;

    // Email kontrolü ve derece ataması
    String derece;
    final email = user.email!;

    if (email == "mustafayayak@gmail.com") {
      derece = "ogretmen";
    } else if (email.endsWith("@stu.omu.edu.tr")) {
      derece = "ogrenci";
    } else {
      // Geçersiz email
      return null;
    }

    return UserModel(name: null, mail: email, id: user.uid, derece: derece);
  }

  Future<UserModel?> getUserData() async {
    try {
      User? _user = await _firebaseAuth.currentUser;

      return _userFromFirebase(_user);
    } catch (e) {
      throw Exception("currentUser hata : $e");
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // 🔹 Web: Firebase’in kendi popup sistemi
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();

        // (isteğe bağlı) ek izinler
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        final userCredential = await _firebaseAuth.signInWithPopup(
          googleProvider,
        );

        return _userFromFirebase(userCredential.user);
      } else {
        // 🔹 Mobil: google_sign_in paketi
        final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return null;

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        final userCredential = await _firebaseAuth.signInWithCredential(
          credential,
        );

        return _userFromFirebase(userCredential.user);
      }
    } catch (e) {
      print('Google sign-in hatası: $e');
      return null;
    }
  }

  Future<bool> signOut() async {
    try {
      final googleSginIn = GoogleSignIn();
      await googleSginIn.signOut();
      await _firebaseAuth.signOut();
      return true;
    } catch (e) {
      return false;
    }
  }
}
