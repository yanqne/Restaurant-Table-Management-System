enum TableStatus {
  available,          // Bàn trống
  waiting,       // Chờ phục vụ
  occupied,       // Đang được phục vụ
  merged,         // Bàn đang được ghép
}

TableStatus statusFromString(String s) {
  switch (s) {
    case 'available': return TableStatus.available;
    case 'waiting': return TableStatus.waiting;
    case 'occupied': return TableStatus.occupied;
    case 'merged': return TableStatus.merged;
    default: return TableStatus.available;
  }
}

String statusToKeyString(TableStatus s) {
  switch (s) {
    case TableStatus.available: return 'available';
    case TableStatus.waiting: return 'waiting';
    case TableStatus.occupied: return 'occupied';
    case TableStatus.merged: return 'merged';
  }
}

String statusToString(TableStatus s) {
  switch (s) {
    case TableStatus.available: return 'Bàn trống';
    case TableStatus.waiting: return 'Đang chờ phục vụ';
    case TableStatus.occupied: return 'Đang phục vụ';
    case TableStatus.merged: return 'Bàn được merge';
  }
}
