import 'package:ex_store/app/modules/authentication/controllers/authentication_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ex_store/app/routes/app_pages.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/image_string.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../../../../utils/validators/validation.dart';

class RegisterView extends GetView<AuthenticationController> {
  RegisterView({super.key});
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
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              /// Logo
              Image(
                height: 100,
                image: AssetImage(
                  dark ? ExImages.darkAppLogo : ExImages.lightAppLogo,
                ),
              ),
              const SizedBox(height: 20),

              /// Title
              Text(
                "Let's create your account.",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: ExSizes.spaceBtwSections),

              /// Form
              _buildRegisterForm(dark, context),
            ],
          ),
        ),
      ),
    );
  }

  Form _buildRegisterForm(bool dark, BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          /// Username
          TextFormField(
            controller: authController.usernameController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your username';
              }
              return null;
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Iconsax.user),
              labelText: "Username",
            ),
          ),
          SizedBox(height: 20),

          /// Email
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
          SizedBox(height: 20),

          /// Password
          Obx(
            () => TextFormField(
              controller: authController.passwordController,
              obscureText: authController.obscurePassword.value,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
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
          SizedBox(height: 20),

          /// Confirm Password
          Obx(
            () => TextFormField(
              controller: authController.confirmPasswordController,
              obscureText: authController.obscurePassword.value,
              validator:
                  (value) => ExValidator.validateConfirmPassword(
                    value,
                    authController.passwordController.text,
                  ),
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.password_check),
                labelText: "Confirm Password",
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
          SizedBox(height: 20),

          /// Sign Up Button
          Obx(
            () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    authController.isLoading.value
                        ? null
                        : () => authController.register(
                          authController.usernameController.text,
                          authController.emailController.text.trim(),
                          authController.passwordController.text,
                          authController.confirmPasswordController.text,
                        ),
                child:
                    authController.isLoading.value
                        ? const CircularProgressIndicator()
                        : const Text("Create Account"),
              ),
            ),
          ),
          const SizedBox(height: ExSizes.spaceBtwItems),

          /// Login Link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: () => Get.toNamed(Routes.LOGIN),
                child: Text(
                  "Login",
                  style: Theme.of(context).textTheme.bodyMedium?.apply(
                    color: dark ? ExColors.white : ExColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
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
                "Or sign up with",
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
          const SizedBox(height: ExSizes.spaceBtwSections),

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
        onPressed: () {},
        icon: Image(
          width: ExSizes.iconMd,
          height: ExSizes.iconMd,
          image: AssetImage(image),
        ),
      ),
    );
  }
}
