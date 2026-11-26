import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

class HallsPage extends StatelessWidget {
  const HallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE HALLS PAGE",
          style: AppTextStyles.screenTitle.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
