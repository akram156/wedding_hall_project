import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE HOME PAGE",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}