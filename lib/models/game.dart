import 'dart:io';
import '../models/player.dart';
import '../models/ship.dart';

/// Основной класс игры
class Game {
  late Player player1;
  late Player player2;
  Player? currentPlayer;
  Player? opponent;
  final int boardSize;

  // Конфигурация кораблей в зависимости от размера поля
  static Map<int, List<Map<String, dynamic>>> shipConfigs = {
    10: [
      {'name': 'Линкор', 'size': 4, 'count': 1},
      {'name': 'Крейсер', 'size': 3, 'count': 2},
      {'name': 'Эсминец', 'size': 2, 'count': 3},
      {'name': 'Катер', 'size': 1, 'count': 4},
    ],
    12: [
      {'name': 'Линкор', 'size': 4, 'count': 2},
      {'name': 'Крейсер', 'size': 3, 'count': 3},
      {'name': 'Эсминец', 'size': 2, 'count': 4},
      {'name': 'Катер', 'size': 1, 'count': 5},
    ],
    14: [
      {'name': 'Линкор', 'size': 5, 'count': 1},
      {'name': 'Линкор', 'size': 4, 'count': 2},
      {'name': 'Крейсер', 'size': 3, 'count': 3},
      {'name': 'Эсминец', 'size': 2, 'count': 4},
      {'name': 'Катер', 'size': 1, 'count': 5},
    ],
  };

  Game({
    required String player1Name,
    required String player2Name,
    required this.boardSize,
  }) {
    player1 = Player(name: player1Name, boardSize: boardSize);
    player2 = Player(name: player2Name, boardSize: boardSize);
    currentPlayer = player1;
    opponent = player2;
  }

  /// Очистка консоли
  void clearConsole() {
    print('\x1B[2J\x1B[0;0H');
  }

  /// Выбор размера поля
  static int? selectBoardSize() {
    print('Выберите размер игрового поля:');
    print('1. 10x10 (стандартный)');
    print('2. 12x12 (средний)');
    print('3. 14x14 (большой)');
    print('Введите номер (1-3): ');

    String? input = stdin.readLineSync();
    int? choice = int.tryParse(input ?? '');

    switch (choice) {
      case 1:
        return 10;
      case 2:
        return 12;
      case 3:
        return 14;
      default:
        print('Неверный выбор. Используется размер 10x10.');
        return 10;
    }
  }

  /// Получить список кораблей для размещения
  List<Ship> getShipsToPlace() {
    List<Ship> ships = [];
    List<Map<String, dynamic>> config = shipConfigs[boardSize] ?? shipConfigs[10]!;

    for (var shipConfig in config) {
      for (int i = 0; i < shipConfig['count']; i++) {
        ships.add(Ship(
          name: shipConfig['name'],
          size: shipConfig['size'],
        ));
      }
    }

    return ships;
  }

  /// Размещение кораблей игрока
  void placeShips(Player player) {
    clearConsole();
    print('${player.name}, разместите свои корабли!\n');
    displayBoard(player, showShips: true);

    List<Ship> shipsToPlace = getShipsToPlace();

    for (var ship in shipsToPlace) {
      bool placed = false;
      while (!placed) {
        print('\nРазместите ${ship.name} (размер: ${ship.size})');
        print('Введите координаты (строка, столбец) и направление:');
        print('Формат: строка столбец направление (h - горизонтально, v - вертикально)');
        print('Например: 0 0 h');

        String? input = stdin.readLineSync();
        if (input == null || input.trim().isEmpty) {
          print('Неверный ввод. Попробуйте снова.');
          continue;
        }

        List<String> parts = input.trim().split(' ');
        if (parts.length != 3) {
          print('Неверный формат. Используйте: строка столбец направление');
          continue;
        }

        int? row = int.tryParse(parts[0]);
        int? col = int.tryParse(parts[1]);
        String direction = parts[2].toLowerCase();

        if (row == null || col == null) {
          print('Неверные координаты.');
          continue;
        }

        if (direction != 'h' && direction != 'v') {
          print('Направление должно быть "h" (горизонтально) или "v" (вертикально).');
          continue;
        }

        bool isHorizontal = direction == 'h';
        placed = player.placeShip(ship, row, col, isHorizontal);

        if (!placed) {
          print('Нельзя разместить корабль здесь. Попробуйте другие координаты.');
        } else {
          clearConsole();
          print('${player.name}, разместите свои корабли!\n');
          displayBoard(player, showShips: true);
        }
      }
    }

    print('\n${player.name}, все корабли размещены! Нажмите Enter для продолжения...');
    stdin.readLineSync();
  }

