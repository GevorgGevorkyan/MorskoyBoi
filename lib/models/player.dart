import '../models/ship.dart';
import '../models/game_board.dart';

/// Модель игрока
class Player {
  final String name;
  final GameBoard board;
  final List<Ship> ships;

  Player({
    required this.name,
    required int boardSize,
  })  : board = GameBoard(size: boardSize),
        ships = [];

  /// Размещение корабля на поле
  bool placeShip(Ship ship, int row, int col, bool isHorizontal) {
    // Проверка границ
    if (isHorizontal) {
      if (col + ship.size > board.size) return false;
    } else {
      if (row + ship.size > board.size) return false;
    }

    // Проверка, что ячейки свободны и не рядом с другими кораблями
    List<ShipCell> shipCells = [];
    for (int i = 0; i < ship.size; i++) {
      int r = isHorizontal ? row : row + i;
      int c = isHorizontal ? col + i : col;

      // Проверка, что ячейка свободна
      if (board.getCell(r, c) != CellType.empty) {
        return false;
      }

      // Проверка соседних ячеек (не должно быть кораблей рядом)
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          int nr = r + dr;
          int nc = c + dc;
          if (nr >= 0 &&
              nr < board.size &&
              nc >= 0 &&
              nc < board.size &&
              board.getCell(nr, nc) == CellType.ship) {
            return false;
          }
        }
      }

      shipCells.add(ShipCell(row: r, col: c));
    }

    // Размещение корабля
    for (var cell in shipCells) {
      board.setCell(cell.row, cell.col, CellType.ship);
    }

    ship.cells.addAll(shipCells);
    ships.add(ship);
    return true;
  }

  /// Атака по координатам
  AttackResult attack(int row, int col) {
    if (row < 0 || row >= board.size || col < 0 || col >= board.size) {
      return AttackResult.invalid;
    }

    CellType cellType = board.getCell(row, col);

    if (cellType == CellType.miss || cellType == CellType.hit) {
      return AttackResult.alreadyAttacked;
    }

    if (cellType == CellType.ship) {
      board.setCell(row, col, CellType.hit);
      // Найти корабль и отметить попадание
      for (var ship in ships) {
        for (var cell in ship.cells) {
          if (cell.row == row && cell.col == col) {
            cell.isHit = true;
            ship.checkDestroyed();
            return ship.isDestroyed
                ? AttackResult.destroyed
                : AttackResult.hit;
          }
        }
      }
      return AttackResult.hit;
    } else {
      board.setCell(row, col, CellType.miss);
      return AttackResult.miss;
    }
  }

  /// Проверка, проиграл ли игрок (все корабли уничтожены)
  bool hasLost() {
    return ships.every((ship) => ship.isDestroyed);
  }
}

/// Результат атаки
enum AttackResult {
  hit,
  miss,
  destroyed,
  invalid,
  alreadyAttacked,
}

