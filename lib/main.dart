import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool isDarkTheme = true; // Default to dark theme

  void toggleTheme() {
    setState(() {
      isDarkTheme = !isDarkTheme;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: isDarkTheme 
        ? ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF1A1A2E), // Dark blue-black
          )
        : ThemeData.light().copyWith(
            scaffoldBackgroundColor: Colors.grey[100],
          ),
      home: CalculatorScreen(
        isDarkTheme: isDarkTheme,
        onThemeToggle: toggleTheme,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final bool isDarkTheme;
  final VoidCallback onThemeToggle;

  const CalculatorScreen({
    super.key,
    required this.isDarkTheme,
    required this.onThemeToggle,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  String firstOperand = '';
  String operator = '';
  bool shouldResetDisplay = false;

  void onButtonPressed(String value) {
    setState(() {
      // Feature 2: Clear/AC Button
      if (value == 'AC') {
        clearAll();
        return;
      }
      if (value == 'C') {
        clearEntry();
        return;
      }

      // Handle numbers
      if ('0123456789'.contains(value)) {
        if (display == '0' || shouldResetDisplay) {
          display = value;
          shouldResetDisplay = false;
        } else {
          display += value;
        }
      }

      // Handle operators
      if ('+-*/'.contains(value)) {
        if (operator.isEmpty) {
          firstOperand = display;
          operator = value;
          shouldResetDisplay = true;
        } else {
          calculate();
          firstOperand = display;
          operator = value;
          shouldResetDisplay = true;
        }
      }

      // Handle equals
      if (value == '=') {
        if (operator.isNotEmpty && firstOperand.isNotEmpty) {
          calculate();
          operator = '';
          firstOperand = '';
        }
      }
    });
  }

  void clearAll() {
    display = '0';
    firstOperand = '';
    operator = '';
    shouldResetDisplay = false;
  }

  void clearEntry() {
    display = '0';
  }

  // Feature 3: Error Handling
  void calculate() {
    try {
      double num1 = double.parse(firstOperand);
      double num2 = double.parse(display);
      double result = 0;

      switch (operator) {
        case '+':
          result = num1 + num2;
          break;
        case '-':
          result = num1 - num2;
          break;
        case '*':
          result = num1 * num2;
          break;
        case '/':
          // Error handling: Division by zero
          if (num2 == 0) {
            display = 'Error';
            shouldResetDisplay = true;
            return;
          }
          result = num1 / num2;
          break;
      }

      // Format result
      if (result == result.toInt()) {
        display = result.toInt().toString();
      } else {
        display = result.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      }
      shouldResetDisplay = true;
    } catch (e) {
      // Error handling: Invalid operations
      display = 'Error';
      shouldResetDisplay = true;
    }
  }

  Widget buildButton(String text, {Color? color, Color? textColor, int flex = 1}) {
    // Purple buttons for numbers, different colors for operators
    final Color purpleColor = const Color(0xFF6C5CE7); // Nice purple
    
    Color bgColor;
    if (color != null) {
      bgColor = color;
    } else {
      bgColor = purpleColor; // Default purple for number buttons
    }
    
    final txtColor = textColor ?? Colors.white;
    
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Material(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onButtonPressed(text),
            child: Container(
              height: 70,
              alignment: Alignment.center,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: txtColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E), // Dark background
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E), // Slightly lighter dark
        title: const Text(
          'Calculator',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // Feature 1: Theme Toggle
          IconButton(
            icon: Icon(
              widget.isDarkTheme ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
      body: Column(
        children: [
          // Display
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Text(
                display,
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          
          // Buttons
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(children: [
                    buildButton('AC', color: Colors.orange), // Clear All
                    buildButton('C', color: Colors.orange),  // Clear Entry
                    buildButton('/', color: const Color(0xFF00D9FF)), // Cyan operator
                    buildButton('*', color: const Color(0xFF00D9FF)),
                  ]),
                  Row(children: [
                    buildButton('7'), // Purple
                    buildButton('8'),
                    buildButton('9'),
                    buildButton('-', color: const Color(0xFF00D9FF)),
                  ]),
                  Row(children: [
                    buildButton('4'),
                    buildButton('5'),
                    buildButton('6'),
                    buildButton('+', color: const Color(0xFF00D9FF)),
                  ]),
                  Row(children: [
                    buildButton('1'),
                    buildButton('2'),
                    buildButton('3'),
                    buildButton('=', color: Colors.green), // Only one equals button
                  ]),
                  Row(children: [
                    buildButton('0', flex: 2), // 0 takes 2 spaces
                
                    
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}