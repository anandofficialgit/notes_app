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

// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:record/record.dart';
// import 'package:audioplayers/audioplayers.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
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
//   String id;
//   String title;
//   String content;
//   String type;
//   String? filePath;

//   Note({
//     required this.id,
//     required this.title,
//     required this.content,
//     this.type = 'text',
//     this.filePath,
//   });

//   Map<String, dynamic> toJson() => {
//     'id': id,
//     'title': title,
//     'content': content,
//     'type': type,
//     'filePath': filePath,
//   };

//   factory Note.fromJson(Map<String, dynamic> json) {
//     return Note(
//       id:
//           json['id']?.toString() ??
//           DateTime.now().microsecondsSinceEpoch.toString(),
//       title: json['title']?.toString() ?? 'Untitled',
//       content: json['content']?.toString() ?? '',
//       type: json['type']?.toString() ?? 'text',
//       filePath: json['filePath']?.toString(),
//     );
//   }
// }

// class NotesHome extends StatefulWidget {
//   const NotesHome({super.key});

//   @override
//   State<NotesHome> createState() => _NotesHomeState();
// }

// class _NotesHomeState extends State<NotesHome> {
//   List<Note> notes = [];

//   final AudioPlayer player = AudioPlayer();

//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     loadNotes();
//   }

//   @override
//   void dispose() {
//     player.dispose();
//     super.dispose();
//   }

//   String newId() => DateTime.now().microsecondsSinceEpoch.toString();

//   // ------------------------------------------------
//   // LOAD NOTES
//   // ------------------------------------------------

//   Future<void> loadNotes() async {
//     final prefs = await SharedPreferences.getInstance();

//     final data = prefs.getString('notes');

//     if (data != null) {
//       final List decoded = jsonDecode(data);

//       notes = decoded
//           .map((item) => Note.fromJson(Map<String, dynamic>.from(item)))
//           .toList();
//     }

//     if (mounted) {
//       setState(() {
//         loading = false;
//       });
//     }
//   }

//   // ------------------------------------------------
//   // SAVE NOTE INFORMATION
//   // ------------------------------------------------

//   Future<void> saveNotes() async {
//     final prefs = await SharedPreferences.getInstance();

//     final data = jsonEncode(notes.map((note) => note.toJson()).toList());

//     await prefs.setString('notes', data);
//   }

//   // ------------------------------------------------
//   // STORAGE DIRECTORY
//   // ------------------------------------------------

//   Future<Directory> getNotesDirectory(String folder) async {
//     Directory baseDirectory;

//     if (Platform.isAndroid) {
//       var status = await Permission.manageExternalStorage.status;

//       if (!status.isGranted) {
//         status = await Permission.manageExternalStorage.request();
//       }

//       if (!status.isGranted) {
//         throw Exception(
//           'Storage permission not granted. Please allow All files access.',
//         );
//       }

//       baseDirectory = Directory('/storage/emulated/0/my_notes_store');
//     } else {
//       final appDirectory = await getApplicationDocumentsDirectory();

//       baseDirectory = Directory('${appDirectory.path}/my_notes_store');
//     }

//     final directory = Directory('${baseDirectory.path}/$folder');

//     if (!await directory.exists()) {
//       await directory.create(recursive: true);
//     }

//     return directory;
//   }

//   // ------------------------------------------------
//   // EXPORT TEXT NOTE
//   // ------------------------------------------------

//   Future<void> exportTextNote(Note note) async {
//     final directory = await getNotesDirectory('Text_Notes');

//     final file = File('${directory.path}/note_${note.id}.txt');

//     final content =
//         '''
// Title: ${note.title}

// ${note.content}
// ''';

//     await file.writeAsString(content);

//     note.filePath = file.path;

//     await saveNotes();
//   }

//   // ------------------------------------------------
//   // ADD NOTE OPTIONS
//   // ------------------------------------------------

//   void showAddOptions() {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return SafeArea(
//           child: Wrap(
//             children: [
//               const Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Text(
//                   'What type of note would you like to add?',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//               ),

