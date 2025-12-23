import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const JauCommunityApp());
}

class JauCommunityApp extends StatelessWidget {
  const JauCommunityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InfoCity Jaú',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}