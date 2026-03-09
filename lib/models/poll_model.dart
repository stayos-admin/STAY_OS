class Poll {
  String id;
  String question;
  List<String> options;

  Poll({
    required this.id,
    required this.question,
    required this.options,
  });

  factory Poll.fromMap(String id, Map<String, dynamic> map) {
    return Poll(
      id: id,
      question: map['question'],
      options: List<String>.from(map['options']),
    );
  }
}