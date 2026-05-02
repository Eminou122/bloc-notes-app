// Phase 1 : Fondations
// Création du modèle Note avec les propriétés de base demandées (id, title, content, createdAt).

class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  // Convertit un objet Note en Map pour le stockage JSON.
  // Lors de la conversion, l'objet DateTime est converti au format String via toIso8601String(),
  // car le format JSON natif ne supporte pas les types de dates complexes.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Reconstruit un objet Note à partir d'une Map JSON.
  // Ici, nous utilisons DateTime.parse() pour transformer la String ISO8601 en objet DateTime utilisable par Flutter.
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
