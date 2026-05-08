import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import 'local_storage_services.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get user => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserProfile?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      if (user != null) {
        UserProfile profile = UserProfile(uid: user.uid, email: user.email ?? '');
        await LocalStorageServices.saveData(LocalStorageKeys.profile.name, profile.toJson());
        return profile;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  Future<UserProfile?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      if (user != null) {
        UserProfile profile = UserProfile(uid: user.uid, email: user.email ?? '');
        await LocalStorageServices.saveData(LocalStorageKeys.profile.name, profile.toJson());
        return profile;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  Future<void> logout() async {
    await _auth.signOut();
    await LocalStorageServices.deleteData(LocalStorageKeys.profile.name);
  }
}
