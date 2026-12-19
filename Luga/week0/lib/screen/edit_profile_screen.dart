import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../view_model/auth_view_model.dart';
import '../view_model/edit_profile_view_model.dart';
import '../widget/movie_log_button.dart';

class EditProfileScreen extends StatefulWidget {
    const EditProfileScreen({super.key});

    @override
    State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
    late final TextEditingController _controller;

    @override
    void initState() {
        super.initState();
        final member = context.read<AuthViewModel>().member;
        _controller = TextEditingController(text: member?.nickname ?? '');
    }

    @override
    void dispose() {
        _controller.dispose();
        super.dispose();
    }

    Future<void> _submit() async {
        final viewModel = context.read<EditProfileViewModel>();
        final messenger = ScaffoldMessenger.of(context);
        final router = GoRouter.of(context);

        final success = await viewModel.save(_controller.text);
        if (!mounted) return;

        if (success) {
            messenger.showSnackBar(const SnackBar(content: Text('프로필을 수정했어요.')));
            router.pop(); // 마이페이지로 돌아가면 새 닉네임이 이미 반영되어 있습니다.
        } else if (viewModel.message != null) {
            messenger.showSnackBar(SnackBar(content: Text(viewModel.message!)));
        }
    }

    @override
    Widget build(BuildContext context) {
        final email = context.select<AuthViewModel, String?>((a) => a.member?.email);

        return Consumer<EditProfileViewModel>(
            builder: (context, viewModel, child) {
                final saving = viewModel.status == EditProfileStatus.saving;
                return PopScope(
                    canPop: !saving,
                    child: Scaffold(
                    appBar: AppBar(centerTitle: true, title: const Text('프로필 수정')),
                    body: SafeArea(
                        child: LayoutBuilder(
                            builder: (context, constraints) => SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: ConstrainedBox(
                                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                                    child: IntrinsicHeight(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                                Text('이메일 (변경할 수 없습니다)', style: Theme.of(context).textTheme.bodyMedium),
                                                const SizedBox(height: 8),
                                                TextFormField(
                                                    initialValue: email,
                                                    readOnly: true,
                                                    enableInteractiveSelection: false,
                                                    decoration: InputDecoration(
                                                        filled: true,
                                                        fillColor: AppColors.primaryLight,
                                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                                        border: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primaryContainer),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primaryContainer),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primaryContainer),
                                                        ),
                                                    ),
                                                ),
                                                const SizedBox(height: 20),
                                                Text('닉네임', style: Theme.of(context).textTheme.bodyMedium),
                                                const SizedBox(height: 8),
                                                TextField(
                                                    controller: _controller,
                                                    enabled: !saving,
                                                    maxLength: 12,
                                                    textInputAction: TextInputAction.done,
                                                    onChanged: (_) => viewModel.clearNicknameError(),
                                                    onSubmitted: (_) => _submit(),
                                                    decoration: InputDecoration(
                                                        errorText: viewModel.nicknameError,
                                                        filled: true,
                                                        fillColor: Colors.white,
                                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                                        border: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primaryContainer),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primaryContainer),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                                                        ),
                                                    ),
                                                ),
                                                const Spacer(),
                                                MovieLogButton(
                                                    label: '저장',
                                                    isLoading: saving,
                                                    onPressed: saving ? null : _submit,
                                                ),
                                            ],
                                        ),
                                    ),
                                ),
                            ),
                        ),
                    ),
                    ),
                );
            },
        );
    }
}
