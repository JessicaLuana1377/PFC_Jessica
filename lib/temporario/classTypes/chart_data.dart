class ChartData {
  final double x;
  final double y;

  ChartData(this.x, this.y);

  factory ChartData.fromStrings(String xValue, String yValue) {
    final double? x = double.tryParse(xValue);
    final double? y = double.tryParse(yValue);

    if (x == null || y == null) {
      throw FormatException('Os valores fornecidos não são válidos: x = '
          '$xValue, y = $yValue');
    }

    return ChartData(x, y);
  }
}
