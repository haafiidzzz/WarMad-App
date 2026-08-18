/// Helper format angka jadi format Rupiah, mis. 15000 -> "Rp15.000".
///
/// Ditulis manual (tanpa package `intl`) supaya tidak menambah dependency
/// baru yang sebenarnya tidak wajib untuk Tahap 1.
class RupiahFormatter {
  static String format(num value) {
    final isNegative = value < 0;
    final intPart = value.abs().round().toString();

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final posFromRight = intPart.length - i;
      buffer.write(intPart[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buffer.write('.');
      }
    }

    return '${isNegative ? '-' : ''}Rp${buffer.toString()}';
  }
}
