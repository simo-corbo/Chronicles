/// Unread mail, reduced to what the edition prints: who and what about. Message bodies
/// are never requested (Gmail `gmail.metadata`, Microsoft `Mail.ReadBasic`).
class MailMessage {
  const MailMessage({
    required this.from,
    required this.subject,
    this.received,
    this.address = '',
    this.marked = false,
    this.flagged = false,
    this.highPriority = false,
  });
  final String from;
  final String subject;
  final DateTime? received;

  /// Sender address, lower case, for the chosen senders.
  final String address;

  /// Marked by the service: Gmail "Important", Outlook "Focused".
  final bool marked;

  /// Starred (Gmail) or flagged (Outlook).
  final bool flagged;

  /// Sent with high priority / importance.
  final bool highPriority;
}

/// Which unread mail is worth printing: any message that meets at least one rule.
class MailRules {
  const MailRules({this.marked = true, this.flagged = true, this.highPriority = true, this.senders = const []});
  final bool marked;
  final bool flagged;
  final bool highPriority;

  /// Addresses or domains ("relatore@uni.it", "@uni.it"), any case.
  final List<String> senders;

  bool keeps(MailMessage m) =>
      (marked && m.marked) ||
      (flagged && m.flagged) ||
      (highPriority && m.highPriority) ||
      senders.any((s) {
        final want = s.trim().toLowerCase();
        return want.isNotEmpty && (want.startsWith('@') ? m.address.endsWith(want) : m.address == want);
      });

  /// [box] with only the messages kept, at most [limit].
  MailSummary apply(MailSummary box, {int limit = 5}) =>
      MailSummary(account: box.account, unread: box.unread, messages: box.messages.where(keeps).take(limit).toList());
}

class MailSummary {
  const MailSummary({required this.account, required this.unread, required this.messages});

  /// Shown above the messages, e.g. the address or "Gmail".
  final String account;

  /// Unread messages in the inbox.
  final int unread;

  /// The most recent unread ones (before [MailRules], up to the fetch limit).
  final List<MailMessage> messages;
}

abstract interface class MailSource {
  String get provider;
  /// The latest unread messages in the inbox, with what [MailRules] needs.
  Future<MailSummary> unread({int limit = 20});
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

/// `"Ada Lovelace" <Ada@Example.com>` → `ada@example.com`.
String senderAddress(String header) {
  final m = RegExp(r'<([^>]+)>').firstMatch(header);
  return (m?.group(1) ?? header).trim().toLowerCase();
}
