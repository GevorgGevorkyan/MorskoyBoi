/// Модель корабля
class Ship {
  final String name;
  final int size;
  final List<ShipCell> cells;
  bool isDestroyed;

  Ship({
    required this.name,
    required this.size,
    List<ShipCell>? cells,
    this.isDestroyed = false,
  }) : cells = cells ?? [];

  /// Проверка, уничтожен ли корабль
  bool checkDestroyed() {
    isDestroyed = cells.every((cell) => cell.isHit);
    return isDestroyed;
  }

  /// Получение количества попаданий
  int get hitsCount => cells.where((cell) => cell.isHit).length;
}

/// Ячейка корабля
class ShipCell {
  final int row;
  final int col;
  bool isHit;

  ShipCell({
    required this.row,
    required this.col,
    this.isHit = false,
  });
}

