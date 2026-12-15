class_name AIBrain
extends Node
# In-game AI interface. NO API key in client, ever.
# Online mode: POST to your backend proxy (Supabase Edge Function / server)
# configured in project settings lusaka/ai_proxy_url. Proxy holds the key,
# rate-limits, moderates. Offline fallback below keeps game fully playable.
var proxy_url: String = ""
var http: HTTPRequest
var pending: Callable
const PERSONAS := {
	"Chanda": "Lusaka guide assistant, warm, knows Cairo Road, markets, minibuses",
	"Mutinta": "market trader, sharp, funny, sells tomatoes and chitenge",
	"Bwalya": "minibus conductor, loud, helpful, knows every route",
	"Grace": "clinic nurse, calm, cares about queues and patients on time",
}
const OFFLINE := {
	"Chanda": ["Muli bwanji! Cairo Road is busy today — market mission pays K150 if you're quick.", "Tip: press E near the yellow car. Traffic brakes for you, mostly.", "Lusaka tip: jacaranda season makes every street look like a film set."],
	"Mutinta": ["Tomatoes fresh! You deliver for me, I pay proper kwacha, no stories.", "Business is business — help me move crates and I'll remember you."],
	"Bwalya": ["Town! Town! One seat left! You driving or walking, boss?", "Route is clear to Civic Centre, no jam if you go now."],
	"Grace": ["Patients wait too long in queues. Anything that saves time saves lives.", "If you pass the clinic, tell them Grace sent you."],
}
var _idx := {}
func _ready() -> void:
	proxy_url = ProjectSettings.get_setting("lusaka/ai_proxy_url", "")
	http = HTTPRequest.new(); add_child(http)
	http.request_completed.connect(_on_done)
func talk(npc: String, player_text: String, context: Dictionary, callback: Callable) -> void:
	if proxy_url == "":
		callback.call(offline_reply(npc, player_text), "offline")
		return
	pending = callback
	var body := JSON.stringify({"npc": npc, "persona": PERSONAS.get(npc, ""), "message": player_text, "context": context})
	var err := http.request(proxy_url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)
	if err != OK:
		callback.call(offline_reply(npc, player_text), "offline-fallback")
func _on_done(_r, code, _h, body: PackedByteArray) -> void:
	if pending.is_valid():
		if code == 200:
			var d = JSON.parse_string(body.get_string_from_utf8())
			if d is Dictionary and d.has("reply"):
				pending.call(str(d.reply), "ai-proxy"); return
		pending.call("Network is quiet — offline brain answering: keep moving, Lusaka rewards hustle.", "offline-fallback")
func offline_reply(npc: String, _text: String) -> String:
	var lines: Array = OFFLINE.get(npc, OFFLINE["Chanda"])
	var i: int = int(_idx.get(npc, 0)); _idx[npc] = i + 1
	return lines[i % lines.size()]
func generate_mission(rng: RandomNumberGenerator) -> Dictionary:
	# Offline procedural mission generator; proxy can replace with LLM JSON validated server-side.
	var jobs := [
		["Deliver parcel to %s", 150], ["Pick up passenger at %s", 220],
		["Drop documents at %s", 300], ["Collect medicine for %s", 380],
		["Rush spare part to %s", 260], ["Escort trader to %s", 320]]
	var places := [["Cairo Road market", Vector3(38,0,-38)], ["bus stop", Vector3(-42,0,10)],
		["civic centre", Vector3(10,0,46)], ["clinic gate", Vector3(-38,0,-42)],
		["depot", Vector3(0,0,0)], ["market stalls", Vector3(-10,0,-24)]]
	var j = jobs[rng.randi() % jobs.size()]; var pl = places[rng.randi() % places.size()]
	return {"name": j[0] % pl[0], "pos": pl[1], "pay": int(j[1]) + rng.randi_range(-20, 60)}
