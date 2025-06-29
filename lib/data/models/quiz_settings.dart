enum AnswerType {
  multipleChoice('multiple_choice'),
  textInput('text_input');

  const AnswerType(this.value);

  factory AnswerType.fromString(String value) {
    return AnswerType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AnswerType.multipleChoice,
    );
  }

  final String value;
}

class QuizSettings {
  QuizSettings({
    this.id,
    this.wordbookId,
    this.sectionId,
    this.isRandom = false,
    this.isReversed = false,
    this.onlyVisible = true,
    this.answerType = AnswerType.multipleChoice,
    this.timeLimit,
    this.questionCount,
  });

  factory QuizSettings.fromMap(Map<String, dynamic> map) {
    return QuizSettings(
      id: map['id'] as int?,
      wordbookId: map['wordbookId'] as int?,
      sectionId: map['sectionId'] as int?,
      isRandom: map['isRandom'] as int == 1,
      isReversed: map['isReversed'] as int == 1,
      onlyVisible: map['onlyVisible'] as int == 1,
      answerType: AnswerType.fromString(map['answerType'] as String),
      timeLimit: map['timeLimit'] as int?,
      questionCount: map['questionCount'] as int?,
    );
  }

  final int? id;
  final int? wordbookId;
  final int? sectionId;
  final bool isRandom;
  final bool isReversed;
  final bool onlyVisible;
  final AnswerType answerType;
  final int? timeLimit;
  final int? questionCount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wordbookId': wordbookId,
      'sectionId': sectionId,
      'isRandom': isRandom ? 1 : 0,
      'isReversed': isReversed ? 1 : 0,
      'onlyVisible': onlyVisible ? 1 : 0,
      'answerType': answerType.value,
      'timeLimit': timeLimit,
      'questionCount': questionCount,
    };
  }

  QuizSettings copyWith({
    int? id,
    int? wordbookId,
    int? sectionId,
    bool? isRandom,
    bool? isReversed,
    bool? onlyVisible,
    AnswerType? answerType,
    int? timeLimit,
    int? questionCount,
  }) {
    return QuizSettings(
      id: id ?? this.id,
      wordbookId: wordbookId ?? this.wordbookId,
      sectionId: sectionId ?? this.sectionId,
      isRandom: isRandom ?? this.isRandom,
      isReversed: isReversed ?? this.isReversed,
      onlyVisible: onlyVisible ?? this.onlyVisible,
      answerType: answerType ?? this.answerType,
      timeLimit: timeLimit ?? this.timeLimit,
      questionCount: questionCount ?? this.questionCount,
    );
  }
}