  /// Отображение игрового поля
  void displayBoard(Player player, {bool showShips = false}) {
    print('Поле ${player.name}:');
    print('   ${List.generate(player.board.size, (i) => i.toString().padLeft(2)).join(' ')}');
    for (int i = 0; i < player.board.size; i++) {
      String row = '${i.toString().padLeft(2)} ';
      for (int j = 0; j < player.board.size; j++) {
        String symbol = showShips
            ? player.board.getOwnCellSymbol(i, j)
            : player.board.getEnemyCellSymbol(i, j);
        row += ' $symbol ';
      }
      print(row);
    }
    print('');
  }

  /// Отображение обоих полей
  void displayBothBoards() {
    print('Ваше поле:');
    displayBoard(currentPlayer!, showShips: true);
    print('Поле противника:');
    displayBoard(opponent!, showShips: false);
  }

  /// Ход игрока
  /// Возвращает true, если игра продолжается, false если игра окончена
  bool makeMove() {
    clearConsole();
    print('Ход игрока: ${currentPlayer!.name}\n');
    displayBothBoards();

    bool validMove = false;
    while (!validMove) {
      print('${currentPlayer!.name}, введите координаты для атаки:');
      print('Формат: строка столбец');
      print('Например: 5 7');

      String? input = stdin.readLineSync();
      if (input == null || input.trim().isEmpty) {
        print('Неверный ввод. Попробуйте снова.');
        continue;
      }

      List<String> parts = input.trim().split(' ');
      if (parts.length != 2) {
        print('Неверный формат. Используйте: строка столбец');
        continue;
      }

      int? row = int.tryParse(parts[0]);
      int? col = int.tryParse(parts[1]);

      if (row == null || col == null) {
        print('Неверные координаты.');
        continue;
      }

      AttackResult result = opponent!.attack(row, col);
      validMove = true;

      clearConsole();
      print('Ход игрока: ${currentPlayer!.name}\n');
      displayBothBoards();

      switch (result) {
        case AttackResult.hit:
          print('Попадание!');
          break;
        case AttackResult.destroyed:
          print('Корабль уничтожен!');
          break;
        case AttackResult.miss:
          print('Промах!');
          break;
        case AttackResult.invalid:
          print('Неверные координаты. Попробуйте снова.');
          validMove = false;
          break;
        case AttackResult.alreadyAttacked:
          print('Вы уже атаковали эту ячейку. Попробуйте снова.');
          validMove = false;
          break;
      }

      if (validMove) {
        // Проверка на победу
        if (opponent!.hasLost()) {
          print('\n🎉 ${currentPlayer!.name} победил! Все корабли противника уничтожены!');
          return false; // Игра окончена
        }

        print('\nНажмите Enter для передачи хода...');
        stdin.readLineSync();

        // Смена игрока
        Player? temp = currentPlayer;
        currentPlayer = opponent;
        opponent = temp;

        clearConsole();
        print('Теперь ходит: ${currentPlayer!.name}');
        print('Нажмите Enter для продолжения...');
        stdin.readLineSync();
        
        return true; // Игра продолжается
      }
    }
    return true; // Игра продолжается (на случай, если цикл завершится)
  }

  /// Статический метод для запуска игры
  static void startGame() {
    print('=== МОРСКОЙ БОЙ ===\n');

    // Ввод имен игроков
    print('Введите имя первого игрока: ');
    String? player1Name = stdin.readLineSync() ?? 'Игрок 1';
    print('Введите имя второго игрока: ');
    String? player2Name = stdin.readLineSync() ?? 'Игрок 2';

    // Выбор размера поля
    int? size = selectBoardSize();
    if (size == null) {
      size = 10;
    }

    // Создание игры с выбранными параметрами
    Game game = Game(
      player1Name: player1Name,
      player2Name: player2Name,
      boardSize: size,
    );

    // Размещение кораблей
    game.placeShips(game.player1);
    game.placeShips(game.player2);

    // Игровой цикл
    bool gameContinues = true;
    while (gameContinues && !game.player1.hasLost() && !game.player2.hasLost()) {
      gameContinues = game.makeMove();
    }
  }
}

