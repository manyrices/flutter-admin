import 'package:flutter/widgets.dart';

extension TextEditingControllerExt on TextEditingController {
  /// 删除光标前的一个字素簇（代理对、组合 emoji 整体算一个）；
  /// 有选区时删除选区内容。
  void deleteBackward() {
    final selection = this.selection;
    final text = this.text;

    // 光标无效时退化为删除末尾
    if (!selection.isValid) {
      if (text.isEmpty) return;
      final newText = text.characters.skipLast(1).toString();
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
      return;
    }

    final start = selection.start;
    final end = selection.end;

    if (start != end) {
      final newText = text.replaceRange(start, end, '');
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start),
      );
      return;
    }

    if (start == 0) return;

    final deletedLength = text.substring(0, start).characters.last.length;
    final newText = text.replaceRange(start - deletedLength, start, '');
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start - deletedLength),
    );
  }

  /// 在光标处插入文本（有选区时替换选区）。
  void insertAtCursor(String textToInsert) {
    final text = this.text;
    final selection = this.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    final newText = text.replaceRange(start, end, textToInsert);
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + textToInsert.length),
    );
  }
}