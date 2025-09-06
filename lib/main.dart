import 'package:flutter/material.dart';
import 'code_editor.dart';

void main() {
  runApp(CodeEditorApp());
}

class CodeEditorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      home: CodeEditorScreen(),
    );
  }
}