//               ListTile(
//                 leading: const Icon(
//                   Icons.edit_note,
//                   color: Colors.deepPurple,
//                   size: 30,
//                 ),
//                 title: const Text('Text Note'),
//                 subtitle: const Text('Write and save a text note'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   addTextNote();
//                 },
//               ),

//               ListTile(
//                 leading: const Icon(Icons.mic, color: Colors.red, size: 30),
//                 title: const Text('Voice Note'),
//                 subtitle: const Text('Record and save an audio note'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   recordVoiceNote();
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ------------------------------------------------
//   // ADD TEXT NOTE
//   // ------------------------------------------------

//   void addTextNote() {
//     final titleController = TextEditingController();
//     final contentController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text('Create Text Note'),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: titleController,
//                   decoration: const InputDecoration(labelText: 'Title'),
//                 ),
//                 TextField(
//                   controller: contentController,
//                   maxLines: 5,
//                   decoration: const InputDecoration(
//                     labelText: 'Write your note',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (titleController.text.trim().isEmpty &&
//                     contentController.text.trim().isEmpty) {
//                   return;
//                 }

//                 final note = Note(
//                   id: newId(),
//                   title: titleController.text.trim().isEmpty
//                       ? 'Untitled'
//                       : titleController.text.trim(),
//                   content: contentController.text,
//                 );

//                 setState(() {
//                   notes.add(note);
//                 });

//                 await saveNotes();

//                 try {
//                   await exportTextNote(note);
//                   showMessage('Text note saved successfully!');
//                 } catch (e) {
//                   showMessage(
//                     'Note saved in app, but storage export failed: $e',
//                   );
//                 }

//                 if (dialogContext.mounted) {
//                   Navigator.pop(dialogContext);
//                 }
//               },
//               child: const Text('Save'),
//             ),
//           ],
//         );
//       },
//     ).then((_) {
//       titleController.dispose();
//       contentController.dispose();
//     });
//   }

//   // ------------------------------------------------
//   // RECORD VOICE NOTE
//   // ------------------------------------------------

//   Future<void> recordVoiceNote() async {
//     final recorder = AudioRecorder();

//     final titleController = TextEditingController();

//     bool isRecording = false;
//     String? recordingPath;
//     String? errorMessage;

//     try {
//       await showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (dialogContext) {
//           return StatefulBuilder(
//             builder: (context, updateDialog) {
//               return AlertDialog(
//                 title: const Text('Voice Note'),

//                 content: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: titleController,
//                       decoration: const InputDecoration(
//                         labelText: 'Voice note title',
//                       ),
//                     ),

//                     const SizedBox(height: 25),

//                     Icon(
//                       isRecording ? Icons.mic : Icons.mic_none,
//                       size: 65,
//                       color: isRecording ? Colors.red : Colors.deepPurple,
//                     ),

//                     const SizedBox(height: 10),

//                     Text(
//                       isRecording
//                           ? 'Recording in progress...'
//                           : 'Ready to record',
//                     ),

//                     if (errorMessage != null)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 10),
//                         child: Text(
//                           errorMessage!,
//                           style: const TextStyle(color: Colors.red),
//                         ),
//                       ),
//                   ],
//                 ),

//                 actions: [
//                   TextButton(
//                     onPressed: () async {
//                       if (isRecording) {
//                         await recorder.cancel();
//                       }

//                       if (recordingPath != null) {
//                         final file = File(recordingPath!);

//                         if (await file.exists()) {
//                           await file.delete();
//                         }
//                       }

//                       if (dialogContext.mounted) {
//                         Navigator.pop(dialogContext);
//                       }
//                     },
//                     child: const Text('Cancel'),
//                   ),

//                   ElevatedButton.icon(
//                     icon: Icon(
//                       isRecording ? Icons.stop : Icons.fiber_manual_record,
//                     ),

//                     label: Text(
//                       isRecording ? 'Stop & Save' : 'Start Recording',
//                     ),

//                     onPressed: () async {
//                       try {
//                         if (!isRecording) {
//                           final hasPermission = await recorder.hasPermission();

