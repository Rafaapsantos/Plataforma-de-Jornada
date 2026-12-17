enum AdjustmentStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected');

  final String value;

  const AdjustmentStatus(this.value);

  static AdjustmentStatus fromValue(String? value) {
    return values.firstWhere(
      (status) => status.value == value,
      orElse: () => pending,
    );
  }
}
