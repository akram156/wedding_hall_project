import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:wedding_hall_project/widget/card.dart';

class Hallslisting extends StatefulWidget {
  Hallslisting({super.key});

  @override
  State<Hallslisting> createState() => _HallslistingState();
}

class _HallslistingState extends State<Hallslisting> {
  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: ListView.builder(
        itemCount: 8,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: CardItem(
            name: 'listing.hallNameSample'.tr(),
            location: 'listing.setif'.tr(),
            description: 'listing.guestCountSample'.tr(args: ['100']),
            price: 120000,
            source: 'halls',
            image: "assets/images/sample_hall.png",
          ),
        ),
      ),
    );
  }
}
