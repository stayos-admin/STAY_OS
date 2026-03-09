class Vote {
  String username;
  DateTime time;

  Vote({
    required this.username,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'time': time,
    };
  }

  factory Vote.fromMap(Map<String, dynamic> map) {
    return Vote(
      username: map['username'],
      time: (map['time']).toDate(),
    );
  }
}