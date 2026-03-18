class OrderModel {
  const OrderModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.outcome,
    required this.side,
    required this.pricePerShare,
    required this.sharesTotal,
    required this.sharesFilled,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String eventId;
  final String userId;
  final String outcome;
  final String side;
  final int pricePerShare;
  final double sharesTotal;
  final double sharesFilled;
  final String status;
  final DateTime createdAt;

  double get sharesAvailable => sharesTotal - sharesFilled;

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id:            j['id'] as String,
        eventId:       j['event_id'] as String,
        userId:        j['user_id'] as String,
        outcome:       j['outcome'] as String,
        side:          j['side'] as String,
        pricePerShare: j['price_per_share'] as int,
        sharesTotal:   double.parse(j['shares_total'].toString()),
        sharesFilled:  double.parse(j['shares_filled'].toString()),
        status:        j['status'] as String,
        createdAt:     DateTime.parse(j['created_at'] as String),
      );
}

class TradeModel {
  const TradeModel({
    required this.id,
    required this.shares,
    required this.pricePerShare,
    required this.totalCoins,
    required this.outcome,
    required this.createdAt,
  });

  final String id;
  final double shares;
  final int pricePerShare;
  final int totalCoins;
  final String outcome;
  final DateTime createdAt;

  factory TradeModel.fromJson(Map<String, dynamic> j) => TradeModel(
        id:            j['id'] as String,
        shares:        double.parse(j['shares'].toString()),
        pricePerShare: j['price_per_share'] as int,
        totalCoins:    j['total_coins'] as int,
        outcome:       j['outcome'] as String,
        createdAt:     DateTime.parse(j['created_at'] as String),
      );
}

class OrderBookEntry {
  const OrderBookEntry({
    required this.pricePerShare,
    required this.availableShares,
    required this.orderCount,
  });
  final int pricePerShare;
  final double availableShares;
  final int orderCount;
}
