import 'package:flutter/material.dart';
import 'package:mad2_ass5/screens/home.dart';

void main() {
  runApp(WebAPI());
}

class WebAPI extends StatelessWidget {
  const WebAPI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LocationScreen(),
    );
  }
}
