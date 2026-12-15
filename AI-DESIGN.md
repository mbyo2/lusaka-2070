# AI in Lusaka Streets
- `project/scripts/ai_brain.gd`: NPC dialogue (Chanda guide assistant, Mutinta, Bwalya, Grace), endless mission generator, proxy client.
- **No API key in client/repo.** Set `lusaka/ai_proxy_url` in project.godot to deployed backend (example `backend/ai-proxy-edge-function.ts`, Supabase Edge Function; key in server secrets only, rate-limit + moderate + cap tokens server-side).
- Offline fallback: authored persona lines + procedural missions — fully playable with no key/network.
- Behaviour AI (local, free): traffic brakes for player in lane, pedestrians step aside/face player, speed variation; next: lane graph, crossing, schedules.
- Press **T** near a named NPC to talk.
