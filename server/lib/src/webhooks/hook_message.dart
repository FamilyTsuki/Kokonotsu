/// Note à écrire dans le journal après un appel de webhook.
class HookMessage {
  const HookMessage({required this.title, required this.text});

  final String title;
  final String text;
}
