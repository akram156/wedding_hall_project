import 'package:flutter/material.dart';

class FavouritePage extends StatelessWidget {
  const FavouritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE FAVOURITE PAGE",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}