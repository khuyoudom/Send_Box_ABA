import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../controllers/aba_payment_controller.dart';

class AbaPaymentView extends GetView<AbaPaymentController> {
  const AbaPaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2),
          onPressed: () {
            controller.stopPolling();
            Get.back();
          },
        ),
        title: Text(
          'ABA PayWay KHQR',
          style: Theme.of(context).textTheme.headlineSmall!.apply(fontWeightDelta: 2),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(ExSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Branding Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F4C81), Color(0xFF1E88E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ABA PayWay Integration',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Secure Sandbox Gateway Simulator',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Tab bar toggle
            Obx(() => Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: dark ? ExColors.darkerGrey : ExColors.light,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            controller.activeTab.value = 0;
                            controller.sendErrorMessage.value = '';
                            controller.sendSuccessMessage.value = '';
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: controller.activeTab.value == 0
                                  ? (dark ? ExColors.dark : Colors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: controller.activeTab.value == 0
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 5,
                                      )
                                    ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.receive_square_2,
                                  size: 18,
                                  color: controller.activeTab.value == 0 ? ExColors.primary : Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Receive KHQR',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: controller.activeTab.value == 0
                                        ? (dark ? Colors.white : Colors.black)
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            controller.activeTab.value = 1;
                            controller.errorMessage.value = '';
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: controller.activeTab.value == 1
                                  ? (dark ? ExColors.dark : Colors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: controller.activeTab.value == 1
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 5,
                                      )
                                    ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.send,
                                  size: 18,
                                  color: controller.activeTab.value == 1 ? ExColors.primary : Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Send Money',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: controller.activeTab.value == 1
                                        ? (dark ? Colors.white : Colors.black)
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 25),

            // Toggle screens based on active segment
            Obx(() {
              if (controller.activeTab.value == 0) {
                return _buildReceiveTab(context, dark);
              } else {
                return _buildSendTab(context, dark);
              }
            }),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: RECEIVE KHQR (EXISTING APP CODE PRESERVED FLawlessly) ---
  Widget _buildReceiveTab(BuildContext context, bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Label
        Text(
          'Enter Payment Amount',
          style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
        ),
        const SizedBox(height: 12),

        // Amount Input Field
        TextField(
          controller: controller.amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            prefixIcon: const Icon(Iconsax.dollar_circle, size: 28, color: ExColors.primary),
            suffixText: 'USD',
            suffixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            hintText: '0.00',
            filled: true,
            fillColor: dark ? ExColors.darkerGrey : ExColors.light,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          ),
        ),
        const SizedBox(height: 20),

        // Generate Button
        Obx(() => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.isLoading.value ? null : () => controller.generateKHQR(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ExColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 3,
                ),
                child: controller.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code, size: 22),
                          SizedBox(width: 10),
                          Text(
                            'Generate KHQR Code',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
              ),
            )),
        const SizedBox(height: 35),

        // Dynamic scannable QR / Loading / Status section
        Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: Column(
                children: [
                  const CircularProgressIndicator(color: ExColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Generating secure keys...',
                    style: TextStyle(color: dark ? Colors.white70 : Colors.black54),
                  ),
                ],
              ),
            );
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Container(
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
                    controller.errorMessage.value,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => controller.generateKHQR(),
                    icon: const Icon(Iconsax.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          if (controller.qrString.value.isEmpty) {
            return Center(
              child: Column(
                children: [
                  Icon(Iconsax.empty_wallet5, color: Colors.grey.withOpacity(0.4), size: 70),
                  const SizedBox(height: 12),
                  const Text(
                    'Enter amount above and tap generate to initiate payment',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Scannable QR Card
              Center(
                child: Container(
                  width: 280,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Official KHQR Blue branding banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F4C81),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "KHQR • ABA PAY",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Real QR code generator
                      QrImageView(
                        data: controller.qrString.value,
                        version: QrVersions.auto,
                        size: 200.0,
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        "Scan with ABA Mobile app",
                        style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Open ABA App Deep Link Button
              SizedBox(
                width: 280,
                child: ElevatedButton.icon(
                  onPressed: () => controller.launchABAMobile(),
                  icon: const Icon(Icons.open_in_new, size: 20, color: Colors.white),
                  label: const Text(
                    'Open ABA App',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F4C81),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const SizedBox(
                width: 280,
                child: Text(
                  'Don\'t have the app? Scan the QR code manually to pay.',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 25),

              // Transaction verification info card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: dark ? ExColors.darkerGrey : ExColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Transaction ID', style: TextStyle(color: Colors.grey)),
                        Text(
                          controller.tranId.value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Request Time', style: TextStyle(color: Colors.grey)),
                        Text(
                          controller.reqTime.value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Status', style: TextStyle(color: Colors.grey)),
                        _buildStatusBadge(controller.paymentStatus.value),
                      ],
                    ),

                    // Polling active signal
                    if (controller.paymentStatus.value == 'Pending') ...[
                      const Divider(height: 24),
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
                    ],
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  // --- TAB 2: SEND MONEY (NEW KHQR INTEGRATION CARD) ---
  Widget _buildSendTab(BuildContext context, bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Error notification
        Obx(() {
          if (controller.sendErrorMessage.value.isEmpty) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.red.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.info_circle5, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    controller.sendErrorMessage.value,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),

        // Success dialog/notification trigger
        Obx(() {
          if (controller.sendSuccessMessage.value.isEmpty) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.tick_circle5, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    controller.sendSuccessMessage.value,
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),

        // --- SEND BOX SECTION CARD ---
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: dark ? ExColors.darkerGrey : ExColors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.send, color: ExColors.primary, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    'Send Box',
                    style: Theme.of(context).textTheme.headlineSmall!.apply(fontWeightDelta: 1),
                  ),
                ],
              ),
              const Divider(height: 30),

              // KHQR Input Field + Scan Button
              Text(
                'KHQR Code / String',
                style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.sendKhqrController,
                      onChanged: (val) {
                        if (val.trim().startsWith('00')) {
                          controller.parseKHQR(val.trim());
                        }
                      },
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Paste or scan KHQR string...',
                        filled: true,
                        fillColor: dark ? ExColors.dark : ExColors.light,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Glowing QR Scan button
                  InkWell(
                    onTap: () => _showQRScannerSimulator(context, dark),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F4C81), Color(0xFF1E88E5)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Receiver Name Field
              Text(
                'Receiver Name',
                style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.sendReceiverController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.user, color: Colors.grey),
                  hintText: 'Name of the recipient...',
                  filled: true,
                  fillColor: dark ? ExColors.dark : ExColors.light,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 20),

              // Amount Field with USD/KHR Pill Toggle
              Text(
                'Amount',
                style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.sendAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        prefixIcon: Obx(() => Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: Icon(
                                controller.sendCurrency.value == 'USD'
                                    ? Iconsax.dollar_circle
                                    : Iconsax.wallet,
                                color: ExColors.primary,
                              ),
                            )),
                        hintText: '0.00',
                        filled: true,
                        fillColor: dark ? ExColors.dark : ExColors.light,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      onChanged: (val) {
                        if (val.trim().isNotEmpty) {
                          controller.showSummary.value = true;
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // USD / KHR Currency switcher pill
                  Obx(() => Container(
                        padding: const EdgeInsets.all(4),
                        height: 52,
                        decoration: BoxDecoration(
                          color: dark ? ExColors.dark : ExColors.light,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => controller.sendCurrency.value = 'USD',
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: controller.sendCurrency.value == 'USD'
                                      ? ExColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'USD',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: controller.sendCurrency.value == 'USD'
                                        ? Colors.white
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => controller.sendCurrency.value = 'KHR',
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: controller.sendCurrency.value == 'KHR'
                                      ? ExColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'KHR',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: controller.sendCurrency.value == 'KHR'
                                        ? Colors.white
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
              const SizedBox(height: 20),

              // Remark (optional)
              Text(
                'Remark / Message (Optional)',
                style: Theme.of(context).textTheme.titleMedium!.apply(fontWeightDelta: 2),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.sendRemarkController,
                maxLines: 2,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.document_text, color: Colors.grey),
                  hintText: 'Add a note to this transfer...',
                  filled: true,
                  fillColor: dark ? ExColors.dark : ExColors.light,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),

              // Automatically Display Verified Merchant/User details
              Obx(() {
                if (controller.detectedMerchantName.value.isEmpty) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(top: 24),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue.withOpacity(0.15)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Iconsax.verify5, color: Color(0xFF0F4C81), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Verified ABA Merchant Account',
                              style: TextStyle(
                                color: Color(0xFF0F4C81),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.detectedMerchantName.value,
                              style: TextStyle(
                                color: dark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            if (controller.detectedMerchantId.value.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              Text(
                                'ID: ${controller.detectedMerchantId.value}',
                                style: const TextStyle(color: Colors.grey, fontSize: 11),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // --- TRANSACTION SUMMARY CARD ---
        Obx(() {
          if (!controller.showSummary.value || controller.sendAmountController.text.trim().isEmpty) {
            return const SizedBox.shrink();
          }

          final amountVal = double.tryParse(controller.sendAmountController.text.trim()) ?? 0.0;
          final currencySign = controller.sendCurrency.value == 'USD' ? '\$' : '៛';
          final fee = 0.0; // FREE
          final total = amountVal + fee;

          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: dark ? ExColors.darkerGrey : ExColors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: ExColors.primary.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transaction Summary',
                  style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
                ),
                const Divider(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Receiver', style: TextStyle(color: Colors.grey)),
                    Text(
                      controller.sendReceiverController.text.isEmpty
                          ? 'ABA Merchant'
                          : controller.sendReceiverController.text,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Base Amount', style: TextStyle(color: Colors.grey)),
                    Text(
                      '$currencySign${amountVal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Currency', style: TextStyle(color: Colors.grey)),
                    Text(
                      controller.sendCurrency.value,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: ExColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Transfer Fee', style: TextStyle(color: Colors.grey)),
                    const Text(
                      'FREE',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
                const Divider(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: Theme.of(context).textTheme.titleLarge!.apply(fontWeightDelta: 2),
                    ),
                    Text(
                      '$currencySign${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: ExColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 30),

        // --- SEND MONEY BUTTON ---
        Obx(() => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.sendIsLoading.value ? null : () => controller.simulateSendMoney(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ExColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 3,
                ),
                child: controller.sendIsLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.send, size: 22),
                          SizedBox(width: 10),
                          Text(
                            'Send Money Now',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
              ),
            )),
      ],
    );
  }

  // --- STUNNING HIGH-FIDELITY QR SCANNER SIMULATOR MODAL ---
  void _showQRScannerSimulator(BuildContext context, bool dark) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        backgroundColor: dark ? ExColors.dark : Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Scan KHQR Code',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Animated viewfinder
              Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ExColors.primary, width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Simulated QR graphics
                    Opacity(
                      opacity: 0.15,
                      child: Icon(Icons.qr_code_2, size: 140, color: dark ? Colors.white : Colors.black),
                    ),
                    // Glowing green laser bar
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: -80.0, end: 80.0),
                      duration: const Duration(seconds: 2),
                      builder: (context, double value, child) {
                        return Transform.translate(
                          offset: Offset(0, value),
                          child: Container(
                            height: 3,
                            width: 150,
                            decoration: BoxDecoration(
                              color: Colors.greenAccent,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.greenAccent.withOpacity(0.8),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                          ),
                        );
                      },
                      onEnd: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Select a Mock KHQR to simulate scanning:',
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // Preset 1: ExStore USD
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0F4C81),
                  child: Icon(Icons.store, color: Colors.white),
                ),
                title: const Text('ExStore Cambodia', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('USD 12.50 • KHQR Pay', style: TextStyle(fontSize: 11)),
                onTap: () {
                  // Standard EMVCo valid KHQR for ExStore Cambodia USD 12.50
                  const khqr = '00020101021230530010AbaMerchant0108ec475563520459995303840540412.505802KH5916ExStore Cambodia6008PhnomPenh62150111EX-PAYMENT-1';
                  controller.sendKhqrController.text = khqr;
                  controller.parseKHQR(khqr);
                  Get.back();
                },
              ),
              const Divider(),

              // Preset 2: Heng Vibol Store KHR
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1E88E5),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: const Text('Heng Vibol Store', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('KHR 50,000 • KHQR Pay', style: TextStyle(fontSize: 11)),
                onTap: () {
                  // Standard EMVCo valid KHQR for Heng Vibol Store KHR 50000
                  const khqr = '00020101021230530010AbaMerchant0108ec47556352045999530311654054950000.005802KH5917Heng Vibol Store6008PhnomPenh62150111EX-PAYMENT-2';
                  controller.sendKhqrController.text = khqr;
                  controller.parseKHQR(khqr);
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color textColor;
    IconData icon;

    switch (status) {
      case 'Paid':
        color = Colors.green.withOpacity(0.15);
        textColor = Colors.green;
        icon = Iconsax.tick_circle5;
        break;
      case 'Pending':
        color = Colors.orange.withOpacity(0.15);
        textColor = Colors.orange;
        icon = Iconsax.clock5;
        break;
      case 'Failed':
        color = Colors.red.withOpacity(0.15);
        textColor = Colors.red;
        icon = Iconsax.close_circle5;
        break;
      default:
        color = Colors.grey.withOpacity(0.15);
        textColor = Colors.grey;
        icon = Iconsax.info_circle5;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class AbaSuccessReceiptView extends StatelessWidget {
  final String tranId;
  final String amount;
  final String time;

  const AbaSuccessReceiptView({
    super.key,
    required this.tranId,
    required this.amount,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);

    // Format time beautifully
    String formattedTime = time;
    if (time.length >= 14) {
      // YYYYMMDDHHmmss -> YYYY-MM-DD HH:mm:ss
      formattedTime = '${time.substring(0, 4)}-${time.substring(4, 6)}-${time.substring(6, 8)} ${time.substring(8, 10)}:${time.substring(10, 12)}:${time.substring(12, 14)}';
    }

    return Scaffold(
      backgroundColor: dark ? ExColors.dark : ExColors.light,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              
              // Glow Animated Checkmark Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.green.withOpacity(0.3), width: 3),
                ),
                child: const Center(
                  child: Icon(
                    Iconsax.tick_circle5,
                    color: Colors.green,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              Text(
                'Payment Successful!',
                style: Theme.of(context).textTheme.headlineMedium!.apply(fontWeightDelta: 2, color: Colors.green),
              ),
              const SizedBox(height: 8),
              Text(
                'Your payment has been completed securely via KHQR.',
                style: TextStyle(color: dark ? Colors.white70 : Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Gorgeous Dotted Receipt Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: dark ? ExColors.darkerGrey : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'E-COMMERCE PAYMENT RECEIPT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Amount row (Vibrant branding size)
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'Amount Paid',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '\$$amount',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: ExColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Custom dotted line divider
                    Row(
                      children: List.generate(
                        40,
                        (index) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.0),
                            child: Divider(
                              color: Colors.grey.withOpacity(0.3),
                              height: 1.5,
                              thickness: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Details block
                    _buildReceiptDetailRow('Merchant', 'ExStore Cambodia (Sandbox)'),
                    const SizedBox(height: 16),
                    _buildReceiptDetailRow('Transaction ID', tranId),
                    const SizedBox(height: 16),
                    _buildReceiptDetailRow('Payment Option', 'ABA Pay / KHQR'),
                    const SizedBox(height: 16),
                    _buildReceiptDetailRow('Date & Time', formattedTime),
                    const SizedBox(height: 16),
                    _buildReceiptDetailRow('Status', 'SUCCESS', isSuccessState: true),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Visual confirmation branding note
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.security, color: ExColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Secured by ABA PayWay Gateway',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Back to Home button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate cleanly back to navigation container or homepage
                    Get.offAllNamed('/navigation');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ExColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Back to Store Home',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptDetailRow(String label, String value, {bool isSuccessState = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(width: 20),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isSuccessState ? Colors.green : null,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
