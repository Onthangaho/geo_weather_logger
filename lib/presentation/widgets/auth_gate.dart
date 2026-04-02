import 'package:firebase_auth/firebase_auth.dart';
//import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:geo_weather_logger/presentation/screens/home_screen.dart';
import 'package:geo_weather_logger/presentation/screens/login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream:  FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if(snapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if(snapshot.hasError){
          return const Scaffold(
            body: Center(
              child: Text('Something went wrong!'),
            ),
          );
        } else if(snapshot.hasData){
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}