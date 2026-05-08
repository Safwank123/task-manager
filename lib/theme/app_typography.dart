import 'package:flutter/material.dart';

abstract class AppTypography {
  
  static const double _baseWidth = 360.0;


  static double get _screenWidth {
    final double devicePixelRatio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    final Size physicalSize = WidgetsBinding.instance.platformDispatcher.views.first.physicalSize;
    return physicalSize.width / devicePixelRatio;
  }

 
  static double _responsiveSize(double baseSize) {
    final double scaleFactor = _screenWidth / _baseWidth;
    final double constrainedScale = scaleFactor.clamp(0.8, 1.3);
    return baseSize * constrainedScale;
  }


  static TextStyle get style10Regular => TextStyle(fontSize: _responsiveSize(10), fontWeight: FontWeight.w400);

  static TextStyle get style10Bold => TextStyle(fontSize: _responsiveSize(10), fontWeight: FontWeight.w700);

  static TextStyle get style12Regular => TextStyle(fontSize: _responsiveSize(12), fontWeight: FontWeight.w400);

  static TextStyle get style12SemiBold => TextStyle(fontSize: _responsiveSize(12), fontWeight: FontWeight.w600);

  static TextStyle get style12Bold => TextStyle(fontSize: _responsiveSize(12), fontWeight: FontWeight.w700);

  static TextStyle get style13Regular => TextStyle(fontSize: _responsiveSize(13), fontWeight: FontWeight.w400);

  static TextStyle get style13SemiBold => TextStyle(fontSize: _responsiveSize(13), fontWeight: FontWeight.w600);

  static TextStyle get style13Bold => TextStyle(fontSize: _responsiveSize(13), fontWeight: FontWeight.w700);

  static TextStyle get style14Regular => TextStyle(fontSize: _responsiveSize(14), fontWeight: FontWeight.w400);

  static TextStyle get style14Medium => TextStyle(fontSize: _responsiveSize(14), fontWeight: FontWeight.w500);

  static TextStyle get style14SemiBold => TextStyle(fontSize: _responsiveSize(14), fontWeight: FontWeight.w600);

  static TextStyle get style14Bold => TextStyle(fontSize: _responsiveSize(14), fontWeight: FontWeight.w700);

  static TextStyle get style16Regular => TextStyle(fontSize: _responsiveSize(16), fontWeight: FontWeight.w400);

  static TextStyle get style16SemiBold => TextStyle(fontSize: _responsiveSize(16), fontWeight: FontWeight.w600);

  static TextStyle get style16Bold => TextStyle(fontSize: _responsiveSize(16), fontWeight: FontWeight.w700);

  static TextStyle get style18Regular => TextStyle(fontSize: _responsiveSize(18), fontWeight: FontWeight.w400);

  static TextStyle get style18SemiBold => TextStyle(fontSize: _responsiveSize(18), fontWeight: FontWeight.w600);

  static TextStyle get style18Bold => TextStyle(fontSize: _responsiveSize(18), fontWeight: FontWeight.w700);

  static TextStyle get style20Regular => TextStyle(fontSize: _responsiveSize(20), fontWeight: FontWeight.w400);

  static TextStyle get style20SemiBold => TextStyle(fontSize: _responsiveSize(20), fontWeight: FontWeight.w600);

  static TextStyle get style20Bold => TextStyle(fontSize: _responsiveSize(20), fontWeight: FontWeight.w700);

  static TextStyle get style24Regular => TextStyle(fontSize: _responsiveSize(24), fontWeight: FontWeight.w400);

  static TextStyle get style24SemiBold => TextStyle(fontSize: _responsiveSize(24), fontWeight: FontWeight.w600);
  
  static TextStyle get style24Bold => TextStyle(fontSize: _responsiveSize(24), fontWeight: FontWeight.w700);

  static TextStyle get style28Regular => TextStyle(fontSize: _responsiveSize(28), fontWeight: FontWeight.w400);
  
  static TextStyle get style28SemiBold => TextStyle(fontSize: _responsiveSize(28), fontWeight: FontWeight.w600);
  
  static TextStyle get style28Bold => TextStyle(fontSize: _responsiveSize(28), fontWeight: FontWeight.w700);

  static TextStyle get style48Regular => TextStyle(fontSize: _responsiveSize(48), fontWeight: FontWeight.w400);
  
  static TextStyle get style48SemiBold => TextStyle(fontSize: _responsiveSize(48), fontWeight: FontWeight.w600);
  
  static TextStyle get style48Bold => TextStyle(fontSize: _responsiveSize(48), fontWeight: FontWeight.w700);

  
  static TextStyle responsiveStyle({
    required double baseSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    TextDecoration? decoration,
    String? fontFamily,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return TextStyle(
      fontSize: _responsiveSize(baseSize),
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: decoration,
      fontFamily: fontFamily,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }
}
