/// Whether a chat message was sent from this account.
///
/// The server stores every message with the account id and the one name of the
/// account. The local profile of a world can carry a different name, so the
/// id decides first and the name is only the fallback for old messages.
bool isOwnChatMessage(
  Map<String, dynamic> msg, {
  required String userId,
  required String username,
}) {
  final id = (msg['userId'] ?? msg['user_id'] ?? '').toString();
  if (id.isNotEmpty && id == userId) return true;
  final mine = username.trim().toLowerCase();
  final name = (msg['username'] ?? '').toString().trim().toLowerCase();
  return mine.isNotEmpty && name == mine;
}
