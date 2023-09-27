import 'package:flutter/material.dart';

class CustomColorScheme {
  Color primaryColor;
  Color secondaryColor;
  Color backgroundColor;
  Color textColor;
  // 添加其他所需的颜色

  CustomColorScheme({
    required this.primaryColor,
    required this.secondaryColor,
    required this.textColor,
    required this.backgroundColor,
    // 添加其他颜色的构造参数
  });

  // 创建一个静态方法来返回自定义的ColorScheme
  ColorScheme get colorScheme {
    return ColorScheme(
      primary: primaryColor,
      secondary: secondaryColor,
      // 添加其他颜色属性
      // 例如，primaryVariant、secondaryVariant、background、surface、error等
      onPrimary: textColor,
      onSecondary: textColor,
      onBackground: textColor,
      onSurface: textColor,
      onError: textColor,
      error: textColor,
      background: textColor,
      surface: textColor,
      brightness: Brightness.light, // 或者 Brightness.dark，根据需要设置
    );
  }
}
