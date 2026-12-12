// Maps the media type the app sends with a chat message to the
// chat_messages.message_type value (CHECK: text|image|voice|file|system).
// The app sends 'voice' for voice messages; older builds sent 'audio'.
export function chatMessageType(mediaType) {
  switch (String(mediaType || '').toLowerCase()) {
    case 'voice':
    case 'audio':
      return 'voice';
    case 'image':
      return 'image';
    case 'file':
      return 'file';
    default:
      return 'text';
  }
}
