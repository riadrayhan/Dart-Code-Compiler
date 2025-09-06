import 'package:flutter/material.dart';

class CodeEditorScreen extends StatefulWidget {
  @override
  _CodeEditorScreenState createState() => _CodeEditorScreenState();
}

class _CodeEditorScreenState extends State<CodeEditorScreen> {
  TextEditingController _codeController = TextEditingController();
  String _output = "";
  Map<String, dynamic> variables = {};

  @override
  void initState() {
    super.initState();
    // Add sample code
    _codeController.text = '''// Example code:
int x = 10;
int y = 5;
var sum = x + y;
print(sum);
x = 20;
print(x * y);''';
  }

  void _simulateCodeExecution() {
    String code = _codeController.text;
    variables.clear(); // Clear previous variables
    setState(() {
      _output = ""; // Clear previous output
    });

    try {
      // Execute the code logic
      _executeCode(code);
    } catch (e) {
      setState(() {
        _output += "Error: $e\n";
      });
    }
  }

  void _executeCode(String code) {
    List<String> lines = code.split('\n');

    for (String line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('//')) {
        continue; // Skip empty lines and comments
      }

      try {
        if (line.startsWith('int ') || line.startsWith('double ') || line.startsWith('var ')) {
          _processVariableDeclaration(line);
        } else if (line.startsWith('print(')) {
          _processPrintStatement(line);
        } else if (line.contains('=')) {
          _processAssignment(line);
        } else {
          throw Exception("Invalid syntax: $line");
        }
      } catch (e) {
        setState(() {
          _output += "Error in line '$line': $e\n";
        });
      }
    }
  }

  void _processVariableDeclaration(String line) {
    RegExp declarationExp = RegExp(r'(int|double|var)\s+(\w+)\s*=\s*(.*);');
    var match = declarationExp.firstMatch(line);

    if (match != null) {
      String varName = match.group(2)!;
      String value = match.group(3)!;
      variables[varName] = _evaluateExpression(value);
    } else {
      throw Exception("Invalid variable declaration");
    }
  }

  void _processPrintStatement(String stmt) {
    RegExp printExp = RegExp(r'print\((.*)\);');
    var match = printExp.firstMatch(stmt);

    if (match != null) {
      String content = match.group(1)!;
      var result = _evaluateExpression(content);

      setState(() {
        _output += "${result.toString()}\n";
      });
    } else {
      throw Exception("Invalid print statement");
    }
  }

  void _processAssignment(String line) {
    RegExp assignmentExp = RegExp(r'(\w+)\s*=\s*(.*);');
    var match = assignmentExp.firstMatch(line);

    if (match != null) {
      String varName = match.group(1)!;
      String value = match.group(2)!;

      if (!variables.containsKey(varName)) {
        throw Exception("Variable '$varName' not declared");
      }

      variables[varName] = _evaluateExpression(value);
    } else {
      throw Exception("Invalid assignment");
    }
  }

  dynamic _evaluateExpression(String expr) {
    expr = expr.trim();

    // If it's a simple variable reference
    if (variables.containsKey(expr)) {
      return variables[expr];
    }

    // Try parsing as a number first
    var numericValue = double.tryParse(expr);
    if (numericValue != null) {
      return numericValue;
    }

    // Handle basic arithmetic operations
    RegExp operationExp = RegExp(r'(\w+|\d+\.?\d*)\s*([\+\-\*\/])\s*(\w+|\d+\.?\d*)');
    var match = operationExp.firstMatch(expr);

    if (match != null) {
      var left = match.group(1)!;
      var operator = match.group(2)!;
      var right = match.group(3)!;

      var leftValue = variables.containsKey(left) ? variables[left] : double.parse(left);
      var rightValue = variables.containsKey(right) ? variables[right] : double.parse(right);

      switch (operator) {
        case '+':
          return leftValue + rightValue;
        case '-':
          return leftValue - rightValue;
        case '*':
          return leftValue * rightValue;
        case '/':
          if (rightValue == 0) throw Exception("Division by zero");
          return leftValue / rightValue;
        default:
          throw Exception("Unsupported operator: $operator");
      }
    }

    throw Exception("Invalid expression: $expr");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Simple Code Editor"),
        actions: [
          IconButton(
            icon: Icon(Icons.cleaning_services),
            onPressed: () {
              setState(() {
                _codeController.clear();
                _output = "";
                variables.clear();
              });
            },
            tooltip: "Clear all",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _codeController,
                maxLines: 10,
                style: TextStyle(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: 'Enter your code here',
                  contentPadding: EdgeInsets.all(16),
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _simulateCodeExecution,
                  icon: Icon(Icons.play_arrow),
                  label: Text("Run Code"),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() => _output = "");
                  },
                  icon: Icon(Icons.clear),
                  label: Text("Clear Output"),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              "Output:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _output.isEmpty ? "No output" : _output,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}