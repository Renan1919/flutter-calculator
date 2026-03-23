import 'package:calculator/enums/operation.type.dart';
import 'package:calculator/widgets/button.widget.dart';
import 'package:calculator/pages/historic.page.dart';
import 'package:flutter/material.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String displayNumber = '0';
  final List<String> historic =
      []; // Histórico de cálculos realizados

  void _updateDisplay(String newValue) {
    setState(() {
      displayNumber = newValue;
    });
  }

  void setOperationType(OperationTypeEnum newType) {
    _updateDisplay(displayNumber + newType.symbol);
  }

  void clear() {
    _updateDisplay('0');
  }

  void appendNumber(String stringNumber) {
    if (displayNumber == '0') {
      _updateDisplay(stringNumber);
    } else {
      _updateDisplay(displayNumber + stringNumber);
    }
  }

  void backspace() {
    if (displayNumber.length > 1) {
      _updateDisplay(displayNumber.substring(0, displayNumber.length - 1));
    } else {
      _updateDisplay('0');
    }
  }

  List<double> parseNumbers(String expression) {
    List<double> numbers = [];
    String currentNumber = '';
    for (int i = 0; i < expression.length; i++) {
      String char = expression[i];
      if (char == '+' || char == '-' || char == 'x' || char == '÷') {
        if (currentNumber.isNotEmpty) {
          numbers.add(double.parse(currentNumber));
          currentNumber = '';
        }
      } else {
        currentNumber += char;
      }
    }
    if (currentNumber.isNotEmpty) {
      numbers.add(double.parse(currentNumber));
    }
    return numbers;
  }

  List<OperationTypeEnum> getOperators(String expression) {
    List<OperationTypeEnum> operators = [];
    for (int i = 0; i < expression.length; i++) {
      String char = expression[i];
      if (char == '+') {
        operators.add(OperationTypeEnum.addition);
      } else if (char == '-') {
        operators.add(OperationTypeEnum.subtraction);
      } else if (char == 'x') {
        operators.add(OperationTypeEnum.multiplication);
      } else if (char == '÷') {
        operators.add(OperationTypeEnum.division);
      }
    }
    return operators;
  }

  void resolvePriorityOperations(
    List<double> numbers,
    List<OperationTypeEnum> operations,
  ) {
    for (int i = 0; i < operations.length; i++) {
      if (operations[i] == OperationTypeEnum.multiplication) {
        numbers[i] = numbers[i] * numbers[i + 1];
        numbers.removeAt(i + 1);
        operations.removeAt(i);
        i--;
      } else if (operations[i] == OperationTypeEnum.division) {
        numbers[i] = numbers[i] / numbers[i + 1];
        numbers.removeAt(i + 1);
        operations.removeAt(i);
        i--;
      }
    }
  }

  double resolveAdditionAndSubtraction(
    List<double> numbers,
    List<OperationTypeEnum> operations,
  ) {
    double result = numbers[0];
    for (int i = 0; i < operations.length; i++) {
      if (operations[i] == OperationTypeEnum.addition) {
        result += numbers[i + 1];
      } else if (operations[i] == OperationTypeEnum.subtraction) {
        result -= numbers[i + 1];
      }
    }
    return result;
  }

  void calculate() {
    // Tratamento de erro básico (Try-Catch) para evitar crash se a conta for inválida
    try {
      String expression = displayNumber.replaceAll(',', '.');
      if (expression.endsWith('+') ||
          expression.endsWith('-') ||
          expression.endsWith('x') ||
          expression.endsWith('÷')) {
        return; // Não calcula se estiver incompleto
      }

      List<double> numbers = parseNumbers(expression);
      List<OperationTypeEnum> operations = getOperators(expression);

      resolvePriorityOperations(numbers, operations);
      final result = resolveAdditionAndSubtraction(numbers, operations);

      // Formatação para remover .0 desnecessário (ex: 5.0 vira 5)
      String resultString = result.toString();
      if (resultString.endsWith('.0')) {
        resultString = resultString.substring(0, resultString.length - 2);
      }

      setState(() {
        historic.add('$displayNumber = ${resultString.replaceAll('.', ',')}');
        displayNumber = resultString.replaceAll('.', ',');
      });
    } catch (e) {
      _updateDisplay('Erro');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoricPage(historic: historic),
                ),
              ).then((_) {
                // Atualiza a tela ao voltar, caso o histórico tenha sido limpo
                setState(() {});
              });
            },
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 200,
            width: double.maxFinite,
            color: Colors.black12,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Text(
                displayNumber,
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ButtonWidget(
                    text: 'C',
                    color: Colors.red,
                    onPressed: () {
                      clear();
                    },
                  ),
                  ButtonWidget(
                    color: Colors.orange,
                    text: "\u232B",
                    onPressed: () {
                      backspace();
                    },
                  ),
                  ButtonWidget(
                    text: "÷",
                    onPressed: () {
                      setOperationType(OperationTypeEnum.division);
                    },
                    color: Colors.blue,
                    textColor: Colors.white,
                  ),
                ],
              ),
              Row(
                children: [
                  ButtonWidget(
                    text: '7',
                    onPressed: () {
                      appendNumber('7');
                    },
                  ),
                  ButtonWidget(
                    text: '8',
                    onPressed: () {
                      appendNumber('8');
                    },
                  ),
                  ButtonWidget(
                    text: '9',
                    onPressed: () {
                      appendNumber('9');
                    },
                  ),
                  ButtonWidget(
                    text: 'x',
                    onPressed: () {
                      setOperationType(OperationTypeEnum.multiplication);
                    },
                    color: Colors.blue,
                    textColor: Colors.white,
                  ),
                ],
              ),
              Row(
                children: [
                  ButtonWidget(
                    text: '4',
                    onPressed: () {
                      appendNumber('4');
                    },
                  ),
                  ButtonWidget(
                    text: '5',
                    onPressed: () {
                      appendNumber('5');
                    },
                  ),
                  ButtonWidget(
                    text: '6',
                    onPressed: () {
                      appendNumber('6');
                    },
                  ),
                  ButtonWidget(
                    text: '-',
                    onPressed: () {
                      setOperationType(OperationTypeEnum.subtraction);
                    },
                    color: Colors.blue,
                    textColor: Colors.white,
                  ),
                ],
              ),
              Row(
                children: [
                  ButtonWidget(
                    text: '1',
                    onPressed: () {
                      appendNumber('1');
                    },
                  ),
                  ButtonWidget(
                    text: '2',
                    onPressed: () {
                      appendNumber('2');
                    },
                  ),
                  ButtonWidget(
                    text: '3',
                    onPressed: () {
                      appendNumber('3');
                    },
                  ),
                  ButtonWidget(
                    text: '+',
                    onPressed: () {
                      setOperationType(OperationTypeEnum.addition);
                    },
                    color: Colors.blue,
                    textColor: Colors.white,
                  ),
                ],
              ),
              Row(
                children: [
                  ButtonWidget(
                    text: '0',
                    onPressed: () {
                      appendNumber('0');
                    },
                  ),
                  ButtonWidget(
                    text: ',',
                    onPressed: () {
                      appendNumber(',');
                    },
                  ),
                  ButtonWidget(
                    text: '=',
                    onPressed: () {
                      calculate();
                    },
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
