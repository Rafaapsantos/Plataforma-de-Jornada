enum EntryType {
  clockIn('ClockIn'),
  breakStart('BreakStart'),
  breakEnd('BreakEnd'),
  clockOut('ClockOut');

  final String value;

  const EntryType(this.value);

  static EntryType fromValue(String? value) {
    return values.firstWhere(
      (type) => type.value == value,
      orElse: () => clockIn,
    );
  }
}
