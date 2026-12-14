// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'dart:io';

// import 'package:permission_handler/permission_handler.dart';

// void main() {
//   runApp(const NotesApp());
// }

// class NotesApp extends StatelessWidget {
//   const NotesApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'My Notes',
//       theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
//       home: const NotesHome(),
//     );
//   }
// }

// class Note {
//   String title;
//   String content;

//   Note({required this.title, required this.content});

//   Map<String, dynamic> toJson() => {'title': title, 'content': content};

//   factory Note.fromJson(Map<String, dynamic> json) {
//     return Note(title: json['title'], content: json['content']);
//   }
// }

// class NotesHome extends StatefulWidget {
//   const NotesHome({super.key});

//   @override
//   State<NotesHome> createState() => _NotesHomeState();
// }

// class _NotesHomeState extends State<NotesHome> {
//   List<Note> notes = [];

//   @override
//   void initState() {
//     super.initState();
//     loadNotes();
//   }

//   Future<void> loadNotes() async {
//     final prefs = await SharedPreferences.getInstance();
//     final data = prefs.getString('notes');

//     if (data != null) {
//       final List decoded = jsonDecode(data);

//       setState(() {
//         notes = decoded.map((item) => Note.fromJson(item)).toList();
//       });
//     }
//   }

//   Future<void> saveNotes() async {
//     // Save notes in SharedPreferences
//     final prefs = await SharedPreferences.getInstance();

//     final data = jsonEncode(notes.map((note) => note.toJson()).toList());

//     await prefs.setString('notes', data);

//     // Export individual text files on Android
//     if (!Platform.isAndroid) return;

//     // Request storage permission
//     var status = await Permission.manageExternalStorage.status;

//     if (!status.isGranted) {
//       status = await Permission.manageExternalStorage.request();
//     }

//     if (!status.isGranted) {
//       debugPrint('Storage permission not granted');
//       return;
//     }

//     try {
//       // Create folder in phone internal storage
//       final directory = Directory('/storage/emulated/0/my_notes_store');

//       if (!await directory.exists()) {
//         await directory.create(recursive: true);
//       }

//       // Delete old note files
//       final existingFiles = directory.listSync();

//       for (final file in existingFiles) {
//         if (file is File && file.path.endsWith('.txt')) {
//           await file.delete();
//         }
//       }

//       // Create individual text files
//       for (int i = 0; i < notes.length; i++) {
//         final note = notes[i];

//         final file = File('${directory.path}/note_${i + 1}.txt');

//         final content =
//             '''
//                         Title: ${note.title}

//                         ${note.content}
//                       ''';

//         await file.writeAsString(content);
//       }

//       debugPrint('Notes saved successfully!');
//     } catch (e) {
//       debugPrint('Error saving notes: $e');
//     }
//   }

//   void addNote() {
//     final titleController = TextEditingController();
//     final contentController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Create Note'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: titleController,
//                 decoration: const InputDecoration(labelText: 'Title'),
//               ),
//               TextField(
//                 controller: contentController,
//                 maxLines: 5,
//                 decoration: const InputDecoration(labelText: 'Write your note'),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 if (titleController.text.trim().isEmpty &&
//                     contentController.text.trim().isEmpty) {
//                   return;
//                 }

//                 setState(() {
//                   notes.add(
//                     Note(
//                       title: titleController.text,
//                       content: contentController.text,
//                     ),
//                   );
//                 });

//                 saveNotes();
//                 Navigator.pop(context);
//               },
//               child: const Text('Save'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void deleteNote(int index) {
//     setState(() {
//       notes.removeAt(index);
//     });

//     saveNotes();
//   }

//   void editNote(int index) {
//     final titleController = TextEditingController(text: notes[index].title);

