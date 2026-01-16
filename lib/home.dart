import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/notes_cubit.dart';
import 'bloc/notes_state.dart';
import 'notes_model.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  final noteColors = [
    Colors.grey,
    Colors.yellow,
    Colors.teal,
    Colors.blue,
    Colors.pink,
    Colors.blueGrey,
  ];

  Color selectedColor = Colors.orange;

  void _showNoteDialog(BuildContext context, {NotesModel? note, int? index}) {
    if (note != null) {
      titleController.text = note.title;
      contentController.text = note.content;
      selectedColor = Color(note.colorValue);
      selectedDate = note.date;
    } else {
      titleController.clear();
      contentController.clear();
      selectedColor = noteColors[0];
      selectedDate = DateTime.now();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(note == null ? 'Add Note' : 'Edit Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'Content'),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                      child: Text(
                        _formatDate(selectedDate),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: noteColors.map((color) {
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = color),
                    child: CircleAvatar(
                      backgroundColor: color,
                      radius: 16,
                      child: selectedColor == color
                          ? const Icon(Icons.check, size: 16)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isEmpty) return;

                final newNote = NotesModel(
                  id: note?.id ?? DateTime.now().toString(),
                  title: titleController.text,
                  content: contentController.text,
                  // Use toARGB32() instead of the deprecated `.value` getter
                  colorValue: selectedColor.toARGB32(),
                  date: selectedDate,
                );

                if (note == null) {
                  context.read<NotesCubit>().addNote(newNote);
                } else {
                  context.read<NotesCubit>().editNote(index!, newNote);
                }

                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: BlocBuilder<NotesCubit, NotesState>(
        builder: (context, state) {
          if (state is LoadingNote) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ErrorNote) {
            return Center(child: Text('Error: ${state.errMsg}'));
          }

          if (state is LoadedNote) {
            if (state.notes.isEmpty) {
              return const Center(child: Text('No notes yet'));
            }

            return ListView.builder(
              itemCount: state.notes.length,
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return Card(
                  color: Color(note.colorValue),
                  child: ListTile(
                    title: Text(note.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          note.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatDate(note.date),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () =>
                          context.read<NotesCubit>().deleteNote(index),
                    ),
                    onTap: () =>
                        _showNoteDialog(context, note: note, index: index),
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

String _formatDate(DateTime dt) {
  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
}
