class WordDatabase {
  String name;
  String emoji;
  color cardColor;
  String[][] words;

  WordDatabase(String name, String emoji, color cardColor, String[][] words) {
    this.name      = name;
    this.emoji     = emoji;
    this.cardColor = cardColor;
    this.words     = words;
  }
}
