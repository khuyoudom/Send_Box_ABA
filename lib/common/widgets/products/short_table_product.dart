import 'package:ex_store/common/widgets/products/product_card_vertical.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constants/sizes.dart';

class ShortTableProduct extends StatelessWidget {
  const ShortTableProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField(
          decoration: InputDecoration(prefixIcon: Icon(Iconsax.sort)),
          onChanged: (value) {},
          items:
              [
                    'Name',
                    'Higher Price',
                    'Lower Price',
                    'Sale',
                    'Newest',
                    'Popularity',
                  ]
                  .map(
                    (option) =>
                        DropdownMenuItem(child: Text(option), value: option),
                  )
                  .toList(),
        ),
        SizedBox(height: ExSizes.spaceBtwItems),
        GridView.builder(
          itemCount: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: ExSizes.gridViewSpacing,
            crossAxisSpacing: ExSizes.gridViewSpacing,
            mainAxisExtent: 288,
          ),
          itemBuilder: (context, index) => ExProductCardVertical(),
        ),
      ],
    );
  }
}
