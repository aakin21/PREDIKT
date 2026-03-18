class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.closesAt,
    required this.poolYes,
    required this.poolNo,
    this.resolvesAt,
    this.resolvedOutcome,
    this.createdAt,
  });

  final String id;
  final String title;
  final String? description;
  final String category;
  final String status;
  final DateTime closesAt;
  final double poolYes;
  final double poolNo;
  final DateTime? resolvesAt;
  final String? resolvedOutcome;
  final DateTime? createdAt;

  double get probYes => poolNo / (poolYes + poolNo);
  double get probNo  => poolYes / (poolYes + poolNo);
  int get probYesPct => (probYes * 100).round();
  int get probNoPct  => (probNo  * 100).round();
  bool get isOpen    => status == 'open';

  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
        id:               j['id'] as String,
        title:            j['title'] as String,
        description:      j['description'] as String?,
        category:         j['category'] as String,
        status:           j['status'] as String,
        closesAt:         DateTime.parse(j['closes_at'] as String),
        poolYes:          double.parse(j['pool_yes'].toString()),
        poolNo:           double.parse(j['pool_no'].toString()),
        resolvesAt:       j['resolves_at'] != null ? DateTime.parse(j['resolves_at']) : null,
        resolvedOutcome:  j['resolved_outcome'] as String?,
        createdAt:        j['created_at'] != null ? DateTime.parse(j['created_at']) : null,
      );
}
