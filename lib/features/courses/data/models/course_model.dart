/// Course Model
class CourseModel {
  final int id;
  final String name;
  final String? description;
  final String? category;
  final int? ageMin;
  final int? ageMax;
  final double? price;
  final int? durationWeeks;
  final int? enrolledCount;
  final int capacity;
  final String? color;
  final String? icon;
  final String? photoUrl;
  final int? teacherId;
  final int? branchId;
  final bool isActive;
  final String? createdAt;

  CourseModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.ageMin,
    this.ageMax,
    this.price,
    this.durationWeeks,
    this.enrolledCount,
    required this.capacity,
    this.color,
    this.icon,
    this.photoUrl,
    this.teacherId,
    this.branchId,
    required this.isActive,
    this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      category: json['category'] as String?,
      ageMin: json['age_min'] is int
          ? json['age_min']
          : int.tryParse(json['age_min']?.toString() ?? ''),
      ageMax: json['age_max'] is int
          ? json['age_max']
          : int.tryParse(json['age_max']?.toString() ?? ''),
      price: (json['price'] as num?)?.toDouble(),
      durationWeeks: json['duration_weeks'] as int?,
      enrolledCount: json['enrolled_count'] as int?,
      capacity: json['capacity'] as int? ?? 0,
      color: json['color'] as String?,
      icon: json['icon'] as String?,
      photoUrl: json['photo_url'] as String?,
      teacherId: json['teacher_id'] is int
          ? json['teacher_id']
          : int.tryParse(json['teacher_id']?.toString() ?? ''),
      branchId: json['branch_id'] is int
          ? json['branch_id']
          : int.tryParse(json['branch_id']?.toString() ?? ''),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'age_min': ageMin,
      'age_max': ageMax,
      'price': price,
      'duration_weeks': durationWeeks,
      'enrolled_count': enrolledCount,
      'capacity': capacity,
      'color': color,
      'icon': icon,
      'photo_url': photoUrl,
      'teacher_id': teacherId,
      'branch_id': branchId,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}