//                           if (!hasPermission) {
//                             updateDialog(() {
//                               errorMessage = 'Microphone permission denied.';
//                             });
//                             return;
//                           }

//                           final directory = await getNotesDirectory(
//                             'Voice_Notes',
//                           );

//                           final id = newId();

//                           recordingPath = '${directory.path}/voice_$id.m4a';

//                           await recorder.start(
//                             const RecordConfig(
//                               encoder: AudioEncoder.aacLc,
//                               bitRate: 128000,
//                               sampleRate: 44100,
//                             ),
//                             path: recordingPath!,
//                           );

//                           updateDialog(() {
//                             isRecording = true;
//                             errorMessage = null;
//                           });
//                         } else {
//                           final savedPath = await recorder.stop();

//                           if (savedPath == null) {
//                             updateDialog(() {
//                               isRecording = false;
//                               errorMessage = 'Recording could not be saved.';
//                             });
//                             return;
//                           }

//                           final note = Note(
//                             id: newId(),
//                             title: titleController.text.trim().isEmpty
//                                 ? 'Voice Note'
//                                 : titleController.text.trim(),
//                             content: 'Voice recording',
//                             type: 'voice',
//                             filePath: savedPath,
//                           );

//                           setState(() {
//                             notes.add(note);
//                           });

//                           await saveNotes();

//                           if (dialogContext.mounted) {
//                             Navigator.pop(dialogContext);
//                           }

//                           showMessage('Voice note saved successfully!');
//                         }
//                       } catch (e) {
//                         updateDialog(() {
//                           errorMessage = e.toString();
//                         });
//                       }
//                     },
//                   ),
//                 ],
//               );
//             },
//           );
//         },
//       );
//     } finally {
//       await recorder.dispose();
//       titleController.dispose();
//     }
//   }

//   // ------------------------------------------------
//   // PLAY VOICE NOTE
//   // ------------------------------------------------

//   Future<void> playVoiceNote(Note note) async {
//     if (note.filePath == null) {
//       showMessage('Audio file path not found.');
//       return;
//     }

//     try {
//       final file = File(note.filePath!);

//       if (!await file.exists()) {
//         showMessage('Voice recording file not found.');
//         return;
//       }

//       await player.stop();

//       await player.play(DeviceFileSource(note.filePath!));
//     } catch (e) {
//       showMessage('Unable to play voice note: $e');
//     }
//   }

//   // ------------------------------------------------
//   // EDIT TEXT NOTE
//   // ------------------------------------------------

//   void editNote(int index) {
//     final note = notes[index];

//     final titleController = TextEditingController(text: note.title);

//     final contentController = TextEditingController(text: note.content);

//     showDialog(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text('Edit Note'),

//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: titleController,
//                   decoration: const InputDecoration(labelText: 'Title'),
//                 ),
//                 TextField(
//                   controller: contentController,
//                   maxLines: 5,
//                   decoration: const InputDecoration(labelText: 'Content'),
//                 ),
//               ],
//             ),
//           ),

//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text('Cancel'),
//             ),

//             ElevatedButton(
//               onPressed: () async {
//                 setState(() {
//                   note.title = titleController.text;
//                   note.content = contentController.text;
//                 });

//                 await saveNotes();

//                 try {
//                   await exportTextNote(note);
//                   showMessage('Note updated successfully!');
//                 } catch (e) {
//                   showMessage('App updated, but storage export failed: $e');
//                 }

//                 if (dialogContext.mounted) {
//                   Navigator.pop(dialogContext);
//                 }
//               },
//               child: const Text('Update'),
//             ),
//           ],
//         );
//       },
//     ).then((_) {
//       titleController.dispose();
//       contentController.dispose();
//     });
//   }

//   // ------------------------------------------------
//   // DELETE CONFIRMATION
//   // ------------------------------------------------

//   Future<void> deleteNote(int index) async {
//     final note = notes[index];

//     final choice = await showDialog<String>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text('Delete Note?'),

//           content: Text('How would you like to delete "${note.title}"?'),

//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext, 'cancel');
//               },
//               child: const Text('Cancel'),
//             ),

//             OutlinedButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext, 'app');
//               },
//               child: const Text('App Only'),
//             ),

