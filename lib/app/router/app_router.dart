import 'package:go_router/go_router.dart';

import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

/// Three routes, no nested shells: the list is the root, the editor and the
/// settings screen are pushed on top.
GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const NotesPage()),
      GoRoute(
        path: '/note/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          // `/note/new` and `/note/<uuid>` share one route; the literal wins.
          return NoteEditorPage(noteId: id == 'new' ? null : id);
        },
      ),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    ],
  );
}
