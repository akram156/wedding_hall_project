import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/widget/card.dart';

class Supplieslisting extends StatefulWidget {
  Supplieslisting({super.key});

  @override
  State<Supplieslisting> createState() => _SupplieslistingState();
}

class _SupplieslistingState extends State<Supplieslisting> {
  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: ListView.builder(
        itemCount: 8,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: CardItem(
            name: 'listing.flowerDecoration'.tr(),
            location: 'listing.algiers'.tr(),
            description: 'listing.decoration'.tr(),
            price: 120000,
            source: 'supplies',
            image: "assets/images/sample_flowers.png",
          ),
        ),
      ),
    );
  }
}
