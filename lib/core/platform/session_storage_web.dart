import 'dart:html' as html;

class SessionStorage {
  String? read(String key) => html.window.localStorage[key];
  void write(String key, String value) => html.window.localStorage[key] = value;
  void remove(String key) => html.window.localStorage.remove(key);
  void redirect(String url) => html.window.location.href = url;
  String? get callbackUserId => Uri.base.queryParameters['user_id'];
  void cleanCallbackUrl() =>
      html.window.history.replaceState(null, html.document.title, '/');
}
