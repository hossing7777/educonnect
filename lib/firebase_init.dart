import 'package:firebase_core/firebase_core.dart';

Future<void> initFirebase() async {
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBrzO4bXlSFvJ3JcncsTqh5xaH-Yrw8QP8',
      appId: '1:46608306910:android:eaf4ed59d1edd7c768e84f',
      messagingSenderId: '46608306910',
      projectId: 'educonnect-4922b',
      storageBucket: 'educonnect-4922b.firebasestorage.app',
    ),
  );
}
