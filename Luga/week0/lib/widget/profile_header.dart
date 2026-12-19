import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../view_model/auth_view_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // member가 바뀔 때(닉네임 수정 후)만 이 위젯이 다시 그려짐
    final member = context.select<AuthViewModel, ({String nickname, String email})>(
      (a) => (nickname: a.member?.nickname ?? '', email: a.member?.email ?? ''),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
            width: 96, height: 96,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
            ),

            child: ClipOval(
                child: Image.asset(
                    'assets/images/profile/profile_movielog.jpg',
                    fit: BoxFit.cover,
                ),
            ),
        ),
        const SizedBox(height: 16),
        Text(member.nickname, style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          member.email,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 50),

        ElevatedButton(
            onPressed: () => context.push('/my/edit'),
            child: Text('프로필 수정', style: textTheme.labelLarge?.copyWith(color: AppColors.primary)),
        ),
      ],
    );
  }
}