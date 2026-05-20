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
import 'package:qr_flutter/qr_flutter.dart';
import '../../aba_payment/controllers/aba_payment_controller.dart';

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
                              onPressed: () => Get.toNamed('/aba-payment'),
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
                                            child: category.image.startsWith('assets/')
                                                ? Image.asset(
                                                    category.image,
                                                    fit: BoxFit.cover,
                                                  )
                                                : CachedNetworkImage(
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
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: poster.image.startsWith('assets/')
                                                        ? Image.asset(
                                                            poster.image,
                                                            fit: BoxFit.cover,
                                                        )
                                                        : CachedNetworkImage(
                                                            imageUrl: poster.image,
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
                                                  Positioned.fill(
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          begin: Alignment.centerLeft,
                                                          end: Alignment.centerRight,
                                                          colors: [
                                                            Colors.black.withOpacity(0.6),
                                                            Colors.transparent,
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    left: 20,
                                                    bottom: 20,
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          poster.title,
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 8),
                                                        if (poster.buttonText != null)
                                                          SizedBox(
                                                            height: 32,
                                                            child: ElevatedButton(
                                                              onPressed: () {
                                                                Get.snackbar(
                                                                  "Purchase Initiated",
                                                                  "Redirecting to ${poster.title} section!",
                                                                  snackPosition: SnackPosition.BOTTOM,
                                                                  backgroundColor: ExColors.primary.withOpacity(0.9),
                                                                  colorText: Colors.white,
                                                                  duration: const Duration(seconds: 2),
                                                                );
                                                                Get.toNamed('/store');
                                                              },
                                                              style: ElevatedButton.styleFrom(
                                                                backgroundColor: ExColors.primary,
                                                                foregroundColor: Colors.white,
                                                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius: BorderRadius.circular(10),
                                                                ),
                                                              ),
                                                              child: Text(
                                                                poster.buttonText!,
                                                                style: const TextStyle(
                                                                  fontWeight: FontWeight.bold,
                                                                  fontSize: 11,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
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
      onTap: () {
        _showPurchaseBottomSheet(context, product, dark);
      },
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
                      child: (product.mediaUpload ?? '').startsWith('assets/')
                          ? Image.asset(
                              product.mediaUpload ?? '',
                              fit: BoxFit.contain,
                            )
                          : CachedNetworkImage(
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
                        icon: const Icon(Iconsax.heart5, size: ExSizes.iconMd, color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ExSizes.spaceBtwItems / 2),

            /// Details (Brand, Name)
            Padding(
              padding: const EdgeInsets.only(left: ExSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge!.apply(fontWeightDelta: 2),
                  ),
                  const SizedBox(height: ExSizes.spaceBtwItems / 4),
                  Row(
                    children: [
                      Text(
                        product.brand?.name ?? 'Generic',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium!.apply(
                          color: dark ? ExColors.white.withOpacity(0.8) : ExColors.dark.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(width: ExSizes.xs),
                      const Icon(
                        Iconsax.verify5,
                        color: ExColors.primary,
                        size: ExSizes.iConXs,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            /// Price and Action Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    '\$${product.price}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge!.apply(fontWeightDelta: 2),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    _showPurchaseBottomSheet(context, product, dark);
                  },
                  child: Container(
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPurchaseBottomSheet(BuildContext context, ProductModel.Product product, bool dark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark ? ExColors.darkerGrey : ExColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      builder: (BuildContext context) {
        int step = 0; // 0: Options, 1: Payment Method, 2: KHQR Code, 3: Success
        int qty = 1;
        String? selectedSize = product.sizes?.split(',').firstOrNull;
        String? selectedColor = product.colors?.split(',').firstOrNull;
        String selectedPaymentMethod = 'ABA KHQR';

        final basePrice = double.tryParse(product.price ?? '0') ?? 0.0;
        final discount = product.discount != null && product.discount!.isNotEmpty
            ? double.tryParse(product.discount!)
            : null;
        final finalUnitPrice = discount != null && discount > 0
            ? basePrice - (basePrice * discount / 100)
            : basePrice;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final double totalPrice = finalUnitPrice * qty;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 15,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle Bar
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (step == 0) ...[
                      // --- STEP 0: SELECTION & DETAILS ---
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Image thumbnail
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: dark ? ExColors.dark : ExColors.light,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: (product.mediaUpload ?? '').startsWith('assets/')
                                  ? Image.asset(product.mediaUpload ?? '', fit: BoxFit.contain)
                                  : CachedNetworkImage(
                                      imageUrl: product.mediaUpload ?? '',
                                      errorWidget: (context, url, error) => const Icon(Icons.error),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Title, Brand & Price
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name ?? '',
                                  style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  product.brand?.name ?? 'Generic',
                                  style: Theme.of(context).textTheme.bodyMedium!.apply(color: Colors.grey),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      '\$${finalUnitPrice.toStringAsFixed(2)}',
                                      style: Theme.of(context).textTheme.titleLarge!.apply(
                                        color: ExColors.primary,
                                        fontWeightDelta: 3,
                                      ),
                                    ),
                                    if (discount != null && discount > 0) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        '\$${basePrice.toStringAsFixed(2)}',
                                        style: Theme.of(context).textTheme.bodyMedium!.apply(
                                          decoration: TextDecoration.lineThrough,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Size Selection
                      if (product.sizes != null && product.sizes!.isNotEmpty) ...[
                        Text(
                          "Select Size / Option",
                          style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          children: product.sizes!.split(',').map((size) {
                            final isSelected = selectedSize == size;
                            return ChoiceChip(
                              label: Text(size),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) setState(() => selectedSize = size);
                              },
                              selectedColor: ExColors.primary,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : (dark ? Colors.white : Colors.black),
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Color Selection
                      if (product.colors != null && product.colors!.isNotEmpty) ...[
                        Text(
                          "Select Color",
                          style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          children: product.colors!.split(',').map((colorName) {
                            final isSelected = selectedColor == colorName;
                            return ChoiceChip(
                              label: Text(colorName),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) setState(() => selectedColor = colorName);
                              },
                              selectedColor: ExColors.primary.withOpacity(0.3),
                              avatar: CircleAvatar(
                                backgroundColor: _getColorFromName(colorName),
                                radius: 10,
                              ),
                              labelStyle: TextStyle(
                                color: dark ? Colors.white : Colors.black,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Quantity Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Quantity",
                            style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: dark ? ExColors.dark : ExColors.light,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Iconsax.minus),
                                  onPressed: () {
                                    if (qty > 1) setState(() => qty--);
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Text(
                                    '$qty',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Iconsax.add),
                                  onPressed: () {
                                    setState(() => qty++);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // Order Summary and Proceed
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Total Price", style: TextStyle(color: Colors.grey)),
                              Text(
                                '\$${totalPrice.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleLarge!.apply(
                                  color: ExColors.primary,
                                  fontWeightDelta: 3,
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() => step = 1);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ExColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text(
                                  "Proceed to Payment",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (step == 1) ...[
                      // --- STEP 1: PAYMENT METHOD ---
                      Text(
                        "Payment Method",
                        style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Please choose how you would like to complete your order.",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),

                      // Payment options list
                      _buildPaymentOptionTile(
                        title: 'ABA Pay / KHQR',
                        subtitle: 'Pay instantly using ABA Mobile App',
                        icon: Iconsax.card5,
                        isSelected: selectedPaymentMethod == 'ABA KHQR',
                        dark: dark,
                        onTap: () => setState(() => selectedPaymentMethod = 'ABA KHQR'),
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentOptionTile(
                        title: 'Cash on Delivery (COD)',
                        subtitle: 'Pay with cash upon package receipt',
                        icon: Iconsax.truck_fast,
                        isSelected: selectedPaymentMethod == 'COD',
                        dark: dark,
                        onTap: () => setState(() => selectedPaymentMethod = 'COD'),
                      ),
                      const SizedBox(height: 30),

                      // Bottom action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => step = 0),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text("Back"),
                            ),
                          ),
                           const SizedBox(width: 12),
                           Expanded(
                             child: ElevatedButton(
                               onPressed: () {
                                 if (selectedPaymentMethod == 'ABA KHQR') {
                                   final payController = Get.put(AbaPaymentController());
                                   payController.amountController.text = totalPrice.toStringAsFixed(2);
                                   payController.generateKHQR();
                                   setState(() => step = 2);
                                 } else {
                                   setState(() => step = 3);
                                 }
                               },
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: ExColors.primary,
                                 foregroundColor: Colors.white,
                                 padding: const EdgeInsets.symmetric(vertical: 16),
                                 shape: RoundedRectangleBorder(
                                   borderRadius: BorderRadius.circular(15),
                                 ),
                               ),
                               child: const Text(
                                 "Continue",
                                 style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ] else if (step == 2) ...[
                      // --- STEP 2: REAL DYNAMIC ABA KHQR FROM BACKEND ---
                      (() {
                        final payController = Get.put(AbaPaymentController());
                        return Obx(() {
                          // Automatic status transition listener
                          if (payController.paymentStatus.value == 'Paid') {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              setState(() {
                                step = 3;
                              });
                            });
                          }

                          if (payController.isLoading.value) {
                            return Center(
                              child: Column(
                                children: [
                                  const SizedBox(height: 30),
                                  const CircularProgressIndicator(color: ExColors.primary),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Requesting secure KHQR from PayWay Sandbox...',
                                    style: TextStyle(color: dark ? Colors.white70 : Colors.black54),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            );
                          }

                          if (payController.errorMessage.value.isNotEmpty) {
                            return Center(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(Iconsax.info_circle5, color: Colors.red, size: 40),
                                    const SizedBox(height: 12),
                                    Text(
                                      payController.errorMessage.value,
                                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () => payController.generateKHQR(),
                                      child: const Text('Try Again'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Center(
                            child: Column(
                              children: [
                                Text(
                                  "Scan to Pay with ABA",
                                  style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Total Due: \$${totalPrice.toStringAsFixed(2)}",
                                  style: TextStyle(color: ExColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 20),

                                // Real QR Box
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(25),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 20,
                                        offset: const Offset(0, 5),
                                      )
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F4C81),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          "KHQR • ABA PAY",
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      if (payController.qrString.value.isNotEmpty)
                                        QrImageView(
                                          data: payController.qrString.value,
                                          version: QrVersions.auto,
                                          size: 180.0,
                                        )
                                      else
                                        Container(
                                          width: 180,
                                          height: 180,
                                          color: Colors.grey.shade100,
                                          child: const Center(child: Text("Generating QR...")),
                                        ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        "Scan with ABA Mobile app",
                                        style: TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Polling active signal
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Checking payment status in real-time...',
                                      style: TextStyle(color: Colors.orange.shade700, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Bottom actions
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          payController.stopPolling();
                                          setState(() => step = 1);
                                        },
                                        child: const Text("Cancel"),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: null, // Disabled manual confirmation for KHQR payments!
                                        style: ElevatedButton.styleFrom(
                                          disabledBackgroundColor: Colors.grey.shade200,
                                          disabledForegroundColor: Colors.grey.shade500,
                                        ),
                                        child: const Text(
                                          "Verifying...",
                                          style: TextStyle(fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        });
                      })(),
                    ] else if (step == 3) ...[
                      // --- STEP 3: SUCCESS CELEBRATION! ---
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            // Confetti animated success circle
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Iconsax.tick_circle5,
                                color: Colors.green,
                                size: 60,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              "Order Placed Successfully!",
                              style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 3),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Your order EX-${10000 + (product.id ?? 1) * 98 + qty} has been confirmed.",
                              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: dark ? ExColors.dark : ExColors.light,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                children: [
                                  _buildReceiptRow("Product", product.name ?? '', dark: dark),
                                  _buildReceiptRow("Option / Size", selectedSize ?? 'Default', dark: dark),
                                  _buildReceiptRow("Color", selectedColor ?? 'Default', dark: dark),
                                  _buildReceiptRow("Quantity", "$qty", dark: dark),
                                  const Divider(),
                                  _buildReceiptRow(
                                    "Total Paid",
                                    "\$${totalPrice.toStringAsFixed(2)}",
                                    isBold: true,
                                    color: ExColors.primary,
                                    dark: dark,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close sheet
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ExColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text(
                                  "Continue Shopping",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getColorFromName(String name) {
    switch (name.toLowerCase().trim()) {
      case 'red': return Colors.red;
      case 'blue': return Colors.blue;
      case 'black': return Colors.black;
      case 'titanium': return Colors.blueGrey.shade300;
      case 'yellow': return Colors.amber;
      case 'gray': return Colors.grey;
      case 'violet': return Colors.purple;
      default: return Colors.blueGrey;
    }
  }

  Widget _buildPaymentOptionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required bool dark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? ExColors.primary.withOpacity(0.08)
              : (dark ? ExColors.dark : ExColors.light),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? ExColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? ExColors.primary : Colors.grey,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Iconsax.tick_circle5,
                color: ExColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, Color? color, required bool dark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color ?? (dark ? Colors.white : Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
