import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../views/aba_payment_view.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AbaPaymentController extends GetxController {
  final amountController = TextEditingController();
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  var isLoading = false.obs;
  var qrString = ''.obs;
  var abapayDeeplink = ''.obs;
  var tranId = ''.obs;
  var reqTime = ''.obs;
  var paymentStatus = 'Initial'.obs; // Initial, Pending, Paid, Failed
  var errorMessage = ''.obs;
  var appStoreUrl = ''.obs;
  var playStoreUrl = ''.obs;

  Timer? _statusTimer;

  // --- NEW SEND MONEY FUNCTIONALITIES ---
  var activeTab = 0.obs; // 0: Receive, 1: Send

  final sendReceiverController = TextEditingController();
  final sendKhqrController = TextEditingController();
  final sendAmountController = TextEditingController();
  final sendRemarkController = TextEditingController();

  var sendCurrency = 'USD'.obs; // USD or KHR
  var sendErrorMessage = ''.obs;
  var sendSuccessMessage = ''.obs;
  var sendIsLoading = false.obs;
  var showSummary = false.obs;

  var detectedMerchantName = ''.obs;
  var detectedMerchantId = ''.obs;

  // --- BACKEND CONNECTION CONFIGURATION ---
  // Set this to your computer's local Wi-Fi IP address (found via `ipconfig` or `ifconfig`)
  // Both your computer running the backend and your real device MUST be connected to the same Wi-Fi network.
  static const String localHostIp = '192.168.51.164';

  // Dynamically determine the backend base URL (handles Emulator, Physical Devices, and Desktop)
  String get baseUrl {
    // If running on Android (Emulator or Physical device), we can use the local host IP.
    // Note: localHostIp (192.168.51.164) works perfectly for both real devices AND emulators!
    if (Platform.isAndroid) {
      return 'http://$localHostIp:3000';
    }
    // Fallback for iOS simulator or other desktop/web platforms
    return 'http://$localHostIp:3000';
  }

  @override
  void onClose() {
    stopPolling();
    amountController.dispose();
    sendReceiverController.dispose();
    sendKhqrController.dispose();
    sendAmountController.dispose();
    sendRemarkController.dispose();
    super.onClose();
  }

  /**
   * Request backend to generate the ABA PayWay KHQR purchase transaction
   */
  Future<void> generateKHQR() async {
    final amountText = amountController.text.trim();
    if (amountText.isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter a payment amount.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    final double? amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter a valid positive number.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      qrString.value = '';
      paymentStatus.value = 'Initial';
      stopPolling();

      final requestData = {
        'amount': amount.toStringAsFixed(2),
        'payment_option': 'abapay_khqr',
        'firstname': 'Client',
        'lastname': 'App',
        'email': 'client.app@example.com',
        'phone': '012345678',
        'items': [
          {
            'name': 'Mobile KHQR Payment',
            'quantity': 1,
            'price': amount.toStringAsFixed(2),
          },
        ],
      };

      // Debug request logging
      print('=== DIO REQUEST ===');
      print('URL: $baseUrl/api/payway/purchase');
      print('Payload: $requestData');

      final response = await dio.post(
        '$baseUrl/api/payway/purchase',
        data: requestData,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      // Debug response logging
      print('=== DIO RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final paywayData = data['paywayResponse'];

        // Extract presence of valid QR data
        final qrStringVal = paywayData?['qrString']?.toString() ?? '';
        final qrImageVal = paywayData?['qrImage']?.toString() ?? '';

        bool hasValidQrData = qrStringVal.isNotEmpty || qrImageVal.isNotEmpty;

        final statusVal = paywayData?['status'];
        bool isStatusSuccess = false;
        if (statusVal is Map) {
          final code = statusVal['code']?.toString();
          isStatusSuccess = code == '0' || code == '00';
        } else {
          final statusStr = statusVal?.toString();
          isStatusSuccess = statusStr == '0' || statusStr == '00';
        }

        if (hasValidQrData || data['success'] == true || isStatusSuccess) {
          qrString.value = qrStringVal.isNotEmpty
              ? qrStringVal
              : (data['abapay_deeplink'] ?? paywayData?['abapay_deeplink'] ?? '');
          abapayDeeplink.value = data['abapay_deeplink'] ?? paywayData?['abapay_deeplink'] ?? '';
          appStoreUrl.value = data['app_store'] ?? paywayData?['app_store'] ?? '';
          playStoreUrl.value = data['play_store'] ?? paywayData?['play_store'] ?? '';
          tranId.value = data['tran_id'] ?? '';
          reqTime.value = data['req_time'] ?? '';
          paymentStatus.value = 'Pending';
          errorMessage.value = ''; // Clean any old error state

          // Instantly launch status polling check
          startPolling();

          // Auto-show beautiful premium Scan & Pay Bottom Sheet / Popup
          showPaymentPopup();

          // Automatically redirect to the ABA Mobile app without requiring a user click!
          launchABAMobile();
        } else {
          // Dynamic backend error parsed cleanly
          errorMessage.value = data['error'] ?? 'ABA PayWay API Error';
          paymentStatus.value = 'Failed';
        }
      } else {
        errorMessage.value = 'Failed to communicate with API server.';
        paymentStatus.value = 'Failed';
      }
    } on DioException catch (e) {
      errorMessage.value = _handleDioError(e);
      paymentStatus.value = 'Failed';
    } catch (e) {
      errorMessage.value =
          'An unexpected connection error occurred. Please check if backend is online.';
      paymentStatus.value = 'Failed';
      print('AbaPayment Generic Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Start status verification polling
   */
  void startPolling() {
    stopPolling();
    _statusTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      checkPaymentStatus();
    });
  }

  /**
   * Stop polling
   */
  void stopPolling() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  /**
   * Verify transaction payment status on the ABA Sandbox via the backend
   */
  Future<void> checkPaymentStatus() async {
    if (tranId.value.isEmpty || reqTime.value.isEmpty) return;

    try {
      final requestData = {'tran_id': tranId.value, 'req_time': reqTime.value};

      // Debug verify request logging
      print('=== DIO STATUS CHECK REQUEST ===');
      print('URL: $baseUrl/api/payway/check-payment');
      print('Payload: $requestData');

      final response = await dio.post(
        '$baseUrl/api/payway/check-payment',
        data: requestData,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      // Debug verify response logging
      print('=== DIO STATUS CHECK RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.data}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final status = response.data['status'];

        if (status?.toString() == '0') {
          // Status 0: Paid successfully!
          paymentStatus.value = 'Paid';
          stopPolling();

          final String paidAmount =
              response.data['amount']?.toString() ?? amountController.text;

          Get.snackbar(
            'Success',
            'Payment received successfully! Thank you!',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.withOpacity(0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );

          // Dismiss bottom sheet or dialog if open
          if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
            Get.back();
          }

          // Route to visual receipt view page
          Get.off(
            () => AbaSuccessReceiptView(
              tranId: tranId.value,
              amount: paidAmount,
              time: reqTime.value,
            ),
          );
        } else if (status?.toString() == '1') {
          // Status 1: Pending (still checking)
          paymentStatus.value = 'Pending';
        } else {
          // Other status: Failed or Cancelled
          paymentStatus.value = 'Failed';
          errorMessage.value =
              response.data['message'] ?? 'Payment failed/cancelled';
          stopPolling();
        }
      }
    } on DioException catch (e) {
      print('Status Check DioException: ${e.message}');
    } catch (e) {
      print('Status Check Error: $e');
    }
  }

  /**
   * Parse EMVCo compliant KHQR strings dynamically to auto-fill receiver info.
   */
  void parseKHQR(String khqr) {
    try {
      sendErrorMessage.value = '';
      sendSuccessMessage.value = '';
      detectedMerchantName.value = '';
      detectedMerchantId.value = '';

      // Basic validation
      if (khqr.length < 10 || !khqr.startsWith('00')) {
        sendErrorMessage.value = 'Invalid KHQR format.';
        return;
      }

      int index = 0;
      while (index < khqr.length - 4) {
        if (index + 4 > khqr.length) break;
        final tag = khqr.substring(index, index + 2);
        final lengthVal = int.tryParse(khqr.substring(index + 2, index + 4));
        if (lengthVal == null) break;

        index += 4;
        if (index + lengthVal > khqr.length) break;
        final value = khqr.substring(index, index + lengthVal);
        index += lengthVal;

        if (tag == '59') {
          // Merchant Name (Tag 59)
          detectedMerchantName.value = value;
          sendReceiverController.text = value;
        } else if (tag == '53') {
          // Currency (Tag 53): 840 = USD, 116 = KHR
          if (value == '840') {
            sendCurrency.value = 'USD';
          } else if (value == '116') {
            sendCurrency.value = 'KHR';
          }
        } else if (tag == '54') {
          // Amount (Tag 54)
          sendAmountController.text = value;
        } else if (tag == '30') {
          // Merchant ID / Account Info (Tag 30)
          detectedMerchantId.value = value;
        }
      }

      if (detectedMerchantName.value.isNotEmpty) {
        sendSuccessMessage.value =
            'Parsed KHQR successfully for "${detectedMerchantName.value}"';
        showSummary.value = true;
      } else {
        // Fallback to paste raw values if EMV tags weren't fully detected
        sendReceiverController.text = 'ABA Merchant';
        detectedMerchantName.value = 'ABA Merchant';
        showSummary.value = true;
      }
    } catch (e) {
      sendErrorMessage.value = 'Failed parsing KHQR: $e';
    }
  }

  /**
   * Securely simulates sending money flow matching exact validation rules.
   */
  Future<void> simulateSendMoney() async {
    final receiver = sendReceiverController.text.trim();
    final amountText = sendAmountController.text.trim();
    final khqr = sendKhqrController.text.trim();

    if (receiver.isEmpty) {
      sendErrorMessage.value = 'Receiver name is required.';
      return;
    }
    if (khqr.isEmpty) {
      sendErrorMessage.value = 'KHQR Code string is required.';
      return;
    }
    if (amountText.isEmpty) {
      sendErrorMessage.value = 'Please enter an amount to send.';
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      sendErrorMessage.value = 'Please enter a valid positive amount.';
      return;
    }

    try {
      sendIsLoading.value = true;
      sendErrorMessage.value = '';
      sendSuccessMessage.value = '';

      // Simulate backend routing and signature checks delay
      await Future.delayed(const Duration(seconds: 2));

      sendSuccessMessage.value =
          'Transaction Succeeded! Sent ${sendCurrency.value == 'USD' ? '\$' : '៛'}${amount.toStringAsFixed(2)} to $receiver successfully.';
      showSummary.value = false;

      // Reset details cleanly
      sendReceiverController.clear();
      sendKhqrController.clear();
      sendAmountController.clear();
      sendRemarkController.clear();
      detectedMerchantName.value = '';
      detectedMerchantId.value = '';
    } catch (e) {
      sendErrorMessage.value = 'Failed to execute transfer: $e';
    } finally {
      sendIsLoading.value = false;
    }
  }

  /**
   * Unified user-friendly error helper mapping Dio exceptions to clear guidelines, hiding technical jargon.
   */
  String _handleDioError(DioException e) {
    print('=== SERVER EXCEPTION LOG ===');
    print('DioException Type: ${e.type}');
    print('DioException Message: ${e.message}');
    if (e.response != null) {
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection and try again.';

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 500) {
          return 'Internal Server Error (500). Please try again or contact support.';
        } else if (statusCode == 404) {
          return 'Payment service endpoint not found (404).';
        }
        return 'Received invalid response from server (Status: $statusCode).';

      case DioExceptionType.connectionError:
        return 'Backend server is currently offline or unreachable. Please verify it is running on your network.';

      default:
        return 'A network error occurred. Please check your connection and try again.';
    }
  }

  /**
   * Launch ABA Mobile Deep Link
   */
  Future<void> launchABAMobile() async {
    try {
      print('=== LAUNCH ABA DEEP LINK ===');
      String deepLink = abapayDeeplink.value;
      if (deepLink.isEmpty && qrString.value.isNotEmpty) {
        // Construct deep link if not present explicitly but qrString exists
        deepLink =
            'abamobilebank://ababank.com?type=payway&qrcode=${Uri.encodeComponent(qrString.value)}';
      }

      if (deepLink.isEmpty) {
        Get.snackbar(
          'Deep Link Error',
          'No payment details or KHQR generated yet.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.9),
          colorText: Colors.white,
        );
        return;
      }

      print('Launching Deep Link URL: $deepLink');
      final Uri uri = Uri.parse(deepLink);

      // Try opening the deep link in external app
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        print('Could not launch deep link natively, redirecting to store...');
        
        // Determine whether to redirect to App Store (iOS) or Play Store (Android)
        String storeUrl = '';
        if (Platform.isAndroid && playStoreUrl.value.isNotEmpty) {
          storeUrl = playStoreUrl.value;
        } else if (Platform.isIOS && appStoreUrl.value.isNotEmpty) {
          storeUrl = appStoreUrl.value;
        }

        if (storeUrl.isNotEmpty) {
          Get.snackbar(
            'ABA App Not Found',
            'ABA Mobile is not installed. Redirecting to download the app...',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue.withOpacity(0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          
          await Future.delayed(const Duration(seconds: 2));
          await launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication);
        } else {
          Get.snackbar(
            'ABA App Not Found',
            'ABA Mobile app is not installed. Please scan the KHQR Code below to pay.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue.withOpacity(0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      }
    } catch (e) {
      print('Deep Link Exception: $e');
      Get.snackbar(
        'Launch Error',
        'Could not open ABA Mobile app. Please scan the KHQR code below.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withOpacity(0.9),
        colorText: Colors.white,
      );
    }
  }

  /**
   * Auto-shows a premium bottom sheet dialog for scan and pay with ABA
   */
  void showPaymentPopup() {
    final context = Get.context;
    if (context == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2732) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pull Handle
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),

              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F4C81),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "KHQR",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Scan & Pay with ABA",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      stopPolling();
                      Get.back();
                    },
                  ),
                ],
              ),
              const Divider(height: 24),

              // Scannable QR Code Card
              Obx(() => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      spreadRadius: 1,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    if (qrString.value.isNotEmpty)
                      QrImageView(
                        data: qrString.value,
                        version: QrVersions.auto,
                        size: 200.0,
                        backgroundColor: Colors.white,
                      )
                    else
                      const SizedBox(
                        height: 200,
                        width: 200,
                        child: Center(
                          child: CircularProgressIndicator(color: Color(0xFF0F4C81)),
                        ),
                      ),
                    const SizedBox(height: 10),
                    const Text(
                      "Scan this KHQR with ABA Mobile",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 24),

              // Pay with App Deep Link Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => launchABAMobile(),
                  icon: const Icon(Icons.open_in_new, color: Colors.white, size: 20),
                  label: const Text(
                    "Pay instantly with ABA App",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F4C81),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 3,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Live Checking Status Row
              Obx(() {
                if (paymentStatus.value == 'Pending') {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Checking payment status...",
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (paymentStatus.value == 'Failed') {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                    ),
                    child: Text(
                      errorMessage.value.isNotEmpty ? errorMessage.value : "Payment failed",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      persistent: false,
    );
  }
}
