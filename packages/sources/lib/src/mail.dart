/// Unread mail, reduced to what the edition prints: who and what about. Message bodies
/// are never requested (Gmail `gmail.metadata`, Microsoft `Mail.ReadBasic`).
class MailMessage {
  const MailMessage({required this.from, required this.subject, this.received});
  final String from;
  final String subject;
  final DateTime? received;
}

class MailSummary {
  const MailSummary({required this.account, required this.unread, required this.messages});

  /// Shown above the messages, e.g. the address or "Gmail".
  final String account;

  /// Unread messages in the inbox.
  final int unread;

  /// The most recent unread ones.
  final List<MailMessage> messages;
}

abstract interface class MailSource {
  String get provider;
  Future<MailSummary> unread({int limit = 5});
}

/// Gives a fresh access token for each request (refreshing it when needed).
typedef AccessToken = Future<String> Function();

/// `"Ada Lovelace" <ada@example.com>` → `Ada Lovelace`; a bare address stays as it is.
String senderName(String header) {
  final m = RegExp(r'^\s*"?([^"<]*?)"?\s*<([^>]+)>\s*$').firstMatch(header);
  if (m == null) return header.trim();
  final name = m.group(1)!.trim();
  return name.isEmpty ? m.group(2)!.trim() : name;
}
