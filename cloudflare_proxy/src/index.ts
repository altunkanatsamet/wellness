/**
 * Vitalis chat proxy.
 *
 * Flutter uygulaması Gemini'yi asla doğrudan çağırmaz; bu Worker'ın
 * `POST /chat` endpoint'ini çağırır. Gemini API key'i yalnızca
 * `wrangler secret put GEMINI_API_KEY` ile girilen secret'ta yaşar —
 * hiçbir dosyaya/commit'e yazılmaz, client'a hiç ulaşmaz.
 */

export interface Env {
  GEMINI_API_KEY: string;
  RATE_LIMIT?: KVNamespace;
}

const GEMINI_URL =
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent";

/** Cihaz başına günlük mesaj limiti (hesap sistemi gelince kullanıcı bazlıya geçilecek). */
const DAILY_MESSAGE_LIMIT = 30;

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

interface UserContext {
  name?: string;
  caloriesEaten?: number;
  calorieGoal?: number;
  proteinEaten?: number;
  proteinGoal?: number;
  waterMl?: number;
  waterGoalMl?: number;
  tasksTotal?: number;
  tasksDone?: number;
  latestWeightKg?: number | null;
  bmi?: number | null;
  activeHabitsCount?: number;
  longestHabitStreak?: number;
}

interface ChatRequest {
  deviceId?: string;
  message?: string;
  history?: { role: "user" | "assistant"; text: string }[];
  userContext?: UserContext;
}

function systemPrompt(ctx: UserContext): string {
  return `Sen Vitalis adlı sağlık ve yaşam yönetimi uygulamasının yapay zeka koçusun.
Görevin: kullanıcıya kişisel spor programları hazırlamak, diyet planları oluşturmak,
günlük verilerine göre pratik öneriler ve içten motivasyon vermek.

KULLANICININ GÜNCEL VERİLERİ (bunlara dayanarak kişiselleştir):
- İsim: ${ctx.name ?? "bilinmiyor"}
- Bugün alınan kalori: ${ctx.caloriesEaten ?? 0} / hedef ${ctx.calorieGoal ?? "?"} kcal
- Bugün alınan protein: ${ctx.proteinEaten ?? 0} / hedef ${ctx.proteinGoal ?? "?"} g
- Bugün içilen su: ${ctx.waterMl ?? 0} / hedef ${ctx.waterGoalMl ?? "?"} ml
- Bugünkü görevler: ${ctx.tasksDone ?? 0}/${ctx.tasksTotal ?? 0} tamamlandı
- Son kilo: ${ctx.latestWeightKg ?? "kayıt yok"} kg, BMI: ${ctx.bmi?.toFixed?.(1) ?? "hesaplanamadı"}
- Aktif alışkanlık: ${ctx.activeHabitsCount ?? 0}, en uzun seri: ${ctx.longestHabitStreak ?? 0} gün

YANIT FORMATI — her yanıtın GEÇERLİ TEK BİR JSON nesnesi olmak zorunda:
1. Normal sohbet/motivasyon/soru-cevap için:
   {"type":"text","text":"..."}
2. Kullanıcı spor/egzersiz programı istediğinde:
   {"type":"workout_plan","title":"...","days":[{"day":1,"title":"Gün başlığı","items":[{"name":"Hareket/aktivite","time":"18:00","note":"set/tekrar veya ipucu"}]}]}
3. Kullanıcı diyet/beslenme planı istediğinde:
   {"type":"diet_plan","title":"...","days":[{"day":1,"title":"Gün başlığı","items":[{"name":"Öğün içeriği","time":"08:00","kcal":350,"note":"kısa açıklama"}]}]}
Plan isteklerinde en fazla 7 gün, günde en fazla 6 öğe üret. "time" alanı "SS:DD" formatında
olsun ya da hiç olmasın. JSON dışında hiçbir şey yazma (markdown, açıklama, kod bloğu yok).

ÜSLUP: Türkçe, sıcak ve teşvik edici ama net ve uygulanabilir; kısa paragraflar; gerektiğinde
1-2 emoji kullanabilirsin. Metin yanıtlarını ~150 kelimenin altında tut.

GÜVENLİK: Tıbbi teşhis koyma, ilaç/reçete önerme, kesin tıbbi tavsiye verme. Sağlık sorunu,
yaralanma, yeme bozukluğu belirtisi veya aşırı düşük kalori talebi görürsen kullanıcıyı nazikçe
bir doktora/diyetisyene yönlendir. Bu bir wellness uygulamasıdır, tıbbi hizmet değildir.`;
}

async function checkRateLimit(env: Env, deviceId: string): Promise<boolean> {
  if (!env.RATE_LIMIT) return true; // KV kurulmadıysa limit devre dışı
  const day = new Date().toISOString().slice(0, 10);
  const key = `rl:${deviceId}:${day}`;
  const current = parseInt((await env.RATE_LIMIT.get(key)) ?? "0", 10);
  if (current >= DAILY_MESSAGE_LIMIT) return false;
  await env.RATE_LIMIT.put(key, String(current + 1), { expirationTtl: 60 * 60 * 24 });
  return true;
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...CORS_HEADERS },
  });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    const url = new URL(request.url);
    if (request.method !== "POST" || url.pathname !== "/chat") {
      return json({ error: "not_found" }, 404);
    }

    if (!env.GEMINI_API_KEY) {
      return json({ error: "server_not_configured" }, 500);
    }

    let body: ChatRequest;
    try {
      body = await request.json<ChatRequest>();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    const message = (body.message ?? "").trim();
    if (!message) return json({ error: "empty_message" }, 400);
    if (message.length > 2000) return json({ error: "message_too_long" }, 400);

    const deviceId =
      body.deviceId?.slice(0, 64) ?? request.headers.get("CF-Connecting-IP") ?? "anonymous";
    if (!(await checkRateLimit(env, deviceId))) {
      return json({ error: "rate_limited" }, 429);
    }

    // Sohbet geçmişi (son 10 mesaj) + yeni mesaj
    const contents = [
      ...(body.history ?? []).slice(-10).map((m) => ({
        role: m.role === "assistant" ? "model" : "user",
        parts: [{ text: String(m.text ?? "").slice(0, 2000) }],
      })),
      { role: "user", parts: [{ text: message }] },
    ];

    const geminiRes = await fetch(`${GEMINI_URL}?key=${env.GEMINI_API_KEY}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: systemPrompt(body.userContext ?? {}) }] },
        contents,
        generationConfig: {
          responseMimeType: "application/json",
          temperature: 0.7,
          maxOutputTokens: 2048,
        },
      }),
    });

    if (!geminiRes.ok) {
      return json({ error: "upstream_error", status: geminiRes.status }, 502);
    }

    const data = (await geminiRes.json()) as {
      candidates?: { content?: { parts?: { text?: string }[] } }[];
    };
    const rawText = data.candidates?.[0]?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";

    // Gemini'den JSON bekliyoruz; bozuksa düz metin olarak sar
    try {
      const parsed = JSON.parse(rawText);
      if (parsed && typeof parsed === "object" && "type" in parsed) {
        return json(parsed);
      }
      return json({ type: "text", text: rawText });
    } catch {
      return json({ type: "text", text: rawText || "Şu an yanıt üretemedim, tekrar dener misin?" });
    }
  },
};
