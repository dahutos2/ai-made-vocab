import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../data/models/word.dart';

// 実運用に耐えられるよう、CSVの読み書きを行うクラス
// 文字コードやエラー処理など必要に応じて更に拡張可能です
class CSVImporterExporter {
  /// 指定された単語リストをCSVファイルに書き出します。
  /// [filename]は拡張子を含まないファイル名で指定してください（例: "my_words"）。
  /// 実際は "[filename].csv" という名前でDocumentsフォルダに出力されます。
  Future<File> exportWordsToCSV(List<Word> words, String filename) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/$filename.csv';
    final file = File(path);

    final sb = StringBuffer();
    sb.writeln('Term,Meaning,Question,Memo,IsVisible');
    for (final w in words) {
      final term = (w.term ?? '').replaceAll('"', '""');
      final meaning = (w.meaning ?? '').replaceAll('"', '""');
      final question = (w.question ?? '').replaceAll('"', '""');
      final memo = (w.memo ?? '').replaceAll('"', '""');
      final visibility = w.isVisible ? 1 : 0;
      // CSVではフィールドをダブルクォートで囲み、内部の"は""とする
      sb.writeln('"$term","$meaning","$question","$memo","$visibility"');
    }

    return file.writeAsString(sb.toString());
  }

  /// CSVファイルを読み込み、Wordリストとして返します。
  /// この関数はファイルをパースしてWordオブジェクト化するだけなので、
  /// 呼び出し元でDB保存などを行ってください。
  /// CSVの1行目はヘッダーとして扱いスキップしています。
  Future<List<Word>> importWordsFromCSV(
    File file,
    int wordbookId, {
    int? sectionId,
  }) async {
    final content = await file.readAsString();
    final lines = content.split('\n').skip(1); // skip header
    final List<Word> words = [];

    for (final line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) continue;
      final columns = _parseCsvLine(trimmedLine);
      // Term, Meaning, Question, Memo, IsVisible の5列と仮定
      if (columns.length < 5) continue;

      final term = columns[0];
      final meaning = columns[1];
      final question = columns[2];
      final memo = columns[3];
      final isVisible = columns[4].trim() == '1';

      words.add(
        Word(
          wordbookId: wordbookId,
          sectionId: sectionId,
          term: term.isNotEmpty ? term : null,
          meaning: meaning.isNotEmpty ? meaning : null,
          question: question.isNotEmpty ? question : null,
          memo: memo.isNotEmpty ? memo : null,
          isVisible: isVisible,
        ),
      );
    }

    return words;
  }

  /// CSVの1行を正しく分割します。ダブルクォート対応
  /// フィールド内にカンマがある場合や"がある場合などにも対処
  List<String> _parseCsvLine(String line) {
    final regex = RegExp(r'(?:\"([^\"]*)\")|([^,]+)');
    // group(1)がダブルクォートで囲まれた文字列
    // group(2)が通常の文字列
    final matches = regex.allMatches(line);
    final fields = <String>[];
    for (final m in matches) {
      // ダブルクォート有無どちらかを使う
      final field = (m.group(1) != null) ? m.group(1)! : m.group(2)!;
      // ダブルクォートで囲まれている場合、内部の""を"に戻す
      fields.add(field.replaceAll('""', '"'));
    }
    return fields;
  }
}
