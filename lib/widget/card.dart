import 'package:flutter/material.dart';
import 'package:wedding_hall_project/core/constants/app_constants.dart';

class CardItem extends StatefulWidget {
  final String name;
  final String location;
  final String description;
  final int price;
  final String source;
  final String image;
  CardItem({
    super.key,
    required this.name,
    required this.location,
    required this.description,
    required this.price,
    required this.source,
    required this.image,
  });

  @override
  State<CardItem> createState() => _CardItemState();
}

class _CardItemState extends State<CardItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outline.withValues(alpha: AppOpacity.subtleBorder),
        ),
      ),
      child: Row(
        children: [
          // Hall image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.asset(
              widget.image,
              width: AppSizes.d108,
              height: AppSizes.d129,
              fit: BoxFit.cover,
            ),
          ),

          SizedBox(width: AppSpacing.md),

          // Hall information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: AppTextStyles.fsTitle,
                    fontWeight: AppTextStyles.weightBold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: AppSpacing.s6),

                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: AppSizes.d14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      widget.location,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: AppTextStyles.fsSmall,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.xs),

                Row(
                  children: [
                    Icon(
                      widget.source == "halls"
                          ? Icons.people_outline
                          : Icons.menu,
                      size: AppSizes.d14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      "${widget.description}",
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: AppTextStyles.fsSmall,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.s18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.price.toString(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: AppTextStyles.fsPrice,
                        fontWeight: AppTextStyles.weightBold,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),

                    IconButton(
                      onPressed: () {},
                      icon: Icon(
                        Icons.favorite_border,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
