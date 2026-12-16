abstract final class MessagesPaths {
  static const messages = '/messages';
  static const roomPattern = '/messages/room/:conversationId';

  static String room(String conversationId) => '/messages/room/$conversationId';
}
