# MovieLog 10주차 Android 릴리스

## 작업 환경과 진행 과정

- Git 루트는 `C:\Users\Administrator\UMC_11th`이며, `dori/week9`에서 `dori/week10`을 생성했다. 작업 경로는 `Dori/week10`이다. 기존 주차에 작업 시작 전부터 Gradle 캐시 변경 및 미추적 파일이 있었다.
- Flutter 3.47.5 stable, Dart 3.13.4, Android SDK 및 Build Tools 36.0.0, Gradle 9.3.1, Kotlin DSL, Android Studio JBR 25.0.4.1을 확인했다. SDK의 `platform-tools\adb.exe`를 직접 사용했다.
- 앱 표시명은 **MovieLog**, applicationId와 namespace는 **kr.ac.swu.umc.movielog**, versionName은 **1.0.0**, versionCode는 **1**이다. Manifest의 인터넷 권한과 HTTPS API 설정을 확인했다.
- 로그인 화면의 Material `movie_filter` 심볼을 기존 테마의 보라색으로 렌더링했다. 레거시 아이콘에는 배경을 합성하고 Adaptive Icon과 스플래시에는 중앙 여백이 있는 투명 PNG를 사용했다. Android 12 마스크의 안전 영역을 고려해 1152px 캔버스에서 심볼 너비를 500px로 제한했다.
- Android 11 이하의 launch background와 Android 12 이상 스플래시 리소스를 생성했다. 배경은 밝은 테마와 어두운 테마 모두 `#FAF9F5`이다. 기존 Flutter JWT 세션 확인 화면은 기존 인증 게이트에서 표시한다.
- 마이페이지의 ⓘ 버튼은 기존 Navigator에서 `/my/about`을 연다. Provider로 AboutViewModel을 제공하고 설치된 앱의 버전과 빌드 번호를 조회한다. 기존 Material 테마와 카드 UI를 기반으로 About 화면에 Manrope, AppColors 및 AppTextStyles를 적용했다. TMDB 공식 SVG의 그라데이션을 그대로 유지하도록 CSS 채우기 속성만 SVG 속성으로 옮겼다. TMDB 공식 SVG를 72px, MovieLog 로고를 144px 너비로 표시한다.
- TMDB 출처 문구는 다음과 같다. This product uses the TMDB API but is not endorsed or certified by TMDB.

## 변경 파일

