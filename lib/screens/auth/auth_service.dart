// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

// /// Wraps Firebase Authentication + Google Sign-In + Facebook Login.
// /// All methods return a [UserCredential] on success and throw a
// /// user-readable [String] on failure.
// class AuthService {
//   static final _auth = FirebaseAuth.instance;
//   static final _googleSignIn = GoogleSignIn();

//   // ── Current user ─────────────────────────────────────────────────────────
//   static User? get currentUser => _auth.currentUser;
//   static Stream<User?> get authStateChanges => _auth.authStateChanges();

//   // ── Email / Password ──────────────────────────────────────────────────────
//   static Future<UserCredential> signInWithEmail(
//       String email, String password) async {
//     try {
//       return await _auth.signInWithEmailAndPassword(
//           email: email.trim(), password: password);
//     } on FirebaseAuthException catch (e) {
//       throw _friendlyError(e.code);
//     }
//   }

//   static Future<UserCredential> registerWithEmail(
//       String name, String email, String password) async {
//     try {
//       final cred = await _auth.createUserWithEmailAndPassword(
//           email: email.trim(), password: password);
//       // Store display name
//       await cred.user?.updateDisplayName(name.trim());
//       await cred.user?.reload();
//       return cred;
//     } on FirebaseAuthException catch (e) {
//       throw _friendlyError(e.code);
//     }
//   }

//   // ── Google ────────────────────────────────────────────────────────────────
//   static Future<UserCredential> signInWithGoogle() async {
//     try {
//       final googleUser = await _googleSignIn.signIn();
//       if (googleUser == null) throw 'Google sign-in cancelled';

//       final googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );
//       return await _auth.signInWithCredential(credential);
//     } on FirebaseAuthException catch (e) {
//       throw _friendlyError(e.code);
//     } catch (e) {
//       throw e.toString();
//     }
//   }

//   // ── Facebook ──────────────────────────────────────────────────────────────
//   static Future<UserCredential> signInWithFacebook() async {
//     try {
//       final result = await FacebookAuth.instance.login();
//       if (result.status != LoginStatus.success) {
//         throw result.message ?? 'Facebook sign-in cancelled';
//       }
//       final credential =
//           FacebookAuthProvider.credential(result.accessToken!.tokenString);
//       return await _auth.signInWithCredential(credential);
//     } on FirebaseAuthException catch (e) {
//       throw _friendlyError(e.code);
//     } catch (e) {
//       throw e.toString();
//     }
//   }

//   // ── Password reset ────────────────────────────────────────────────────────
//   static Future<void> sendPasswordReset(String email) async {
//     try {
//       await _auth.sendPasswordResetEmail(email: email.trim());
//     } on FirebaseAuthException catch (e) {
//       throw _friendlyError(e.code);
//     }
//   }

//   // ── Sign out ──────────────────────────────────────────────────────────────
//   static Future<void> signOut() async {
//     await _googleSignIn.signOut();
//     await FacebookAuth.instance.logOut();
//     await _auth.signOut();
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────
//   static String _friendlyError(String code) {
//     switch (code) {
//       case 'user-not-found':
//         return 'No account found with this email.';
//       case 'wrong-password':
//         return 'Incorrect password. Please try again.';
//       case 'email-already-in-use':
//         return 'An account already exists with this email.';
//       case 'weak-password':
//         return 'Password must be at least 6 characters.';
//       case 'invalid-email':
//         return 'Please enter a valid email address.';
//       case 'user-disabled':
//         return 'This account has been disabled.';
//       case 'too-many-requests':
//         return 'Too many attempts. Please wait a moment and try again.';
//       case 'network-request-failed':
//         return 'Network error. Check your connection.';
//       case 'account-exists-with-different-credential':
//         return 'An account already exists with a different sign-in method.';
//       default:
//         return 'Something went wrong. Please try again.';
//     }
//   }
// }
