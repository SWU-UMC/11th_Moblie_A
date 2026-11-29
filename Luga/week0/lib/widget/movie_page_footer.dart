import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../view_model/load_phase.dart';
import '../view_model/paged_movies_view_model.dart';
import 'movie_log_button.dart';

class MoviePageFooter extends StatelessWidget {
    const MoviePageFooter({super.key, required this.vm, this.moreLabel = '더 보기'});

    final PagedMoviesViewModel vm;
    final String moreLabel;

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

        // 마지막 page (500 상한 포함)
        if (!vm.hasMore && !vm.isLoadingMore && vm.loadMoreError == null) {
            return Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                    '모든 영화를 확인했습니다.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
            );
        }

        final hasError = vm.loadMoreError != null;

        return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                    if (hasError) ...[
                        Text(
                            '추가 영화 조회에 실패했습니다.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                    ],
                    MovieLogButton(
                        width: double.infinity,
                        label: hasError ? '다음 페이지 다시 시도' : moreLabel,
                        isLoading: vm.isLoadingMore,
                        onPressed: vm.phase == LoadPhase.ready && !vm.isLoadingMore
                            ? () => vm.loadNextPage()
                            : null,
                    ),
                ],
            ),
        );
    }
}