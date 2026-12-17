import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/util/date_only.dart';
import 'package:intl/intl.dart';

String dueDateLabel(AppLocalizations l10n, DateTime dueDate, String locale) {
  final int days = daysFromToday(dueDate);
  if (days == 0) {
    return l10n.dueToday;
  }
  if (days == 1) {
    return l10n.dueTomorrow;
  }
  if (days == -1) {
    return l10n.dueYesterday;
  }
  if (days < 0) {
    return l10n.dueOverdueDays(-days);
  }
  if (days < 7) {
    return DateFormat.EEEE(locale).format(dueDate);
  }
  return DateFormat.MMMd(locale).format(dueDate);
}
