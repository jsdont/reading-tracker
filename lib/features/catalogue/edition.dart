import '../../core/api/json_field.dart';

class Edition {
  const Edition({required this.key, required this.title});
  final String key;
  final String title;
  factory Edition.fromJson(Map<String, dynamic> json) => Edition(
    key: field<String>(json, 'key'),
    title: field<String>(json, 'title'),
  );
  Map<String, dynamic> toJson() => {'key': key, 'title': title};
  Edition copyWith({String? key, String? title}) =>
      Edition(key: key ?? this.key, title: title ?? this.title);
}
