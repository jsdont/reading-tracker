import '../../core/api/json_field.dart';

class ShelfEntry {
  const ShelfEntry({
    this.id,
    required this.workKey,
    required this.title,
    required this.status,
    required this.pagesRead,
    required this.goalDate,
    required this.review,
  });
  static const statuses = ['Planned', 'Reading', 'Finished'];
  final String? id;
  final String workKey, title, status, review;
  final int pagesRead;
  final DateTime goalDate;
  bool get finished => status == 'Finished';

  factory ShelfEntry.fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse(field<String>(json, 'goalDate'));
    if (date == null) {
      throw const FormatException('goalDate: expected ISO date');
    }
    final status = field<String>(json, 'status');
    if (!statuses.contains(status)) {
      throw const FormatException('status: unknown shelf status');
    }
    return ShelfEntry(
      id: field<String?>(json, 'id'),
      workKey: field<String>(json, 'workKey'),
      title: field<String>(json, 'title'),
      status: status,
      pagesRead: field<num>(json, 'pagesRead').toInt(),
      goalDate: date,
      review: field<String>(json, 'review'),
    );
  }
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'workKey': workKey,
    'title': title,
    'status': status,
    'pagesRead': pagesRead,
    'goalDate': goalDate.toIso8601String(),
    'review': review,
  };
  ShelfEntry copyWith({
    String? id,
    String? workKey,
    String? title,
    String? status,
    int? pagesRead,
    DateTime? goalDate,
    String? review,
  }) => ShelfEntry(
    id: id ?? this.id,
    workKey: workKey ?? this.workKey,
    title: title ?? this.title,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    goalDate: goalDate ?? this.goalDate,
    review: review ?? this.review,
  );
}
