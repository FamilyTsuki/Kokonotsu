/// Action impossible, avec un message à montrer tel quel.
class ActionException implements Exception {
  const ActionException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}
