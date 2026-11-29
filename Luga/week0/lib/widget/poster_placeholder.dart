import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PosterPlaceholder extends StatelessWidget {
    const PosterPlaceholder({super.key});

    @override
    Widget build(BuildContext context) {
        return Container(
            color: AppColors.primaryLight,
            child: const Center(
                child: Icon(Icons.movie_outlined, size: 28, color: AppColors.primary),
            ),
        );
    }
}