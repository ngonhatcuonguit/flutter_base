# Flutter Base

Bộ khung cho Android và iOS dùng BLoC/Cubit, GetIt và Dio. App chạy được ngay khi chưa có backend. Màn hình cài đặt minh họa một luồng hoàn chỉnh từ giao diện đến lưu trữ, có tiếng Việt, tiếng Anh và chế độ theo hệ thống.

<p>
  <img src="docs/light.png" width="240" alt="Màn hình cài đặt ở giao diện sáng">
  <img src="docs/dark.png" width="240" alt="Màn hình cài đặt ở giao diện tối">
</p>

## Tạo dự án riêng

Dùng Flutter 3.41.6 và Dart 3.11.4 đi kèm Flutter. Chạy từ thư mục gốc của bản clone. Nếu máy có Dart cũ cài riêng, kiểm tra bằng `dart --version` và dùng `fvm dart` hoặc đường dẫn `bin/dart` trong Flutter SDK.

```sh
dart tool/create_app.dart ../my_app com.company.myapp "Ứng dụng mới"
cd ../my_app
flutter pub get
flutter run
```

Tên thư mục mới là tên package Dart. Tham số thứ hai đặt Android namespace, application ID và iOS bundle ID. Tham số cuối đặt tên hiển thị. Công cụ tạo thư mục mới, chỉ sao chép các tệp Git đang theo dõi và bỏ qua lịch sử Git, remote, công cụ khởi tạo cùng ảnh minh họa. Bạn có thể chạy `git init -b main` trong app mới để quản lý mã nguồn riêng.

## Chạy ứng dụng

Dùng phiên bản Flutter trong `.fvmrc`, JDK 17 và Android SDK 36. Với iOS, dùng Xcode và CocoaPods. App hỗ trợ Android từ API 24 và iOS từ 13. Nếu dùng FVM, thay `flutter` và `dart` bằng `fvm flutter` và `fvm dart`.

```sh
flutter pub get
flutter run
flutter run --flavor prod
```

| Flavor | Android và iOS | Cấu hình API mẫu |
| --- | --- | --- |
| `dev` mặc định | Tên có đuôi Dev, ID có đuôi `.dev` | `config/dev.example.json` |
| `prod` | Tên và ID chính | `config/prod.example.json` |

Hai bản có thể cài song song. Cả hai dùng `lib/main.dart` và lấy môi trường từ `appFlavor`. Trong Xcode, mở `ios/Runner.xcworkspace` và chọn scheme `dev` hoặc `prod`.

## Cấu hình API

Sao chép tệp mẫu thành `config/dev.json` hoặc `config/prod.json`. Đặt `API_BASE_URL` thành URL HTTPS của dự án, ví dụ `https://api.example.org/v1/`. `API_TIMEOUT_MS` mặc định là 15000. Khi URL trống, client trả `Failure.configuration` và không gửi yêu cầu.

```sh
flutter run --flavor dev --dart-define-from-file=config/dev.json
```

Các giá trị build có thể đọc được từ ứng dụng. Giữ khóa bí mật ở backend. Cất access token nhận trong phiên bằng `TokenStore`, xóa bằng `clear()` khi đăng xuất. Không lưu token trong SharedPreferences. Chỉ truyền `authenticated: true` cho API cần Bearer token. Client từ chối URL tuyệt đối và không đi theo redirect.

Ví dụ trong một data source nhận `ApiClient` qua constructor.

```dart
Future<DataState<int>> loadCount(ApiClient api) => api.request<int>(
  'items',
  query: {'limit': 10},
  authenticated: true,
  decode: (body) => (body as Map<String, dynamic>)['count'] as int,
);
```

Dùng `switch` trên `DataSuccess` và `DataFailed` trong Cubit. Tầng tính năng quyết định cách xử lý 401, làm mới phiên và thử lại. Truyền `CancelToken` của Dio cho yêu cầu cần hủy. Banner mạng chỉ phản ánh trạng thái kết nối của thiết bị. Luôn xử lý lỗi khi gửi yêu cầu.

## Thêm tính năng

| Thư mục trong `lib/` | Trách nhiệm |
| --- | --- |
| `base/`, `core/configs/` | Kiểu kết quả, lỗi, cấu hình ứng dụng và theme |
| `domain/` | Entity, hợp đồng repository và use case thuần Dart |
| `data/` | Repository cụ thể, giải mã và lưu dữ liệu |
| `services/` | HTTP, token, kết nối mạng và xử lý lỗi toàn ứng dụng |
| `common/`, `presentation/` | Widget chung, Cubit, màn hình, trạng thái tải, trống, lỗi và thử lại |
| `l10n/` | Chuỗi tiếng Việt và tiếng Anh trong tệp ARB |

1. Bắt đầu từ `domain/entities/app_settings.dart`, `domain/repository/settings_repository.dart` và `domain/usecases/load_settings.dart` để xem cách tách hợp đồng khỏi Flutter.
2. Viết repository trong `data/repositories/`. Thêm data source khi cần và truyền `ApiClient` từ `lib/injection_container.dart`.
3. Đăng ký dịch vụ dùng chung bằng `registerLazySingleton` và Cubit bằng `registerFactory`. Dùng `BlocProvider(create: ...)` ở màn hình sở hữu Cubit.
4. Khai báo route trong `lib/app.dart`. Đổi route `/` khi đã có màn hình chính. Thêm chuỗi vào cả hai tệp ARB, chạy `flutter gen-l10n`.
5. Thêm unit test và widget test trong `test/`. Dùng adapter giả cho API để test chạy ngoại tuyến.

Cài đặt được ghi theo thứ tự thay đổi. Khi không thể đọc cài đặt trong 3 giây, app chuyển về tiếng Việt và giao diện hệ thống. Nếu ghi lỗi, người dùng có thể thử lại. Có thể thay `reportError` ở điểm khởi động để tích hợp dịch vụ báo lỗi. Chưa bật Firebase, analytics, thông báo đẩy hay đăng nhập của nhà cung cấp nào.

## Kiểm tra

```sh
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug --flavor dev
flutter build ios --simulator --flavor dev
```

GitHub Actions chạy kiểm tra định dạng, phân tích tĩnh, test và build APK khi có pull request hoặc push vào `main`.

## Trước khi phát hành

- Kiểm tra tên, ID, icon, màn hình khởi động, phiên bản trong `pubspec.yaml`, cấu hình prod và quyền thiết bị. Chỉ thêm quyền khi tính năng cần dùng.
- Android đọc `android/key.properties` với bốn trường `storeFile`, `storePassword`, `keyAlias` và `keyPassword`. Dùng đường dẫn tuyệt đối cho `storeFile`. Khi thiếu tệp, bản release chưa ký. Lưu keystore bên ngoài repo.
- Trên iOS, cấu hình Team và provisioning của dự án trong Xcode. Lệnh `--no-codesign` bên dưới chỉ kiểm tra biên dịch. Dùng `flutter build ipa` với cấu hình ký hợp lệ để xuất bản.

```sh
flutter build appbundle --release --flavor prod --dart-define-from-file=config/prod.json
flutter build ios --release --flavor prod --no-codesign --dart-define-from-file=config/prod.json
```
