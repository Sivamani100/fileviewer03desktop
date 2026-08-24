import 'package:intl/intl.dart';

class DateTimeHelper {
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, y').format(date);
  }

  static String formatDateWithTime(DateTime date) {
    return DateFormat('MMM d, y h:mm a').format(date);
  }

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formatDate(date);
    }
  }
}

class FileSizeHelper {
  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = (bytes.log / 1024.log).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + ' ${suffixes[i]}';
  }

  static int parseBytes(String size) {
    final parts = size.split(' ');
    if (parts.length != 2) return 0;

    final number = double.tryParse(parts[0]) ?? 0;
    final unit = parts[1].toUpperCase();

    const multipliers = {'B': 1, 'KB': 1024, 'MB': 1024 * 1024, 'GB': 1024 * 1024 * 1024};

    return (number * (multipliers[unit] ?? 1)).toInt();
  }
}

class ValidationHelper {
  static bool isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  static bool isValidFileName(String fileName) {
    return fileName.isNotEmpty && !['<', '>', ':', '"', '/', '\\', '|', '?', '*'].any((char) => fileName.contains(char));
  }

  static bool isPDF(String filePath) {
    return filePath.toLowerCase().endsWith('.pdf');
  }

  static bool isImage(String filePath) {
    const imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    final extension = filePath.toLowerCase();
    return imageExtensions.any((ext) => extension.endsWith(ext));
  }
}

extension IntExtension on int {
  double get log => log10(toDouble());
}

double log10(double value) => (value.toString().length - 1).toDouble();

double pow(int base, int exponent) {
  double result = 1;
  for (int i = 0; i < exponent; i++) {
    result *= base;
  }
  return result;
}
