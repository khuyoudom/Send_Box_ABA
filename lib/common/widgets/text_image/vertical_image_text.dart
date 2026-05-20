import 'package:flutter/material.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/helper_functions.dart';

class ExVerticaImageText extends StatelessWidget {
  const ExVerticaImageText({
    super.key,
    required this.image,
    required this.title,
    this.textColor = ExColors.white,
    this.backgroundColor = ExColors.white,
    this.onTap,
  });

  final String image, title;
  final Color textColor;
  final Color? backgroundColor;
  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: ExSizes.spaceBtwItems),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(ExSizes.sm),
              decoration: BoxDecoration(
                color:
                    backgroundColor ?? (dark ? ExColors.dark : ExColors.dark),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: Image(
                  image: image.startsWith('assets/')
                      ? AssetImage(image) as ImageProvider
                      : NetworkImage(image),
                  fit: BoxFit.cover,
                  color: dark ? ExColors.light : ExColors.dark,
                ),
              ),
            ),
            const SizedBox(height: ExSizes.spaceBtwItems / 2),
            SizedBox(
              width: 55,
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium!.apply(color: ExColors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
