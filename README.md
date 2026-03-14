# Flutter Booking Table App

Ứng dụng đặt bàn nhà hàng được xây dựng bằng Flutter với Firebase Authentication và Google Sign-In.

## Tính năng

- ✅ Đăng nhập bằng Google
- ✅ Quản lý trạng thái đăng nhập với GetX
- ✅ Lưu trữ dữ liệu người dùng trên Firestore
- ✅ Giao diện đẹp và responsive
- ✅ Hỗ trợ đa nền tảng (Android, iOS, Web)

## Cài đặt

### 1. Cài đặt dependencies

```bash
flutter pub get
```

### 2. Cấu hình Firebase

#### Android
1. Tạo project trên [Firebase Console](https://console.firebase.google.com/)
2. Thêm ứng dụng Android với package name: `com.example.flutter_bookingtable`
3. Tải file `google-services.json` và đặt vào `android/app/`
4. Cập nhật `android/app/build.gradle` với plugin Google Services

#### iOS
1. Thêm ứng dụng iOS vào Firebase project
2. Tải file `GoogleService-Info.plist` và đặt vào `ios/Runner/`
3. Cập nhật `ios/Runner/Info.plist` với URL scheme từ `REVERSED_CLIENT_ID`

#### Web
1. Thêm ứng dụng Web vào Firebase project
2. Cập nhật `web/index.html` với cấu hình Firebase

### 3. Cấu hình Google Sign-In

1. Bật Google Sign-In trong Firebase Authentication
2. Cập nhật SHA-1 fingerprint cho Android (nếu cần)
3. Cập nhật Bundle ID cho iOS

### 4. Chạy ứng dụng

```bash
flutter run
```

## Cấu trúc dự án

```
lib/
├── controllers/
│   └── auth_controller.dart      # Controller xử lý authentication
├── pages/
│   ├── sign_in/
│   │   └── sign_in.dart         # Trang đăng nhập
│   └── home/
│       └── home_page.dart       # Trang chính sau đăng nhập
└── main.dart                    # Entry point của ứng dụng
```

## Sử dụng

1. **Khởi chạy**: Ứng dụng sẽ kiểm tra trạng thái đăng nhập
2. **Đăng nhập**: Nhấn nút "Đăng nhập với Google" để xác thực
3. **Trang chính**: Sau khi đăng nhập thành công, hiển thị thông tin người dùng
4. **Đăng xuất**: Nhấn nút logout trên AppBar

## Dependencies chính

- `get: ^4.6.6` - State management và routing
- `firebase_core: ^2.24.2` - Firebase core functionality
- `firebase_auth: ^4.15.3` - Firebase Authentication
- `google_sign_in: ^6.1.6` - Google Sign-In
- `cloud_firestore: ^4.13.6` - Cloud Firestore database

## Lưu ý

- Đảm bảo đã cấu hình đúng Firebase project
- Kiểm tra quyền internet trên thiết bị
- Test trên cả Android và iOS để đảm bảo hoạt động tốt

## Hỗ trợ

Nếu gặp vấn đề, hãy kiểm tra:
1. Cấu hình Firebase
2. Dependencies trong `pubspec.yaml`
3. Log lỗi trong console
4. Quyền internet và Google Play Services