| 파일 | 내용 |
| --- | --- |
| `pubspec.yaml`, `pubspec.lock` | 버전, 생성 도구, About 의존성, 자산 및 폰트 |
| `assets/icon/app_icon.png`, `assets/icon/launcher.png` | 스플래시·Adaptive Icon·레거시 런처 자산 |
| `assets/fonts/Manrope.ttf`, `assets/fonts/OFL.txt`, `assets/images/tmdb.svg` | 폰트 및 라이선스, 공식 TMDB 로고 |
| `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `android/gradle.properties`, `android/app/src/main/kotlin/kr/ac/swu/umc/movielog/MainActivity.kt` | 앱 표시명, 패키지 변경, 릴리스 서명 |
| `android/app/src/main/res/` | 밀도별 런처와 스플래시 PNG, Adaptive Icon XML, launch background, API 31 테마 |
| `lib/main.dart`, `lib/screens/my_page_screen.dart`, `lib/screens/about_screen.dart`, `lib/view_models/about_view_model.dart` | About 경로, 버튼, 화면 및 패키지 정보 |
| `lib/screens/login_screen.dart` | 로그인 화면 브랜드 문구를 `MovieLog`로 수정 |
| `lib/core/network/movie_log_client.dart`, `lib/core/network/auth_interceptor.dart`, `android/app/src/main/res/xml/network_security_config.xml` | 에뮬레이터 로컬 서버 주소 지정, 해당 호스트에만 HTTP 허용, 보호 API의 JWT 전송 대상을 설정된 백엔드로 제한 |
| `.gitignore`, `android/key.properties.example`, `android/setup-upload-key.ps1` | 로컬 비밀 파일 제외 및 안전한 업로드 키 설정 |
| `test/about_screen_test.dart`, `WEEK10_REPORT.md` | 버전·출처 표시 회귀 테스트, 제출 기록 |

## 환경 변수 및 서명

- `.env`에 `TMDB_ACCESS_TOKEN`이 있으며 `pubspec.yaml`의 assets에 등록되어 있다. Git 무시 여부와 추적 여부는 값 대신 파일명만 검사했다. 로컬 Git의 접근 가능한 브랜치 이력에서 `.env`, `key.properties`, `*.jks`, `*.keystore` 경로의 커밋은 발견되지 않았다.
- `.env`, `android/key.properties`, 키 파일, APK, Gradle 캐시를 제외한다. Flutter asset에 들어간 TMDB 토큰은 **릴리스 APK에서 추출될 수 있다**. JWT는 기존 보안 저장소를 사용하며 로그인 비밀번호는 이번 변경에 저장하지 않았다.
- 업로드 키와 서명 설정은 숨김 프롬프트 입력으로 생성했고, `keytool`에서 인증서를 읽을 수 있는지 확인했다. Gradle `release` 빌드는 로컬 `android/key.properties`의 업로드 키를 사용한다. 설정 파일 예제와 서로 일치하는 숨김 입력을 받는 PowerShell 스크립트를 준비했다. 로컬 서명 값과 개인 서명키의 위치는 보고서에서 생략했다.
- `keytool.exe`는 Flutter doctor가 표시한 Android Studio JBR의 `bin`에서 확인했다. `apksigner.bat`는 SDK Build Tools 36.0.0에서 확인했다.

## 명령과 결과

Windows PowerShell에서 Flutter 및 Dart는 `C:\src\flutter\bin`의 실행 파일로 호출했다.

| 명령 | 실제 결과 |
| --- | --- |
| `flutter doctor -v` | Android SDK 및 JDK 확인, No issues found |
| `flutter clean` | 실행 완료, 오류 출력 없음 |
| `flutter pub get` | package_info_plus 9.0.1로 의존성 해결 |
| `dart run flutter_launcher_icons` | 레거시 및 Adaptive Icon 생성 성공 |
| `dart run flutter_native_splash:create` | Android 기본 및 API 31 리소스 생성 성공 |
| `flutter analyze` | 최종 문구 수정 후 성공, No issues found |
| `flutter test` | 최종 문구 수정 후 성공, About 위젯 테스트 1개 통과 |
| `flutter build apk --release --no-pub`, `flutter build apk --release` | 첫 시도는 Metaspace 부족으로 실패. 메모리 설정 적용 후 성공, 초기 성공 빌드 assembleRelease 191.9초. 로그인 문구 수정 후 최종 재빌드 80.0초, 종료 코드 0 |
| `apksigner verify --verbose --print-certs`, `keytool -list -v` | APK Signature Scheme v2 검증 성공. 서명자 1명. 업로드 키와 SHA-256 일치 |
| `flutter devices`, SDK `adb devices -l` | 빌드 시 연결 기기 없음. 후속 검증에서 emulator-5554 연결 확인 |
| `git check-ignore`, `git status`, `git diff` | week10은 추가 폴더로 표시됨. 키, 로컬 환경 변수, APK의 제외 규칙 확인 |
| Workbook API 루트에 HTTP 요청 | `https://workbook.devnoco.com` HTTP 200. 로그인과 영화 API 인증 동작은 미검증 |

최종 에뮬레이터용 APK 산출물은 `build/app/outputs/flutter-apk/app-release.apk`이며 크기는 55,121,803바이트(52.6 MiB)다.

APK 인증서와 업로드 키 인증서의 SHA-256은 둘 다 `eca60f2c4d560fd07bcc911a14d266de2663f15b7df02208d85d3e8c7634d895`이다. SDK의 `aapt dump badging`으로 MovieLog, `kr.ac.swu.umc.movielog`, versionName 1.0.0, versionCode 1, 인터넷 권한을 확인했다.

## 설치와 릴리스 스모크 테스트

### 에뮬레이터 실측 결과

2026-12-06에 `adb devices -l`로 `emulator-5554` 연결을 확인했다. 기기는 Android API 36이다. 이전에 서명을 검증한 55,121,247바이트의 `app-release.apk`를 재빌드 없이 `adb -s emulator-5554 install -r`로 설치해 `Success`를 확인했다. 설치된 패키지는 `kr.ac.swu.umc.movielog`, versionName은 1.0.0, versionCode는 1이다.

