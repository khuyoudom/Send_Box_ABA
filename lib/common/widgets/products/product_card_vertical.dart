import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../container/rounded_container.dart';
import '../images/rounded_image.dart';
import '../texts/product_text.dart';

class ExProductCardVertical extends StatelessWidget {
  const ExProductCardVertical({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: ExColors.darkGrey,
              // blurRadius: 1,
              // spreadRadius: 1,
              offset: const Offset(0, 0.3),
            ),
          ],
          borderRadius: BorderRadius.circular(ExSizes.productImageRadius),
          color: dark ? ExColors.darkerGrey : ExColors.white,
        ),
        child: Column(
          children: [
            ExRoundedContainer(
              height: 180,
              padding: const EdgeInsets.all(ExSizes.sm),
              backgroundColor: dark ? ExColors.dark : ExColors.light,
              child: Stack(
                children: [
                  ExRoundedImage(
                    imageUrl: 'assets/images/products/phone1.png',
                    applyImageRadius: true,
                  ),
                  Positioned(
                    top: 12,
                    child: ExRoundedContainer(
                      radius: ExSizes.sm,
                      backgroundColor: ExColors.secondary,
                      child: Padding(
                        padding: const EdgeInsets.all(ExSizes.sm),
                        child: Text(
                          '25%',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.apply(color: ExColors.black),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color:
                            dark
                                ? ExColors.black.withOpacity(0.9)
                                : ExColors.white.withOpacity(0.9),
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: Icon(Iconsax.heart5, color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: ExSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExProductText(title: 'Iphone 16 Pro Max', smallSize: true),
                  SizedBox(height: ExSizes.spaceBtwItems / 2),
                  Row(
                    children: [
                      Text(
                        'Apple',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium!.apply(
                          color: dark ? ExColors.white : ExColors.dark,
                        ),
                      ),
                      SizedBox(width: ExSizes.xs),
                      Icon(
                        Iconsax.verify5,
                        color: ExColors.primary,
                        size: ExSizes.iConXs,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    '\$1500',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: ExColors.dark,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(ExSizes.cardRadiusMd),
                      bottomRight: Radius.circular(ExSizes.productImageRadius),
                    ),
                  ),
                  child: const SizedBox(
                    width: ExSizes.iconLg * 1.2,
                    height: ExSizes.iconLg * 1.2,
                    child: Center(
                      child: Icon(Iconsax.add, color: ExColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
