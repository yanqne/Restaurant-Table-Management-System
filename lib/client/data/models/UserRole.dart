enum UserRole {
  admin,
  user,
}

UserRole userRoleFromString(String s){
  switch(s) {
    case 'admin': return UserRole.admin;
    case 'user': return UserRole.user;
    default: return UserRole.user;
  }
}

String userRoleToKeyString(UserRole r) {
  switch (r) {
    case UserRole.admin: return 'admin';
    case UserRole.user: return 'user';
  }
}

String userRoleToString(UserRole r) {
  switch (r) {
    case UserRole.admin: return 'Admin';
    case UserRole.user: return 'Nhân viên';
  }
}