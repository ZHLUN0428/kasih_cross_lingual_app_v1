import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void showCustomToast({
  required BuildContext context,
  required String title,
  required String body,
  required ToastificationType type,
  required AlignmentGeometry alignment,
  required Icon icon,
  Color? backgroundColor,
  Duration? duration,
  BorderRadiusGeometry? borderRadius,
  bool showProgressBar = false,
  bool showIcon = true,
  bool dragToClose = true,
  bool closeOnClick = true,
  bool applyBlurEffect = false,
  CloseButtonShowType closeButtonShowType = CloseButtonShowType.always,
  DismissDirection dismissDirection = DismissDirection.horizontal,
}) {
  Toastification().show(
    alignment: alignment,
    autoCloseDuration: duration ?? const Duration(seconds: 2),
    showProgressBar: showProgressBar,
    type: type,
    backgroundColor: backgroundColor ?? Colors.red[400],
    borderRadius: borderRadius ?? BorderRadius.circular(12),
    margin: EdgeInsets.symmetric(
        horizontal: 20, vertical: MediaQuery.of(context).size.height * 0.15),
    padding: const EdgeInsets.all(8),
    description: Text(
      body,
      style: const TextStyle(fontSize: 14),
    ),
    icon: icon,
    showIcon: showIcon,
    closeButtonShowType: closeButtonShowType,
    animationDuration: const Duration(milliseconds: 300),
    dragToClose: dragToClose,
    dismissDirection: dismissDirection,
    closeOnClick: closeOnClick,
    applyBlurEffect: applyBlurEffect,
  );
}
