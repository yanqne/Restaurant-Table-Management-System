# Hướng dẫn chức năng Đăng xuất

## Tổng quan
Đã cải thiện chức năng đăng xuất với UX tốt hơn và tái sử dụng code.

## Tính năng chính

### 1. Dialog xác nhận
- Hiển thị dialog xác nhận trước khi đăng xuất
- Có nút "Hủy" và "Đăng xuất"
- Nút "Đăng xuất" có màu đỏ để cảnh báo

### 2. Loading indicator
- Hiển thị loading spinner khi đang xử lý đăng xuất
- Không thể đóng dialog loading (barrierDismissible: false)

### 3. Thông báo kết quả
- **Thành công**: Snackbar màu xanh với thông báo thành công
- **Lỗi**: Snackbar màu đỏ với thông báo lỗi chi tiết

### 4. Redirect tự động
- Sau khi đăng xuất thành công, tự động chuyển về login screen
- Sử dụng `Get.offAllNamed()` để xóa tất cả route cũ

## Cấu trúc code

### LogoutWidget (lib/client/widgets/logout_widget.dart)
Widget chung để tái sử dụng chức năng đăng xuất:

```dart
// Hiển thị dialog đăng xuất
LogoutWidget.showLogoutDialog(
  title: 'Xác nhận đăng xuất',
  content: 'Bạn có chắc chắn muốn đăng xuất?',
  successMessage: 'Bạn đã đăng xuất thành công',
);

// Tạo nút đăng xuất
LogoutWidget.logoutButton(
  onPressed: () => _showLogoutDialog(),
  tooltip: 'Đăng xuất',
);
```

### Sử dụng trong HomeScreen
- Nút đăng xuất trong AppBar
- Dialog xác nhận với thông báo phù hợp cho user

### Sử dụng trong AdminHomePage
- Nút đăng xuất trong AppBar
- Dialog xác nhận với thông báo phù hợp cho admin

## Luồng hoạt động

1. **User click nút đăng xuất**
   - Hiển thị dialog xác nhận

2. **User xác nhận đăng xuất**
   - Hiển thị loading spinner
   - Gọi `UserController.signOut()`
   - Đóng loading spinner

3. **Xử lý kết quả**
   - **Thành công**: 
     - Redirect về login screen
     - Hiển thị snackbar thành công
   - **Lỗi**:
     - Hiển thị snackbar lỗi
     - Không redirect

## Lợi ích

### 1. UX tốt hơn
- Xác nhận trước khi đăng xuất tránh đăng xuất nhầm
- Loading indicator cho biết đang xử lý
- Thông báo rõ ràng về kết quả

### 2. Code tái sử dụng
- `LogoutWidget` có thể dùng ở nhiều nơi
- Logic đăng xuất tập trung ở một chỗ
- Dễ maintain và cập nhật

### 3. Error handling
- Xử lý lỗi đầy đủ
- Thông báo lỗi chi tiết
- Không crash app khi có lỗi

## Cách sử dụng

### Trong bất kỳ screen nào:
```dart
// Import widget
import 'package:flutter_bookingtable/client/widgets/logout_widget.dart';

// Sử dụng nút đăng xuất
LogoutWidget.logoutButton(
  onPressed: () {
    LogoutWidget.showLogoutDialog(
      title: 'Xác nhận đăng xuất',
      content: 'Bạn có chắc chắn muốn đăng xuất?',
      successMessage: 'Bạn đã đăng xuất thành công',
    );
  },
);
```

### Tùy chỉnh thông báo:
```dart
LogoutWidget.showLogoutDialog(
  title: 'Đăng xuất khỏi admin panel',
  content: 'Bạn có chắc chắn muốn đăng xuất khỏi admin panel?',
  successMessage: 'Bạn đã đăng xuất khỏi admin panel',
);
```

