// Pure Dart Gregorian <-> Pahlavi (Shahanshahi / Imperial Iranian) calendar utilities
// Imperial year = Solar Iranian year + 1180 (Epoch: 559 BCE, Cyrus the Great)

class PahlaviCalendar {
  PahlaviCalendar._();

  static const int imperialOffset = 1180;

  static const List<String> months = [
    'Farvardin',
    'Ordibehesht',
    'Khordad',
    'Tir',
    'Amordad',
    'Shahrivar',
    'Mehr',
    'Aban',
    'Azar',
    'Dey',
    'Bahman',
    'Esfand',
  ];

  static const List<String> monthsFa = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'امرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static int _floorDiv(int a, int b) => (a / b).floor();

  static List<int> gregorianToPahlavi(int gy, int gm, int gd) {
    const gdm = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    final gy2 = gm > 2 ? gy + 1 : gy;
    int days =
        355666 +
        365 * gy +
        _floorDiv(gy2 + 3, 4) -
        _floorDiv(gy2 + 99, 100) +
        _floorDiv(gy2 + 399, 400) +
        gd +
        gdm[gm - 1];
    int sy = -1595 + 33 * _floorDiv(days, 12053);
    days %= 12053;
    sy += 4 * _floorDiv(days, 1461);
    days %= 1461;
    if (days > 365) {
      sy += _floorDiv(days - 1, 365);
      days = (days - 1) % 365;
    }
    final pm = days < 186 ? 1 + _floorDiv(days, 31) : 7 + _floorDiv(days - 186, 30);
    final pd = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
    final py = sy + imperialOffset;
    return [py, pm, pd];
  }

  static List<int> pahlaviToGregorian(int py, int pm, int pd) {
    final sy = py - imperialOffset;
    final sy1 = sy + 1595;
    int days = -355668 +
        365 * sy1 +
        _floorDiv(sy1, 33) * 8 +
        _floorDiv((sy1 % 33) + 3, 4) +
        pd +
        (pm < 7 ? (pm - 1) * 31 : (pm - 7) * 30 + 186);
    int gy = 400 * _floorDiv(days, 146097);
    days %= 146097;
    if (days > 36524) {
      days--;
      gy += 100 * _floorDiv(days, 36524);
      days %= 36524;
      if (days >= 365) days++;
    }
    gy += 4 * _floorDiv(days, 1461);
    days %= 1461;
    if (days > 365) {
      gy += _floorDiv(days - 1, 365);
      days = (days - 1) % 365;
    }
    int gd = days + 1;
    final salA = [
      0,
      31,
      ((gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0) ? 29 : 28,
      31,
      30,
      31,
      30,
      31,
      31,
      30,
      31,
      30,
      31,
    ];
    int gm = 0;
    for (gm = 1; gm <= 12 && gd > salA[gm]; gm++) {
      gd -= salA[gm];
    }
    return [gy, gm, gd];
  }

  static bool isPahlaviLeap(int py) {
    final sy = py - imperialOffset;
    const breaks = [1, 5, 9, 13, 17, 22, 26, 30];
    final candidate = ((sy + 1595) % 33) + 1;
    return breaks.contains(candidate) || (((sy - 474) % 128) % 33) == 0;
  }

  static int daysInMonth(int py, int pm) {
    if (pm <= 6) return 31;
    if (pm <= 11) return 30;
    return isPahlaviLeap(py) ? 30 : 29;
  }

  static String monthName(int pm, {String lang = 'en'}) {
    final idx = (pm - 1).clamp(0, 11);
    return lang == 'fa' ? monthsFa[idx] : months[idx];
  }

  static String isoToPahlaviString(String isoDate, {String lang = 'en'}) {
    if (isoDate.isEmpty) return '';
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    final y = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final d = int.tryParse(parts[2]) ?? 0;
    if (y == 0 || m == 0 || d == 0) return isoDate;
    final p = gregorianToPahlavi(y, m, d);
    final mName = monthName(p[1], lang: lang);
    return '${p[2]} $mName ${p[0]}';
  }
}
