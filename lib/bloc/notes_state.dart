import 'package:colorful_notes/notes_model.dart';
import 'package:equatable/equatable.dart';

abstract class NotesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class InitialNote extends NotesState {}

class LoadingNote extends NotesState {}

class LoadedNote extends NotesState {
  final List<NotesModel> notes;

  LoadedNote(this.notes);

  @override
  List<Object?> get props => [notes];
}

class ErrorNote extends NotesState {
  final String errMsg;

  ErrorNote(this.errMsg);
}
