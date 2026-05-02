import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

// Phase 2 : Refactoring Avancé
// Déplacement de la logique de gestion des notes vers un service dédié qui étend ChangeNotifier.
// Ce service gère les ajouts, suppressions, la recherche et le tri des notes.

enum SortOption {
  dateDesc, // Date: Du plus récent au plus ancien
  titleAsc, // Titre: A-Z
  titleDesc, // Titre: Z-A
}

class NoteService extends ChangeNotifier {
  // Liste privée des notes complète
  final List<Note> _notes = [];

  NoteService() {
    _loadNotes();
  }

  // --- Sauvegarde & Chargement (Persistance Locale) ---
  
  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    
    if (notesJson != null) {
      final List<dynamic> decodedList = jsonDecode(notesJson);
      _notes.clear();
      _notes.addAll(decodedList.map((item) => Note.fromJson(item)).toList());
      notifyListeners();
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String notesJson = jsonEncode(_notes.map((note) => note.toJson()).toList());
    await prefs.setString('notes', notesJson);
  }

  // Critères de filtrage et tri
  String _searchQuery = '';
  SortOption _currentSort = SortOption.dateDesc;

  // Getter qui renvoie la liste filtrée et triée
  List<Note> get notes {
    // 1. Filtrage par recherche
    List<Note> filtered = _notes.where((note) {
      final query = _searchQuery.toLowerCase();
      return note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);
    }).toList();

    // 2. Tri
    filtered.sort((a, b) {
      switch (_currentSort) {
        case SortOption.dateDesc:
          return b.createdAt.compareTo(a.createdAt);
        case SortOption.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case SortOption.titleDesc:
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
      }
    });

    return filtered;
  }

  // Getter optimisé pour ne renvoyer que le nombre total de notes
  int get notesCount => _notes.length;

  int get filteredNotesCount => notes.length;

  String get searchQuery => _searchQuery;

  SortOption get currentSort => _currentSort;

  // --- Actions ---

  void addNote(Note note) {
    _notes.add(note);
    _saveNotes(); // Sauvegarde après un ajout
    notifyListeners(); // Informe les Consumers qu'il faut se mettre à jour
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    _saveNotes(); // Sauvegarde après une suppression
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void updateSortOption(SortOption option) {
    _currentSort = option;
    notifyListeners();
  }
}
