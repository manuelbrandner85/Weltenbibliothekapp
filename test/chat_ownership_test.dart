// Own chat messages are recognised by the account, not only by the name.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/utils/chat_ownership.dart';

void main() {
  bool own(Map<String, dynamic> msg,
          {String userId = 'id-1', String username = 'Mira'}) =>
      isOwnChatMessage(msg, userId: userId, username: username);

  test('the account decides, even when the stored name differs', () {
    expect(own({'user_id': 'id-1', 'username': 'user_0a1b'}), isTrue);
    expect(own({'userId': 'id-1', 'username': 'Mitglied'}), isTrue);
  });

  test('old messages without id fall back to the name', () {
    expect(own({'username': 'mira '}), isTrue);
    expect(own({'username': 'Lena'}), isFalse);
  });

  test('messages of others and empty values are not own', () {
    expect(own({'user_id': 'id-2', 'username': 'Lena'}), isFalse);
    expect(own({'user_id': '', 'username': ''}, userId: '', username: ''),
        isFalse);
    expect(own(<String, dynamic>{}, userId: '', username: ''), isFalse);
  });

  test('automatic account names are never shown', () {
    expect(chatSenderLabel('user_${'0a1b2c3d' * 4}'), 'Mitglied');
    expect(chatSenderLabel('Mira'), 'Mira');
    expect(chatSenderLabel('user_friendly'), 'user_friendly');
    expect(chatSenderLabel(null), 'Unbekannt');
  });
}
