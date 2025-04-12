import 'package:flutter/cupertino.dart';

import '../../../utils/constants/colors.dart';
import '../shapes/curved_edges_widget.dart';
import 'circularContainer.dart';

class ExPrimaryHeaderContainer extends StatelessWidget {
  const ExPrimaryHeaderContainer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return ExCurvedEdgeWidget(
      child: SizedBox(
        height: 350,
        child: Container(
          color: ExColors.primary,
          child: Stack(
            children: [
              Positioned(
                top: -150,
                right: -250,
                child: ExCircularContainer(
                  backgroundColor: ExColors.textWhite.withOpacity(0.1),
                ),
              ),
              Positioned(
                top: 100,
                right: -300,
                child: ExCircularContainer(
                  backgroundColor: ExColors.textWhite.withOpacity(0.1),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
