
class ChartPoint {
  final DateTime time;
  final double price;

  const ChartPoint({ required this.time,required this.price });

  factory ChartPoint.fromJson(List<dynamic> json) {
    return ChartPoint(
      time: DateTime.fromMillisecondsSinceEpoch((json[0] as num).toInt()),
      price: (json[1] as num).toDouble(),
    );
  }
}
