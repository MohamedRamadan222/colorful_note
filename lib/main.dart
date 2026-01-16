import 'package:colorful_notes/bloc/notes_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';

import 'home.dart';
import 'notes_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // init the hive
  await Hive.initFlutter();

  // register the adopter
  Hive.registerAdapter(NotesModelAdapter());

  // open the Hive and get the opened box instance
  final notesBox = await Hive.openBox<NotesModel>('notesHive');

  runApp(MyApp(notesBox: notesBox));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.notesBox});

  final Box<NotesModel> notesBox;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NotesCubit(notesBox)..getAllNotes(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Note App',
        home: Home(),
      ),
    );
  }
}
