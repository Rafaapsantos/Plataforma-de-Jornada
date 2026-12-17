class Company {
  final String name;

  const Company({required this.name});

  factory Company.fromJson(Map<String, Object?> json) {
    return Company(name: json['name'] as String);
  }

  String get initials {
    final words = name
        .split(RegExp(r'\s+'))
        .where((word) => RegExp(r'^\p{L}', unicode: true).hasMatch(word));
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }

  Map<String, Object?> toJson() => {'name': name};
}
