import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ex_store/app/modules/home/controllers/category_controller.dart';
import 'package:ex_store/app/modules/home/views/widgets/slideshow.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../common/widgets/container/primary_header_container.dart';
import '../../../../common/widgets/container/rounded_container.dart';
import '../../../../common/widgets/container/search_container.dart';
import '../../../../common/widgets/images/rounded_image.dart';
import '../../../../common/widgets/texts/section_heading.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../../../data/models/product.res.model.dart' as ProductModel;
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);
    final controller = Get.put(HomeController());
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => controller.fetchCategories(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Header with Search and Categories
              ExPrimaryHeaderContainer(
                child: Column(
                  children: [
                    /// AppBar
                    ExAppBar(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Good day for shopping",
                            style: Theme.of(context).textTheme.labelMedium!
                                .apply(color: ExColors.grey),
                          ),
                          Text(
                            "Heng Vibol",
                            style: Theme.of(context).textTheme.headlineSmall!
                                .apply(color: ExColors.white),
                          ),
                        ],
                      ),
                      actions: [
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () => Get.toNamed('/cart'),
                              icon: const Icon(
                                Iconsax.shopping_bag,
                                color: ExColors.white,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: ExColors.warning,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Center(
                                  child: Text(
                                    '3',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelLarge!.apply(
                                      color: ExColors.white,
                                      fontSizeFactor: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: ExSizes.spaceBtwItems),

                    /// Search Bar
                    const ExSearchContainer(text: 'Search in Store'),
                    const SizedBox(height: ExSizes.spaceBtwSections),

                    /// Popular Categories
                    Padding(
                      padding: const EdgeInsets.only(
                        left: ExSizes.defaultSpace,
                      ),
                      child: Column(
                        children: [
                          /// Section Heading
                          ExSectionHeading(
                            title: 'Popular Categories',
                            showActionButton: false,
                            textColor: ExColors.white,
                          ),
                          const SizedBox(height: ExSizes.spaceBtwItems),

                          /// Categories List
                          Obx(() {
                            // Handle loading state
                            if (controller.isLoading.value &&
                                controller.categories.isEmpty) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            // Handle error state (add this if your controller has error state)
                            if (controller.error.value.isNotEmpty) {
                              return Center(
                                child: Text(
                                  controller.error.value,
                                  style: Theme.of(context).textTheme.bodyMedium!
                                      .apply(color: Colors.white),
                                ),
                              );
                            }

                            // Handle empty state
                            if (controller.categories.isEmpty) {
                              return Center(
                                child: Text(
                                  "No Data Found!",
                                  style: Theme.of(context).textTheme.bodyMedium!
                                      .apply(color: Colors.white),
                                ),
                              );
                            }
                            // Main content
                            return SizedBox(
                              height: 80,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: controller.categories.length,
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) {
                                  final category = controller.categories[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0,
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color:
                                                dark
                                                    ? ExColors.dark
                                                    : ExColors.white,
                                            borderRadius: BorderRadius.circular(
                                              100,
                                            ),
                                          ),
                                          child: Center(
                                            child: CachedNetworkImage(
                                              imageUrl: category.image,
                                              fit: BoxFit.cover,
                                              placeholder:
                                                  (context, url) => Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      Icon(Icons.error),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: ExSizes.spaceBtwItems / 2,
                                        ),
                                        SizedBox(
                                          width: 70,
                                          child: Text(
                                            category.name.toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium!
                                                .apply(color: ExColors.white),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: ExSizes.spaceBtwSections),
                  ],
                ),
              ),

              /// Body Content
              Padding(
                padding: const EdgeInsets.all(ExSizes.defaultSpace),
                child: Column(
                  children: [
                    Obx(() {
                      if (controller.isLoading.value &&
                          controller.posters.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (controller.error.value.isNotEmpty) {
                        return Center(
                          child: Text('Error: ${controller.error.value}'),
                        );
                      }

                      if (controller.posters.isEmpty) {
                        return const Center(
                          child: Text('No posters available'),
                        );
                      }
                      return Column(
                        children: [
                          /// Promo Slideshow
                          Column(
                            children: [
                              CarouselSlider(
                                options: CarouselOptions(
                                  viewportFraction: 1,
                                  autoPlay: true,
                                  autoPlayInterval: const Duration(seconds: 3),
                                  onPageChanged:
                                      (index, reason) =>
                                          controller.updatePageIndicator(index),
                                ),
                                items:
                                    controller.posters
                                        .map(
                                          (poster) => Container(
                                            width: double.infinity,
                                            height: 180,
                                            margin: const EdgeInsets.only(
                                              right: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ExColors.light,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              child: CachedNetworkImage(
                                                imageUrl: poster.image,
                                                placeholder:
                                                    (context, url) => Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    ),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        Icon(Icons.error),
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (
                                    int i = 0;
                                    i < controller.posters.length;
                                    i++
                                  )
                                    Container(
                                      width: 20,
                                      height: 5,
                                      margin: const EdgeInsets.only(right: 10),
                                      decoration: BoxDecoration(
                                        color:
                                            controller
                                                        .carouselCurrentIndex
                                                        .value ==
                                                    i
                                                ? ExColors.primary
                                                : ExColors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: ExSizes.spaceBtwSections),

                    /// Popular Products
                    ExSectionHeading(
                      title: 'Popular Products',
                      onPressed: () => Get.toNamed('/products'),
                    ),
                    const SizedBox(height: ExSizes.spaceBtwItems),

                    /// Product Grid
                    Obx(() {
                      if (controller.isLoading.value &&
                          controller.products.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (controller.error.value.isNotEmpty) {
                        return Center(
                          child: Text('Error: ${controller.error.value}'),
                        );
                      }
                      if (controller.products.isEmpty) {
                        return const Center(
                          child: Text('No products available'),
                        );
                      }

                      return GridView.builder(
                        itemCount: controller.products.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: ExSizes.gridViewSpacing,
                              crossAxisSpacing: ExSizes.gridViewSpacing,
                              mainAxisExtent: 288,
                            ),
                        itemBuilder: (context, index) {
                          final product = controller.products[index];
                          return _buildProductCard(product, dark, context);
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(
    ProductModel.Product product,
    bool dark,
    BuildContext context,
  ) {
    // Parse discount to double if it exists and is valid
    final discount =
        product.discount != null && product.discount!.isNotEmpty
            ? double.tryParse(product.discount!)
            : null;

    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ExSizes.productImageRadius),
          color: dark ? ExColors.darkerGrey : ExColors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Product Image with Discount and Favorite
            ExRoundedContainer(
              height: 180,
              padding: const EdgeInsets.all(ExSizes.sm),
              backgroundColor: dark ? ExColors.dark : ExColors.light,
              child: Stack(
                children: [
                  /// Main Product Image
                  Container(
                    height: 180,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: ExColors.light,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CachedNetworkImage(
                        imageUrl: product.mediaUpload ?? '',
                        placeholder:
                            (context, url) =>
                                Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                    ),
                  ),

                  /// Discount Tag - Fixed condition
                  if (discount != null && discount > 0)
                    Positioned(
                      top: 12,
                      child: ExRoundedContainer(
                        radius: ExSizes.sm,
                        backgroundColor: ExColors.secondary.withOpacity(0.8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: ExSizes.sm,
                          vertical: ExSizes.xs,
                        ),
                        child: Text(
                          '${discount.toStringAsFixed(0)}% OFF',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.apply(color: ExColors.black),
                        ),
                      ),
                    ),

                  /// Favorite Button
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color:
                            dark
                                ? ExColors.black.withOpacity(0.8)
                                : ExColors.white.withOpacity(0.9),
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(Iconsax.heart5, size: ExSizes.iconMd),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// ... rest of your product card implementation
          ],
        ),
      ),
    );
  }
}
