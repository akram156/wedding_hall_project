import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

class SuppliesPage extends StatelessWidget {
  const SuppliesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Text(
          "THIS IS THE SUPPLIES PAGE",
          style: AppTextStyles.screenTitle.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
