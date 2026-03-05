import 'package:flutter/material.dart';

void main() {
  runApp(const ConnectBApp());
}

class ConnectBApp extends StatelessWidget {
  const ConnectBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Connect B',
      home: const Scaffold(
        body: SizedBox.shrink(),
      ),
    );
  }
}
