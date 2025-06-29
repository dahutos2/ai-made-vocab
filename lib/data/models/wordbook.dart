class Wordbook {
  Wordbook({
    required this.title,
    required this.isVisible,
    this.id,
    this.orderIndex = 0,
  });

  factory Wordbook.fromMap(Map<String, dynamic> map) {
    return Wordbook(
      id: map['id'] as int?,
      title: map['title'] as String,
      isVisible: map['isVisible'] as int == 1,
      orderIndex: map['orderIndex'] as int? ?? 0,
    );
  }
  final int? id;
  final String title;
  final bool isVisible;
  final int orderIndex;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isVisible': isVisible ? 1 : 0,
      'orderIndex': orderIndex,
    };
  }

  Wordbook copyWith({
    int? id,
    String? title,
    bool? isVisible,
    int? orderIndex,
  }) {
    return Wordbook(
      id: id ?? this.id,
      title: title ?? this.title,
      isVisible: isVisible ?? this.isVisible,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }
}
