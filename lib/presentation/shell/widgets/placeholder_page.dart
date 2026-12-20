import 'package:flutter/material.dart';

class UnmigratedFeaturePage extends StatelessWidget {
  final String title;
  const UnmigratedFeaturePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(title),
      ),
    );
  }
}
