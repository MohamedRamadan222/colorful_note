import 'package:hive/hive.dart';

part 'notes_model.g.dart';

@HiveType(typeId: 0)
class NotesModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final int colorValue;

  @HiveField(4)
  final DateTime date;

  NotesModel({
    required this.id,
    required this.title,
    required this.content,
    required this.colorValue,
    required this.date,
  });
}

// dart run build_runner build    /// the code that generate the g file
