/// Uygulama yapılandırması.
///
/// [chatProxyUrl] gizli DEĞİLDİR — gizli olan (Gemini API key) yalnızca
/// Cloudflare Worker'ın secret'ında durur (bkz. cloudflare_proxy/README.md).
/// Worker'ı deploy ettikten sonra buradaki URL'i kendi Worker adresinle değiştir.
class AppConfig {
  AppConfig._();

  static const String chatProxyUrl = String.fromEnvironment(
    'CHAT_PROXY_URL',
    defaultValue: 'https://vitalis-chat-proxy.samet-wellness.workers.dev',
  );

  /// Worker deploy edilip URL güncellenene kadar false kalır; false iken
  /// chatbot doğrudan kural tabanlı motoru kullanır (boşuna istek atılmaz).
  static bool get chatProxyConfigured => !chatProxyUrl.contains('REPLACE-ME');
}
