class AppSettings {
  AppSettings({required this.settingKey, required this.settingValue, this.id});

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'] as int?,
      settingKey: map['settingKey'] as String,
      settingValue: map['settingValue'] as String,
    );
  }

  final int? id;
  final String settingKey;
  final String settingValue;

  Map<String, dynamic> toMap() {
    return {'id': id, 'settingKey': settingKey, 'settingValue': settingValue};
  }

  AppSettings copyWith({int? id, String? settingKey, String? settingValue}) {
    return AppSettings(
      id: id ?? this.id,
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
    );
  }
}
