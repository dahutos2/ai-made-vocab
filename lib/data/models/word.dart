class Word {
  Word({
    required this.isVisible,
    this.id,
    this.wordbookId,
    this.sectionId,
    this.term,
    this.meaning,
    this.question,
    this.memo,
    this.orderIndex = 0,
  });

  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int?,
      wordbookId: map['wordbookId'] as int?,
      sectionId: map['sectionId'] as int?,
      term: map['term'] as String?,
      meaning: map['meaning'] as String?,
      question: map['question'] as String?,
      memo: map['memo'] as String?,
      isVisible: map['isVisible'] as int == 1,
      orderIndex: map['orderIndex'] as int? ?? 0,
    );
  }
  final int? id;
  final int? wordbookId;
  final int? sectionId;
  final String? term; // 単語
  final String? meaning; // 意味
  final String? question; // 問題文
  final String? memo; // メモ
  final bool isVisible;
  final int orderIndex;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wordbookId': wordbookId,
      'sectionId': sectionId,
      'term': term,
      'meaning': meaning,
      'question': question,
      'memo': memo,
      'isVisible': isVisible ? 1 : 0,
      'orderIndex': orderIndex,
    };
  }

  Word copyWith({
    int? id,
    int? wordbookId,
    int? sectionId,
    String? term,
    String? meaning,
    String? question,
    String? memo,
    bool? isVisible,
    int? orderIndex,
  }) {
    return Word(
      id: id ?? this.id,
      wordbookId: wordbookId ?? this.wordbookId,
      sectionId: sectionId ?? this.sectionId,
      term: term ?? this.term,
      meaning: meaning ?? this.meaning,
      question: question ?? this.question,
      memo: memo ?? this.memo,
      isVisible: isVisible ?? this.isVisible,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }
}
