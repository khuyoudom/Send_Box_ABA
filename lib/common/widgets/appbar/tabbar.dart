import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/device/device_utility.dart';
import '../../../utils/helpers/helper_functions.dart';

class ExTabBar extends StatelessWidget implements PreferredSizeWidget {
  const ExTabBar({super.key, required this.tabs});

  final List<Widget> tabs;

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);
    return Material(
      child: TabBar(
        tabs: tabs,
        padding: EdgeInsets.only(left: 0),
        isScrollable: true,
        indicatorColor: ExColors.primary,
        unselectedLabelColor: ExColors.darkGrey,
        labelColor: dark ? ExColors.white : ExColors.primary,
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(ExDeviceUtils.getAppBarHeight());
}
