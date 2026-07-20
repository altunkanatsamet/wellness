enum AiSuggestionType { nutrition, task, reminder, motivation, weight }

class AiSuggestion {
  final String icon; // material icon adı, UI'da map'lenir
  final String title;
  final String message;
  final AiSuggestionType type;

  AiSuggestion({required this.icon, required this.title, required this.message, required this.type});
}
