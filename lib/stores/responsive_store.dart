import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

part 'responsive_store.g.dart';

class ResponsiveStore = _ResponsiveStore with _$ResponsiveStore;

abstract class _ResponsiveStore with Store {
  @observable
  double screenHeight = 0;

  @observable
  double screenWidth = 0;

  @action
  void updateDimensions(BuildContext context) {
    final size = MediaQuery.of(context).size;
    screenHeight = size.height;
    screenWidth = size.width;
  }

  // Helper method to get percentage of screen height
  // Usage: getHeight(5) returns 5% of screen height
  double getHeight(double percentage) {
    return (screenHeight * percentage) / 100;
  }

  // Helper method to get percentage of screen width
  // Usage: getWidth(10) returns 10% of screen width
  double getWidth(double percentage) {
    return (screenWidth * percentage) / 100;
  }

  // Responsive font size based on screen height
  double getFontSize(double baseSize) {
    // Scale font size based on screen height
    // Base calculation: for 800px height, use baseSize
    return (screenHeight / 800) * baseSize;
  }

  // Responsive spacing
  double getSpacing(double baseSpacing) {
    return (screenHeight / 800) * baseSpacing;
  }

  // Get responsive padding
  EdgeInsets getResponsivePadding({
    double top = 0,
    double bottom = 0,
    double left = 0,
    double right = 0,
  }) {
    return EdgeInsets.only(
      top: getHeight(top),
      bottom: getHeight(bottom),
      left: getWidth(left),
      right: getWidth(right),
    );
  }

  // Get responsive margin
  EdgeInsets getResponsiveMargin({
    double top = 0,
    double bottom = 0,
    double left = 0,
    double right = 0,
  }) {
    return EdgeInsets.only(
      top: getHeight(top),
      bottom: getHeight(bottom),
      left: getWidth(left),
      right: getWidth(right),
    );
  }

  // Check screen size category
  bool get isSmallScreen => screenHeight < 600;
  bool get isMediumScreen => screenHeight >= 600 && screenHeight < 900;
  bool get isLargeScreen => screenHeight >= 900;

  // Get responsive icon size
  double getIconSize(double baseSize) {
    return (screenHeight / 800) * baseSize;
  }

  // Get responsive border radius
  double getBorderRadius(double baseRadius) {
    return (screenHeight / 800) * baseRadius;
  }
}

// Global instance
final responsiveStore = ResponsiveStore();