//     final contentController = TextEditingController(text: notes[index].content);

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Edit Note'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: titleController,
//                 decoration: const InputDecoration(labelText: 'Title'),
//               ),
//               TextField(
//                 controller: contentController,
//                 maxLines: 5,
//                 decoration: const InputDecoration(labelText: 'Content'),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 setState(() {
//                   notes[index].title = titleController.text;
//                   notes[index].content = contentController.text;
//                 });

//                 saveNotes();
//                 Navigator.pop(context);
//               },
//               child: const Text('Update'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'My Notes',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//       ),

//       body: notes.isEmpty
//           ? const Center(
//               child: Text(
//                 'No notes yet!\nTap + to create your first note.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 18),
//               ),
//             )
//           : GridView.builder(
//               padding: const EdgeInsets.all(12),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 0.85,
//                 crossAxisSpacing: 12,
//                 mainAxisSpacing: 12,
//               ),
//               itemCount: notes.length,
//               itemBuilder: (context, index) {
//                 return Card(
//                   elevation: 3,
//                   color: Colors.amber.shade100,
//                   child: InkWell(
//                     onTap: () => editNote(index),
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             notes[index].title,
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           Expanded(
//                             child: Text(
//                               notes[index].content,
//                               overflow: TextOverflow.fade,
//                             ),
//                           ),
//                           Align(
//                             alignment: Alignment.bottomRight,
//                             child: IconButton(
//                               icon: const Icon(Icons.delete, color: Colors.red),
//                               onPressed: () => deleteNote(index),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),

//       floatingActionButton: FloatingActionButton(
//         onPressed: addNote,
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Notes',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
      home: const NotesHome(),
    );
  }
}

class Note {
  String id;
  String title;
  String content;
  String type;
  String? filePath;

  Note({
    required this.id,
    required this.title,
    required this.content,
    this.type = 'text',
    this.filePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'type': type,
    'filePath': filePath,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Untitled',
      content: json['content']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      filePath: json['filePath']?.toString(),
    );
  }
}

class NotesHome extends StatefulWidget {
  const NotesHome({super.key});

  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  List<Note> notes = [];

  final AudioPlayer player = AudioPlayer();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ------------------------------------------------
  // LOAD NOTES
  // ------------------------------------------------

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString('notes');

    if (data != null) {
      final List decoded = jsonDecode(data);

      notes = decoded
          .map((item) => Note.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  // ------------------------------------------------
  // SAVE NOTE INFORMATION
  // ------------------------------------------------

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(notes.map((note) => note.toJson()).toList());

    await prefs.setString('notes', data);
  }

  // ------------------------------------------------
  // STORAGE DIRECTORY
  // ------------------------------------------------

  Future<Directory> getNotesDirectory(String folder) async {
    Directory baseDirectory;

    if (Platform.isAndroid) {
      var status = await Permission.manageExternalStorage.status;

      if (!status.isGranted) {
        status = await Permission.manageExternalStorage.request();
      }

      if (!status.isGranted) {
        throw Exception(
          'Storage permission not granted. Please allow All files access.',
        );
      }

      baseDirectory = Directory('/storage/emulated/0/my_notes_store');
    } else {
      final appDirectory = await getApplicationDocumentsDirectory();

      baseDirectory = Directory('${appDirectory.path}/my_notes_store');
    }

    final directory = Directory('${baseDirectory.path}/$folder');

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  // ------------------------------------------------
  // EXPORT TEXT NOTE
  // ------------------------------------------------

  Future<void> exportTextNote(Note note) async {
    final directory = await getNotesDirectory('Text_Notes');

    final file = File('${directory.path}/note_${note.id}.txt');

    final content =
        '''
Title: ${note.title}

${note.content}
''';

    await file.writeAsString(content);

    note.filePath = file.path;

    await saveNotes();
  }

  // ------------------------------------------------
  // ADD NOTE OPTIONS
  // ------------------------------------------------

  void showAddOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'What type of note would you like to add?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.edit_note,
                  color: Colors.deepPurple,
                  size: 30,
                ),
                title: const Text('Text Note'),
                subtitle: const Text('Write and save a text note'),
                onTap: () {
                  Navigator.pop(context);
                  addTextNote();
                },
              ),

