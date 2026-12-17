enum ShiftState {
  working('Working'),
  onBreak('OnBreak'),
  closed('Closed'),
  incomplete('Incomplete');

  final String value;

  const ShiftState(this.value);

  static ShiftState fromValue(String? value) {
    return values.firstWhere(
      (state) => state.value == value,
      orElse: () => closed,
    );
  }
}