`am start -W`로 두 차례 콜드 스타트를 실행했다. 두 번 모두 `Status: ok`로 MainActivity가 실행됐고 5초 또는 3초 뒤에도 PID가 있었다. 첫 실행에서 MainActivity가 포그라운드에 있었고 UI 계층에서 `MovieLog 로그인`을 확인했다. 초기 점검에서는 로그인 화면에 기존 `MovieLog · 7주차` 문구가 표시됐다. 두 실행 각각의 시작 시점부터 `adb logcat -b crash -d -T`를 확인한 결과 MovieLog 관련 항목은 0건이었다. 앱 서랍에서 `MovieLog` 항목 1개를 확인했으며 아이콘의 그림과 마스크는 직접 촬영해 확인할 항목이다.

### 로그인 문구 수정 후 최종 APK

로그인 화면 중앙 문구를 `MovieLog`로 변경했다. 소스 diff에서 문구 한 줄을 확인했다. 최종 빌드의 APK 서명을 apksigner로 다시 검증했고 업로드 키 인증서와 SHA-256이 일치했다. `emulator-5554`에 `adb install -r` 재설치 후 콜드 스타트가 성공했다. 실행 직후 MovieLog 크래시 로그는 0건이었다. 로그인 화면 UI 계층에서 `MovieLog`가 1개 표시됐으며 `7주차` 문구는 0개였다.

다른 기기에서 재현하려면 week10 폴더에서 아래 명령을 실행한다. 서명이 충돌하면 기존 앱을 삭제하기 전에 사용자에게 확인한다.

```powershell
$sdk = "$env:LOCALAPPDATA\Android\sdk"
$adb = "$sdk\platform-tools\adb.exe"
& $adb devices
& $adb install -r .\build\app\outputs\flutter-apk\app-release.apk
& $adb shell am start -W -n kr.ac.swu.umc.movielog/.MainActivity
& $adb logcat -b crash -d
```

| 번호 | 확인 항목 | 실제 릴리스 결과 |
| --- | --- | --- |
| 1 | 앱 시작 | 성공. 최종 APK 재설치 후 콜드 스타트 및 관찰 구간의 앱 크래시 로그 0건 |
| 2 | MovieLog 런처 아이콘 | 미검증. 앱 서랍의 MovieLog 항목은 확인했고 아이콘 그림과 마스크는 시각 검증 대기 |
| 3 | 네이티브 스플래시 | 미검증 |
| 4 | JWT 세션 확인 스플래시 | 미검증 |
| 5 | 로그인 또는 홈 진입 | 성공. 최종 릴리스의 로그인 화면과 중앙 MovieLog 문구 확인 |
| 6 | 로그인 성공 | 성공. 실제 로컬 API 로그인 및 회원 정보 조회 후 홈 진입 |
| 7 | 홈 인기 영화 5개 | 미검증 |
| 8 | 영화 목록 및 검색 | 미검증 |
| 9 | 영화 상세 | 미검증 |
| 10 | 즐겨찾기 등록·해제 | 미검증 |
| 11 | 마이페이지 내 즐겨찾기 | 미검증 |
| 12 | About 및 TMDB 출처 | 미검증 |
| 13 | 평점 기능 | 미검증 |
| 14 | 페이지네이션 | 미검증 |
| 15 | 로그아웃 | 성공. 로그인 화면 복귀 확인 |
| 16 | 보호 화면 접근 차단 | 미검증 |
| 17 | 재실행 시 세션 복원 | 성공. 재실행 후 회원 정보 API 200 및 홈 진입 |
| 18 | 계정 전환 시 이전 계정 데이터 비노출 | 미검증 |

## 남은 수동 검증 순서

