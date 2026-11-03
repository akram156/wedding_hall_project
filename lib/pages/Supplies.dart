import 'package:flutter/material.dart';

class SuppliesPage extends StatelessWidget {
  const SuppliesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE SUPPLIES PAGE",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
