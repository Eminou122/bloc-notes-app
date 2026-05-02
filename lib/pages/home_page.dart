import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../services/note_service.dart';
import 'add_note_page.dart';
import 'api_notes_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Phase 1 : Cette page utilisait setState au départ. 
  // Phase 2 : Elle utilise désormais Provider/Consumer pour un état global.
  // La gestion de la recherche est faite directement via le Textfield
  final TextEditingController _searchController = TextEditingController();

  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      if (mounted) {
        setState(() {
          _isOnline = !result.contains(ConnectivityResult.none);
        });
      }
    });
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    if (mounted) {
      setState(() {
        _isOnline = !result.contains(ConnectivityResult.none);
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddNote(BuildContext context) async {
    // Phase 1 : Utilise Navigator.push pour aller vers la page d'ajout
    final Note? newNote = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const AddNotePage()),
    );

    // Si on a reçu une nouvelle note en retour (via Navigator.pop), on l'ajoute
    if (newNote != null && context.mounted) {
      // Phase 2 : On utilise le provider pour ajouter la note
      Provider.of<NoteService>(context, listen: false).addNote(newNote);
      
      // En Phase 1, on aurait fait:
      // setState(() { _notes.add(newNote); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bloc-Notes'),
        // Phase 2 : TextField dans l'AppBar pour la recherche en temps réel
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une note...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor:Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                // Phase 2 : Met à jour la recherche via le service
                Provider.of<NoteService>(context, listen: false).updateSearchQuery(value);
              },
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Icon(
              _isOnline ? Icons.wifi : Icons.wifi_off,
              color: _isOnline ? Colors.green : Colors.red,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cloud),
            tooltip: 'Notes API',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ApiNotesPage()),
              );
            },
          ),
          // Phase 2 : Menu de tri
          Consumer<NoteService>(
            builder: (context, noteService, child) {
              return PopupMenuButton<SortOption>(
                onSelected: (option) {
                  noteService.updateSortOption(option);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: SortOption.dateDesc,
                    child: Text('Le plus récent en premier'),
                  ),
                  const PopupMenuItem(
                    value: SortOption.titleAsc,
                    child: Text('Titre (A-Z)'),
                  ),
                  const PopupMenuItem(
                    value: SortOption.titleDesc,
                    child: Text('Titre (Z-A)'),
                  ),
                ],
                icon: const Icon(Icons.sort),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Phase 2 : Consumer ciblé et optimisé uniquement pour afficher le compteur (ne re-reconstruit pas toute la vue)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vos Notes',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Consumer<NoteService>(
                  builder: (context, noteService, child) {
                    return Text(
                      '${noteService.notesCount} note(s)',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Phase 2 : Affichage de la liste consommant le Service
          Expanded(
            child: Consumer<NoteService>(
              builder: (context, noteService, child) {
                final notes = noteService.notes;

                if (notes.isEmpty) {
                  return const Center(
                    child: Text('Aucune note trouvée.'),
                  );
                }

                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    
                    // Phase 1 & 2 : Utilisation de Dismissible pour la suppression
                    return Dismissible(
                      key: Key(note.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        // Phase 2 : Suppression via le service
                        noteService.deleteNote(note.id);
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${note.title} supprimée')),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(
                            note.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            note.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      // Phase 1 : Bouton pour naviguer vers la création
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddNote(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
