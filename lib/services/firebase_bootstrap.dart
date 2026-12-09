import 'package:firebase_core/firebase_core.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isAvailable = false;

  static bool get isAvailable => _isAvailable;

  static Future<bool> initialize({FirebaseOptions? options}) async {
    if (_isAvailable) return true;
    try {
      if (Firebase.apps.isEmpty) {
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }
      _isAvailable = Firebase.apps.isNotEmpty;
    } on FirebaseException catch (e) {
      if (e.code == 'duplicate-app') {
        _isAvailable = true;
      } else {
        _isAvailable = false;
      }
    } catch (_) {
      _isAvailable = false;
    }
    return _isAvailable;
  }
}