//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 Navigator.pop(dialogContext, 'both');
//               },
//               child: const Text('App + Storage'),
//             ),
//           ],
//         );
//       },
//     );

//     if (choice == null || choice == 'cancel') {
//       return;
//     }

//     if (choice == 'both') {
//       try {
//         if (note.filePath != null) {
//           final file = File(note.filePath!);

//           if (await file.exists()) {
//             await file.delete();
//           }
//         }
//       } catch (e) {
//         showMessage('Could not delete storage file: $e');
//         return;
//       }
//     }

//     setState(() {
//       notes.removeWhere((item) => item.id == note.id);
//     });

//     await saveNotes();

//     showMessage(
//       choice == 'app'
//           ? 'Note removed from app. Storage file retained.'
//           : 'Note deleted from app and storage.',
//     );
//   }

//   // ------------------------------------------------
//   // MESSAGE
//   // ------------------------------------------------

//   void showMessage(String message) {
//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
//     );
//   }

//   // ------------------------------------------------
//   // NOTE CARD
//   // ------------------------------------------------

//   Widget buildNoteCard(int index) {
//     final note = notes[index];

//     final isVoice = note.type == 'voice';

//     return Card(
//       elevation: 3,
//       color: isVoice ? Colors.deepPurple.shade100 : Colors.amber.shade100,

//       child: InkWell(
//         onTap: () {
//           if (isVoice) {
//             playVoiceNote(note);
//           } else {
//             editNote(index);
//           }
//         },

//         child: Padding(
//           padding: const EdgeInsets.all(12),

//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,

//             children: [
//               Row(
//                 children: [
//                   Icon(
//                     isVoice ? Icons.mic : Icons.edit_note,
//                     color: Colors.deepPurple,
//                   ),

//                   const SizedBox(width: 5),

//                   Expanded(
//                     child: Text(
//                       note.title,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 17,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 10),

//               Expanded(
//                 child: Center(
//                   child: isVoice
//                       ? Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: const [
//                             Icon(
//                               Icons.play_circle_fill,
//                               size: 55,
//                               color: Colors.deepPurple,
//                             ),
//                             SizedBox(height: 5),
//                             Text('Tap to play'),
//                           ],
//                         )
//                       : Align(
//                           alignment: Alignment.topLeft,
//                           child: Text(
//                             note.content,
//                             overflow: TextOverflow.fade,
//                           ),
//                         ),
//                 ),
//               ),

//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   if (isVoice)
//                     const Icon(Icons.audiotrack, color: Colors.deepPurple),

//                   IconButton(
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                     onPressed: () => deleteNote(index),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ------------------------------------------------
//   // MAIN UI
//   // ------------------------------------------------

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

//       body: loading
//           ? const Center(child: CircularProgressIndicator())
//           : notes.isEmpty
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
//                 return buildNoteCard(index);
//               },
//             ),

//       floatingActionButton: FloatingActionButton(
//         onPressed: showAddOptions,
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesApp());
}

class Note {
  final String id;
  String title;
  String folder;
  String deltaJson;
  String plainText;
  String type;
  String? filePath;

  Note({
    required this.id,
    required this.title,
    required this.folder,
    required this.deltaJson,
    required this.plainText,
    this.type = 'text',
    this.filePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'folder': folder,
    'deltaJson': deltaJson,
    'plainText': plainText,
    'type': type,
    'filePath': filePath,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    // Backward compatibility with the earlier title/content note format.
    final oldContent = (json['content'] ?? '').toString();
    final oldDelta = json['deltaJson']?.toString();
    final delta =
        oldDelta ??
        jsonEncode([
          {'insert': '$oldContent\n'},
        ]);

    return Note(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      folder: (json['folder'] ?? 'General').toString(),
      deltaJson: delta,
      plainText: (json['plainText'] ?? oldContent).toString(),
      type: (json['type'] ?? 'text').toString(),
      filePath: json['filePath']?.toString(),
    );
  }
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString('theme_mode') ?? 'system';
    if (!mounted) return;
    setState(() {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == savedMode,
        orElse: () => ThemeMode.system,
      );
    });
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode.name);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Notes',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        quill.FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: NotesHome(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
    );
  }
}

