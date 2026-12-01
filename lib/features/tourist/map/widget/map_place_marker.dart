import 'package:flutter/material.dart';

import 'package:triply/core/theme/app_colors.dart';
import 'package:triply/core/theme/app_theme_colors.dart';

/// Marker child extracted from `map_view.dart:54-63`.
class MapPlaceMarker extends StatelessWidget {
  final VoidCallback onTap;

  const MapPlaceMarker({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        Icons.location_on,
        color: AppThemeColors.resolve(
          context,
          light: AppColors.primaryTeal,
          dark: const Color(0xFFFF6B6B),
        ),
        size: 40,
      ),
    );
  }
}
