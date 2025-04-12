import 'package:ex_store/app/modules/authentication/controllers/authentication_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/image_string.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';

class LoginView extends GetView<AuthenticationController> {
  LoginView({super.key});
  final AuthenticationController authController =
      Get.find<AuthenticationController>();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final dark = ExHelperFunctions.isDarkMode(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(ExSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Logo, Title & Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image(
                    height: 100,
                    image: AssetImage(
                      dark ? ExImages.darkAppLogo : ExImages.lightAppLogo,
                    ),
                  ),
                  const SizedBox(height: ExSizes.spaceBtwItems),
                  Text(
                    "Welcome back,",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    "Discover Limitless Choices and Unmatched Convenience.",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: ExSizes.spaceBtwSections),

              /// Form
              _buildLoginForm(authController, dark, context),
            ],
          ),
        ),
      ),
    );
  }

  Form _buildLoginForm(
    AuthenticationController authController,
    bool dark,
    BuildContext context,
  ) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          /// Email Field
          TextFormField(
            controller: authController.emailController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!GetUtils.isEmail(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Iconsax.direct),
              labelText: "Email",
            ),
          ),
          const SizedBox(height: 20),

          /// Password Field
          Obx(
            () => TextFormField(
              controller: authController.passwordController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              obscureText: authController.obscurePassword.value,
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.password_check),
                labelText: "Password",
                suffixIcon: IconButton(
                  onPressed: () => authController.togglePasswordVisibility(),
                  icon: Icon(
                    authController.obscurePassword.value
                        ? Iconsax.eye_slash
                        : Iconsax.eye,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ExSizes.spaceBtwItems / 2),

          /// Remember Me & Forgot Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Remember Me
              Row(
                children: [
                  Obx(
                    () => Checkbox(
                      value: authController.rememberMe.value,
                      onChanged:
                          (value) => authController.toggleRememberMe(value),
                    ),
                  ),
                  const Text("Remember me"),
                ],
              ),

              /// Forgot Password
              TextButton(
                // onPressed: () => controller.goToForgotPassword(),
                onPressed: () {},
                child: const Text("Forgot Password?"),
              ),
            ],
          ),
          const SizedBox(height: ExSizes.spaceBtwSections),

          /// Sign In Button
          Obx(
            () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    authController.isLoading.value
                        ? null
                        : () => authController.login(
                          authController.emailController.text.trim(),
                          authController.passwordController.text,
                        ),
                child:
                    authController.isLoading.value
                        ? const CircularProgressIndicator(
                          color: ExColors.primary,
                        )
                        : const Text("Sign In"),
              ),
            ),
          ),
          const SizedBox(height: ExSizes.spaceBtwItems),

          /// Create Account Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => authController.goToRegister(),
              child: const Text("Create Account"),
            ),
          ),
          const SizedBox(height: ExSizes.spaceBtwSections),

          /// Divider
          Row(
            children: [
              Flexible(
                child: Divider(
                  color: dark ? ExColors.darkGrey : ExColors.grey,
                  thickness: 0.5,
                  indent: 60,
                  endIndent: 5,
                ),
              ),
              Text(
                "Or sign in with",
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Flexible(
                child: Divider(
                  color: dark ? ExColors.darkGrey : ExColors.grey,
                  thickness: 0.5,
                  indent: 5,
                  endIndent: 60,
                ),
              ),
            ],
          ),
          const SizedBox(height: ExSizes.spaceBtwItems),

          /// Social Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialButton(ExImages.google),
              const SizedBox(width: ExSizes.spaceBtwItems),
              _buildSocialButton(ExImages.facebook),
            ],
          ),
        ],
      ),
    );
  }

  Container _buildSocialButton(String image) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: ExColors.grey),
        borderRadius: BorderRadius.circular(100),
      ),
      child: IconButton(
        onPressed: () {}, // Add your social login functionality
        icon: Image(
          width: ExSizes.iconMd,
          height: ExSizes.iconMd,
          image: AssetImage(image),
        ),
      ),
    );
  }
}