1. 앱 서랍에서 MovieLog 아이콘과 Android 12 이상에서 적용된 Adaptive Icon 마스크를 촬영한다. 앱을 강제 종료한 뒤 화면 녹화를 시작하고 런처 아이콘을 눌러 네이티브 스플래시와 JWT 확인 스플래시를 확인한다. Android 11 이하 스플래시는 해당 API 기기에서 별도로 확인한다.
2. 테스트 계정 A로 로그인한다. 로그인 과정의 계정과 비밀번호가 영상에 나오지 않도록 하고, 홈에서 인기 영화 5개를 확인한다.
3. 영화 목록을 스크롤해 다음 페이지를 확인한다. 영화 검색 결과에서 상세 화면을 열고 평점을 등록한 뒤 수정·삭제 동작을 확인한다.
4. 상세 화면에서 즐겨찾기를 등록하고 마이페이지의 내 즐겨찾기에 표시되는지 확인한다. 즐겨찾기를 해제하고 목록에서 사라지는지 확인한다.
5. 마이페이지에서 ⓘ를 눌러 앱 정보 화면을 촬영한다. MovieLog, 버전 1.0.0 (1), TMDB 로고와 출처 문구를 확인한다.
6. 계정 A 로그인 상태에서 앱을 강제 종료하고 다시 열어 세션이 복원되는지 확인한다. 로그아웃 후 로그인 화면으로 돌아오는지와 Android 뒤로가기로 보호 화면에 다시 들어갈 수 없는지 확인한다.
7. 테스트 계정 B로 로그인해서 계정 A의 즐겨찾기나 세션 평점이 표시되지 않는지 확인한다.

## 인증 자료 촬영 위치

| 번호 | 촬영할 화면 |
| --- | --- |
| 1 | 터미널에서 `flutter analyze`와 `flutter test` 최종 결과 |
| 2 | `pubspec.yaml`의 `version`, `flutter_launcher_icons`, `flutter_native_splash` |
| 3 | Manifest의 `android:label`과 Gradle의 `applicationId` |
| 4 | 토큰 값이 가려진 `.env`의 변수명, `.gitignore`, `git check-ignore .env android/key.properties android/upload-keystore.jks` |
| 5 | Android 앱 서랍의 MovieLog 아이콘 |
| 6 | 런처에서 앱을 콜드 스타트할 때의 스플래시. 가능하면 Android 11 및 Android 12 이상 각각 녹화 |
| 7 | 로그인 → 마이페이지 → ⓘ → 앱 정보의 버전, 양쪽 로고, 출처 문구 |
| 8 | 빌드 성공 로그와 `Get-Item .\build\app\outputs\flutter-apk\app-release.apk` |
| 9 | `& "$sdk\build-tools\36.0.0\apksigner.bat" verify --verbose --print-certs .\build\app\outputs\flutter-apk\app-release.apk`의 SHA-256과 `keytool -list -v`의 SHA-256. 개인 키 파일 경로를 가리고 비밀번호는 숨김 프롬프트에 입력 |
| 10 | 설치 성공 메시지, `am start -W` 결과 및 첫 화면 |
| 11 | 스모크 테스트 18개 항목의 실제 동작 영상. 로그인 화면에서 계정과 비밀번호가 보이지 않도록 촬영 |
| 12 | 런처 또는 에뮬레이터에서 서로 다른 마스크의 아이콘 캡처 및 `mipmap-anydpi-v26/ic_launcher.xml` |

업로드 키 인증서 지문을 직접 재확인하려면 JBR의 `keytool.exe -list -v -keystore "<로컬 업로드 키 파일>" -alias upload`를 실행한다. 기존 키를 사용하는 경우 실제 alias를 사용한다. 프롬프트에만 비밀번호를 입력하고, 인증서 SHA-256에서 콜론을 제거해 APK의 SHA-256과 비교한다.

인증 사진과 영상은 생성하지 않았다.

## 회원가입 API 장애 분석과 로컬 복구

2026-12-06에 기존 릴리스 APK의 닉네임 중복 확인 오류를 에뮬레이터에서 재현했다. 실패 시점의 `adb logcat`에는 TLS 또는 cleartext 관련 메시지가 기록되지 않았다. 호스트에서 같은 원격 호스트 및 닉네임 경로를 인증서 검증을 켠 상태로 요청하자 Windows TLS가 `SEC_E_CERT_EXPIRED`를 반환했다. `keytool -printcert -sslserver`로 서버 인증서의 만료 시각이 2026-12-06 20:00:16 KST임을 확인했다. HTTP 응답을 받기 전에 TLS 연결이 종료됐다. 기존 APK는 `https://workbook.devnoco.com`으로 연결하므로 로컬 서버를 켜는 것만으로는 해당 APK의 목적지가 바뀌지 않는다.

