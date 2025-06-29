class Section {
  Section({
    required this.title,
    required this.isVisible,
    this.id,
    this.wordbookId,
    this.parentSectionId,
    this.orderIndex = 0,
  });

  factory Section.fromMap(Map<String, dynamic> map) {
    return Section(
      id: map['id'] as int?,
      wordbookId: map['wordbookId'] as int?,
      parentSectionId: map['parentSectionId'] as int?,
      title: map['title'] as String,
      isVisible: map['isVisible'] as int == 1,
      orderIndex: map['orderIndex'] as int? ?? 0,
    );
  }
  final int? id;
  final int? wordbookId;
  final int? parentSectionId;
  final String title;
  final bool isVisible;
  final int orderIndex;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wordbookId': wordbookId,
      'parentSectionId': parentSectionId,
      'title': title,
      'isVisible': isVisible ? 1 : 0,
      'orderIndex': orderIndex,
    };
  }

  Section copyWith({
    int? id,
    int? wordbookId,
    int? parentSectionId,
    String? title,
    bool? isVisible,
    int? orderIndex,
  }) {
    return Section(
      id: id ?? this.id,
      wordbookId: wordbookId ?? this.wordbookId,
      parentSectionId: parentSectionId ?? this.parentSectionId,
      title: title ?? this.title,
      isVisible: isVisible ?? this.isVisible,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }
}