              ListTile(
                leading: const Icon(Icons.mic, color: Colors.red, size: 30),
                title: const Text('Voice Note'),
                subtitle: const Text('Record and save an audio note'),
                onTap: () {
                  Navigator.pop(context);
                  recordVoiceNote();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------------------------
  // ADD TEXT NOTE
  // ------------------------------------------------

  void addTextNote() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Text Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Write your note',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty &&
                    contentController.text.trim().isEmpty) {
                  return;
                }

                final note = Note(
                  id: newId(),
                  title: titleController.text.trim().isEmpty
                      ? 'Untitled'
                      : titleController.text.trim(),
                  content: contentController.text,
                );

                setState(() {
                  notes.add(note);
                });

                await saveNotes();

                try {
                  await exportTextNote(note);
                  showMessage('Text note saved successfully!');
                } catch (e) {
                  showMessage(
                    'Note saved in app, but storage export failed: $e',
                  );
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).then((_) {
      titleController.dispose();
      contentController.dispose();
    });
  }

  // ------------------------------------------------
  // RECORD VOICE NOTE
  // ------------------------------------------------

  Future<void> recordVoiceNote() async {
    final recorder = AudioRecorder();

    final titleController = TextEditingController();

    bool isRecording = false;
    String? recordingPath;
    String? errorMessage;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, updateDialog) {
              return AlertDialog(
                title: const Text('Voice Note'),

                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Voice note title',
                      ),
                    ),

                    const SizedBox(height: 25),

