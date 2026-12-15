// Supabase Edge Function example: deploy as `lusaka-ai`. Key lives ONLY in
// Supabase secrets (AI_API_KEY), never in the game client/repo.
// Client POST {npc, persona, message, context} -> {reply}
// Add auth/rate-limit per player id + moderation before production.
Deno.serve(async (req) => {
  const { npc, persona, message, context } = await req.json();
  if (!npc || !message || String(message).length > 500)
    return Response.json({ error: "bad request" }, { status: 400 });
  const key = Deno.env.get("AI_API_KEY");
  if (!key) return Response.json({ reply: "Offline brain: keep hustling, Lusaka rewards work." });
  const r = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
    body: JSON.stringify({ model: Deno.env.get("AI_MODEL") ?? "gpt-4o-mini", max_tokens: 120,
      messages: [
        { role: "system", content: `You are ${npc}, ${persona}. In a Lusaka street game. Reply in character, max 2 sentences, family-friendly, no real-money promises. Context: ${JSON.stringify(context ?? {})}` },
        { role: "user", content: String(message) }] }) });
  const d = await r.json();
  return Response.json({ reply: d.choices?.[0]?.message?.content ?? "…" });
});
