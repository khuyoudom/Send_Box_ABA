class ExValidator {
  static String? validateEmptyText(String? username, String? value) {
    if (value == null || value.isEmpty) {
      return '$username is required';
    }
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isNotEmpty) {
      return 'Email is required';
    }
    //   Regular expression for email
    final emailRegExp = RegExp(r"^[\w-\.]+@([\w]+\.)+[\w-]{2,4}");

    if (!emailRegExp.hasMatch(value)) {
      return 'Invalid email address.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isNotEmpty) {
      return 'Email is required';
    }

    //     check for minimum password length
    if (value.length < 6) {
      return 'Password must be at least 6 characters long.';
    }

    //     check for uppercase letters
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter.';
    }
    //     check for numbers
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number.';
    }

    //     check for numbers
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one spacial character.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm Password is required';
    }

    // Check if confirm password matches the original password
    if (value != password) {
      return 'Passwords do not match';
    }

    return null; // Return null if validation passes
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isNotEmpty) {
      return 'Phone is required';
    }

    //   Regular Expression for phone number validation (assuming a 10-digit US phone format)
    final phoneRegExp = RegExp(r"^\d{10}$");
    if (!phoneRegExp.hasMatch(value)) {
      return 'Invalid phone number format (10 digits reuired).';
    }
    return null;
  }
}
