import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نجم الراوتر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.amber,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('نجم الراوتر ⭐'),
          backgroundColor: const Color(0xFF0A0E21),
        ),
        body: const Center(
          child: Text(
            'مرحباً بك في نجم الراوتر! 🎉',
            style: TextStyle(color: Colors.green, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
