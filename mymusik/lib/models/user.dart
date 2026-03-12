class User {
  final String name;
  final String? userProfile;
  final int createAt;
  int playedCount;

  User({required this.name, this.userProfile, required this.createAt, required this.playedCount});
}
