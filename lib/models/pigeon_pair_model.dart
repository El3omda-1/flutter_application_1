class PigeonPair {
  final String id;
  final String loftId;         // معرف السلاكة (مثال: سلاكة أ، سلاكة ب)
  final int cageNumber;        // رقم العين
  final String breed;          // نوع الطيور (السلالة)
  final String status;         // الحالات المتقدمة
  final int squabsCount;       // عدد الزغاليل
  final List<double> squabsWeights; // أوزان الزغاليل الحالية
  final DateTime pairDate;
  final String notes;
  final DateTime? eggLayingDate;   // حقل جديد: تاريخ وضع البيض
  final Map<String, dynamic> weights; // حقل جديد: التواريخ والأوزان الدورية المسجلة

  PigeonPair({
    required this.id,
    required this.loftId,
    required this.cageNumber,
    required this.breed,
    required this.status,
    this.squabsCount = 0,
    this.squabsWeights = const [],
    required this.pairDate,
    this.notes = '',
    this.eggLayingDate,
    this.weights = const {},
  });

  factory PigeonPair.fromMap(String id, Map<dynamic, dynamic> data) {
    return PigeonPair(
      id: id,
      loftId: data['loftId'] ?? '',
      cageNumber: data['cageNumber'] ?? 0,
      breed: data['breed'] ?? '',
      status: data['status'] ?? 'تحت التجهيز',
      squabsCount: data['squabsCount'] ?? 0,
      squabsWeights: List<double>.from(data['squabsWeights'] ?? []),
      pairDate: DateTime.parse(data['pairDate'] ?? DateTime.now().toIso8601String()),
      notes: data['notes'] ?? '',
      eggLayingDate: data['eggLayingDate'] != null ? DateTime.parse(data['eggLayingDate']) : null,
      weights: data['weights'] != null ? Map<String, dynamic>.from(data['weights']) : {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loftId': loftId,
      'cageNumber': cageNumber,
      'breed': breed,
      'status': status,
      'squabsCount': squabsCount,
      'squabsWeights': squabsWeights,
      'pairDate': pairDate.toIso8601String(),
      'notes': notes,
      'eggLayingDate': eggLayingDate?.toIso8601String(),
      'weights': weights,
    };
  }
}