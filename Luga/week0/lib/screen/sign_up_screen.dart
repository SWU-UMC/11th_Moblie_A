import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/gestures.dart';
import '../widget/labeled_text_field.dart';
import '../widget/movie_log_button.dart';
import '../widget/terms_checkbox.dart';
import '../widget/submit_button.dart';
import '../widget/common_app_bar.dart';
import '../theme/app_colors.dart';
import '../view_model/sign_up_view_model.dart' hide CheckStatus;
import '../view_model/submit_status.dart';
import '../view_model/learning_member_session.dart';
import '../data/models/create_member_request.dart';
import '../data/services/sign_up_service.dart';

enum CheckStatus { idle, checking, available, duplicated, error }

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _nicknameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  final _duplicatedNicknames = <String>{};
  final _duplicatedEmails = <String>{};

  bool _agreedToTerms = false;

  CheckStatus _nicknameStatus = CheckStatus.idle;
  CheckStatus _emailStatus = CheckStatus.idle;

  bool get _isNicknameFormatValid {
    final length = _nicknameController.text.trim().length;
    return length >= 2 && length <= 12;
  }

  bool _isPasswordValid(String value) {
    return value.length >= 8 &&
        RegExp(r'[a-z]').hasMatch(value) &&
        RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value) &&
        RegExp(r'[!@#$%^&*]').hasMatch(value);
  }

  bool get _isEmailFormatValid => _isEmailValid(_emailController.text.trim());

  bool get _isFormValid {
    final submitting = 
      context.read<SignUpViewModel>().submitStatus == SubmitStatus.submitting;
    final passwordValid = _isPasswordValid(_passwordController.text);
    return !submitting && 
      _isNicknameFormatValid &&
      _isEmailFormatValid &&
      passwordValid &&
      _nicknameStatus == CheckStatus.available &&
      _emailStatus == CheckStatus.available &&
      _agreedToTerms;
  }

  bool _isEmailValid(String email) {
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Future<bool> _isNicknameAvailable(String nickname) async {
    return context.read<SignUpService>().checkNickname(nickname);
  }

  Future<bool> _isEmailAvailable(String email) async {
    return context.read<SignUpService>().checkEmail(email);
  }

  Future<void> _checkNickname() async {
    final nickname = _nicknameController.text.trim();
    setState(() => _nicknameStatus = CheckStatus.checking);
    try {
      final available = await _isNicknameAvailable(nickname);
      // 확인 중 입력이 바뀌었거나 화면이 닫혔으면 결과 무시
      if (!mounted || nickname != _nicknameController.text.trim()) return;
      setState(() {
        if(available) {
          _nicknameStatus = CheckStatus.available;
        } else {
          _duplicatedNicknames.add(nickname);
          _nicknameStatus = CheckStatus.duplicated;
        }
      });
    } on DioException {
      if(!mounted || nickname != _nicknameController.text.trim()) return;
      setState(() => _nicknameStatus = CheckStatus.error);
    } catch (_) {
      if (!mounted || nickname != _nicknameController.text.trim()) return;
      setState(() => _nicknameStatus = CheckStatus.error);
    }
  }

  Future<void> _checkEmail() async {
    final email = _emailController.text.trim();
    setState(() => _emailStatus = CheckStatus.checking);
    try {
      final available = await _isEmailAvailable(email);
      if (!mounted || email != _emailController.text.trim()) return;
      setState(() {
        if(available) {
          _emailStatus = CheckStatus.available;
        } else {
          _duplicatedEmails.add(email);
          _emailStatus = CheckStatus.duplicated;
        }
      });
    } on DioException {
      if(!mounted || email != _emailController.text.trim()) return;
      setState(() => _emailStatus = CheckStatus.error);
    } catch (_) {
      if (!mounted || email != _emailController.text.trim()) return;
      setState(() => _emailStatus = CheckStatus.error);
    }
  }

  // 상태별 안내 문구/색상
  (String?, Color?) _message(CheckStatus status, String target) {
    return switch (status) {
      CheckStatus.idle => (null, null),
      CheckStatus.checking => ('$target 사용 가능 여부를 확인 중입니다.', const Color(0xFF1565C0)),
      CheckStatus.available => ('사용 가능한 $target입니다.', const Color(0xFF2E7D32)),
      CheckStatus.duplicated => ('이미 사용 중인 $target입니다.', AppColors.error),
      CheckStatus.error => ('확인하지 못했어요. 다시 시도해 주세요.', AppColors.error),
    };
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || !_isFormValid) return;

    final viewModel = context.read<SignUpViewModel>();
    await viewModel.submit(CreateMemberRequest(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      nickname: _nicknameController.text.trim(),
    ));
    if(!mounted) return;

    if(viewModel.submitStatus == SubmitStatus.success && viewModel.createdMemberId != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('가입이 완료됐어요. 로그인해 주세요.')),
      );
      context.go('/login');
      return;
    }

    final message = viewModel.snackbarMessage;
    if(message != null ){
      setState(() {
        if(message.contains('이메일')) {
          _duplicatedEmails.add(_emailController.text.trim());
          _emailStatus = CheckStatus.duplicated;
        } else if (message.contains('닉네임')) {
            _duplicatedNicknames.add(_nicknameController.text.trim());
            _nicknameStatus = CheckStatus.duplicated;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nicknameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signUpVm = context.watch<SignUpViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final (nicknameMsg, nicknameColor) = _message(_nicknameStatus, '닉네임');
    final (emailMsg, emailColor) = _message(_emailStatus, '이메일');

    bool isError(CheckStatus s) =>
      s == CheckStatus.duplicated || s == CheckStatus.error;

    final nicknameError = isError(_nicknameStatus) ? nicknameMsg : null;
    final emailError = isError(_emailStatus) ? emailMsg : null;

    return Scaffold(
      appBar: const CommonAppBar(title: '회원가입', showBackButton: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxFormWidth = constraints.maxWidth >= 700 ? 560.0 : double.infinity;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxFormWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 24),
                              Text.rich(
                                TextSpan(
                                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
                                  children: [
                                    TextSpan(
                                      text: '환영합니다!\n',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const TextSpan(text: '간단한 정보만 입력하고 시작해보세요.'),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),

                              // 닉네임 + 중복 확인
                              LabeledTextField(
                                controller: _nicknameController,
                                focusNode: _nicknameFocusNode,
                                nextFocusNode: _emailFocusNode,
                                labelText: '닉네임',
                                hintText: '닉네임을 입력해주세요',
                                validator: (value) {
                                  final trimmed = value?.trim() ?? '';
                                  if (trimmed.isEmpty) return '닉네임을 입력해주세요';
                                  if (trimmed.length < 2 || trimmed.length > 12) {
                                    return '닉네임은 2~12자여야 합니다';
                                  }
                                  return null;
                                },
                                showValidIcon: _nicknameStatus == CheckStatus.available,
                                helperText: isError(_nicknameStatus) ? null : nicknameMsg,
                                helperColor: nicknameColor,
                                errorText: nicknameError,
                                trailing: MovieLogButton(
                                  label: '중복 확인',
                                  isLoading: _nicknameStatus == CheckStatus.checking,
                                  onPressed: _isNicknameFormatValid ? _checkNickname : null,
                                ),
                                onChanged: (value) => setState(() {
                                  _nicknameStatus = _duplicatedNicknames.contains(value.trim())
                                      ? CheckStatus.duplicated
                                      : CheckStatus.idle;
                                }),
                              ),
                              const SizedBox(height: 20),

                              // 이메일 + 중복 확인
                              LabeledTextField(
                                controller: _emailController,
                                focusNode: _emailFocusNode,
                                nextFocusNode: _passwordFocusNode,
                                labelText: '이메일',
                                hintText: '이메일 주소를 입력해주세요',
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return '이메일을 입력해주세요';
                                  }
                                  if (!_isEmailValid(value.trim())) {
                                    return '올바른 이메일 형식이 아닙니다';
                                  }
                                  return null;
                                },
                                showValidIcon: _emailStatus == CheckStatus.available,
                                helperText: isError(_emailStatus) ? null : emailMsg,
                                helperColor: emailColor,
                                errorText: emailError,
                                trailing: MovieLogButton(
                                  label: '중복 확인',
                                  isLoading: _emailStatus == CheckStatus.checking,
                                  onPressed: _isEmailFormatValid ? _checkEmail : null,
                                ),
                                onChanged: (value) => setState(() {
                                  _emailStatus = _duplicatedEmails.contains(value.trim())
                                      ? CheckStatus.duplicated
                                      : CheckStatus.idle;
                                }),
                              ),
                              const SizedBox(height: 20),

                              // 비밀번호
                              LabeledTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                labelText: '비밀번호',
                                hintText: '비밀번호를 입력해주세요',
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return '비밀번호를 입력해주세요';
                                  }
                                  if (!_isPasswordValid(value)) {
                                    return '8자 이상, 대문자·소문자·숫자·특수문자(!@#\$%^&*)를 각각 포함해야 합니다';
                                  }
                                  return null;
                                },
                                showValidIcon: false,
                                errorText: signUpVm.passwordErrorText,
                                onChanged: (_) {
                                  context.read<SignUpViewModel>().onPasswordChanged();
                                  setState(() {});
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),

                      // 하단 고정 영역
                      Padding(
                        padding: EdgeInsets.only(
                          left: 24,
                          right: 24,
                          top: 8,
                          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TermsCheckbox(
                              value: _agreedToTerms,
                              onChanged: (value) {
                                setState(() => _agreedToTerms = value ?? false);
                              },
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: SubmitButton(
                                enabled: _isFormValid,
                                onPressed: _handleSubmit,
                              ),
                            ),
                            const SizedBox(height: 24),
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: textTheme.bodyMedium,
                                children: [
                                  const TextSpan(text: '이미 계정이 있나요?\u00A0'),
                                  TextSpan(
                                    text: '로그인',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => context.go('/login'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}