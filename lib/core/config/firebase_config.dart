import 'package:firebase_core/firebase_core.dart' as fb;
import '../config/api_keys.dart';

class FirebaseConfig {
  static fb.FirebaseOptions get webOptions => fb.FirebaseOptions(
    apiKey: ApiKeys.firebaseApiKey,
    projectId: ApiKeys.firebaseProjectId,
    messagingSenderId: ApiKeys.firebaseMessagingSenderId,
    appId: ApiKeys.firebaseAppId,
  );

  static fb.FirebaseOptions get androidOptions => fb.FirebaseOptions(
    apiKey: ApiKeys.firebaseApiKey,
    projectId: ApiKeys.firebaseProjectId,
    messagingSenderId: ApiKeys.firebaseMessagingSenderId,
    appId: ApiKeys.firebaseAppId,
  );

  static fb.FirebaseOptions get iosOptions => fb.FirebaseOptions(
    apiKey: ApiKeys.firebaseApiKey,
    projectId: ApiKeys.firebaseProjectId,
    messagingSenderId: ApiKeys.firebaseMessagingSenderId,
    appId: ApiKeys.firebaseAppId,
  );

  static Future<void> initialize() async {
    await fb.Firebase.initializeApp(
      options: androidOptions,
    );
  }
}
