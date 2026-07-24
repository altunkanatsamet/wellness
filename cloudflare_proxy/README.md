# Vitalis Chat Proxy (Cloudflare Worker)

Flutter uygulaması Gemini'yi **doğrudan çağırmaz**. Bu Worker araya girer:
uygulama → `POST /chat` → Worker → Gemini. API key yalnızca Cloudflare
secret'ında durur; uygulama binary'sinden çıkarılamaz.

## Kurulum (bir kez, ~5 dakika)

1. **Cloudflare hesabı aç** (ücretsiz, kredi kartı istemez):
   https://dash.cloudflare.com/sign-up — e-posta ile kayıt ol, doğrula.

2. **Bağımlılıkları kur ve giriş yap** (bu klasörde):

   ```bash
   cd cloudflare_proxy
   npm install
   npx wrangler login        # tarayıcı açılır, Cloudflare hesabınla onayla
   ```

3. **Rate limit için KV namespace oluştur** (isteğe bağlı ama önerilir):

   ```bash
   npx wrangler kv namespace create RATE_LIMIT
   ```

   Çıktıdaki `id = "..."` değerini `wrangler.toml` içindeki
   `REPLACE_WITH_KV_NAMESPACE_ID` yerine yapıştır.
   (KV istemiyorsan `wrangler.toml`'daki `[[kv_namespaces]]` bloğunu
   yorum satırı yap — limit devre dışı kalır ama proxy çalışır.)

4. **Deploy et**:

   ```bash
   npx wrangler deploy
   ```

   Çıktıda Worker URL'in görünür, ör:
   `https://vitalis-chat-proxy.<hesap-adin>.workers.dev`

5. **Gemini API key'ini gir** (SADECE bu komutla — hiçbir dosyaya yazma):

   ```bash
   npx wrangler secret put GEMINI_API_KEY
   ```

   Komut key'i gizli olarak sorar; yapıştır, Enter'a bas. Bitti.

   > ÖNEMLİ: Daha önce bir sohbete/mesaja yapıştırdığın key varsa onu
   > **kullanma** — https://aistudio.google.com/apikey adresinden eski key'i
   > silip yenisini oluştur, buraya yenisini gir.

6. **Flutter'a URL'i tanıt**: `lib/core/config/app_config.dart` içindeki
   `chatProxyUrl` değerini 4. adımdaki Worker URL'inle değiştir.

## Test

```bash
curl -s https://vitalis-chat-proxy.<hesap-adin>.workers.dev/chat \
  -H 'Content-Type: application/json' \
  -d '{"deviceId":"test","message":"merhaba"}'
```

`{"type":"text","text":"..."}` benzeri bir yanıt dönmeli.
