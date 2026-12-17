enum UserRole {
  employee('Employee'),
  manager('Manager');

  final String value;

  const UserRole(this.value);

  static UserRole fromValue(String? value) {
    return values.firstWhere(
      (role) => role.value == value,
      orElse: () => employee,
    );
  }
}