- 기존 Spring Boot 프로젝트는 `C:\Users\Administrator\Downloads\UMC_movie_week9\movie`에 있었다. 초기에는 8080 리스너가 없었고 MySQL80 서비스는 이미 3306에서 실행 중이었다.
- Spring Boot 첫 실행은 MySQL 인증 오류 `1045 / SQLState 28000`으로 종료됐다. 백엔드의 기존 로컬 `.env`에 설정된 DB 비밀번호를 프로세스 환경의 `SPRING_DATASOURCE_PASSWORD`로 제공한 뒤, Java 21로 실행했다. MySQL 서비스나 계정 설정은 변경하지 않았다.
- Spring Boot를 `127.0.0.1:8080`, 컨텍스트 경로 `/v8`로 실행했다. 로컬 컨트롤러의 `/members`, `/auth` 매핑에 컨텍스트 경로가 앞에 붙어 기존 Flutter API 경로와 일치한다. Tomcat 시작 메시지와 8080 리스너를 확인했다.
- 기존 Release Manifest에 `android.permission.INTERNET`이 있다. 로컬 HTTP용 Network Security Configuration은 `10.0.2.2`에만 cleartext를 허용한다. TLS 인증서 검증은 그대로 적용된다. [Android 네트워크 보안 설정](https://developer.android.com/privacy-and-security/security-config)
- `MOVIELOG_BASE_URL`의 기본값은 기존 HTTPS 주소다. 이번 에뮬레이터용 APK는 호스트 루프백으로 연결되는 `http://10.0.2.2:8080`을 명시해 빌드했다. 원격 기본 주소로 실제 배포하려면 원격 인증서가 유효해야 한다. [Android 에뮬레이터 네트워크 주소](https://developer.android.com/studio/run/emulator-networking-address)

- 첫 로컬 APK에서 에뮬레이터 가입에 성공했다. Tomcat에서 닉네임 및 이메일 확인 200, 가입 201, 로그인 200을 확인했다. 다만 직후 `GET /v8/members/me`는 401을 반환했다. Flutter AuthInterceptor가 JWT 전송 대상 호스트를 원격 주소로 고정한 것이 원인이었다. 설정된 백엔드의 스킴·호스트·포트가 일치하는 보호 경로에만 JWT를 붙이도록 수정했다.
- Android 릴리스 Lint가 네트워크 설정의 `includeSubdomains` 명시를 요구했다. `false`를 지정해 에뮬레이터 주소 한 곳으로 제한했다.

| 요청 | 로컬 API 계약 |
| --- | --- |
| `GET /v8/members/nickname/{닉네임}` | HTTP 200, `{"available":true}` 또는 `{"available":false}` |
| `GET /v8/members/email/{이메일}` | HTTP 200, 동일한 `available` 응답 형태 |
| `POST /v8/members` | HTTP 201, `result.memberId` |
| `POST /v8/auth/login` | HTTP 200, `result.accessToken` |

재실행 시 백엔드 프로젝트에서 기존 `.env`의 `DB_PASSWORD`를 Spring 프로세스 환경의 `SPRING_DATASOURCE_PASSWORD`로 제공하고, 기존 JWT 환경 설정을 로드한 뒤 아래 명령을 실행한다. 이번 실행에 사용한 로컬 보조 스크립트와 Spring 및 Tomcat 로그는 Git에서 제외되는 `build/backend-local/`에 있다.

```powershell
.\gradlew.bat bootRun '--args=--server.address=127.0.0.1 --server.port=8080 --server.servlet.context-path=/v8'
```

week10 에뮬레이터용 릴리스 명령은 아래와 같다.

```powershell
flutter build apk --release --dart-define=MOVIELOG_BASE_URL=http://10.0.2.2:8080
```

### 최종 에뮬레이터 검증

- `flutter analyze`는 문제 없이 완료했고 `flutter test`는 1개 통과했다. 로컬 주소를 지정한 릴리스 APK는 79.5초에 빌드됐다. 산출물은 55,121,803바이트다.
- `apksigner verify --verbose --print-certs`의 APK Signature Scheme v2 검증과 업로드 키 SHA-256 대조가 성공했다. `aapt dump xmltree`에서 패키징된 Manifest의 INTERNET 권한과 Network Security Configuration을 확인했다.
- `emulator-5554`에 덮어 설치하고 콜드 스타트에 성공했다. 실제 화면에서 닉네임·이메일 사용 가능 확인, 가입 완료 후 로그인 화면 복귀, 로그인 후 홈 진입, 앱 재실행 시 세션 복원, 로그아웃을 확인했다.
- Tomcat 액세스 로그에서 닉네임·이메일 GET 200, 회원가입 POST 201, 로그인 POST 200, 로그인 직후와 앱 재실행의 `GET /v8/members/me` 200을 확인했다. 가입에 사용한 닉네임을 같은 서버에 재조회했을 때 HTTP 200과 `available: false`가 반환됐다.
- 테스트 검증용 회원 2개가 로컬 MySQL에 생성됐다. 에뮬레이터는 로그아웃 후 로그인 화면으로 돌아왔으며 Spring Boot와 MySQL80은 실행 중이다.

## 트러블슈팅

| 이슈 | 문제 | 해결 | 참고 |
| --- | --- | --- | --- |
| 의존성 충돌 | package_info_plus 10.2.2와 flutter_secure_storage 9.2.4의 win32 제약이 충돌 | package_info_plus 9.0.1 적용 | [package_info_plus](https://pub.dev/packages/package_info_plus/versions/9.0.1) |
| Android 12 아이콘 잘림 | 시스템 스플래시는 원형으로 마스킹 | 중앙 여백이 있는 투명 원본 적용 | [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) |
| TMDB 로고 | 기존 자산에 공식 로고가 없음 | TMDB의 공식 Alt short (blue) SVG 적용 | [TMDB 로고 가이드](https://www.themoviedb.org/about/logos-attribution) |
| Gradle Metaspace 부족 | 기본 Metaspace 384 MB에서 첫 릴리스 빌드 데몬이 중단 | week10 Gradle의 JVM 힙을 2 GB, Metaspace를 768 MB로 설정하고 워커를 2개로 제한한 뒤 재빌드 | [Gradle 빌드 환경](https://docs.gradle.org/current/userguide/build_environment.html) |
| 최초 빌드 시 기기 미연결 | 당시 SDK adb에 Android 기기가 표시되지 않음 | 에뮬레이터 연결 후 기존 APK 설치 및 콜드 스타트 검증 완료 | [Android adb](https://developer.android.com/tools/adb) |

## 커밋 및 PR 초안

- 커밋 메시지 `feat: prepare MovieLog Android release for week 10`
- PR 제목 `[Dori] 10주차 MovieLog Android 릴리스`
- PR 본문

> ### 변경 사항
> - Dori/week10에 MovieLog 1.0.0+1 릴리스 프로젝트 추가
> - 런처 및 Adaptive Icon, Android 네이티브 스플래시 적용
> - 마이페이지의 앱 정보 화면에 설치 버전과 TMDB 출처 표시
> - Android 업로드 키 서명 구성과 로컬 비밀 파일 제외 규칙 추가
>
> ### 검증
> - 정적 분석, 위젯 테스트, APK 빌드 및 서명 상태는 WEEK10_REPORT.md에 기록
> - Android 에뮬레이터에서 설치, 두 차례 콜드 스타트, 로그인 화면 진입 확인. 인증 이후 동작 및 시각 검증은 대기

## 학습 후기 초안

Android 스플래시 리소스가 Flutter 초기화 전에 표시되고, JWT 확인 화면은 초기화 이후 동작한다는 것을 확인했다. Android 12의 원형 마스크를 고려해 같은 심볼에 충분한 여백을 주었다. 릴리스 서명은 앱 이름이나 인증서 이름만으로 판단할 수 없으므로 APK와 업로드 키의 SHA-256 지문을 비교하는 절차를 정리했다. 로컬 환경 변수 파일을 Git에서 제외해도 APK에 번들링한 값은 추출될 수 있다는 점도 배웠다.