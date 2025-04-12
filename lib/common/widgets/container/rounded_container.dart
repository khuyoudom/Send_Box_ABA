import 'package:flutter/cupertino.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';

class ExRoundedContainer extends StatelessWidget {
  const ExRoundedContainer({
    super.key,
    this.width,
    this.height,
    this.radius = ExSizes.cardRadiusLg,
    this.padding,
    this.child,
    this.backgroundColor = ExColors.white,
    this.showBorder = false,
    this.borderColor = ExColors.borderPrimary,
    this.margin,
  });

  final double? width;
  final double? height;
  final double radius;
  final bool showBorder;
  final Color borderColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Widget? child;
  final Color backgroundColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: backgroundColor,
        border: showBorder ? Border.all(color: borderColor) : null,
      ),
      child: child,
    );
  }
}
