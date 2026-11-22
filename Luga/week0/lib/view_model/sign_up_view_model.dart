import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../data/models/create_member_request.dart';
import '../data/services/sign_up_service.dart';
import 'submit_status.dart';

enum CheckStatus { idle, checking, available, duplicated, error }

class SignUpViewModel extends ChangeNotifier {
    SignUpViewModel(this._service);
    final SignUpService _service;

    bool _disposed = false;

    // ----- 닉네임 -----
    CheckStatus nicknameCheckStatus = CheckStatus.idle;
    String? nicknameErrorText;
    String? _duplicatedNickname;
    String _currentNickname = '';
    int _nicknameVersion = 0;

    // ----- 제출 -----
    SubmitStatus submitStatus = SubmitStatus.idle;
    int? createdMemberId;
    String? passwordErrorText;
    String? snackbarMessage;

    bool get canCheckNickname =>
        _currentNickname.isNotEmpty &&
        nicknameCheckStatus != CheckStatus.checking &&
        nicknameCheckStatus != CheckStatus.duplicated &&
        nicknameCheckStatus != CheckStatus.available;

    void onNicknameChanged(String value) {
        final trimmed = value.trim();
        _currentNickname = trimmed;
        _nicknameVersion++; // 이전 요청의 응답을 무효화합니다.
        if (_duplicatedNickname != null && trimmed == _duplicatedNickname) {
            nicknameCheckStatus = CheckStatus.duplicated;
            nicknameErrorText = '이미 사용 중인 닉네임입니다.';
        } else {
            nicknameCheckStatus = CheckStatus.idle;
            nicknameErrorText = null;
        }
        _notify();
    }

    Future<void> checkNickname(String value) async {
        final requested = value.trim();
        if (requested.isEmpty ||
            requested != _currentNickname ||
            !canCheckNickname) {
        return;
        }

        final version = ++_nicknameVersion;
        nicknameCheckStatus = CheckStatus.checking;
        nicknameErrorText = null;
        _notify();

        try {
            final available = await _service.checkNickname(requested);
            if (_disposed ||
                version != _nicknameVersion ||
                _currentNickname != requested) {
                return;
            }
            nicknameCheckStatus =
                available ? CheckStatus.available : CheckStatus.duplicated;
            nicknameErrorText = available ? null : '이미 사용 중인 닉네임입니다.';
            if (!available) {
                _duplicatedNickname = requested;
            }
        } on DioException {
            if (_disposed ||
                version != _nicknameVersion ||
                _currentNickname != requested) {
                return;
            }
            nicknameCheckStatus = CheckStatus.error;
            nicknameErrorText = '중복 확인에 실패했습니다. 다시 시도해 주세요.';
        }
        _notify();
    }

    // ---------- 이메일 ----------
    CheckStatus emailCheckStatus = CheckStatus.idle;
    String? emailErrorText;
    String? _duplicatedEmail;
    String _currentEmail = '';
    int _emailVersion = 0;

    bool get canCheckEmail =>
        _currentEmail.isNotEmpty &&
        emailCheckStatus != CheckStatus.checking &&
        emailCheckStatus != CheckStatus.duplicated &&
        emailCheckStatus != CheckStatus.available;

    void onEmailChanged(String value) {
        final trimmed = value.trim();
        _currentEmail = trimmed;
        _emailVersion++;
        if (_duplicatedEmail != null && trimmed == _duplicatedEmail) {
            emailCheckStatus = CheckStatus.duplicated;
            emailErrorText = '이미 사용 중인 이메일입니다.';
        } else {
            emailCheckStatus = CheckStatus.idle;
            emailErrorText = null;
        }
        _notify();
    }

    Future<void> checkEmail(String value) async {
        final requested = value.trim();
        if (requested.isEmpty || requested != _currentEmail || !canCheckEmail) {
            return;
        }

        final version = ++_emailVersion;
        emailCheckStatus = CheckStatus.checking;
        emailErrorText = null;
        _notify();

        try {
        final available = await _service.checkEmail(requested);
        if (_disposed ||
            version != _emailVersion ||
            _currentEmail != requested) {
            return;
        }
        emailCheckStatus =
            available ? CheckStatus.available : CheckStatus.duplicated;
        emailErrorText = available ? null : '이미 사용 중인 이메일입니다.';
        if (!available) {
            _duplicatedEmail = requested;
        }
        } on DioException {
        if (_disposed ||
            version != _emailVersion ||
            _currentEmail != requested) {
            return;
        }
        emailCheckStatus = CheckStatus.error;
        emailErrorText = '중복 확인에 실패했습니다. 다시 시도해 주세요.';
        }
        if (!_disposed && version == _emailVersion) {
            notifyListeners();
        }
    }

    void onPasswordChanged() {
        if(passwordErrorText == null) return;
        passwordErrorText = null;
        _notify();
    }

    Future<void> submit(CreateMemberRequest request) async {
        if(submitStatus == SubmitStatus.submitting) return;
        submitStatus = SubmitStatus.submitting;
        createdMemberId = null;
        passwordErrorText = null;
        snackbarMessage = null;
        _notify();

        try{
            final response = await _service.signUp(request);
            final id = response.result?.memberId;
            if (id == null) throw StateError('회원가입 결과에 memberId가 없습니다.');
            createdMemberId = id;
            submitStatus = SubmitStatus.success;
        } on DioException catch (error) {
            submitStatus = SubmitStatus.error;
            final message = writeSignUpErrorMessage(error);
            if(error.response?.statusCode == 400 && message.contains('비밀번호')) {
                passwordErrorText = message;
            } else {
                snackbarMessage = message;
            }
        } on StateError {
                submitStatus = SubmitStatus.error;
                snackbarMessage = '가입 결과를 확인하지 못했습니다. 새 요쳥 전에 서버 상태를 확인해 주세요.';
        }
        _notify();
    }

    Future<void> restoreSession() async {
        if(storageCleanupInProgress || _disposed) return;
        final version = ++_sessionVersion;
        status = AuthStatus.initializing;
        message = null;
        member = null;
        memberStatus = MemberLoadStatus.idle;
        _notify();
        try {
            final token = await _storage.readAccessToken();
            if (!_isCurrent(version)) return;
            if (token = null || token.isEmpty) {
                status = AuthStatus.signedOut;
            } else {
                final verifiedMember = await _memberApi.fetchMe();
                if (!_isCurrent(version)) return;
                member = verifiedMember;
                memberStatus = MemberLoadStatus.success;
                status = AuthStatus.signedIn;
            }
        } on DioException catch (error) {
            if (!_isCurrent(version)) return;
            final code = apiErrorCode(error);
            if (code == 'AUTH401_2' || code == 'AUTH401_3' || code == 'AUTH401_4') {
                await _clearCurrentSession(expired: true);
                return;
            }
            status = AuthStatus.retryRequired;
            message = '로그인 상태를 확인하지 못했어요. 다시 시도해 주세요.';
        } catch (_) {
            if (!_isCurrent(version)) return;
            status = AuthStatus.retryRequired;
            message = '인증 저장소를 읽지 못했어요. 다시 시도해 주세요.';
        }
        if (_isCurrent(version)) _notify();
    }

    void _notify() {
        if (!_disposed) {
            notifyListeners();
        }
    }

    @override
    void dispose() {
        _disposed = true;
        _nicknameVersion++;
        _emailVersion++;
        super.dispose();
    }
}