class NotesHome extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const NotesHome({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  List<Note> notes = [];
  final AudioPlayer audioPlayer = AudioPlayer();
  List<String> folders = ['General'];
  String selectedFolder = 'All folders';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final noteData = prefs.getString('notes');
    final folderData = prefs.getStringList('note_folders') ?? ['General'];

    if (noteData != null) {
      final decoded = jsonDecode(noteData) as List;
      notes = decoded
          .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    folders = folderData.toSet().toList();
    if (!folders.contains('General')) folders.insert(0, 'General');

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> persistData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'notes',
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
    await prefs.setStringList('note_folders', folders);
  }

  Future<Directory> notesRoot() async {
    if (Platform.isAndroid) {
      var status = await Permission.manageExternalStorage.status;
      if (!status.isGranted) {
        status = await Permission.manageExternalStorage.request();
      }
      if (!status.isGranted) {
        throw Exception(
          'Storage access was not granted. Allow "All files access" in Android settings.',
        );
      }
      return Directory('/storage/emulated/0/my_notes_store');
    }

    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/my_notes_store');
  }

  String safeFolderName(String value) {
    final cleaned = value
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');
    return cleaned.isEmpty ? 'General' : cleaned;
  }

  Future<Directory> folderDirectory(String folder) async {
    final root = await notesRoot();
    final directory = Directory('${root.path}/${safeFolderName(folder)}');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<void> writeNoteFiles(Note note) async {
    final directory = await folderDirectory(note.folder);

    if (note.type == 'voice') {
      // Voice recordings are already written as .m4a files by the recorder.
      if (note.filePath == null || !await File(note.filePath!).exists()) {
        throw Exception('Voice recording file was not found.');
      }
      return;
    }

    // JSON preserves rich formatting; TXT is a portable plain-text copy.
    final jsonFile = File('${directory.path}/note_${note.id}.json');
    final txtFile = File('${directory.path}/note_${note.id}.txt');

    await jsonFile.writeAsString(
      jsonEncode({
        'id': note.id,
        'title': note.title,
        'folder': note.folder,
        'delta': jsonDecode(note.deltaJson),
      }),
    );

    await txtFile.writeAsString('Title: ${note.title}\n\n${note.plainText}');
  }

  Future<void> removeNoteFiles(Note note) async {
    if (note.filePath != null) {
      final audioFile = File(note.filePath!);
      if (await audioFile.exists()) await audioFile.delete();
    }

    final directory = await folderDirectory(note.folder);
    for (final extension in ['json', 'txt']) {
      final file = File('${directory.path}/note_${note.id}.$extension');
      if (await file.exists()) await file.delete();
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void showAddOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose note type',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Text note'),
              onTap: () {
                Navigator.pop(sheetContext);
                openEditor();
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic, color: Colors.red),
              title: const Text('Voice note'),
              onTap: () {
                Navigator.pop(sheetContext);
                recordVoiceNote();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> recordVoiceNote() async {
    final recorder = AudioRecorder();
    final titleController = TextEditingController();
    final folder = selectedFolder == 'All folders' ? 'General' : selectedFolder;
    String? savedPath;
    bool recording = false;
    String? error;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, updateDialog) => AlertDialog(
            title: const Text('Record voice note'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 18),
                Icon(
                  recording ? Icons.mic : Icons.mic_none,
                  size: 58,
                  color: recording ? Colors.red : Colors.deepPurple,
                ),
                Text(recording ? 'Recording...' : 'Ready to record'),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  if (recording) await recorder.cancel();
                  if (savedPath != null && await File(savedPath!).exists()) {
                    await File(savedPath!).delete();
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                icon: Icon(recording ? Icons.stop : Icons.fiber_manual_record),
                label: Text(recording ? 'Stop & save' : 'Start recording'),
                onPressed: () async {
                  try {
                    if (!recording) {
                      if (!await recorder.hasPermission()) {
                        updateDialog(
                          () => error = 'Microphone permission denied.',
                        );
                        return;
                      }
                      final dir = await folderDirectory(folder);
                      final id = DateTime.now().microsecondsSinceEpoch
                          .toString();
                      savedPath = '${dir.path}/voice_$id.m4a';
                      await recorder.start(
                        const RecordConfig(
                          encoder: AudioEncoder.aacLc,
                          bitRate: 128000,
                          sampleRate: 44100,
                        ),
                        path: savedPath!,
                      );
                      updateDialog(() {
                        recording = true;
                        error = null;
                      });
                    } else {
                      final path = await recorder.stop();
                      if (path == null) {
                        updateDialog(() {
                          recording = false;
                          error = 'Recording could not be saved.';
                        });
                        return;
                      }
                      final id = DateTime.now().microsecondsSinceEpoch
                          .toString();
                      final note = Note(
                        id: id,
                        title: titleController.text.trim().isEmpty
                            ? 'Voice note'
                            : titleController.text.trim(),
                        folder: folder,
                        deltaJson: '[]',
                        plainText: 'Voice recording',
                        type: 'voice',
                        filePath: path,
                      );
                      setState(() => notes.insert(0, note));
                      await persistData();
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      showMessage('Voice note saved.');
                    }
                  } catch (e) {
                    updateDialog(() => error = e.toString());
                  }
                },
              ),
            ],
          ),
        ),
      );
    } finally {
      await recorder.dispose();
      titleController.dispose();
    }
  }

  Future<void> playVoiceNote(Note note) async {
    if (note.filePath == null || !await File(note.filePath!).exists()) {
      showMessage('Voice recording file not found.');
      return;
    }
    try {
      await audioPlayer.stop();
      await audioPlayer.play(DeviceFileSource(note.filePath!));
    } catch (e) {
      showMessage('Could not play recording: $e');
    }
  }

  Future<void> createFolder() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Folder name',
            hintText: 'e.g. Work, Personal, Study',
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null) return;
    final folder = safeFolderName(name);

    if (folders.contains(folder)) {
      showMessage('A folder with that name already exists.');
      return;
    }

    try {
      await folderDirectory(folder);
      setState(() {
        folders.add(folder);
        selectedFolder = folder;
      });
      await persistData();
      showMessage('Folder "$folder" created.');
    } catch (e) {
      showMessage('Could not create folder: $e');
    }
  }

  Future<void> openEditor({Note? existing}) async {
    final defaultFolder =
        existing?.folder ??
        (selectedFolder == 'All folders' ? 'General' : selectedFolder);

    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteEditorPage(
          existing: existing,
          folders: folders,
          initialFolder: defaultFolder,
        ),
      ),
    );

    if (result == null) return;

    final old = existing;
    setState(() {
      if (old == null) {
        notes.insert(0, result);
      } else {
        final index = notes.indexWhere((n) => n.id == old.id);
        if (index >= 0) notes[index] = result;
      }
    });

    try {
      if (old != null && old.folder != result.folder) {
        await removeNoteFiles(old);
      }
      await writeNoteFiles(result);
      await persistData();
      showMessage('Note saved.');
    } catch (e) {
      await persistData();
      showMessage('Note saved in the app, but file export failed: $e');
    }
  }

  Future<void> confirmDelete(Note note) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('What should happen to "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'cancel'),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, 'app'),
            child: const Text('App only'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, 'both'),
            child: const Text('App + storage'),
          ),
        ],
      ),
    );

    if (choice == null || choice == 'cancel') return;

    if (choice == 'both') {
      try {
        await removeNoteFiles(note);
      } catch (e) {
        showMessage('Could not remove storage files: $e');
        return;
      }
    }

    setState(() => notes.removeWhere((n) => n.id == note.id));
    await persistData();
    showMessage(
      choice == 'app'
          ? 'Removed from app. Storage copy was kept.'
          : 'Deleted from app and storage.',
    );
  }

  Future<void> openStorageBrowser() async {
    try {
      final root = await notesRoot();
      if (!await root.exists()) await root.create(recursive: true);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StorageBrowserPage(root: root)),
      );
    } catch (e) {
      showMessage('Cannot access phone storage: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleNotes = selectedFolder == 'All folders'
        ? notes
        : notes.where((n) => n.folder == selectedFolder).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Saved files in phone storage',
            icon: const Icon(Icons.folder_open),
            onPressed: openStorageBrowser,
          ),
          IconButton(
            tooltip: 'Create folder',
            icon: const Icon(Icons.create_new_folder_outlined),
            onPressed: createFolder,
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Choose appearance',
            initialValue: widget.themeMode,
            onSelected: widget.onThemeModeChanged,
            icon: const Icon(Icons.brightness_6_outlined),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ThemeMode.light,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.light_mode_outlined),
                  title: Text('Light mode'),
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.dark_mode_outlined),
                  title: Text('Dark mode'),
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.system,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.settings_brightness_outlined),
                  title: Text('Use device setting'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.folder_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: selectedFolder,
                          items: [
                            const DropdownMenuItem(
                              value: 'All folders',
                              child: Text('All folders'),
                            ),
                            ...folders.map(
                              (f) => DropdownMenuItem(value: f, child: Text(f)),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => selectedFolder = value);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: 'New folder',
                        onPressed: createFolder,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: visibleNotes.isEmpty
                      ? const Center(
                          child: Text(
                            'No notes in this view.\nTap + to create a note.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.85,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: visibleNotes.length,
                          itemBuilder: (context, index) {
                            final note = visibleNotes[index];
                            return Card(
                              color: Colors.amber.shade100,
                              child: InkWell(
                                onTap: () => note.type == 'voice'
                                    ? playVoiceNote(note)
                                    : openEditor(existing: note),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            note.type == 'voice'
                                                ? Icons.mic
                                                : Icons.edit_note,
                                            size: 18,
                                            color: Colors.deepPurple,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              note.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.folder,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Expanded(
                                        child: note.type == 'voice'
                                            ? const Center(
                                                child: Icon(
                                                  Icons.play_circle_fill,
                                                  size: 48,
                                                  color: Colors.deepPurple,
                                                ),
                                              )
                                            : Text(
                                                note.plainText,
                                                maxLines: 5,
                                                overflow: TextOverflow.fade,
                                                style: const TextStyle(
                                                  color: Colors.black87,
                                                ),
                                              ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => confirmDelete(note),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddOptions,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Full-screen rich-text editor.
class NoteEditorPage extends StatefulWidget {
  final Note? existing;
  final List<String> folders;
  final String initialFolder;

  const NoteEditorPage({
    super.key,
    this.existing,
    required this.folders,
    required this.initialFolder,
  });

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late final TextEditingController titleController;
  late final quill.QuillController quillController;
  late String selectedFolder;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.existing?.title ?? '');
    selectedFolder = widget.initialFolder;

    final existing = widget.existing;
    quill.Document document;

    if (existing != null) {
      try {
        document = quill.Document.fromJson(
          jsonDecode(existing.deltaJson) as List,
        );
      } catch (_) {
        document = quill.Document()..insert(0, '${existing.plainText}\n');
      }
    } else {
      document = quill.Document();
    }

    quillController = quill.QuillController(
      document: document,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    quillController.dispose();
    super.dispose();
  }

  void save() {
    final title = titleController.text.trim();
    final plainText = quillController.document.toPlainText().trim();

    if (title.isEmpty && plainText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title or note content.')),
      );
      return;
    }

    final note = Note(
      id:
          widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Untitled' : title,
      folder: selectedFolder,
      deltaJson: jsonEncode(quillController.document.toDelta().toJson()),
      plainText: plainText,
    );

    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Create text note' : 'Edit note'),
        actions: [
          IconButton(
            tooltip: 'Save note',
            icon: const Icon(Icons.save),
            onPressed: save,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Note title',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.folder_outlined),
                  const SizedBox(width: 8),
                  const Text('Save in:'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedFolder,
                      items: widget.folders
                          .map(
                            (folder) => DropdownMenuItem(
                              value: folder,
                              child: Text(folder),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedFolder = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Quill's toolbar provides bold, italic, underline, strike-through,
            // H1/H2/H3, font color and highlight/background color controls.
            quill.QuillSimpleToolbar(
              controller: quillController,
              config: const quill.QuillSimpleToolbarConfig(),
            ),
            const Divider(height: 1),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: quill.QuillEditor.basic(
                  controller: quillController,
                  config: const quill.QuillEditorConfig(
                    placeholder: 'Start writing your note...',
                    expands: true,
                    padding: EdgeInsets.all(8),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: save,
                  icon: const Icon(Icons.save),
                  label: const Text('Save note'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Separate browser for files physically stored under my_notes_store.
class StorageBrowserPage extends StatefulWidget {
  final Directory root;

  const StorageBrowserPage({super.key, required this.root});

  @override
  State<StorageBrowserPage> createState() => _StorageBrowserPageState();
}

class _StorageBrowserPageState extends State<StorageBrowserPage> {
  late Directory currentDirectory;
  List<FileSystemEntity> entries = [];
  final AudioPlayer storagePlayer = AudioPlayer();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    currentDirectory = widget.root;
    refresh();
  }

  @override
  void dispose() {
    storagePlayer.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    if (!await currentDirectory.exists()) {
      await currentDirectory.create(recursive: true);
    }
    final list = await currentDirectory.list(followLinks: false).toList();
    list.sort((a, b) {
      final aDir = a is Directory;
      final bDir = b is Directory;
      if (aDir != bDir) return aDir ? -1 : 1;
      return a.path.toLowerCase().compareTo(b.path.toLowerCase());
    });

    if (mounted) {
      setState(() {
        entries = list;
        loading = false;
      });
    }
  }

  Future<void> openEntry(FileSystemEntity entry) async {
    if (entry is Directory) {
      setState(() {
        currentDirectory = entry;
        loading = true;
      });
      await refresh();
      return;
    }

    if (entry is File && entry.path.toLowerCase().endsWith('.m4a')) {
      await storagePlayer.stop();
      await storagePlayer.play(DeviceFileSource(entry.path));
      return;
    }

    if (entry is File && entry.path.toLowerCase().endsWith('.txt')) {
      final text = await entry.readAsString();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            entry.uri.pathSegments.last,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(child: SelectableText(text)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> goUp() async {
    if (currentDirectory.path == widget.root.path) return;
    final parent = currentDirectory.parent;
    if (!parent.path.startsWith(widget.root.path)) return;

    setState(() {
      currentDirectory = parent;
      loading = true;
    });
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    final relativePath = currentDirectory.path.replaceFirst(
      widget.root.path,
      '',
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (currentDirectory.path == widget.root.path) {
              Navigator.pop(context);
            } else {
              goUp();
            }
          },
        ),
        title: const Text('Saved in phone storage'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'my_notes_store${relativePath.isEmpty ? '' : relativePath}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : entries.isEmpty
                ? const Center(child: Text('No saved files in this folder.'))
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final isDirectory = entry is Directory;
                      final name = entry.uri.pathSegments.isNotEmpty
                          ? entry.uri.pathSegments
                                .where((s) => s.isNotEmpty)
                                .last
                          : entry.path;

                      // Show the human-readable TXT export, not its JSON
                      // formatting sidecar.
                      if (!isDirectory &&
                          !entry.path.toLowerCase().endsWith('.txt') &&
                          !entry.path.toLowerCase().endsWith('.m4a')) {
                        return const SizedBox.shrink();
                      }

                      return ListTile(
                        leading: Icon(
                          isDirectory
                              ? Icons.folder
                              : (entry.path.toLowerCase().endsWith('.m4a')
                                    ? Icons.mic
                                    : Icons.description_outlined),
                          color: isDirectory
                              ? Colors.amber.shade800
                              : Colors.deepPurple,
                        ),
                        title: Text(name),
                        subtitle: Text(
                          isDirectory
                              ? 'Folder'
                              : (entry.path.toLowerCase().endsWith('.m4a')
                                    ? 'Voice recording — tap to play'
                                    : 'Text file — tap to read'),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openEntry(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
