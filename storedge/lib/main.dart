import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storedge/firebase/cart_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:storedge/firebase_options.dart';
import 'screen/homepage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,); 
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create:(context) => CartModel(),
      child: MaterialApp(
      title: 'Storedge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 249, 246, 238),
        scaffoldBackgroundColor: const Color.fromARGB(255, 249, 246, 238),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 6, 64, 43),
          elevation: 0,
        ),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
        )),
      ),
      home: const HomePage(),
    ),
      );
  }
}

