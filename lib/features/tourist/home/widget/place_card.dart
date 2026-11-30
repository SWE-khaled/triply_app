import 'package:flutter/material.dart';
import '../../../../core/network/cached_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/place_favorite_cubit.dart';
import '../cubit/place_favorite_state.dart';
import '../model/place.dart';
import '../../../../core/theme/app_text_styles.dart';

class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback? onTap;

  const PlaceCard({super.key, required this.place, this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaceFavoriteCubit, PlaceFavoriteState>(
      builder: (context, favoriteState) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: cachedImageProvider(place.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(place.name, style: AppTextStyles.cardTitle),
                      Text(
                        '${place.city}, ${place.country}',
                        style: AppTextStyles.cardSubtitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
