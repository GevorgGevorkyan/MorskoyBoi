/// Тип ячейки на игровом поле
enum CellType {
  empty, // Пустая ячейка
  ship, // Корабль
  hit, // Попадание
  miss, // Промах
}

/// Игровое поле
class GameBoard {
  final int size;
  final List<List<CellType>> _grid;

  GameBoard({required this.size})
      : _grid = List.generate(
            size, (_) => List.filled(size, CellType.empty, growable: false),
            growable: false);

  /// Получить тип ячейки
  CellType getCell(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) {
      return CellType.empty;
    }
    return _grid[row][col];
  }

  /// Установить тип ячейки
  void setCell(int row, int col, CellType type) {
    if (row >= 0 && row < size && col >= 0 && col < size) {
      _grid[row][col] = type;
    }
  }

  /// Получить символ для отображения ячейки (для своего поля)
  String getOwnCellSymbol(int row, int col) {
    switch (_grid[row][col]) {
      case CellType.ship:
        return '■';
      case CellType.hit:
        return 'X';
      case CellType.miss:
        return '·';
      case CellType.empty:
        return ' ';
    }
  }

  /// Получить символ для отображения ячейки (для поля противника)
  String getEnemyCellSymbol(int row, int col) {
    switch (_grid[row][col]) {
      case CellType.hit:
        return 'X';
      case CellType.miss:
        return '·';
      case CellType.ship:
      case CellType.empty:
        return ' ';
    }
  }
}

