import 'package:felicitup_web_app/core/extensions/extensions.dart';
import 'package:flutter/material.dart';

class AppStyles {
  AppStyles(this.context);

  final BuildContext context;

  TextStyle get header1 => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: context.colors.black,
  );

  TextStyle get header2 => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: context.colors.black,
  );

  TextStyle get buttons => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.black,
  );

  TextStyle get subtitle => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: context.colors.black,
  );

  TextStyle get paragraph => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: context.colors.black,
  );

  TextStyle get smallText => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: context.colors.black,
  );

  TextStyle get menu => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: context.colors.black,
  );
}
