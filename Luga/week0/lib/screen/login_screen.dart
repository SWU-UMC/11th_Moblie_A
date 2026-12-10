import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../view_model/auth_view_model.dart';
import '../widget/movie_log_button.dart';
import '../theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
    const LoginScreen({super.key});
    
    @override
    State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
    final _formKey = GlobalKey<FormState>();
    final _email = TextEditingController();
    final _password = TextEditingController();
    late final AuthViewModel _auth;

    @override
    void initState() {
        super.initState();
        _auth = context.read<AuthViewModel>();
        _auth.addListener(_showSessionExpired);
        WidgetsBinding.instance.addPostFrameCallback((_) => _showSessionExpired());
    }

    void _showSessionExpired() {
        if (!mounted || !_auth.sessionExpired) return;
        _auth.consumeSessionExpired();
        ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('로그인이 만료됐어요. 다시 로그인해 주세요.')));
    }

    @override
    void dispose() {
        _auth.removeListener(_showSessionExpired);
        _email.dispose();
        _password.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

        final auth = context.watch<AuthViewModel>();
        final loading = auth.status == AuthStatus.authenticating;
        final enabled = !loading && !auth.storageCleanupInProgress;
        return Scaffold(
            appBar: AppBar(
                centerTitle: true,
                automaticallyImplyLeading: false,
                title: Text(
                    '로그인',
                    style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                    ),
                ),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        const SizedBox(height: 64),
                        SvgPicture.asset('assets/logos/movielog_logo.svg', width: 84, height: 84),
                        const SizedBox(height: 24),
                        Text(
                            'MovieLog에 로그인',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                            ),
                        ),
                        const SizedBox(height: 48),
                        Text('이메일', style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        TextFormField(
                            controller: _email, enabled: enabled,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) => (value?.trim().isEmpty ?? true) ? '이메일을 입력해 주세요.' : null,
                        ),
                        const SizedBox(height: 20),
                        Text('비밀번호', style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        TextFormField(
                            controller: _password, enabled: enabled, obscureText: true,
                            validator: (value) => (value?.trim().isEmpty ?? true) ? '비밀번호를 입력해 주세요.' : null,
                        ),
                        if(auth.message != null) Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(auth.message!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        ),
                        const SizedBox(height: 100),
                        MovieLogButton(
                            label: '로그인', width: double.infinity, isLoading: loading,
                            onPressed: enabled ? () {
                                if(_formKey.currentState!.validate()) _auth.login(_email.text.trim(), _password.text);
                            } : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                Text('계정이 없나요?', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                                TextButton(
                                    onPressed: enabled ? () => context.push('/signup') : null,
                                    style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 6),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text('회원가입', style: textTheme.bodyMedium?.copyWith(
                                        color: AppColors.primary, fontWeight: FontWeight.w700)),
                                ),
                            ],
                        ),
                    ]),
                ),
            ),
        );
    }
}