                    Icon(
                      isRecording ? Icons.mic : Icons.mic_none,
                      size: 65,
                      color: isRecording ? Colors.red : Colors.deepPurple,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      isRecording
                          ? 'Recording in progress...'
                          : 'Ready to record',
                    ),

                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),

                actions: [
                  TextButton(
                    onPressed: () async {
                      if (isRecording) {
                        await recorder.cancel();
                      }

                      if (recordingPath != null) {
                        final file = File(recordingPath!);

                        if (await file.exists()) {
                          await file.delete();
                        }
                      }

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
                    child: const Text('Cancel'),
                  ),

                  ElevatedButton.icon(
                    icon: Icon(
                      isRecording ? Icons.stop : Icons.fiber_manual_record,
                    ),

                    label: Text(
                      isRecording ? 'Stop & Save' : 'Start Recording',
                    ),

                    onPressed: () async {
                      try {
                        if (!isRecording) {
                          final hasPermission = await recorder.hasPermission();

                          if (!hasPermission) {
                            updateDialog(() {
                              errorMessage = 'Microphone permission denied.';
                            });
                            return;
                          }

                          final directory = await getNotesDirectory(
                            'Voice_Notes',
                          );

                          final id = newId();

                          recordingPath = '${directory.path}/voice_$id.m4a';

                          await recorder.start(
                            const RecordConfig(
                              encoder: AudioEncoder.aacLc,
                              bitRate: 128000,
                              sampleRate: 44100,
                            ),
                            path: recordingPath!,
                          );

                          updateDialog(() {
                            isRecording = true;
                            errorMessage = null;
                          });
                        } else {
                          final savedPath = await recorder.stop();

                          if (savedPath == null) {
                            updateDialog(() {
                              isRecording = false;
                              errorMessage = 'Recording could not be saved.';
                            });
                            return;
                          }

                          final note = Note(
                            id: newId(),
                            title: titleController.text.trim().isEmpty
                                ? 'Voice Note'
                                : titleController.text.trim(),
                            content: 'Voice recording',
                            type: 'voice',
                            filePath: savedPath,
                          );

                          setState(() {
                            notes.add(note);
                          });

                          await saveNotes();

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }

                          showMessage('Voice note saved successfully!');
                        }
                      } catch (e) {
                        updateDialog(() {
                          errorMessage = e.toString();
                        });
                      }
                    },
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      await recorder.dispose();
      titleController.dispose();
    }
  }

  // ------------------------------------------------
  // PLAY VOICE NOTE
  // ------------------------------------------------

  Future<void> playVoiceNote(Note note) async {
    if (note.filePath == null) {
      showMessage('Audio file path not found.');
      return;
    }

    try {
      final file = File(note.filePath!);

      if (!await file.exists()) {
        showMessage('Voice recording file not found.');
        return;
      }

      await player.stop();

      await player.play(DeviceFileSource(note.filePath!));
    } catch (e) {
      showMessage('Unable to play voice note: $e');
    }
  }

  // ------------------------------------------------
  // EDIT TEXT NOTE
  // ------------------------------------------------

  void editNote(int index) {
    final note = notes[index];

    final titleController = TextEditingController(text: note.title);

    final contentController = TextEditingController(text: note.content);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Note'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Content'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                setState(() {
                  note.title = titleController.text;
                  note.content = contentController.text;
                });

                await saveNotes();

                try {
                  await exportTextNote(note);
                  showMessage('Note updated successfully!');
                } catch (e) {
                  showMessage('App updated, but storage export failed: $e');
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    ).then((_) {
      titleController.dispose();
      contentController.dispose();
    });
  }

  // ------------------------------------------------
  // DELETE CONFIRMATION
  // ------------------------------------------------

  Future<void> deleteNote(int index) async {
    final note = notes[index];

    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Note?'),

          content: Text('How would you like to delete "${note.title}"?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, 'cancel');
              },
              child: const Text('Cancel'),
            ),

            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext, 'app');
              },
              child: const Text('App Only'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, 'both');
              },
              child: const Text('App + Storage'),
            ),
          ],
        );
      },
    );

    if (choice == null || choice == 'cancel') {
      return;
    }

    if (choice == 'both') {
      try {
        if (note.filePath != null) {
          final file = File(note.filePath!);

          if (await file.exists()) {
            await file.delete();
          }
        }
      } catch (e) {
        showMessage('Could not delete storage file: $e');
        return;
      }
    }

    setState(() {
      notes.removeWhere((item) => item.id == note.id);
    });

    await saveNotes();

    showMessage(
      choice == 'app'
          ? 'Note removed from app. Storage file retained.'
          : 'Note deleted from app and storage.',
    );
  }

  // ------------------------------------------------
  // MESSAGE
  // ------------------------------------------------

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  // ------------------------------------------------
  // NOTE CARD
  // ------------------------------------------------

  Widget buildNoteCard(int index) {
    final note = notes[index];

    final isVoice = note.type == 'voice';

    return Card(
      elevation: 3,
      color: isVoice ? Colors.deepPurple.shade100 : Colors.amber.shade100,

      child: InkWell(
        onTap: () {
          if (isVoice) {
            playVoiceNote(note);
          } else {
            editNote(index);
          }
        },

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Icon(
                    isVoice ? Icons.mic : Icons.edit_note,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(width: 5),

                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Center(
                  child: isVoice
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.play_circle_fill,
                              size: 55,
                              color: Colors.deepPurple,
                            ),
                            SizedBox(height: 5),
                            Text('Tap to play'),
                          ],
                        )
                      : Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            note.content,
                            overflow: TextOverflow.fade,
                          ),
                        ),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isVoice)
                    const Icon(Icons.audiotrack, color: Colors.deepPurple),

                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteNote(index),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------
  // MAIN UI
  // ------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
          ? const Center(
              child: Text(
                'No notes yet!\nTap + to create your first note.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),

              itemCount: notes.length,

              itemBuilder: (context, index) {
                return buildNoteCard(index);
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddOptions,
        child: const Icon(Icons.add),
      ),
    );
  }
}
//
//** */
/////////
