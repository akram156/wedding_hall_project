import 'package:flutter/material.dart';

class HallsPage extends StatelessWidget {
  const HallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE HALLS PAGE",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
