import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Muhandislik Kalkulyatori',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '0';
  bool _isScientificMode = false;
  bool _isDarkMode = false;
  List<String> _history = [];

  // Tugmalar ro'yxati
  final List<String> _basicButtons = [
    'C', '(', ')', '/',
    '7', '8', '9', '*',
    '4', '5', '6', '-',
    '1', '2', '3', '+',
    '0', '.', '⌫', '=',
  ];

  final List<String> _scientificButtons = [
    'sin', 'cos', 'tan', 'ln',
    'log', 'sqrt', '^', 'π',
    'e', '!', '%', 'abs',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: const Text('Muhandislik Kalkulyatori'),
        actions: [
          IconButton(
            icon: Icon(_isScientificMode ? Icons.science : Icons.calculate),
            onPressed: () {
              setState(() {
                _isScientificMode = !_isScientificMode;
              });
            },
            tooltip: 'Ilmiy rejim',
          ),
          IconButton(
            icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
            },
            tooltip: 'Mavzu',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showHistory,
            tooltip: 'Tarix',
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          return Column(
            children: [
              // Displey qismi
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  alignment: Alignment.bottomRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          _expression,
                          style: TextStyle(
                            fontSize: 24,
                            color: _isDarkMode ? Colors.grey[400] : Colors.grey[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          _result,
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: _isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tugmalar qismi
              Expanded(
                flex: 5,
                child: orientation == Orientation.portrait
                    ? _buildPortraitLayout()
                    : _buildLandscapeLayout(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        if (_isScientificMode)
          Expanded(
            flex: 2,
            child: _buildButtonGrid(_scientificButtons, 4),
          ),
        Expanded(
          flex: 5,
          child: _buildButtonGrid(_basicButtons, 4),
        ),
      ],
    );
  }

  Widget _buildLandscapeLayout() {
    List<String> allButtons = [..._scientificButtons, ..._basicButtons];
    return _buildButtonGrid(allButtons, 8);
  }

  Widget _buildButtonGrid(List<String> buttons, int crossAxisCount) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.2,
      ),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        return _buildButton(buttons[index]);
      },
    );
  }

  Widget _buildButton(String text) {
    Color backgroundColor;
    Color textColor = _isDarkMode ? Colors.white : Colors.black;

    // Tugma ranglarini aniqlash
    if (text == '=') {
      backgroundColor = Colors.blue;
      textColor = Colors.white;
    } else if (text == 'C' || text == '⌫') {
      backgroundColor = Colors.red;
      textColor = Colors.white;
    } else if (_isOperator(text)) {
      backgroundColor = Colors.orange;
      textColor = Colors.white;
    } else if (_isScientificFunction(text)) {
      backgroundColor = Colors.green;
      textColor = Colors.white;
    } else {
      backgroundColor = _isDarkMode ? Colors.grey[800]! : Colors.white;
    }

    return ElevatedButton(
      onPressed: () => _onButtonPressed(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 3,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: text.length > 3 ? 16 : 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  bool _isOperator(String text) {
    return ['+', '-', '*', '/', '^', '%', '(', ')'].contains(text);
  }

  bool _isScientificFunction(String text) {
    return ['sin', 'cos', 'tan', 'ln', 'log', 'sqrt', 'abs', '!'].contains(text);
  }

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'C') {
        _expression = '';
        _result = '0';
      } else if (buttonText == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          if (_expression.isEmpty) {
            _result = '0';
          }
        }
      } else if (buttonText == '=') {
        _calculateResult();
      } else if (buttonText == 'π') {
        _expression += math.pi.toString();
      } else if (buttonText == 'e') {
        _expression += math.e.toString();
      } else if (_isScientificFunction(buttonText)) {
        _expression += '$buttonText(';
      } else {
        _expression += buttonText;
      }
    });
  }

  void _calculateResult() {
    try {
      String expressionToEvaluate = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '^');

      // Faktorial hisoblash
      expressionToEvaluate = _handleFactorial(expressionToEvaluate);

      // Matematik ifodani tahlil qilish
      Parser parser = Parser();
      Expression exp = parser.parse(expressionToEvaluate);

      ContextModel contextModel = ContextModel();

      double result = exp.evaluate(EvaluationType.REAL, contextModel);

      // Natijani formatlash
      if (result.isInfinite) {
        _result = 'Infinity';
      } else if (result.isNaN) {
        _result = 'Xato';
      } else {
        // Agar butun son bo'lsa, kasr qismini ko'rsatmaslik
        _result = result == result.toInt()
            ? result.toInt().toString()
            : result.toStringAsFixed(8).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }

      // Tarixga qo'shish
      if (_result != 'Xato' && _result != 'Infinity') {
        _history.insert(0, '$_expression = $_result');
        if (_history.length > 50) {
          _history.removeLast();
        }
      }
    } catch (e) {
      setState(() {
        _result = 'Xato: ${e.toString().split(':').last.trim()}';
      });
    }
  }

  String _handleFactorial(String expression) {
    // Faktorialni hisoblash
    RegExp factorialRegex = RegExp(r'(\d+)!');
    while (factorialRegex.hasMatch(expression)) {
      expression = expression.replaceAllMapped(factorialRegex, (match) {
        int number = int.parse(match.group(1)!);
        if (number > 20) {
          throw Exception('Faktorial uchun son juda katta');
        }
        int result = 1;
        for (int i = 2; i <= number; i++) {
          result *= i;
        }
        return result.toString();
      });
    }
    return expression;
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _isDarkMode ? Colors.grey[850] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hisoblash tarixi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      setState(() {
                        _history.clear();
                      });
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: _history.isEmpty
                    ? Center(
                  child: Text(
                    'Hali hisoblashlar yo\'q',
                    style: TextStyle(
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                )
                    : ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        _history[index],
                        style: TextStyle(
                          color: _isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      onTap: () {
                        String result = _history[index].split('=').last.trim();
                        setState(() {
                          _expression = result;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}