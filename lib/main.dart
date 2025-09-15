import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const GameHomePage(),
    );
  }
}

class GameHomePage extends StatefulWidget {
  const GameHomePage({super.key});

  @override
  State<GameHomePage> createState() => _GameHomePageState();
}

class _GameHomePageState extends State<GameHomePage> {
  // Экран приветствия
  bool showWelcome = true;
  // Режим игры
  GameMode gameMode = GameMode.pvp; // по умолчанию игрок против игрока
  String robotPlayer = 'O'; // бот играет за O (человек за X)
  int? boardSize; // размер поля 3..9
  late List<List<String>> board; // '', 'X', 'O'
  String currentPlayer = 'X';
  bool gameOver = false;
  String? winner; // 'X', 'O' или 'Draw'

  final TextEditingController sizeController = TextEditingController(text: '3');

  @override
  void dispose() {
    sizeController.dispose();
    super.dispose();
  }

  // Инициализация новой партии на уже выбранном размере
  void _startNewRound() {
    if (boardSize == null) return;
    board = List.generate(
      boardSize!,
      (_) => List.filled(boardSize!, ''),
    );
    // Случайно выбираем первым X или O
    currentPlayer = Random().nextBool() ? 'X' : 'O';
    gameOver = false;
    winner = null;
    setState(() {});
    _maybeMakeRobotMove();
  }

  // Начать игру с указанным размером
  void _confirmSizeAndStart() {
    final parsed = int.tryParse(sizeController.text.trim());
    if (parsed == null || parsed < 3 || parsed > 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Размер должен быть числом от 3 до 9')),
      );
      return;
    }
    boardSize = parsed;
    _startNewRound();
  }

  void _handleTap(int row, int col) {
    if (gameOver) return;
    if (board[row][col].isNotEmpty) return;

    setState(() {
      board[row][col] = currentPlayer;
      if (_checkWin(currentPlayer)) {
        gameOver = true;
        winner = currentPlayer;
        _showResultDialog('$currentPlayer победил!');
      } else if (_isBoardFull()) {
        gameOver = true;
        winner = 'Draw';
        _showResultDialog('Ничья!');
      } else {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      }
    });

    _maybeMakeRobotMove();
  }

  bool _isBoardFull() {
    for (final row in board) {
      for (final cell in row) {
        if (cell.isEmpty) return false;
      }
    }
    return true;
  }

  bool _checkWin(String player) {
    final n = boardSize!;
    // строки
    for (int r = 0; r < n; r++) {
      bool all = true;
      for (int c = 0; c < n; c++) {
        if (board[r][c] != player) {
          all = false;
          break;
        }
      }
      if (all) return true;
    }
    // столбцы
    for (int c = 0; c < n; c++) {
      bool all = true;
      for (int r = 0; r < n; r++) {
        if (board[r][c] != player) {
          all = false;
          break;
        }
      }
      if (all) return true;
    }
    // главная диагональ
    bool mainDiag = true;
    for (int i = 0; i < n; i++) {
      if (board[i][i] != player) {
        mainDiag = false;
        break;
      }
    }
    if (mainDiag) return true;

    // побочная диагональ
    bool antiDiag = true;
    for (int i = 0; i < n; i++) {
      if (board[i][n - 1 - i] != player) {
        antiDiag = false;
        break;
      }
    }
    return antiDiag;
  }

  Future<void> _showResultDialog(String message) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text('Игра окончена'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Новая партия с тем же размером и новым случайным первым ходом
                _startNewRound();
              },
              child: const Text('Новая партия'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Вернуться к выбору размера
                setState(() {
                  boardSize = null;
                });
              },
              child: const Text('Сменить размер'),
            ),
          ],
        );
      },
    );
  }

  // ====== BOT LOGIC ======
  void _maybeMakeRobotMove() {
    if (gameOver) return;
    if (boardSize == null) return;
    if (gameMode != GameMode.vsBot) return;
    if (currentPlayer != robotPlayer) return;

    // Небольшая задержка для UX
    Future.delayed(const Duration(milliseconds: 220), () {
      if (!mounted || gameOver) return;
      final move = _pickBotMove();
      if (move != null) {
        _handleTap(move.$1, move.$2);
      }
    });
  }

  /// Простой бот: ходит в случайную свободную клетку
  (int, int)? _pickBotMove() {
    final n = boardSize!;
    final empties = <(int, int)>[];
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (board[r][c].isEmpty) empties.add((r, c));
      }
    }
    if (empties.isEmpty) return null;
    return empties[Random().nextInt(empties.length)];
  }

  @override
  Widget build(BuildContext context) {
    // Экран приветствия перед выбором размера/режима
    if (showWelcome) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ура, крестики-нолики')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Начать игру',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Выберите размер поля и режим игры на следующем экране',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => setState(() => showWelcome = false),
                  child: const Text('Начать'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Экран выбора размера
    if (boardSize == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Крестики-нолики')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Введите размер поля (3–9)',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sizeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'от выбора числа будет зависеть кол-во клеток на поле;)',
                ),
                onSubmitted: (_) => _confirmSizeAndStart(),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Режим игры',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              RadioListTile<GameMode>(
                value: GameMode.pvp,
                groupValue: gameMode,
                title: const Text('ты против другого игрока'),
                onChanged: (v) => setState(() => gameMode = v!),
              ),
              RadioListTile<GameMode>(
                value: GameMode.vsBot,
                groupValue: gameMode,
                title: const Text('ты против робота (ты за X)'),
                onChanged: (v) => setState(() => gameMode = v!),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _confirmSizeAndStart,
                child: const Text('начать игру'),
              ),
            ],
          ),
        ),
      );
    }

    // Экран игры
    final n = boardSize!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Поле $n×$n — ход: $currentPlayer${gameMode == GameMode.vsBot ? ' (бот: $robotPlayer)' : ''}') ,
        actions: [
          IconButton(
            tooltip: 'новая партия',
            onPressed: _startNewRound,
            icon: const Icon(Icons.restart_alt),
          ),
          IconButton(
            tooltip: 'сменить размер игрового поля',
            onPressed: () => setState(() {
              boardSize = null;
            }),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              itemCount: n * n,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: n,
                childAspectRatio: 1,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                final r = index ~/ n;
                final c = index % n;
                final value = board[r][c];

                return InkWell(
                  onTap: () => _handleTap(r, c),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Theme.of(context).colorScheme.surfaceVariant,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 28 + (n <= 4 ? 12 : 0),
                        fontWeight: FontWeight.bold,
                        color: value == 'X'
                            ? Colors.indigo
                            : (value == 'O' ? Colors.deepOrange : null),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Определение режимов игры
enum GameMode { pvp, vsBot }