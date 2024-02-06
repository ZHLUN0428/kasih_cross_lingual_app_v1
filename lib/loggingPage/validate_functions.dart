import 'package:easy_localization/easy_localization.dart';

bool isValidPhoneNumber(String input) {
  RegExp phoneRegex = RegExp(r'(?:0|886-?)9\d{2}-?\d{6}');
  return phoneRegex.hasMatch(input);
}

String? validateEmail(String? value) {
  if (isValidPhoneNumber(value!)) {
    return "";
  }
  const pattern = r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
      r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
      r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
      r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
      r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
      r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
      r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';

  final regex = RegExp(pattern);
  // final phoneRegex = RegExp(phonePattern);

  // if (value!.isEmpty) {
  //   return 'LOGIN_EMAIL_PHONE_REQUIRED_NOTICE'.tr();
  // }
  //
  // if (!regex.hasMatch(value) && !phoneRegex.hasMatch(value)) {
  //   return 'LOGIN_INVALID_EMAIL_PHONE_NOTICE'.tr();
  // }
  //
  // return null;

  return value!.isNotEmpty && !regex.hasMatch(value)
      ? 'LOGIN_INVALID_EMAIL_NOTICE'.tr()
      : null;
}
