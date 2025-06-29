class DummyOption {
  DummyOption({
    required this.optionText,
    this.id,
    this.wordbookId,
    this.sectionId,
  });

  factory DummyOption.fromMap(Map<String, dynamic> map) {
    return DummyOption(
      id: map['id'] as int?,
      wordbookId: map['wordbookId'] as int?,
      sectionId: map['sectionId'] as int?,
      optionText: map['optionText'] as String,
    );
  }

  final int? id;
  final int? wordbookId;
  final int? sectionId;
  final String optionText;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wordbookId': wordbookId,
      'sectionId': sectionId,
      'optionText': optionText,
    };
  }

  DummyOption copyWith({
    int? id,
    int? wordbookId,
    int? sectionId,
    String? optionText,
  }) {
    return DummyOption(
      id: id ?? this.id,
      wordbookId: wordbookId ?? this.wordbookId,
      sectionId: sectionId ?? this.sectionId,
      optionText: optionText ?? this.optionText,
    );
  }
}
