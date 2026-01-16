import 'package:bloc/bloc.dart';
import 'package:colorful_notes/bloc/notes_state.dart';
import 'package:colorful_notes/notes_model.dart';
import 'package:hive_flutter/adapters.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._box) : super(InitialNote());

  final Box<NotesModel> _box;

  void getAllNotes() {
    emit(LoadingNote());
    try {
      final notes = _box.values.cast<NotesModel>().toList();
      emit(LoadedNote(notes));
    } catch (e) {
      emit(ErrorNote('error happened $e'));
    }
  }

  void addNote(NotesModel note) async {
    await _box.add(note);
    getAllNotes();
  }

  void editNote(int index, NotesModel updatedNote) async {
    await _box.putAt(index, updatedNote);
    getAllNotes();
  }

  void deleteNote(int index) async {
    await _box.deleteAt(index);
    getAllNotes();
  }
}
