import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/device/device_utility.dart';
import '../../../utils/helpers/helper_functions.dart';

class ExSearchContainer extends StatelessWidget {
  const ExSearchContainer({
    super.key,
    required this.text,
    this.icon = Iconsax.search_normal,
    this.showBackground = true,
    this.showBorder = true,
  });
  final String text;
  final IconData? icon;
  final bool showBackground, showBorder;
  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: ExDeviceUtils.getScreenWidth(),
        padding: const EdgeInsets.all(ExSizes.md),
        decoration: BoxDecoration(
          color:
              showBackground
                  ? dark
                      ? ExColors.dark
                      : ExColors.light
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(ExSizes.cardRadiusLg),
          border: showBorder ? Border.all(color: ExColors.grey) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: ExColors.darkGrey),
            const SizedBox(width: 12),
            Text(text, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
