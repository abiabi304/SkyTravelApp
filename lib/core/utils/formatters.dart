import 'package:intl/intl.dart';

class AppFormatters {
  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  static final _date = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  static final _shortDate = DateFormat('d MMM yyyy', 'id_ID');
  static final _time = DateFormat('HH:mm', 'id_ID');
  static final _month = DateFormat('MMMM yyyy', 'id_ID');

  static String rupiah(num value) => _currency.format(value);
  static String date(DateTime value) => _date.format(value);
  static String shortDate(DateTime value) => _shortDate.format(value);
  static String time(DateTime value) => _time.format(value);
  static String month(DateTime value) => _month.format(value);

  static String duration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '$mins menit';
    if (mins == 0) return '$hours jam';
    return '$hours jam $mins menit';
  }
}
