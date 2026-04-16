class Visitor {
  const Visitor({
    required this.id,
    required this.name,
    required this.place,
    this.mobile,
    required this.totalVisitCount,
  });

  final int id;
  final String name;
  final String place;
  final String? mobile;
  final int totalVisitCount;

  factory Visitor.fromMap(Map<String, Object?> map) {
    return Visitor(
      id: map['id']! as int,
      name: map['name']! as String,
      place: map['place']! as String,
      mobile: map['mobile'] as String?,
      totalVisitCount: map['total_visit_count']! as int,
    );
  }
}

class Visit {
  const Visit({
    required this.id,
    required this.visitorId,
    required this.recordedAt,
    required this.adultMales,
    required this.adultFemales,
    required this.otherCount,
    this.description,
  });

  final int id;
  final int visitorId;
  final DateTime recordedAt;
  final int adultMales;
  final int adultFemales;
  /// Additional people not split into male/female (e.g. "plus N").
  final int otherCount;
  final String? description;

  /// Sum of optional counts for this visit row (primary visitor name is stored separately).
  int get headcount => adultMales + adultFemales + otherCount;

  factory Visit.fromMap(Map<String, Object?> map) {
    return Visit(
      id: map['id']! as int,
      visitorId: map['visitor_id']! as int,
      recordedAt: DateTime.parse(map['recorded_at']! as String),
      adultMales: map['adult_males']! as int,
      adultFemales: map['adult_females']! as int,
      otherCount: map['other_count']! as int,
      description: map['description'] as String?,
    );
  }
}

class VisitWithVisitor {
  const VisitWithVisitor({
    required this.visit,
    required this.visitorName,
    required this.visitorPlace,
    this.visitorMobile,
  });

  final Visit visit;
  final String visitorName;
  final String visitorPlace;
  final String? visitorMobile;
}
