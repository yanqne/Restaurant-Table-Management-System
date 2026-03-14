# Luồng Đăng Nhập Role-Based

## Flow Chart (Text-based)

```
┌─────────────────┐
│   Login Screen  │
└─────────┬───────┘
          │
          ▼
    ┌──────────┐
    │ User nhập │
    │ email &  │
    │ password │
    └─────┬────┘
          │
          ▼
    ┌──────────┐
    │ Validation│
    │ (không để │
    │  trống)   │
    └─────┬────┘
          │
          ▼
    ┌──────────┐
    │ AuthService│
    │ .signIn() │
    └─────┬────┘
          │
          ▼
    ┌──────────┐
    │ Thành công?│
    └─────┬────┘
          │
    ┌────▼────┐
    │   Có    │
    └────┬────┘
          │
          ▼
    ┌──────────┐
    │UserController│
    │.loadUser() │
    └─────┬────┘
          │
          ▼
    ┌──────────┐
    │ Lấy role │
    │ từ user  │
    └─────┬────┘
          │
          ▼
    ┌──────────┐
    │ role ==  │
    │ 'admin'? │
    └─────┬────┘
          │
    ┌────▼────┐
    │   Có    │
    └────┬────┘
          │
          ▼
    ┌──────────┐
    │ Redirect │
    │ to /admin│
    │ (Admin   │
    │ HomePage)│
    └──────────┘
          │
          │
    ┌────▼────┐
    │   Không │
    └────┬────┘
          │
          ▼
    ┌──────────┐
    │ Redirect │
    │ to /home │
    │ (Home    │
    │ Screen)  │
    └──────────┘
```

## Chi tiết từng bước

### 1. Login Screen
- User nhập email và password
- Validation: Kiểm tra không để trống
- Gọi `AuthService.signInWithEmailPassword()`

### 2. Authentication
- AuthService xử lý đăng nhập với Firebase
- Trả về kết quả: `success` hoặc `error`

### 3. Nếu đăng nhập thành công
- Gọi `UserController.loadUser()` để load user data
- Lấy role từ user data
- Redirect dựa trên role:
  - `role == 'admin'` → `/admin` (AdminHomePage)
  - `role != 'admin'` → `/home` (HomeScreen)

### 4. Nếu đăng nhập thất bại
- Hiển thị snackbar lỗi
- Vẫn ở login screen

## Code Flow

```dart
// 1. Validation
if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
  // Show error snackbar
  return;
}

// 2. Authentication
final result = await _authService.signInWithEmailPassword(
  _emailController.text.trim(),
  _passwordController.text.trim(),
);

// 3. Handle result
if (result.success) {
  // Load user data
  await UserController.to.loadUser();
  
  // Get role and redirect
  final role = UserController.to.role;
  if (role == 'admin') {
    Get.offAllNamed(AppRoutes.adminHome);
  } else {
    Get.offAllNamed(AppRoutes.home);
  }
} else {
  // Show error
  Get.snackbar('Error', result.message);
}
```

## Security Features

### 1. Role-based Redirect
- Admin → Admin Panel
- User/Staff → User Home
- Tự động redirect dựa trên role

### 2. Middleware Protection
- Admin pages được bảo vệ bởi `RoleMiddleware("admin")`
- Chỉ user có role "admin" mới truy cập được
- User thường bị chặn truy cập admin pages

### 3. Session Management
- UserController quản lý session
- Tự động load user data khi đăng nhập
- Clear user data khi logout

## Error Handling

### 1. Validation Errors
- Email/password trống → Snackbar warning
- Không gọi API nếu validation fail

### 2. Authentication Errors
- Sai email/password → Snackbar error
- Network error → Snackbar error
- Firebase error → Snackbar error

### 3. Data Loading Errors
- Không load được user data → Fallback to home
- Role không xác định → Treat as user

## Testing Checklist

- [ ] User login → HomeScreen
- [ ] Admin login → AdminHomePage  
- [ ] Wrong credentials → Error message
- [ ] Empty fields → Validation error
- [ ] Logout → Back to LoginScreen
- [ ] Role protection → Middleware blocks access
- [ ] Session persistence → Stay logged in

