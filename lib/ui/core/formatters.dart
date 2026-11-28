String formatPrice(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${rounded < 0 ? '-' : ''}₹$digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  var remaining = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  while (remaining.length > 2) {
    buffer.write(',${remaining.substring(remaining.length - 2)}');
    remaining = remaining.substring(0, remaining.length - 2);
  }
  final prefix = remaining +
      buffer
          .toString()
          .split(',')
          .where((part) => part.isNotEmpty)
          .toList()
          .reversed
          .map((part) => ',$part')
          .join();
  return '${rounded < 0 ? '-' : ''}₹$prefix,$lastThree';
}

String formatOrderDate(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour12:$minute $period';
}
