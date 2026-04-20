// utils/formatter.dart
import 'package:intl/intl.dart';


final formatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

final dateFormatter = DateFormat('dd MMMM yyyy', 'id_ID');
final timeFormatter = DateFormat.Hm();
