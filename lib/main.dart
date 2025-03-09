import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:payasa_challenge/splash_screen.dart';
import 'package:provider/provider.dart';

import 'main_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp();

    FirebaseDatabase database = FirebaseDatabase.instance;
    database.setPersistenceEnabled(true);
    database.setPersistenceCacheSizeBytes(10000000);

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((value)=> runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => MainProvider()),
      ],
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PAYASA CHALLENGE',
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!,
            );
          },
          theme: ThemeData(
            textSelectionTheme: const TextSelectionThemeData(
              cursorColor: Colors.black,),

            primarySwatch: Colors.blue,
          ),
          home: const SplashScreen()
      ),
    );
  }
}
