abstract final class AppDates {
  static const int pickerSpanDays = 3650;

  static DateTime subtractDays(DateTime value, int days) {
    return value.subtract(Duration(days: days));
  }

  static DateTime addDays(DateTime value, int days) {
    return value.add(Duration(days: days));
  }

  static DateTime pickerFirstDate(DateTime anchor) {
    return subtractDays(anchor, pickerSpanDays);
  }

  static DateTime pickerLastDate(DateTime anchor) {
    return addDays(anchor, pickerSpanDays);
  }
}
