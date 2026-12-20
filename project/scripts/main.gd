extends Node3D
# Lusaka Streets - vertical slice. Original code/assets only, CC0 PBR textures.
var player: CharacterBody3D
var car: CharacterBody3D
var camera: Camera3D
var sun: DirectionalLight3D
var env: WorldEnvironment
var hud: Label
var mission_label: Label
var in_car := false
var cam_yaw := 3.14
var cam_pitch := 0.32
var car_speed := 0.0
var car_heading := 0.0
var day_t := 0.35
var cash := 0
var reputation := 0  # people trust; rises helping, falls harming
var wanted := 0  # 0-5 stars; corrupt network frames hero
var followers := 0  # movement following
var businesses: Array = []  # owned: {name, income/min}
var story_chapter := 1
var mission_idx := 0
var checkpoint: MeshInstance3D
var npcs: Array = []
var traffic: Array = []
var limbs: Array = []
var walk_phase := 0.0
var demo := false
var night_shot := false
var physics_test := false
var car_health := 100.0
var xp := 0
var level := 1
var weather := "clear"  # clear | rain | fog, cycles; affects grip/visibility
var weather_t := 0.0
var radio_idx := 0
var radio_stations := ["Radio Lusaka: traffic + truth headlines", "Copperbelt FM: kalindula classics", "Movement Radio: Chileshe evidence tapes", "Night Drive: slow Zambian soul"]
var police: CharacterBody3D
var bust_meter := 0.0
var choice_pending := false
var paint_idx := 0
var street_lights: Array = []
var headlights: Array = []
var rain: GPUParticles3D
var smoke: GPUParticles3D
var revenge_targets := ["Councillor Vale", "Meridian depot chief", "Sergeant Mumba (redeemable)", "Syndicate accountant", "Vale's media fixer"]
var targets_exposed := 0
var chapters := [
 {"n":1,"title":"The Queue (Matero, 2070)","hours":3},{"n":2,"title":"Ledger of Lies","hours":3},
 {"n":3,"title":"Depot of Thieves","hours":4},{"n":4,"title":"Buy Back the Streets","hours":4},
 {"n":5,"title":"Neon Council","hours":4},{"n":6,"title":"Drone War over Cairo Road","hours":4},
 {"n":7,"title":"The Accountant's Vault","hours":4},{"n":8,"title":"Sergeant's Choice","hours":4},
 {"n":9,"title":"Citywide Blackout","hours":4},{"n":10,"title":"Election Day 2070","hours":4}]
var loading: ColorRect
var loading_bar: ProgressBar
var loading_tip: Label
var loading_t := 0.0
var drones: Array = []
var audio_players := {}
var menu: ColorRect
var menu_content: Label
var menu_page := "MAIN"
var settings := {"quality":2,"volume":0.8,"sensitivity":1.0,"subtitle":20,"contrast":false,"difficulty":1,"traffic":1.0,"hud":true}
var clutter_pool: Array = []
var relationships := {"Naledi":10,"Grace":20,"Mutinta":15,"Mumba":0}  # gameplay bond, not cutscene-only
var heat := 0.0  # syndicate/police attention 0-100, decays, feeds wanted/police speed
var evidence: Array = []  # hidden discovery collectibles (no hand-holding markers)
var evidence_found := 0
var interior_windows: Array = []
var puddles: Array = []
var asphalt_mat: Material
var minimap_dots: Array = []
var minimap_panel: ColorRect
var slider_rows: Array = []
var stress_test := false
var player_vy := 0.0
var car_vy := 0.0
var coyote_t := 0.0
var jump_buffer_t := 0.0
var crash_cooldown := 0.0
var mint_faces: Array = []  # {face_x, side, z, z_span, height} for interior windows on real facades
var static_colliders := 0
var paint_mat: StandardMaterial3D
var paint_names := ["Factory Silver","Copperbelt Copper","Neon Cyan","Matero Magenta","Movement Gold","Clinic Green","Revenge Red","Midnight Purple"]
var paint_colors := [Color(1,1,1),Color(0.95,0.55,0.3),Color(0.35,0.9,1.0),Color(1.0,0.4,0.85),Color(1.0,0.8,0.25),Color(0.4,0.95,0.55),Color(1.0,0.3,0.28),Color(0.6,0.45,1.0)]
var test_max_jump_y := 0.0
var test_save_ok := false
var tips := ["TIP: Rain cuts grip — brake early on Cairo Road.", "TIP: EXPOSE builds followers; hush money bleeds trust.", "TIP: Businesses pay honest wages and income every minute.", "TIP: Police bust only if they hold you close and slow — keep moving.", "TIP: F5 save, F9 load. Autosave fires every mission.", "STORY SO FAR: Chileshe of Matero avenges Mr Phiri — every corrupt name pays in court."]
var shot := false
var playthrough := false
var pt_t := 0.0
var pt_quit := 0.0
var pt_frames_dir := ""
var pt_frame_idx := 0
var pt_capturing := false
var pt_route: Array = []
var pt_best_dist := 9999.0
var pt_no_progress := 0.0
var pt_flags := {}
var pt_input_dir := Vector3.ZERO
var pt_drive_target := Vector3.ZERO
var pt_driving := false
var pt_stuck_t := 0.0
var pt_last_pos := Vector3.ZERO
var hero_name := "Chileshe of Matero"
var char_idx := 0
var char_select: ColorRect
var char_desc: Label
var char_buttons: Array = []
var characters := [
 {"name":"CHILESHE OF MATERO","model":"hero","role":"Revenge lead — balanced driver, fighter, movement builder.","stat":"Driving ★★★ · Charisma ★★★ · Repair ★★","drive":3,"charisma":3,"repair":2},
 {"name":"NALEDI THE JOURNALIST","model":"businesswoman","role":"Evidence hunter — press access, truth broadcasts.","stat":"Driving ★★ · Charisma ★★★★ · Repair ★","drive":2,"charisma":4,"repair":1},
 {"name":"GRACE THE NURSE","model":"nurse","role":"Clinic hero — community trust, stamina, healing.","stat":"Driving ★★ · Charisma ★★★ · Repair ★★","drive":2,"charisma":3,"repair":2},
 {"name":"BWALYA THE ROAD WORKER","model":"road_worker","role":"Depot insider — strength, repairs, road knowledge.","stat":"Driving ★★★ · Charisma ★★ · Repair ★★★★","drive":3,"charisma":2,"repair":4},
 {"name":"MUTINTA THE EXECUTIVE","model":"executive","role":"Business mind — negotiation, income, boardroom revenge.","stat":"Driving ★★ · Charisma ★★★★ · Repair ★","drive":2,"charisma":4,"repair":1},
]
var frames := 0
var game_started := false
var save_version := 2
var world_bound := 118.0
var rng := RandomNumberGenerator.new()
var ai: AIBrain
var dialogue: Label
var npc_names := ["Chanda","Mutinta","Bwalya","Grace"]
var missions := [
	{"name":"REVENGE CH1: Mr Phiri died in their queue — deliver medicine Grace clinic", "pos":Vector3(-33,0,-42), "pay":200, "rep":10, "fol":5},
	{"name":"REVENGE CH1: Mutinta's rent was stolen — move her market crates", "pos":Vector3(33,0,-38), "pay":250, "rep":10, "fol":8},
	{"name":"REVENGE CH2: Ledger to journalist Naledi — first corrupt name falls", "pos":Vector3(-33,0,10), "pay":400, "rep":15, "fol":20, "wanted":1, "target":true},
	{"name":"REVENGE CH2: Protect water-pump fundraiser they tried to loot", "pos":Vector3(10,0,33), "pay":500, "rep":20, "fol":35, "wanted":1},
	{"name":"REVENGE CH3: Film Meridian depot — depot chief pays in court", "pos":Vector3(0,0,-60), "pay":900, "rep":30, "fol":80, "wanted":2, "target":true},
	{"name":"REVENGE CH3: Rally market — Vale's lies die in daylight", "pos":Vector3(-10,0,-24), "pay":600, "rep":25, "fol":120, "target":true},
	{"name":"REVENGE CH4: Seize syndicate workshop legally — jobs for honest youth", "pos":Vector3(45,0,30), "pay":1200, "rep":35, "fol":150, "wanted":1, "target":true},
	{"name":"REVENGE CH5: Election-day truth broadcast — every corrupt name pays", "pos":Vector3(0,0,60), "pay":2000, "rep":50, "fol":300, "target":true},
]

func mat(c: Color, rough:=0.85, metal:=0.0, emis:=Color.BLACK, e:=0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = rough; m.metallic = metal
	if e > 0.0:
		m.emission_enabled = true; m.emission = emis; m.emission_energy_multiplier = e
	return m

func pbr(color_path:String, normal_path:String, rough_path:String, scale:float, ao_path:String="") -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(color_path)
	if normal_path != "": m.normal_enabled = true; m.normal_texture = load(normal_path)
	if rough_path != "": m.roughness_texture = load(rough_path)
	if ao_path != "": m.ao_enabled = true; m.ao_texture = load(ao_path); m.ao_light_affect = 0.65
	m.roughness = 0.95
	m.albedo_color = Color(1.05,1.02,0.98)
	m.uv1_scale = Vector3(scale, scale, scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

func box(parent:Node, pos:Vector3, size:Vector3, material:Material, collide:=false, rot_y:=0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size; bm.material = material; mi.mesh = bm
	mi.position = pos; mi.rotation.y = rot_y; parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new(); var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new(); shape.size = size; cs.shape = shape
		body.add_child(cs); body.position = pos; body.rotation.y = rot_y; parent.add_child(body)
	return mi

func _static_box(pos:Vector3, size:Vector3, rot_y:=0.0) -> StaticBody3D:
	var body := StaticBody3D.new(); var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new(); shape.size = size; cs.shape = shape
	body.add_child(cs); body.position = pos; body.rotation.y = rot_y
	body.collision_layer = 1; body.collision_mask = 0
	add_child(body); static_colliders += 1; return body

func _add_aabb_collider(n:Node3D, xz_shrink:=0.9, max_h:=999.0) -> AABB:
	# Static collider matching a spawned model's world AABB (buildings/props were walk-through).
	if n == null: return AABB()
	var a := _model_aabb(n, n.transform)
	if a.size == Vector3.ZERO: return a
	var h := minf(a.size.y, max_h)
	var size := Vector3(maxf(0.2,a.size.x*xz_shrink), h, maxf(0.2,a.size.z*xz_shrink))
	_static_box(Vector3(a.position.x+a.size.x/2.0, a.position.y+h/2.0, a.position.z+a.size.z/2.0), size)
	return a

func cyl(parent:Node, pos:Vector3, r:float, h:float, material:Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var cm := CylinderMesh.new()
	cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.material = material
	mi.mesh = cm; mi.position = pos; parent.add_child(mi); return mi

func spawn_model(slug:String, pos:Vector3, scale_f:=1.0, rot_y:=0.0, collide:=false, xz_shrink:=0.9, max_h:=999.0) -> Node3D:
	var path := "res://assets/models/%s/%s_1k.gltf" % [slug, slug]
	var scene: PackedScene = load(path)
	if scene == null: push_warning("missing model "+path); return null
	var n: Node3D = scene.instantiate()
	n.position = pos; n.rotation.y = rot_y; n.scale = Vector3.ONE * scale_f
	add_child(n)
	if collide: _add_aabb_collider(n, xz_shrink, max_h)
	return n


func _lod(n:Node, dist:float) -> void:
	for c in n.get_children(): _lod(c, dist)
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).visibility_range_end = dist
		(n as GeometryInstance3D).visibility_range_end_margin = 12.0
		(n as GeometryInstance3D).visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

func spawn_glb(path:String, pos:Vector3, scale_f:=1.0, rot_y:=0.0, lod:=110.0) -> Node3D:
	var scene: PackedScene = load(path)
	if scene == null: push_warning("missing glb "+path); return null
	var n: Node3D = scene.instantiate(); n.position = pos; n.rotation.y = rot_y; n.scale = Vector3.ONE * scale_f
	add_child(n); _lod(n, lod); return n

func _anim_player(n:Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c in n.get_children():
		var r := _anim_player(c)
		if r: return r
	return null

func _play(n:Node, clip:String, speed:=1.0) -> void:
	var ap := _anim_player(n)
	if ap == null: return
	for name in ap.get_animation_list():
		if name.to_lower() == clip.to_lower():
			if ap.current_animation != name: ap.play(name)
			ap.speed_scale = speed; return

func spawn_facade(pos:Vector3, rot_y:float) -> void:
	# Poly Haven facade is a modular KIT spread over ~30m; keep one wall column only.
	var scene: PackedScene = load("res://assets/models/modular_urban_apartments_facade/modular_urban_apartments_facade_1k.gltf")
	var n: Node3D = scene.instantiate()
	for child in n.get_children():
		var c := child as Node3D
		if c == null or abs(c.position.x - 27.0) > 0.6 or c.position.z < -6.5:
			n.remove_child(child); child.queue_free()
		else:
			c.position.x = 0.0; c.position.z = 0.0; c.position.y = max(0.0, c.position.y - 4.0)
	print("FACADE kept=", n.get_child_count(), " first=", (n.get_child(0) as Node3D).position if n.get_child_count()>0 else Vector3.ZERO)
	n.position = pos; n.rotation.y = rot_y; n.scale = Vector3.ONE * 0.78
	add_child(n); _static_box(pos + Vector3(0,4.5,0), Vector3(0.8,9.0,5.0), rot_y)

func _ready() -> void:
	rng.seed = 20261215
	var args := OS.get_cmdline_user_args()
	demo = "--demo" in args
	playthrough = "--playthrough" in args
	if playthrough: day_t = 0.30
	shot = "--screenshot-menu" in args or "--screenshot" in args or "--screenshot-night" in args or "--screenshot-day" in args
	night_shot = "--screenshot-night" in args
	physics_test = "--physics-test" in args
	stress_test = "--stress-test" in args
	if night_shot: day_t = 0.92
	if "--screenshot-day" in args: day_t = 0.38
	ai = AIBrain.new(); add_child(ai); process_mode = Node.PROCESS_MODE_ALWAYS
	_build_environment(); _build_city(); _build_player(); _build_car(); _build_people(); _build_systems(); _build_hud(); _build_menu(); _build_char_select(); _load_settings(); _next_checkpoint()
	if physics_test or stress_test or shot: loading.visible = false  # harness skips fake loading
	if playthrough:
		# capture on software renderer: honest low settings (also shown in SETTINGS tour)
		sun.shadow_enabled = false
		env.environment.glow_enabled = false
		env.environment.ssao_enabled = false; env.environment.sdfgi_enabled = false
		env.environment.ssr_enabled = false; env.environment.ssil_enabled = false
		camera.far = 240.0
		_pt_cap_lod(self)
		settings.quality = 0
		for a in args:
			if a.begins_with("--pt-speed="): Engine.time_scale = float(a.trim_prefix("--pt-speed="))
			if a.begins_with("--pt-quit="): pt_quit = float(a.trim_prefix("--pt-quit="))
			if a.begins_with("--pt-frames="): pt_frames_dir = a.trim_prefix("--pt-frames=")
		print("PLAYTHROUGH_START renderer=", RenderingServer.get_current_rendering_method(), " time_scale=", Engine.time_scale)
	player.collision_layer = 2; player.collision_mask = 1|4|8
	car.collision_layer = 4; car.collision_mask = 1|2|8
	police.collision_layer = 8; police.collision_mask = 1|2|4
	for t in traffic: t.node.collision_layer = 8; t.node.collision_mask = 0
	player.floor_snap_length = 0.4; car.floor_snap_length = 0.35
	player.safe_margin = 0.08; car.safe_margin = 0.06

func _build_environment() -> void:
	env = WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new(); var sm := PanoramaSkyMaterial.new()
	sm.panorama = load("res://assets/hdri/kloofendal_43d_clear_puresky_2k.hdr")
	sm.energy_multiplier = 0.55
	sky.sky_material = sm; sky.process_mode = Sky.PROCESS_MODE_AUTOMATIC; e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.65
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.sdfgi_enabled = true; e.sdfgi_use_occlusion = true; e.sdfgi_cascades = 4; e.sdfgi_min_cell_size = 0.2; e.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
	e.ssao_enabled = true; e.ssao_radius = 1.4; e.ssao_intensity = 1.1
	e.ssil_enabled = true; e.ssil_radius = 4.0; e.ssil_intensity = 0.7
	e.ssr_enabled = true; e.ssr_max_steps = 48
	e.volumetric_fog_enabled = false
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.glow_enabled = true; e.fog_enabled = true; e.fog_light_color = Color(0.72,0.78,0.84); e.fog_density = 0.0015
	e.tonemap_exposure = 0.82
	e.adjustment_enabled = true; e.adjustment_saturation = 1.08; e.adjustment_contrast = 1.05
	env.environment = e; add_child(env)
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true
	sun.light_energy = 1.6; sun.shadow_blur = 1.4; sun.directional_shadow_max_distance = 180.0; sun.light_angular_distance = 0.6; sun.light_color = Color(1.0,0.92,0.8); add_child(sun)
	camera = Camera3D.new(); camera.fov = 62; add_child(camera)

func _build_city() -> void:
	asphalt_mat = pbr("res://assets/textures/asphalt_02_diff_2k.jpg","res://assets/textures/asphalt_02_nor_gl_2k.jpg","res://assets/textures/asphalt_02_rough_2k.jpg", 55.0, "res://assets/textures/asphalt_02_ao_2k.jpg")
	var concrete := pbr("res://assets/textures/concrete_pavement_02_diff_2k.jpg","res://assets/textures/concrete_pavement_02_nor_gl_2k.jpg","res://assets/textures/concrete_pavement_02_rough_2k.jpg", 30.0, "res://assets/textures/concrete_pavement_02_ao_2k.jpg")
	var brick := pbr("res://assets/textures/brick_wall_001_diffuse_2k.jpg","res://assets/textures/brick_wall_001_nor_gl_2k.jpg","res://assets/textures/brick_wall_001_rough_2k.jpg", 7.0, "res://assets/textures/brick_wall_001_ao_2k.jpg")
	brick.albedo_color = Color(0.92,0.86,0.8)
	var grass := pbr("res://assets/textures/Grass001_1K-JPG_Color.jpg","res://assets/textures/Grass001_1K-JPG_NormalGL.jpg","res://assets/textures/Grass001_1K-JPG_Roughness.jpg", 50.0)
	box(self, Vector3(0,-0.45,0), Vector3(220,1,220), grass, true)  # top y=0.05 = road surface
	# Road grid: Cairo-Road-inspired main avenue + cross streets
	for x in [-60,-30,0,30,60]:
		box(self, Vector3(x,0.01,0), Vector3(11,0.08,220), asphalt_mat)
		box(self, Vector3(0,0.02,x), Vector3(220,0.08,11), asphalt_mat)
		for i in range(-100,101,8):
			box(self, Vector3(x,0.07,i), Vector3(0.28,0.03,3.2), mat(Color(0.95,0.9,0.65)))
			box(self, Vector3(i,0.07,x), Vector3(3.2,0.03,0.28), mat(Color(0.95,0.9,0.65)))
	# Sidewalks
	for x in [-60,-30,0,30,60]:
		box(self, Vector3(x-6.4,0.055,0), Vector3(1.8,0.11,220), concrete)  # near-flush: no invisible curb sink
		box(self, Vector3(x+6.4,0.055,0), Vector3(1.8,0.11,220), concrete)
	# Buildings in blocks, warm Lusaka palette, lit windows
	var palette := [Color(0.82,0.74,0.62),Color(0.72,0.55,0.42),Color(0.62,0.66,0.7),Color(0.85,0.8,0.72),Color(0.55,0.48,0.44),Color(0.7,0.62,0.5)]
	var glass := mat(Color(0.12,0.18,0.24),0.08,0.85,Color(1.0,0.75,0.4),0.05)
	var glass_lit := mat(Color(0.95,0.72,0.38),0.35,0.1,Color(1.0,0.72,0.35),0.9)
	var glass_curtain := mat(Color(0.62,0.5,0.46),0.8)
	var glass_mats := [glass, glass, glass_lit, glass_curtain]
	for bx in [-45,-15,15,45,75,-75]:
		for bz in [-45,-15,15,45,75,-75]:
			if abs(bx) == 15: continue  # hero avenue: Mint photoreal buildings below
			var h := rng.randf_range(9.0, 34.0)
			var w := rng.randf_range(13.0, 19.0); var d := rng.randf_range(13.0, 19.0)
			var bmat: Material = brick if rng.randf() < 0.45 else mat(palette[rng.randi() % palette.size()], 0.88)
			box(self, Vector3(bx,h/2.0,bz), Vector3(w,h,d), bmat, true)
			box(self, Vector3(bx,h+0.35,bz), Vector3(w+0.7,0.7,d+0.7), mat(Color(0.32,0.3,0.3)))
			# window strips on all four faces, lit/curtained/dark mix, below roofline
			var floors := int((h - 1.2) / 3.2)
			for f in range(1, floors+1):
				var y := f * 3.2 - 0.6
				var gm: Material = glass_mats[rng.randi() % glass_mats.size()]
				box(self, Vector3(bx, y, bz + d/2.0 + 0.06), Vector3(w*0.82, 0.95, 0.1), gm)
				box(self, Vector3(bx, y, bz - d/2.0 - 0.06), Vector3(w*0.82, 0.95, 0.1), glass_mats[rng.randi() % glass_mats.size()])
				box(self, Vector3(bx + w/2.0 + 0.06, y, bz), Vector3(0.1, 0.95, d*0.82), glass_mats[rng.randi() % glass_mats.size()])
				box(self, Vector3(bx - w/2.0 - 0.06, y, bz), Vector3(0.1, 0.95, d*0.82), glass_mats[rng.randi() % glass_mats.size()])
			# rooftop life at THIS building's real roof height (was fixed y: floating/buried)
			cyl(self, Vector3(bx+3.5,h+1.8,bz-3.0), 1.15, 2.2, mat(Color(0.1,0.12,0.14),0.8))
			box(self, Vector3(bx-3.8,h+1.15,bz+3.4), Vector3(1.7,0.9,1.2), mat(Color(0.62,0.66,0.7),0.55,0.5))
			cyl(self, Vector3(bx,h+3.7,bz+4.5), 0.05, 6.0, mat(Color(0.3,0.32,0.36),0.4,0.8))
			# shop awning + sign glow at street level
			box(self, Vector3(bx,3.1,bz+d/2.0+1.1), Vector3(w*0.7,0.22,2.2), mat(Color(0.75,0.22,0.16),0.7))
			box(self, Vector3(bx,4.0,bz+d/2.0+0.12), Vector3(w*0.55,0.8,0.12), mat(Color(0.05,0.18,0.3),0.4,0.1,Color(1.0,0.72,0.2),1.4))
	# Mint CC0 realistic buildings lining hero avenue (normalised ~1.9m tall -> scale to metres)
	var mint_buildings := ["brick-apartment-building","glass-office-building","modern-office-building","mid-rise-office-building","apartment-tower-block","downtown-storefront-row","barber-shop-building","car-mechanic-workshop"]
	for i in range(12):
		var side := 1.0 if i % 2 == 0 else -1.0
		var slug: String = mint_buildings[i % mint_buildings.size()]
		var sc := 7.0 if slug in ["downtown-storefront-row","barber-shop-building","car-mechanic-workshop"] else 11.0
		var bld := spawn_glb("res://assets/models/buildings/%s.glb" % slug, Vector3(side*20.5, 0.0, -66 + i*12), sc*0.85, -PI/2.0*side, 160.0)
		if bld:
			_ground_model(bld, 0.05)
			var ba := _add_aabb_collider(bld, 0.96)
			mint_faces.append({"face_x": ba.position.x if side > 0 else ba.position.x + ba.size.x,
				"side": side, "z": ba.position.z + ba.size.z/2.0, "z_span": ba.size.z, "height": ba.size.y})
	# Crosswalks + stop lines at every intersection (traffic/ped affordance, visual storytelling)
	for ix in [-60,-30,0,30,60]:
		for iz in [-60,-30,0,30,60]:
			for k in range(-2,3):
				box(self, Vector3(ix+k*1.9,0.075,iz-6.8), Vector3(1.1,0.03,2.6), mat(Color(0.92,0.92,0.9)))
				box(self, Vector3(ix-6.8,0.075,iz+k*1.9), Vector3(2.6,0.03,1.1), mat(Color(0.92,0.92,0.9)))
	# Bus stops, bollards, bins, vendor umbrellas densify sidewalks (pooled-look clutter, cheap boxes)
	for i in range(10):
		var sx2 := 7.6 if i%2==0 else -7.6
		var sz2 := -72.0 + i*16.0
		box(self, Vector3(sx2,1.25,sz2), Vector3(0.14,2.5,4.6), mat(Color(0.16,0.34,0.42),0.35,0.5), true)
		box(self, Vector3(sx2-(0.9 if sx2>0 else -0.9),2.62,sz2), Vector3(2.0,0.12,4.8), mat(Color(0.08,0.42,0.5),0.5,0.3,Color(0,0.7,0.9),0.5))
		var bst := Label3D.new(); bst.text = "BUS · MATERO 2070" if i%2==0 else "BUS · CAIRO RD"
		bst.position = Vector3(sx2,3.05,sz2); bst.rotation.y = -PI/2.0*(1.0 if sx2>0 else -1.0)
		bst.font_size = 72; bst.modulate = Color(0.4,0.95,1); add_child(bst)
		cyl(self, Vector3(sx2*0.92,0.45,sz2+3.2), 0.34, 0.9, mat(Color(0.14,0.42,0.3),0.7))
		_static_box(Vector3(sx2*0.92,0.45,sz2+3.2), Vector3(0.62,0.9,0.62))
	for z in range(-84,85,12):
		for sx3 in [-6.0,6.0]:
			cyl(self, Vector3(sx3,0.42,z), 0.13, 0.84, mat(Color(0.85,0.65,0.1),0.45,0.55))
			_static_box(Vector3(sx3,0.42,z), Vector3(0.26,0.84,0.26))
	# (rooftop tanks/AC/antennas now placed per-building at real roof height above)
	# Market stalls near centre
	for i in range(10):
		var x := -22.0 + i * 4.6; var z := -24.0
		box(self, Vector3(x,0.8,z), Vector3(3.6,1.6,2.4), mat(Color(0.55,0.38,0.24)), true)
		box(self, Vector3(x,2.15,z), Vector3(4.1,0.18,3.0), mat([Color(0.85,0.45,0.12),Color(0.15,0.55,0.35),Color(0.8,0.2,0.25)][i%3]))
		for j in range(5):
			var s := MeshInstance3D.new(); var sm2 := SphereMesh.new(); sm2.radius=0.32; sm2.height=0.64
			sm2.material = mat([Color(0.9,0.55,0.1),Color(0.85,0.2,0.15),Color(0.35,0.7,0.25)][j%3]); s.mesh=sm2
			s.position = Vector3(x-1.2+j*0.6, 1.85, z); add_child(s)
	for i in range(8):  # second stall row + vendor umbrellas: market density, not empty grass
		var mx := -20.0 + i*5.4
		box(self, Vector3(mx,0.75,-31.5), Vector3(3.4,1.5,2.2), mat(Color(0.5,0.34,0.2)), true)
		cyl(self, Vector3(mx,1.9,-31.5), 0.06, 2.4, mat(Color(0.3,0.22,0.14)))
		var um := MeshInstance3D.new(); var umm := CylinderMesh.new()
		umm.top_radius = 0.12; umm.bottom_radius = 2.3; umm.height = 0.55
		umm.material = mat([Color(0.9,0.6,0.1),Color(0.15,0.6,0.55),Color(0.85,0.3,0.35),Color(0.25,0.45,0.85)][i%4],0.85)
		um.mesh = umm; um.position = Vector3(mx,3.15,-31.5); add_child(um)
	# Trees + streetlights
	var trunk := mat(Color(0.36,0.25,0.16)); var leaf := mat(Color(0.13,0.34,0.15),1.0)
	for i in range(46):
		var x: float = [-66,-36,-6,6,36,66][rng.randi()%6] + rng.randf_range(-1,1)
		var z := rng.randf_range(-100,100)
		cyl(self, Vector3(x,1.6,z), 0.18, 3.2, trunk)
		_static_box(Vector3(x,1.6,z), Vector3(0.4,3.2,0.4))
		for k in range(3):
			var s := MeshInstance3D.new(); var sm3 := SphereMesh.new()
			sm3.radius = rng.randf_range(0.9,1.4); sm3.height = sm3.radius*2; sm3.material = leaf; s.mesh = sm3
			s.position = Vector3(x+rng.randf_range(-0.5,0.5), 3.6+k*0.55, z+rng.randf_range(-0.8,0.8)); add_child(s)
	for x in [-30,0,30]:
		for z in range(-90,91,30):
			cyl(self, Vector3(x+6,3.2,z), 0.09, 6.4, mat(Color(0.25,0.27,0.3),0.5,0.6))
			_static_box(Vector3(x+6,3.2,z), Vector3(0.24,6.4,0.24))
			var lamp := MeshInstance3D.new(); var lm := SphereMesh.new(); lm.radius=0.28; lm.height=0.56
			lm.material = mat(Color(1,0.85,0.55),0.3,0,Color(1,0.8,0.45),2.2); lamp.mesh=lm
			lamp.position = Vector3(x+6,6.55,z); add_child(lamp)

	# --- Photoreal CC0 props (Poly Haven) densifying the hero avenue ---
	for z in range(-75, 76, 25):
		spawn_model("street_lamp_01", Vector3(6.8, 0.1, z), 1.55, -PI/2.0, true, 0.25, 3.0)
		spawn_model("street_lamp_01", Vector3(-6.8, 0.1, z+12), 1.55, PI/2.0, true, 0.25, 3.0)
	for i in range(12):
		var tx: float = 8.6 if i % 2 == 0 else -8.6
		spawn_model("quiver_tree_01", Vector3(tx, 0.05, -70 + i*13), rng.randf_range(2.0,2.8), rng.randf()*TAU)
		_static_box(Vector3(tx,1.5,-70 + i*13), Vector3(0.55,3.0,0.55))  # trunk only, canopy stays passable
	# facade tiles on hero-block fronts (modular piece ~3.78w x 3.06h)
	spawn_facade(Vector3(6.6, 0.0, 8.0), PI/2.0)
	spawn_facade(Vector3(-6.6, 0.0, -2.0), -PI/2.0)
	spawn_facade(Vector3(6.6, 0.0, -20.0), PI/2.0)
	for i in range(6):
		spawn_model("covered_car", Vector3(8.9 if i%2==0 else -8.9, 0.08, -55 + i*21), 1.0, 0.0 if i%2==0 else PI, true, 0.95)
	for i in range(8):
		spawn_model("concrete_road_barrier", Vector3(-7.6, 0.08, -48 + i*13), 1.0, PI/2.0, true, 0.95)
		spawn_model("planter_box_01", Vector3(7.4, 0.12, -42 + i*13), 1.6, 0.0, true, 0.9)
		spawn_model("painted_wooden_bench", Vector3(-7.5, 0.12, -36 + i*13), 1.5, PI/2.0, true, 0.9)
	for i in range(10):
		spawn_model("plastic_crate_01", Vector3(-20 + i*4.4, 0.15, -20.5), 2.2, rng.randf()*0.6, true, 0.85)
		spawn_model("wooden_crate_01", Vector3(-19 + i*4.4, 0.15, -27.5), 1.7, rng.randf()*0.6, true, 0.85)
		spawn_model("barrel_03", Vector3(-21 + i*4.6, 0.1, -22.2), 1.15, 0.0, true, 0.85)
		spawn_model("cardboard_box_01", Vector3(-18 + i*4.3, 0.12, -19.2), 1.8, rng.randf()*TAU, true, 0.85)
	for i in range(8):
		var rb := RigidBody3D.new(); rb.position = Vector3(-14 + i*3.5, 1.2, -17.5); rb.mass = 6.0
		var cs2 := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.8,0.8,0.8); cs2.shape = bs; rb.add_child(cs2)
		var mi2 := MeshInstance3D.new(); var bm2 := BoxMesh.new(); bm2.size = Vector3(0.8,0.8,0.8)
		bm2.material = mat(Color(0.55,0.4,0.25), 0.9); mi2.mesh = bm2; rb.add_child(mi2); add_child(rb)
	for i in range(5):
		spawn_model("potted_plant_01", Vector3(7.3, 0.12, -30 + i*16), 1.3, rng.randf()*TAU, true, 0.7)
		spawn_model("modular_street_seating", Vector3(-7.8, 0.12, -24 + i*18), 1.4, PI/2.0, true, 0.9)
	for z in [-60, -20, 20, 60]:
		spawn_model("modular_electricity_poles", Vector3(11.5, 0.0, z), 1.0, 0.0)
		_static_box(Vector3(11.5,3.0,z), Vector3(0.35,6.0,0.35))  # pole trunk (kit AABB is a spread, not one pole)


func _person(parent:Node, shirt:Color, pants:Color, skin:Color) -> Array:
	var parts := []
	var torso := box(parent, Vector3(0,1.15,0), Vector3(0.52,0.72,0.3), mat(shirt,0.9))
	var head := MeshInstance3D.new(); var hm := SphereMesh.new(); hm.radius=0.24; hm.height=0.48; hm.material=mat(skin,0.75)
	head.mesh=hm; head.position=Vector3(0,1.78,0); parent.add_child(head)
	box(parent, Vector3(0,1.95,0), Vector3(0.42,0.16,0.42), mat(Color(0.08,0.07,0.07)))
	for sx in [-1,1]:
		var arm := box(parent, Vector3(sx*0.36,1.12,0), Vector3(0.16,0.68,0.18), mat(skin,0.8))
		var leg := box(parent, Vector3(sx*0.16,0.42,0), Vector3(0.2,0.84,0.22), mat(pants,0.95))
		parts.append(arm); parts.append(leg)
	return parts

func _build_player() -> void:
	player = CharacterBody3D.new(); player.position = Vector3(2,0.2,24); add_child(player)
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius=0.38; cap.height=1.8
	cs.shape=cap; cs.position.y=0.90; player.add_child(cs)  # capsule bottom = origin = feet
	var hero_scene: PackedScene = load("res://assets/models/characters/hero.glb")
	var hero: Node3D = hero_scene.instantiate(); hero.rotation.y = PI; player.add_child(hero); _lod(hero, 80.0); _play(hero, "Idle")
	player.set_meta("model", hero)

func _model_aabb(n:Node, xf:Transform3D) -> AABB:
	var out := AABB(); var first := true
	if n is MeshInstance3D:
		out = xf * (n as MeshInstance3D).get_aabb(); first = false
	for c in n.get_children():
		var cx := xf
		if c is Node3D: cx = xf * (c as Node3D).transform
		var sub := _model_aabb(c, cx)
		if sub.size != Vector3.ZERO:
			out = sub if first else out.merge(sub); first = false
	return out

func _ground_model(m:Node3D, clearance:=0.0) -> float:
	var a := _model_aabb(m, m.transform)
	m.position.y += clearance - a.position.y
	return a.position.y

func _make_car(color:Color, model_slug:String="silver_sedan") -> CharacterBody3D:
	var c := CharacterBody3D.new()
	var cs := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(1.9,1.1,4.4)
	cs.shape=shape; cs.position.y=0.55; c.add_child(cs)  # collision bottom = origin = tyre contact
	if model_slug != "":
		var cs2: PackedScene = load("res://assets/models/mint/%s.glb" % model_slug)
		if cs2:
			var m: Node3D = cs2.instantiate(); m.scale = Vector3.ONE * 2.3; c.add_child(m); _ground_model(m); _lod(m, 130.0)
			m.set_meta("base_y", m.position.y); c.set_meta("model", m); return c
	var paint := mat(color,0.32,0.25); paint.clearcoat_enabled = true; paint.clearcoat = 1.0; paint.clearcoat_roughness = 0.12; paint.metallic_specular = 0.7
	box(c, Vector3(0,0.62,0), Vector3(1.9,0.62,4.4), paint)
	box(c, Vector3(0,1.18,-0.15), Vector3(1.7,0.58,2.2), mat(Color(0.1,0.16,0.22),0.12,0.7))
	box(c, Vector3(0,0.95,2.18), Vector3(1.7,0.28,0.08), mat(Color(1,0.9,0.6),0.3,0,Color(1,0.85,0.5),1.6))
	box(c, Vector3(0,0.95,-2.18), Vector3(1.7,0.24,0.08), mat(Color(0.8,0.1,0.1),0.3,0,Color(0.9,0.1,0.1),1.2))
	for sx in [-0.85,0.85]:
		for sz in [-1.45,1.45]:
			var w := cyl(c, Vector3(sx,0.38,sz), 0.38, 0.28, mat(Color(0.05,0.05,0.06),0.95))
			w.rotation.z = PI/2.0
	return c

func _build_car() -> void:
	car = _make_car(Color(0.85,0.55,0.08)); car.position = Vector3(-2,0.05,18); add_child(car)
	# traffic
	var cols := [Color(0.75,0.78,0.8),Color(0.15,0.3,0.6),Color(0.65,0.15,0.15),Color(0.2,0.5,0.35)]
	var mint_cars := ["brown_hatchback","white_suv","pickup_canopy","orange_minivan","yellow_taxi","red_suv","white_van","silver_sedan"]
	for i in range(8):
		var t := _make_car(cols[i%4], mint_cars[i])
		var lane_x: float = [-30.0,0.0,30.0][i%3] + (2.6 if i%2==0 else -2.6)
		t.position = Vector3(lane_x, 0.05, -90 + i*24)
		t.rotation.y = 0.0 if i%2==0 else PI
		var brake := box(t, Vector3(0,0.92,-2.24), Vector3(1.55,0.2,0.07), mat(Color(0.5,0.05,0.05),0.35,0,Color(1,0.08,0.08),0.35))
		add_child(t)
		traffic.append({"node":t,"dir":1.0 if i%2==0 else -1.0,"speed":rng.randf_range(7,12),
			"top":rng.randf_range(10.5,15.5),"brake":brake,"cur":0.0})  # vehicle-type speed profile

func _build_people() -> void:
	for i in range(18):
		var n := Node3D.new()
		n.position = Vector3([-6.4,6.4,-36.4,36.4][i%4], 0.11, rng.randf_range(-80,80))
		add_child(n)
		var cast := ["executive","nurse","road_worker","businesswoman"]
		var csc: PackedScene = load("res://assets/models/characters/%s.glb" % cast[i % cast.size()])
		var cmodel: Node3D = csc.instantiate() if csc else Node3D.new(); cmodel.rotation.y = PI; n.add_child(cmodel); _lod(cmodel, 70.0); _play(cmodel, "Walk", rng.randf_range(0.85,1.15))
		n.set_meta("model", cmodel)
		var nm: String = npc_names[i % npc_names.size()]
		var tag := Label3D.new(); tag.text = nm; tag.position = Vector3(0,2.35,0); tag.font_size = 64; tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tag.modulate = Color(1,0.9,0.6)
		n.add_child(tag)
		npcs.append({"node":n,"dir":1.0 if i%2==0 else -1.0,"speed":rng.randf_range(1.2,2.2),"name":nm,"phase":rng.randf()*TAU})

func _build_systems() -> void:
	_build_future_lusaka(); _build_audio(); _build_police_weather()
func _build_future_lusaka() -> void:
	# Lusaka 2070: neon holo-signs, drones, solar canopy, EV chargers, maglev guideway
	var neon := [Color(0,0.9,1), Color(1,0.2,0.8), Color(1,0.75,0.1), Color(0.2,1,0.5)]
	for i in range(14):
		var side := 1.0 if i%2==0 else -1.0
		var sign := box(self, Vector3(side*14.6, rng.randf_range(6,13), -72+i*11), Vector3(0.25,2.2,5.5), mat(neon[i%4],0.3,0,neon[i%4],2.6))
		var tag := Label3D.new(); tag.text = ["LUSAKA 2070","SOLAR GRID","EV CHARGE","TRUTH FM","MEDI-DRONE","MAGLEV"][i%6]
		tag.position = Vector3(side*14.3, sign.position.y, sign.position.z); tag.rotation.y = -PI/2.0*side
		tag.font_size = 96; tag.modulate = neon[i%4]; add_child(tag)
	for i in range(6):
		var d := Node3D.new(); d.position = Vector3(rng.randf_range(-25,25), rng.randf_range(14,22), rng.randf_range(-70,70)); add_child(d)
		box(d, Vector3.ZERO, Vector3(0.9,0.22,0.9), mat(Color(0.15,0.17,0.2),0.4,0.6))
		box(d, Vector3(0,-0.18,0), Vector3(0.3,0.12,0.3), mat(Color(0,0.9,1),0.3,0,Color(0,0.9,1),3.0))
		for sx in [-0.55,0.55]:
			for sz in [-0.55,0.55]: cyl(d, Vector3(sx,0.16,sz), 0.3, 0.04, mat(Color(0.6,0.65,0.7),0.5))
		drones.append({"node":d,"phase":rng.randf()*TAU,"speed":rng.randf_range(2.5,5.0)})
	var solar := mat(Color(0.05,0.1,0.16,0.82),0.18,0.85,Color(0,0.35,0.8),0.18)
	solar.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for z in range(-80,81,20):  # solar canopy: dark glass panels on posts, not blue slabs
		for cx in [8.2,-8.2]:
			var cz := z if cx > 0 else z + 10
			box(self, Vector3(cx,4.35,cz), Vector3(2.5,0.09,6.5), solar)
			box(self, Vector3(cx,4.42,cz), Vector3(2.62,0.05,0.18), mat(Color(0.55,0.6,0.66),0.35,0.8))
			for pz in [-2.9,2.9]:
				cyl(self, Vector3(cx,2.15,cz+pz), 0.09, 4.3, mat(Color(0.32,0.36,0.42),0.4,0.8))
				_static_box(Vector3(cx,2.15,cz+pz), Vector3(0.22,4.3,0.22))
	for i in range(6):  # EV chargers
		box(self, Vector3(6.9,0.8,-60+i*24), Vector3(0.5,1.6,0.5), mat(Color(0.1,0.5,0.35),0.4,0.3,Color(0.2,1,0.6),1.2), true)
	box(self, Vector3(15,11,0), Vector3(1.2,0.6,220), mat(Color(0.35,0.4,0.48),0.35,0.7))  # maglev guideway
	for z in range(-100,101,25):
		cyl(self, Vector3(15,5.5,z), 0.45, 11.0, mat(Color(0.4,0.44,0.5),0.6,0.5))
		_static_box(Vector3(15,5.5,z), Vector3(0.9,11.0,0.9))
	for i in range(28):  # interior mapping ON the mint facades (was floating at x=±13.8 in mid-air)
		if mint_faces.is_empty(): break
		var face: Dictionary = mint_faces[i % mint_faces.size()]
		var side2: float = face.side
		var kind := i % 4
		var wcol: Color = [Color(1,0.78,0.45),Color(0.08,0.1,0.16),Color(0.75,0.55,0.5),Color(0.55,0.75,1.0)][kind]
		var wy := minf(2.4 + float(i % 4) * 2.6, face.height - 1.2)
		var wz: float = face.z + rng.randf_range(-0.32, 0.32) * face.z_span
		var wx: float = face.face_x - side2 * 0.09
		var win := box(self, Vector3(wx, wy, wz), Vector3(0.15,1.7,2.6),
			mat(wcol,0.6,0,wcol, 0.0 if kind==1 else 1.15))
		interior_windows.append({"node":win,"kind":kind,"phase":rng.randf()*TAU})
		if kind == 0 or kind == 3:
			box(self, Vector3(wx - side2*0.12, wy-0.35, wz+rng.randf_range(-0.5,0.5)), Vector3(0.12,0.95,0.45), mat(Color(0.1,0.09,0.11)))
		if kind == 2:
			box(self, Vector3(wx - side2*0.12, wy, wz-0.8), Vector3(0.12,1.7,0.8), mat(Color(0.55,0.28,0.3)))
	# Discovery: 6 hidden evidence drives, no markers — environmental storytelling only
	var ev_spots := [Vector3(-8.6,0.7,-58),Vector3(36.4,0.7,14),Vector3(-36.4,0.7,48),Vector3(8.6,0.7,66),Vector3(-22,0.7,-18),Vector3(52,0.7,-44)]
	for i in range(ev_spots.size()):
		var ev := MeshInstance3D.new(); var evm := BoxMesh.new(); evm.size = Vector3(0.42,0.1,0.62)
		evm.material = mat(Color(0.1,0.9,0.85),0.3,0.2,Color(0,0.95,0.9),2.4); ev.mesh = evm
		ev.position = ev_spots[i]; ev.rotation.y = rng.randf()*TAU; add_child(ev)
		evidence.append({"node":ev,"taken":false})
	# Puddles: appear only in rain, mirror-neon discs (weather reactivity)
	for i in range(18):
		var pd := MeshInstance3D.new(); var pdm := CylinderMesh.new()
		pdm.top_radius = rng.randf_range(0.9,1.9); pdm.bottom_radius = pdm.top_radius; pdm.height = 0.02
		pdm.material = mat(Color(0.12,0.2,0.34,0.72),0.05,0.9,Color(0,0.45,0.8),0.35)
		pdm.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pd.mesh = pdm; pd.position = Vector3([-30,0,30][i%3]+rng.randf_range(-3.4,3.4), 0.085, rng.randf_range(-80,80))
		pd.visible = false; add_child(pd); puddles.append(pd)
	var poster := Label3D.new(); poster.text = "VALE LIED. PHIRI DIED.\nCHILESHE REMEMBERS."; poster.position = Vector3(14.5,4.5,-8)
	poster.rotation.y = -PI/2.0; poster.font_size = 110; poster.modulate = Color(1,0.85,0.2); add_child(poster)
	for i in range(6):
		var pst := Label3D.new()
		pst.text = ["MEDICINE IS NOT FOR SALE","QUEUE KILLED PHIRI","VALE: WHERE IS THE MONEY?","MATERO REMEMBERS","EXPOSE THEM ALL","2070: OUR CITY"][i]
		var ps := 1.0 if i%2==0 else -1.0
		pst.position = Vector3(ps*14.6, 3.4, -52+i*19); pst.rotation.y = -PI/2.0*ps
		pst.font_size = 84; pst.modulate = [Color(1,0.85,0.2),Color(1,0.45,0.4),Color(0.4,0.95,1)][i%3]; add_child(pst)
	var train := box(self, Vector3(15,12.1,-40), Vector3(2.6,2.0,26), mat(Color(0.85,0.9,0.95),0.2,0.6,Color(0,0.8,1),0.7))
	train.name = "maglev_train"; drones.append({"node":train,"phase":0.0,"speed":14.0,"maglev":true})

func _build_audio() -> void:
	for name in ["city_ambient","rain","engine","radio_music","ui_click","mission_complete","siren"]:
		var ap := AudioStreamPlayer.new(); var stream: AudioStreamWAV = load("res://assets/audio/%s.wav" % name)
		if stream and name in ["city_ambient","rain","engine","radio_music","siren"]:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD; stream.loop_end = stream.data.size() / 2
		ap.stream = stream; add_child(ap); audio_players[name] = ap
	audio_players.city_ambient.volume_db = -16.0; audio_players.city_ambient.play()
	audio_players.radio_music.volume_db = -20.0
	audio_players.engine.volume_db = -24.0
func _sfx(name:String) -> void:
	if audio_players.has(name): audio_players[name].play()

func _char_stat(key:String) -> int:
	return int(characters[clampi(char_idx,0,characters.size()-1)].get(key, 3))

func _apply_paint() -> void:
	# Visible paint: tint the sedan's single textured surface (tyres/windows stay dark under multiply).
	if paint_mat == null:
		paint_mat = StandardMaterial3D.new()
		paint_mat.metallic = 0.35; paint_mat.roughness = 0.3
		paint_mat.clearcoat_enabled = true; paint_mat.clearcoat = 1.0; paint_mat.clearcoat_roughness = 0.12
	var model_node: Node = car.get_meta("model") if car else null
	if model_node == null: return
	var src: Material = null
	var stack: Array = [model_node]
	while stack.size():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh and (n as MeshInstance3D).mesh.get_surface_count() > 0:
			if src == null: src = (n as MeshInstance3D).mesh.surface_get_material(0)
		for c in n.get_children(): stack.append(c)
	if src is StandardMaterial3D:
		paint_mat.albedo_texture = (src as StandardMaterial3D).albedo_texture
		paint_mat.normal_enabled = (src as StandardMaterial3D).normal_enabled
		paint_mat.normal_texture = (src as StandardMaterial3D).normal_texture
	paint_mat.albedo_color = paint_colors[paint_idx % paint_colors.size()]
	stack = [model_node]
	while stack.size():
		var n2: Node = stack.pop_back()
		if n2 is MeshInstance3D: (n2 as MeshInstance3D).material_override = paint_mat
		for c2 in n2.get_children(): stack.append(c2)

func _repair_cost() -> int:
	var cost := int(round(400.0 * (1.0 - _char_stat("repair") * 0.1)))  # Repair stat discount
	if businesses.any(func(b): return b.name == "Repair workshop"): cost /= 2
	return cost

func _repair_car() -> void:
	if car_health >= 99.0:
		dialogue.text = "Car is already at %d%% — no repair needed." % int(car_health); return
	var cost := _repair_cost()
	if cash < cost:
		dialogue.text = "Repair costs K%d (car %d%%). Earn via missions, then press F." % [cost, int(car_health)]; return
	cash -= cost; car_health = 100.0
	if smoke: smoke.emitting = false
	dialogue.text = "Repaired to 100%% for K%d%s. Back to the revenge." % [cost, " (own workshop discount)" if businesses.any(func(b): return b.name == "Repair workshop") else ""]
	_sfx("mission_complete"); Input.start_joy_vibration(0, 0.4, 0.7, 0.25)

func _save_path(slot:String="manual") -> String:
	if physics_test or stress_test: return "user://lusaka2070_test_save.cfg"
	return "user://lusaka2070_autosave.cfg" if slot=="auto" else "user://lusaka2070_save.cfg"
func _save_game(slot:String="manual") -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save","version",save_version)
	for k in ["cash","reputation","wanted","followers","mission_idx","xp","level","targets_exposed","car_health","day_t"]:
		cfg.set_value("save", k, get(k))
	cfg.set_value("save","businesses", businesses)
	cfg.set_value("save","relationships", relationships); cfg.set_value("save","heat", heat)
	cfg.set_value("save","evidence_found", evidence_found)
	# completeness: character+stats, paint, weather/radio, choice/bust, positions, WHICH evidence taken
	cfg.set_value("save","char_idx", char_idx); cfg.set_value("save","hero_name", hero_name)
	cfg.set_value("save","paint_idx", paint_idx); cfg.set_value("save","weather", weather)
	cfg.set_value("save","weather_t", weather_t); cfg.set_value("save","radio_idx", radio_idx)
	cfg.set_value("save","choice_pending", choice_pending); cfg.set_value("save","bust_meter", bust_meter)
	cfg.set_value("save","in_car", in_car); cfg.set_value("save","car_heading", car_heading)
	cfg.set_value("save","player_pos", player.global_position); cfg.set_value("save","car_pos", car.global_position)
	cfg.set_value("save","cam_yaw", cam_yaw); cfg.set_value("save","cam_pitch", cam_pitch)
	cfg.set_value("save","evidence_taken", evidence.map(func(e): return bool(e.taken)))
	var err := cfg.save(_save_path(slot))
	if err != OK: dialogue.text = "Save failed (error %d) — progress not written." % err
	_sfx("ui_click")
func _load_game(slot:String="manual") -> void:
	var cfg := ConfigFile.new()
	if cfg.load(_save_path(slot)) != OK and cfg.load(_save_path("auto")) != OK:
		dialogue.text = "No save found yet — finish a mission to autosave."; return
	for k in ["cash","reputation","wanted","followers","mission_idx","xp","level","targets_exposed","car_health","day_t"]:
		set(k, cfg.get_value("save", k, get(k)))
	mission_idx = clampi(mission_idx, 0, missions.size()+50); cash=maxi(0,cash); wanted=clampi(wanted,0,5); followers=maxi(0,followers); reputation=maxi(0,reputation); level=clampi(level,1,99); car_health=clampf(car_health,0,100); day_t=clampf(day_t,0,1)
	var raw_biz = cfg.get_value("save","businesses",[])
	businesses = raw_biz if raw_biz is Array else []
	businesses = businesses.filter(func(b): return b is Dictionary and b.has("name"))
	var raw_rel = cfg.get_value("save","relationships", {})
	if raw_rel is Dictionary:
		for k in relationships: relationships[k]=clampi(int(raw_rel.get(k,relationships[k])),0,100)
	heat = float(cfg.get_value("save","heat", 0.0)); evidence_found = int(cfg.get_value("save","evidence_found", 0))
	paint_idx = int(cfg.get_value("save","paint_idx", 0)); _apply_paint()
	weather = str(cfg.get_value("save","weather", "clear")); weather_t = float(cfg.get_value("save","weather_t", 0.0))
	radio_idx = int(cfg.get_value("save","radio_idx", 0))
	choice_pending = bool(cfg.get_value("save","choice_pending", false))
	bust_meter = float(cfg.get_value("save","bust_meter", 0.0))
	car_heading = float(cfg.get_value("save","car_heading", 0.0)); car.rotation.y = car_heading; car_speed = 0.0
	cam_yaw = float(cfg.get_value("save","cam_yaw", cam_yaw)); cam_pitch = float(cfg.get_value("save","cam_pitch", cam_pitch))
	if cfg.has_section_key("save","car_pos"): car.global_position = cfg.get_value("save","car_pos")
	if cfg.has_section_key("save","player_pos"): player.global_position = cfg.get_value("save","player_pos")
	in_car = bool(cfg.get_value("save","in_car", false)); player.visible = not in_car
	var taken: Array = cfg.get_value("save","evidence_taken", [])
	if taken.size() == evidence.size():
		evidence_found = 0
		for i in range(evidence.size()):
			evidence[i].taken = bool(taken[i]); evidence[i].node.visible = not evidence[i].taken
			if evidence[i].taken: evidence_found += 1
	var saved_char := int(cfg.get_value("save","char_idx", char_idx))
	if saved_char != char_idx or str(cfg.get_value("save","hero_name","")) != hero_name:
		_apply_character(saved_char, false)
	hero_name = str(cfg.get_value("save","hero_name", hero_name))
	_next_checkpoint(); _sfx("ui_click")
	dialogue.text = "Loaded. STORY SO FAR: Chileshe, Chapter %d, %d followers — revenge continues." % [mini(10, mission_idx/2+1), followers]

	# Police pursuer (active when wanted>=2), headlights, rain, damage smoke, night streetlights
func _build_police_weather() -> void:
	police = _make_car(Color(0.1,0.1,0.35), "white_suv"); police.position = Vector3(30,0.05,-80); add_child(police)
	var beacon := box(police, Vector3(0,1.85,0), Vector3(1.2,0.22,0.5), mat(Color(0.1,0.2,0.9),0.3,0,Color(0.2,0.3,1.0),3.0))
	beacon.name = "beacon"
	var blob := MeshInstance3D.new(); var bcm := CylinderMesh.new(); bcm.top_radius=2.3; bcm.bottom_radius=2.3; bcm.height=0.03
	bcm.material = mat(Color(0,0,0,0.32),1.0); bcm.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob.mesh = bcm; blob.position.y = 0.04; blob.scale = Vector3(0.55,1,1.15); car.add_child(blob)
	for sx in [-0.65, 0.65]:
		var hl := SpotLight3D.new(); hl.position = Vector3(sx,0.75,2.25); hl.rotation.x = -0.06
		hl.spot_range = 26.0; hl.spot_angle = 34.0; hl.light_energy = 0.0; hl.light_color = Color(1,0.9,0.7)
		car.add_child(hl); headlights.append(hl)
	rain = GPUParticles3D.new(); rain.amount = 900; rain.lifetime = 0.7; rain.emitting = false
	var pm := ParticleProcessMaterial.new(); pm.direction = Vector3(0.12,-1,0); pm.spread = 4.0
	pm.initial_velocity_min = 16.0; pm.initial_velocity_max = 20.0
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(22,1,22)
	rain.process_material = pm
	var drop := MeshInstance3D.new(); var dm := BoxMesh.new(); dm.size = Vector3(0.012,0.34,0.012)
	dm.material = mat(Color(0.75,0.85,1.0,0.55),0.2); dm.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.mesh = dm; rain.draw_pass_1 = dm; add_child(rain)
	smoke = GPUParticles3D.new(); smoke.amount = 40; smoke.lifetime = 1.4; smoke.emitting = false; smoke.position = Vector3(0,1.0,2.0)
	var sp := ParticleProcessMaterial.new(); sp.direction = Vector3(0,1,-0.3); sp.initial_velocity_min = 1.2; sp.initial_velocity_max = 2.2; sp.scale_min = 0.25; sp.scale_max = 0.6
	smoke.process_material = sp
	var smesh := SphereMesh.new(); smesh.radius = 0.22; smesh.height = 0.44
	smesh.material = mat(Color(0.25,0.25,0.27,0.5),1.0); smesh.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke.draw_pass_1 = smesh; car.add_child(smoke)
	for z in range(-60, 61, 30):
		var ol := OmniLight3D.new(); ol.position = Vector3(6,6.2,z); ol.omni_range = 17.0; ol.light_energy = 0.0
		ol.light_color = Color(1,0.8,0.5); add_child(ol); street_lights.append(ol)

func _build_hud() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var bg := ColorRect.new(); bg.color = Color(0,0,0,0.45); bg.position=Vector2(14,14); bg.size=Vector2(700,104); layer.add_child(bg)
	hud = Label.new(); hud.position=Vector2(28,22); hud.add_theme_font_size_override("font_size",26)
	hud.add_theme_color_override("font_color", Color(1,0.85,0.35)); layer.add_child(hud)
	mission_label = Label.new(); mission_label.position=Vector2(28,58); mission_label.add_theme_font_size_override("font_size",19)
	mission_label.add_theme_color_override("font_color", Color.WHITE); layer.add_child(mission_label)
	dialogue = Label.new(); dialogue.position=Vector2(28,560); dialogue.size=Vector2(900,90)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size",20); dialogue.add_theme_color_override("font_color", Color(1,0.95,0.8))
	layer.add_child(dialogue)
	loading = ColorRect.new(); loading.color = Color(0.01,0.03,0.09,0.97); loading.size = Vector2(1280,720); layer.add_child(loading)
	var lt := Label.new(); lt.text = "LUSAKA 2070"; lt.position = Vector2(90,180); lt.add_theme_font_size_override("font_size",84)
	lt.add_theme_color_override("font_color", Color(0,0.9,1)); loading.add_child(lt)
	var ls := Label.new(); ls.text = "Chileshe of Matero — every corrupt name pays."; ls.position = Vector2(94,285)
	ls.add_theme_font_size_override("font_size",28); ls.add_theme_color_override("font_color", Color.WHITE); loading.add_child(ls)
	loading_tip = Label.new(); loading_tip.text = tips[0]; loading_tip.position = Vector2(94,560); loading_tip.size = Vector2(1000,60)
	loading_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; loading_tip.add_theme_font_size_override("font_size",22)
	loading_tip.add_theme_color_override("font_color", Color(1,0.85,0.35)); loading.add_child(loading_tip)
	loading_bar = ProgressBar.new(); loading_bar.position = Vector2(94,640); loading_bar.size = Vector2(1050,22)
	loading_bar.max_value = 100; loading.add_child(loading_bar)
	minimap_panel = ColorRect.new(); minimap_panel.color = Color(0.01,0.05,0.1,0.78)
	minimap_panel.position = Vector2(1086,16); minimap_panel.size = Vector2(178,178); layer.add_child(minimap_panel)
	var mm_title := Label.new(); mm_title.text = "PA LUSAKA"; mm_title.position = Vector2(1096,20)
	mm_title.add_theme_font_size_override("font_size",15); mm_title.add_theme_color_override("font_color", Color(0.4,0.95,1))
	layer.add_child(mm_title)
	for i in range(14):  # pooled minimap dots: player, objective, traffic, police
		var dot := ColorRect.new(); dot.size = Vector2(7,7); dot.color = Color.WHITE; layer.add_child(dot); minimap_dots.append(dot)
	var help := Label.new(); help.position=Vector2(28,660); help.add_theme_font_size_override("font_size",17)
	help.text = "WASD move/drive • Space jump/brake • E car • T talk • B business • F repair • G paint • R radio • P phone • 1/2 choice"
	help.add_theme_color_override("font_color", Color.WHITE); layer.add_child(help)

func _build_menu() -> void:
	var layer := CanvasLayer.new(); layer.layer = 10; layer.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(layer)
	menu = ColorRect.new(); menu.color = Color(0.01,0.03,0.09,0.96); menu.size = Vector2(1280,720); menu.visible = false; layer.add_child(menu)
	var title := Label.new(); title.text = "LUSAKA 2070"; title.position = Vector2(60,36); title.add_theme_font_size_override("font_size",54)
	title.add_theme_color_override("font_color", Color(0,0.9,1)); menu.add_child(title)
	var pages := ["MAIN","STORY","MAP","MISSIONS","CHARACTER","INVENTORY","BUSINESSES","SETTINGS","SAVE / LOAD","CREDITS"]
	for i in range(pages.size()):
		var b := Button.new(); b.text = pages[i]; b.position = Vector2(60,120+i*54); b.size = Vector2(250,44)
		b.add_theme_font_size_override("font_size",22)
		var pg: String = pages[i]
		b.pressed.connect(func() -> void: menu_page = pg; _refresh_menu(); _sfx("ui_click"))
		menu.add_child(b)
	menu_content = Label.new(); menu_content.position = Vector2(360,120); menu_content.size = Vector2(850,540)
	menu_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; menu_content.add_theme_font_size_override("font_size",23)
	menu_content.add_theme_color_override("font_color", Color.WHITE); menu.add_child(menu_content)
	# functional settings controls (visible on SETTINGS page via content + keys, sliders always clickable in menu)
	var labels := ["Quality","Volume","Sensitivity","Subtitles","Difficulty","Traffic"]
	for i in range(labels.size()):
		var sl := HSlider.new(); sl.position = Vector2(360,560+i*24); sl.size = Vector2(420,20); sl.min_value = 0; sl.max_value = 100
		sl.value = [66,80,50,50,33,50][i]; sl.name = "slider_"+labels[i]
		var idx := i
		sl.value_changed.connect(func(v:float) -> void: _apply_setting(idx, v/100.0))
		menu.add_child(sl); slider_rows.append(sl)
		var lb := Label.new(); lb.text = labels[i]; lb.position = Vector2(800,556+i*24); lb.add_theme_font_size_override("font_size",17)
		lb.add_theme_color_override("font_color", Color(1,0.85,0.35)); menu.add_child(lb); slider_rows.append(lb)
func _sync_settings_ui() -> void:
	# Sliders must reflect loaded/programmatic settings, not hardcoded defaults.
	if slider_rows.size() < 11: return
	var vals := [float(settings.quality)/2.0, float(settings.volume),
		(float(settings.sensitivity)-0.4)/1.6, (float(settings.subtitle)-14.0)/16.0,
		float(settings.difficulty)/2.0, (float(settings.traffic)-0.4)/1.4]
	for i in range(6):
		(slider_rows[i*2] as HSlider).set_value_no_signal(clampf(vals[i],0.0,1.0)*100.0)

func _apply_setting(idx:int, v:float, save:=true) -> void:
	match idx:
		0:
			settings.quality = int(round(v*2)); sun.directional_shadow_max_distance = [70.0,130.0,190.0][settings.quality]
			env.environment.ssao_enabled = settings.quality > 0; env.environment.sdfgi_enabled = settings.quality > 1
		1:
			settings.volume = v; AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.01,v)))
		2:
			settings.sensitivity = 0.4 + v*1.6
		3:
			settings.subtitle = int(14+v*16); dialogue.add_theme_font_size_override("font_size", settings.subtitle)
		4:
			settings.difficulty = int(round(v*2))
		5:
			settings.traffic = 0.4+v*1.4
	if save: _save_settings()
	_refresh_menu()
func _save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in settings: cfg.set_value("settings", k, settings[k])
	cfg.save("user://lusaka2070_settings.cfg")
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://lusaka2070_settings.cfg") == OK:
		for k in settings: settings[k] = cfg.get_value("settings", k, settings[k])
	# apply EVERY persisted setting (was quality+volume only), then sync sliders + HUD
	_apply_setting(0, float(settings.quality)/2.0, false); _apply_setting(1, float(settings.volume), false)
	_apply_setting(2, (float(settings.sensitivity)-0.4)/1.6, false)
	_apply_setting(3, (float(settings.subtitle)-14.0)/16.0, false)
	_apply_setting(4, float(settings.difficulty)/2.0, false)
	_apply_setting(5, (float(settings.traffic)-0.4)/1.4, false)
	env.environment.adjustment_contrast = 1.18 if settings.contrast else 1.05
	hud.visible = bool(settings.hud); mission_label.visible = bool(settings.hud)
	_sync_settings_ui()
func _refresh_menu() -> void:
	if menu_content == null: return
	_sync_settings_ui()
	for r in slider_rows: r.visible = menu_page == "SETTINGS"
	var ch := mini(10, mission_idx/2+1)
	match menu_page:
		"MAIN":
			menu_content.text = hero_name.to_upper() + "\nRevenge: every corrupt name pays.\n\nChapter %d/10 · K%d · Followers %d\nEsc/M resume · F5 save · F9 load · H minimal HUD" % [ch,cash,followers]
		"STORY":
			menu_content.text = "STORY SO FAR\nMr Phiri died in their queue. Chileshe exposes %d/%d targets.\n" % [targets_exposed,revenge_targets.size()] + "\n".join(chapters.map(func(c): return "Ch%d %s (%dh designed)" % [c.n,c.title,c.hours]))
		"MAP":
			var grid := ""
			for gz in range(-3,4):
				for gx in range(-3,4):
					var cell := Vector2(gx*30.0, gz*30.0)
					if Vector2(player.global_position.x,player.global_position.z).distance_to(cell) < 16.0: grid += " @ "
					elif mission_idx < missions.size() and Vector2(missions[mission_idx].pos.x,missions[mission_idx].pos.z).distance_to(cell) < 16.0: grid += " ★ "
					else: grid += " · "
				grid += "\n"
			menu_content.text = "MAP — PA LUSAKA 2070  (@ you · ★ objective)\n" + grid + "Districts: Matero · Cairo Road CBD · Market · Civic Centre · Depot · Maglev\nHidden evidence found: %d/6 (unmarked — explore)" % evidence_found
		"MISSIONS":
			menu_content.text = "MISSIONS\n" + "\n".join(missions.map(func(m): return ("✓ " if missions.find(m)<mission_idx else "• ")+m.name))
		"CHARACTER":
			menu_content.text = hero_name.to_upper() + "\n" + str(characters[char_idx].stat) + " (applied: driving/charisma/repair)\nLevel %d · XP %d · Rep %d · Wanted ★%d\nRelationships: Naledi %d · Grace %d · Mutinta %d · Mumba %d (%s)\nHeat %.0f/100 — expose/crash raises it, community trust cools it" % [level,xp,reputation,wanted,relationships.Naledi,relationships.Grace,relationships.Mutinta,relationships.Mumba,"redeemable" if relationships.Mumba>=30 else "cornered",heat]
		"INVENTORY":
			menu_content.text = "INVENTORY\nEvidence ledger (%d/6) · Phone · Radio\nPaint: %s (G, K300) · Repair F: K%d\nCar health %d%% · Cash K%d" % [evidence_found,paint_names[paint_idx % paint_names.size()],_repair_cost(),int(car_health),cash]
		"BUSINESSES":
			menu_content.text = "BUSINESSES\nOwned: %s\nBuy: stall K1000 · minibus K5000 · workshop K12000 (B)" % [", ".join(businesses.map(func(b): return b.name)) if businesses.size() else "none yet"]
		"SETTINGS":
			menu_content.text = "SETTINGS (sliders below, persisted)\nGraphics quality %d · Volume %.0f%% · Sensitivity %.1f\nSubtitles %d · Difficulty %d · Traffic %.1fx\nAccessibility: large subtitles, high-contrast HUD, minimal UI (H)" % [settings.quality,settings.volume*100,settings.sensitivity,settings.subtitle,settings.difficulty,settings.traffic]
		"SAVE / LOAD":
			menu_content.text = "SAVE / LOAD\nAutosave every mission checkpoint.\nF5 manual save · F9 load · Settings persist separately."
		"CREDITS":
			menu_content.text = "CREDITS\nLusaka 2070 — original story/world. Godot 4.8.\nCC0: Poly Haven, Mint, MakeHuman/Ara, ambientCG. Original synth sound.\nNo real persons depicted."
func _build_char_select() -> void:
	var layer := CanvasLayer.new(); layer.layer = 20; layer.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(layer)
	char_select = ColorRect.new(); char_select.color = Color(0.01,0.03,0.09,0.97); char_select.size = Vector2(1280,720); char_select.visible = false; layer.add_child(char_select)
	var t := Label.new(); t.text = "CHOOSE YOUR CHARACTER"; t.position = Vector2(90,54); t.add_theme_font_size_override("font_size",56)
	t.add_theme_color_override("font_color", Color(0,0.9,1)); char_select.add_child(t)
	var sub := Label.new(); sub.text = "Pa Lusaka 2070 — one city, five ways to make the corrupt pay. Keys 1-5 + Enter, or click."
	sub.position = Vector2(94,128); sub.add_theme_font_size_override("font_size",22); sub.add_theme_color_override("font_color", Color.WHITE); char_select.add_child(sub)
	for i in range(characters.size()):
		var b := Button.new(); b.text = "%d  %s" % [i+1, characters[i].name]
		b.position = Vector2(90,190+i*74); b.size = Vector2(560,60); b.add_theme_font_size_override("font_size",26)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx := i
		b.pressed.connect(func() -> void: _highlight_character(idx); _confirm_character())
		char_select.add_child(b); char_buttons.append(b)
	char_desc = Label.new(); char_desc.position = Vector2(700,210); char_desc.size = Vector2(480,320)
	char_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; char_desc.add_theme_font_size_override("font_size",26)
	char_desc.add_theme_color_override("font_color", Color(1,0.9,0.6)); char_select.add_child(char_desc)
	_highlight_character(0)

func _highlight_character(i:int) -> void:
	char_idx = i
	for j in range(char_buttons.size()):
		char_buttons[j].modulate = Color(1.25,1.1,0.55) if j == i else Color(0.75,0.8,0.9)
	char_desc.text = "%s\n\n%s\n\n%s\n\nENTER / click = start revenge" % [characters[i].name, characters[i].role, characters[i].stat]
	_sfx("ui_click")

func _confirm_character() -> void:
	game_started = true
	_apply_character(char_idx, true)

func _apply_character(i:int, announce:=true) -> void:
	char_idx = clampi(i, 0, characters.size()-1)
	var c: Dictionary = characters[char_idx]
	hero_name = c.name.capitalize()
	var old: Node = player.get_meta("model")
	if old: old.queue_free()
	var scene: PackedScene = load("res://assets/models/characters/%s.glb" % c.model)
	var m: Node3D = scene.instantiate(); m.rotation.y = PI; player.add_child(m); _lod(m, 80.0); _play(m, "Idle")
	player.set_meta("model", m)
	char_select.visible = false
	if announce:
		dialogue.text = "%s — pa Lusaka 2070. %s Mr Phiri died in their queue. Every corrupt name pays." % [hero_name, c.stat]
		_sfx("mission_complete")
	print("CHARACTER_SELECTED ", hero_name)

func _toggle_menu() -> void:
	menu.visible = not menu.visible; get_tree().paused = menu.visible
	if menu.visible: _refresh_menu()
	_sfx("ui_click")

func _next_checkpoint() -> void:
	if checkpoint: checkpoint.queue_free()
	if mission_idx >= missions.size():
		missions.append(ai.generate_mission(rng))  # AI/procedural endless jobs
	var m: Dictionary = missions[mission_idx]
	checkpoint = MeshInstance3D.new(); var cm := CylinderMesh.new()
	cm.top_radius=2.6; cm.bottom_radius=2.6; cm.height=7.0
	cm.material = mat(Color(1,0.75,0.15,0.35),0.4,0,Color(1,0.7,0.1),1.5)
	cm.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	checkpoint.mesh = cm; checkpoint.position = m.pos + Vector3(0,3.5,0); add_child(checkpoint)

func _input(event: InputEvent) -> void:
	if char_select and char_select.visible and event is InputEventKey and event.pressed:
		if event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]: _highlight_character(event.keycode - KEY_1); return
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]: _confirm_character(); return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		cam_yaw -= event.relative.x * 0.005 * float(settings.sensitivity)
		cam_pitch = clamp(cam_pitch + event.relative.y * 0.004, 0.08, 1.1)
	if event is InputEventKey and event.pressed and event.keycode == KEY_B:
		# Buy nearest business if affordable: market stall K1000, minibus route K5000, workshop K12000
		var catalogue := [["Market stall", 1000, 12], ["Minibus route", 5000, 70], ["Repair workshop", 12000, 180]]
		var bought := false
		for b in catalogue:
			if cash >= int(b[1]) and not businesses.any(func(x): return x.name == b[0]):
				cash -= int(b[1]); businesses.append({"name": b[0], "income": int(b[2])})
				dialogue.text = "You own: %s (+K%d/min, honest wages paid). Press B for next." % [b[0], int(b[2])]
				Input.start_joy_vibration(0, 0.4, 0.7, 0.25); bought = true; break
		if not bought:
			dialogue.text = "Businesses: stall K1000, minibus K5000, workshop K12000. Earn via missions first."
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		var best: Dictionary = {}; var bd := 6.0
		for n in npcs:
			var d: float = player.global_position.distance_to(n.node.position)
			if d < bd: bd = d; best = n
		if best.is_empty():
			dialogue.text = "Nobody close enough to talk to — walk up to someone first."; return
		var npc_name: String = best.get("name", "Chanda")
		if relationships.has(npc_name): relationships[npc_name] = mini(100, relationships[npc_name] + 1 + _char_stat("charisma")/2)
		ai.talk(npc_name, "Hello, any work or advice?", {"cash": cash, "mission": mission_idx}, func(reply: String, mode: String) -> void:
			dialogue.text = "%s (%s, bond %d): %s" % [npc_name, mode, relationships.get(npc_name,0), reply])
	if event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE, KEY_M]:
		if (char_select and char_select.visible) or (loading and loading.visible): return
		_toggle_menu(); return
	if event is InputEventKey and event.pressed and event.keycode == KEY_H:
		settings.hud = not settings.hud; hud.visible = settings.hud; mission_label.visible = settings.hud; _save_settings()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F5:
		_save_game("manual"); dialogue.text = "Saved — checkpoint written."
	if event is InputEventKey and event.pressed and event.keycode == KEY_F9:
		_load_game()
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		radio_idx = (radio_idx + 1) % radio_stations.size()
		dialogue.text = "📻 " + radio_stations[radio_idx]
		if not audio_players.radio_music.playing: audio_players.radio_music.play()
	if event is InputEventKey and event.pressed and event.keycode == KEY_P:
		dialogue.text = "📱 Naledi (bond %d): evidence safe. Grace (%d): clinic queue %s. Mumba (%d): %s. Targets %d/%d · Heat %.0f · %s." % [relationships.Naledi, relationships.Grace, "shorter, thanks to you" if reputation > 30 else "still long", relationships.Mumba, "I can testify" if relationships.Mumba>=30 else "don't call me", targets_exposed, revenge_targets.size(), heat, weather]
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		_repair_car()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE and not in_car:
		jump_buffer_t = 0.15  # buffered jump, consumed in physics with coyote time
	if event is InputEventKey and event.pressed and event.keycode == KEY_G:
		# Ethical cosmetics sink: visible paint with in-game cash; DLC district is paid expansion, never pay-to-win
		if cash >= 300:
			cash -= 300; paint_idx = (paint_idx + 1) % paint_colors.size(); _apply_paint()
			dialogue.text = "Paint fitted: %s (K300). DLC: Copperbelt district — cosmetic/story expansion, no power sold." % paint_names[paint_idx]
		else: dialogue.text = "Garage paint K300 (now: %s). Earn honestly; no loot boxes, no pay-to-win." % paint_names[paint_idx % paint_names.size()]
	if choice_pending and event is InputEventKey and event.pressed and event.keycode in [KEY_1, KEY_2]:
		choice_pending = false
		if event.keycode == KEY_1:
			reputation += 15; followers += 25; wanted = clampi(wanted+1,0,5); heat = minf(100.0, heat+22.0)
			relationships.Naledi = mini(100,relationships.Naledi+8); relationships.Mumba = mini(100,relationships.Mumba+5)
			dialogue.text = "You EXPOSED the bribe. Movement surges; syndicate frames you (+wanted)."
		else:
			cash += 800; reputation = maxi(0, reputation-20); followers = maxi(0, followers-30); heat = maxf(0.0, heat-15.0)
			relationships.Naledi = maxi(0,relationships.Naledi-10); relationships.Grace = maxi(0,relationships.Grace-8)
			dialogue.text = "You took K800 hush money. Cash up, trust bleeds. Mr Phiri deserved better."
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		if in_car:
			if abs(car_speed) > 3.0:
				dialogue.text = "Too fast to jump out — brake first (Space)."; return
			in_car = false; player.visible = true; car_speed = 0.0
			player.global_position = car.global_position + Vector3(2.2,0.05,0); player_vy = 0.0
		elif player.global_position.distance_to(car.global_position) < 4.0:
			in_car = true; player.visible = false

func _physics_process(delta: float) -> void:
	frames += 1
	if get_tree().paused and not playthrough:
		return  # real pause: world, missions, income, police all freeze under menu
	if loading and loading.visible:
		loading_t += delta
		var load_dur := 6.0 if playthrough else 2.8
		loading_bar.value = minf(100.0, loading_t / load_dur * 100.0)
		loading_tip.text = tips[int(loading_t * 0.9) % tips.size()]
		if loading_t > load_dur:
			loading.visible = false
			if not demo and not shot and not physics_test and not stress_test:
				char_select.visible = true; _highlight_character(0)
	if (loading and loading.visible) or (char_select and char_select.visible):
		if playthrough: _pt_update(delta)
		return  # no moving/completing missions behind loading or character select
	if playthrough:
		_pt_update(delta)
		_pt_world_visible(not (loading.visible or char_select.visible or menu.visible))
	for d in drones:
		if d.get("maglev", false):
			d.node.position.z += d.speed * delta
			if d.node.position.z > 130: d.node.position.z = -130
		else:
			d.node.position.x += sin(Time.get_ticks_msec()*0.0004 + d.phase) * d.speed * delta
			d.node.position.y += sin(Time.get_ticks_msec()*0.002 + d.phase) * delta * 0.7
	if audio_players.has("rain"):
		if weather == "rain" and not audio_players.rain.playing: audio_players.rain.play()
		if weather != "rain" and audio_players.rain.playing: audio_players.rain.stop()
		if in_car and not audio_players.engine.playing: audio_players.engine.play()
		if not in_car and audio_players.engine.playing: audio_players.engine.stop()
		audio_players.engine.pitch_scale = 0.8 + abs(car_speed) / 28.0
		if wanted >= 2 and not audio_players.siren.playing: audio_players.siren.play()
		if wanted < 2 and audio_players.siren.playing: audio_players.siren.stop()
	heat = maxf(0.0, heat - delta * (0.55 if reputation > 40 else 0.22))  # community cools heat
	for w in interior_windows:  # TV-room flicker + occupancy life
		if w.kind == 3:
			var wm: StandardMaterial3D = w.node.mesh.material
			wm.emission_energy_multiplier = 0.85 + 0.55*abs(sin(Time.get_ticks_msec()*0.006 + w.phase))
	for pd in puddles: pd.visible = weather == "rain"
	if asphalt_mat:  # wet roads darken + shine in rain
		var am := asphalt_mat as StandardMaterial3D
		am.roughness = 0.42 if weather == "rain" else 0.95
		am.albedo_color = Color(0.62,0.64,0.7) if weather == "rain" else Color(1.05,1.02,0.98)
	for ev in evidence:  # discovery pickup, unmarked
		if ev.taken: continue
		ev.node.rotation.y += delta*1.8
		ev.node.position.y = 0.7 + sin(Time.get_ticks_msec()*0.003)*0.12
		var hero_pos := car.global_position if in_car else player.global_position
		if hero_pos.distance_to(ev.node.position) < 2.4:
			ev.taken = true; ev.node.visible = false; evidence_found += 1
			cash += 350; reputation += 6; relationships.Naledi = mini(100,relationships.Naledi+6)
			dialogue.text = "EVIDENCE DRIVE %d/6 found by exploring — Naledi pays K350, bond up. No marker led you here." % evidence_found
			_sfx("mission_complete"); Input.start_joy_vibration(0,0.5,0.8,0.3)
	if frames % 3600 == 0:
		for b in businesses: cash += int(b.income)
		if wanted > 0 and reputation > 40: wanted -= 1  # community shields hero
	day_t = fmod(day_t + delta * 0.004, 1.0)  # full day ~4.2 min; night is real night
	var ang := lerpf(-0.25, PI + 0.25, day_t)
	var daylight := clampf(sin(ang), 0.0, 1.0)
	sun.rotation = Vector3(-max(0.08, sin(ang)) * 1.05, 0.7, 0)
	sun.light_energy = daylight * 1.5
	sun.light_color = Color(1.0, lerpf(0.55,0.92,daylight), lerpf(0.35,0.8,daylight))
	var e := env.environment
	e.ambient_light_energy = lerpf(0.14, 0.65, daylight)
	e.background_energy_multiplier = lerpf(0.12, 1.0, daylight)
	e.fog_density = 0.004 if weather == "fog" else (0.0022 if weather == "rain" else 0.0015)
	for hl in headlights: hl.light_energy = 3.2 if daylight < 0.35 else 0.0
	for ol in street_lights: ol.light_energy = 1.6 if daylight < 0.35 else 0.0
	weather_t += delta
	if weather_t > 55.0:
		weather_t = 0.0; weather = ["clear","rain","clear","fog"][rng.randi()%4]
		dialogue.text = "Weather: %s over Lusaka." % weather
	rain.emitting = weather == "rain"
	if rain.emitting: rain.global_position = camera.global_position + Vector3(0,14,0)
	smoke.emitting = car_health < 45.0
	var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var right := Vector3(fwd.z, 0, -fwd.x)
	var input_dir := Vector3.ZERO
	if demo:
		# scripted showcase: walk, then drive avenue
		if frames < 150:
			input_dir = Vector3(0,0,-1); cam_yaw = lerpf(cam_yaw, 0.0, 0.02)
		else:
			if not in_car: in_car = true; player.visible = false
			car_speed = min(car_speed + delta*9.0, 17.0); car_heading = lerpf(car_heading, 0.0, 0.03)
			cam_yaw = lerpf(cam_yaw, PI, 0.02)
	elif playthrough:
		input_dir = pt_input_dir
	else:
		if Input.is_key_pressed(KEY_W): input_dir -= fwd
		if Input.is_key_pressed(KEY_S): input_dir += fwd
		if Input.is_key_pressed(KEY_A): input_dir -= right
		if Input.is_key_pressed(KEY_D): input_dir += right
	if in_car:
		if playthrough:
			_pt_drive(delta)
		elif not demo:
			var drive_mul := 0.85 + _char_stat("drive") * 0.1  # Driving stat: accel + top speed
			if Input.is_key_pressed(KEY_W): car_speed = min(car_speed + delta*11.0*drive_mul, (15.0 if car_health < 45.0 else 24.0*drive_mul) * (0.82 if weather=="rain" else 1.0))
			elif Input.is_key_pressed(KEY_S): car_speed = max(car_speed - delta*14.0, -8.0)
			else: car_speed = move_toward(car_speed, 0.0, delta*4.0)
			if Input.is_key_pressed(KEY_SPACE): car_speed = move_toward(car_speed, 0.0, delta*26.0)
			if Input.is_key_pressed(KEY_SHIFT) and abs(car_speed) > 8.0:  # handbrake drift: looser rear, faster turn
				car_speed = move_toward(car_speed, sign(car_speed)*8.0, delta*9.0); heat = minf(100.0, heat + delta*2.0)
			var steer := 0.0
			if Input.is_key_pressed(KEY_A): steer += 1.0
			if Input.is_key_pressed(KEY_D): steer -= 1.0
			car_heading += steer * delta * clamp(abs(car_speed)/9.0, 0.0, 1.0) * (1.0 if car_speed>=0 else -1.0)
		car.rotation.y = car_heading
		var on_road := [ -60,-30,0,30,60 ].any(func(x): return abs(car.global_position.x-x)<6.0 or abs(car.global_position.z-x)<6.0)
		var traction := (0.78 if weather=="rain" else 1.0) * (1.0 if on_road else 0.72)  # grass/mud drag, terrain handling
		car_speed = clampf(car_speed, -9.0, 26.0)
		car_vy = -2.0 if car.is_on_floor() else maxf(car_vy - 22.0*delta, -30.0)
		car.velocity = Vector3(sin(car_heading), 0, cos(car_heading)) * car_speed * traction
		car.velocity.y = car_vy
		var steer_now := (1.0 if Input.is_key_pressed(KEY_A) else 0.0) - (1.0 if Input.is_key_pressed(KEY_D) else 0.0)
		car.rotation.z = lerpf(car.rotation.z, clampf(steer_now*abs(car_speed)*0.0035, -0.07, 0.07), 0.1)  # body roll from steering load
		car.rotation.x = lerpf(car.rotation.x, clampf(-car_speed*0.0009, -0.03, 0.03), 0.06)  # accel squat / brake dive
		var model_node: Node3D = car.get_meta("model")
		if model_node:  # suspension bob AROUND grounded base (was += every frame: unbounded drift)
			var bob := sin(Time.get_ticks_msec()*0.02)*0.014*minf(1.0,abs(car_speed)/10.0)
			model_node.position.y = float(model_node.get_meta("base_y", 0.0)) + bob
		car.move_and_slide()
		crash_cooldown = maxf(0.0, crash_cooldown - delta)
		var hit_wall := false
		for ci in range(car.get_slide_collision_count()):
			if abs(car.get_slide_collision(ci).get_normal().y) < 0.7: hit_wall = true
		if hit_wall and abs(car_speed) > 6.0 and crash_cooldown <= 0.0:
			crash_cooldown = 0.8
			Input.start_joy_vibration(0, 0.9, 1.0, 0.3)
			car_health = maxf(5.0, car_health - abs(car_speed) * 1.1); car_speed *= 0.45
			if reputation > 0: reputation -= 1
			heat = minf(100.0, heat + 8.0)
			dialogue.text = "Crash! Car health %d%%. Press F to repair (K%d)." % [int(car_health), _repair_cost()]
		player.global_position = car.global_position
	else:
		var speed := 8.5 if Input.is_key_pressed(KEY_SHIFT) else 4.6
		if input_dir.length() > 0.01:
			input_dir = input_dir.normalized()
			player.rotation.y = atan2(-input_dir.x, -input_dir.z)
			walk_phase += delta * speed * 1.7
			_play(player.get_meta("model"), "Run" if speed > 6.0 else "Walk", speed/4.6)
		player.velocity = input_dir * speed * (0.85 if weather=="rain" else 1.0)
		player.velocity = player.velocity.limit_length(11.0)
		if player.is_on_floor():
			coyote_t = 0.12
			if player_vy < 0.0: player_vy = -2.0  # ground stick, not a slam
		else:
			coyote_t = maxf(0.0, coyote_t - delta)
			player_vy = maxf(player_vy - 22.0*delta, -30.0)
		jump_buffer_t = maxf(0.0, jump_buffer_t - delta)
		if jump_buffer_t > 0.0 and coyote_t > 0.0:
			player_vy = 7.4; jump_buffer_t = 0.0; coyote_t = 0.0
		player.velocity.y = player_vy
		player.move_and_slide()
		test_max_jump_y = maxf(test_max_jump_y, player.global_position.y)
		if input_dir.length() <= 0.01: _play(player.get_meta("model"), "Idle")
	# NPCs + traffic
	for n in npcs:
		if frames % 3 != 0 and player.global_position.distance_to(n.node.position) > 55.0: continue  # distance-scaled AI
		var hour := day_t * 24.0
		var routine_speed := 1.5 if hour > 6.0 and hour < 19.0 else 0.55  # market/work by day, home drift at night
		var to_player: Vector3 = player.global_position - n.node.position
		if in_car and abs(car_speed) > 10.0 and to_player.length() < 7.0:
			n.node.position -= to_player.normalized() * delta * 3.4  # flee speeding car
			continue
		var sp: float = n.speed * routine_speed * (1.45 if weather=="rain" else 1.0)  # hurry in rain * (0.55 + 0.45*sin(Time.get_ticks_msec()*0.001 + n.phase))
		if to_player.length() < 2.2:
			n.node.position -= to_player.normalized() * delta * 1.6  # step aside
			n.node.rotation.y = atan2(to_player.x, to_player.z)
		else:
			n.node.position.z += n.dir * sp * delta
			n.node.rotation.y = 0.0 if n.dir > 0 else PI
		if abs(n.node.position.z) > 100: n.dir *= -1.0
	for t in traffic:
		var ahead: float = (player.global_position.z - t.node.position.z) * t.dir
		var lane_gap: float = abs(player.global_position.x - t.node.position.x)
		var target_speed: float = t.top * float(settings.traffic) * (0.78 if weather=="rain" else 1.0)
		if ahead > 0.0 and ahead < 11.0 and lane_gap < 2.6: target_speed = max(0.0, t.top * (ahead / 11.0) - 2.0)
		# yield at crosswalks when hero crosses on foot
		if not in_car and abs(fmod(abs(t.node.position.z)+15.0,30.0)-15.0) < 7.0 and ahead > 0.0 and ahead < 8.0 and lane_gap < 5.5:
			target_speed = 0.0
		var braking: bool = target_speed < t.cur - 0.4
		t.cur = move_toward(t.cur, target_speed, delta * (9.0 if braking else 4.5))  # weight: brake hard, accelerate soft
		var bm: StandardMaterial3D = t.brake.mesh.material
		bm.emission_energy_multiplier = 3.2 if braking else 0.35  # brake lights tell the story
		t.node.position.z += t.dir * t.cur * delta
		var tmodel: Node3D = t.node.get_meta("model")
		if tmodel: tmodel.position.y = float(tmodel.get_meta("base_y",0.0)) + sin(Time.get_ticks_msec()*0.018 + t.node.position.z)*0.01*minf(1.0,t.cur/10.0)
		if abs(t.node.position.z) > 105: t.node.position.z = -105.0 * t.dir
		# Police: chase at wanted>=2, bust meter fills when close & slow; escape by distance/rep
	if wanted >= 2:
		var to_p: Vector3 = (car.global_position if in_car else player.global_position) - police.global_position
		police.rotation.y = atan2(to_p.x, to_p.z)
		police.velocity = to_p.normalized() * (11.5 + heat*0.045 + float(settings.difficulty)*1.2); police.velocity.y = -2.0 if police.is_on_floor() else -12.0; police.move_and_slide()
		if to_p.length() < 6.0 and (not in_car or abs(car_speed) < 4.0):
			bust_meter += delta
			if bust_meter > 3.0:
				cash = maxi(0, cash - 500); wanted = 1; bust_meter = 0.0
				dialogue.text = "Busted on framed charges: K500 bail. Movement pays it, trust holds."
		else: bust_meter = maxf(0.0, bust_meter - delta)
	# anti-clipping/fallthrough guards + dynamic traffic spawn near player view
	if player.global_position.y < -5.0: player.global_position = Vector3(2,0.4,24); player_vy = 0.0
	if car.global_position.y < -0.02: car.global_position.y = 0.05; car_vy = 0.0  # anti-clip lift to road top
	if car.global_position.y > 3.0: car.global_position.y = 0.05; car.velocity = Vector3.ZERO; car_speed = 0.0; car_vy = 0.0  # anti-launch cap
	# world bounds: Matero/CBD slice edge is a soft wall, not driving on air
	for body in [player, car]:
		body.global_position.x = clampf(body.global_position.x, -world_bound, world_bound)
		body.global_position.z = clampf(body.global_position.z, -world_bound, world_bound)
	if heat >= 85.0 and wanted < 3: wanted = 3
	elif heat >= 60.0 and wanted < 2: wanted = 2
	for t in traffic:
		if abs(t.node.position.z) > 105:
			t.node.position.z = player.global_position.z - 95.0 * t.dir  # respawn proximity, density over scale
	# object-pooled clutter: reuse crates near market instead of spawning new
	if frames % 600 == 0 and clutter_pool.size() < 8:
		var crate := RigidBody3D.new(); crate.mass = 5.0; crate.position = Vector3(-14+clutter_pool.size()*3.5, 2.5, -15.5)
		var ccs := CollisionShape3D.new(); var cbs := BoxShape3D.new(); cbs.size = Vector3(0.8,0.8,0.8); ccs.shape = cbs; crate.add_child(ccs)
		var cmi := MeshInstance3D.new(); var cbm := BoxMesh.new(); cbm.size = Vector3(0.8,0.8,0.8); cbm.material = mat(Color(0.5,0.38,0.24)); cmi.mesh = cbm; crate.add_child(cmi)
		add_child(crate); clutter_pool.append(crate)
	if checkpoint: checkpoint.rotation.y += delta * 1.5
	# mission check
	if mission_idx < missions.size():
		var target: Vector3 = missions[mission_idx].pos
		var here := car.global_position if in_car else player.global_position
		if Vector2(here.x,here.z).distance_to(Vector2(target.x,target.z)) < 3.4:
			cash += int(missions[mission_idx].pay)
			var charisma_mul := 1.0 + (_char_stat("charisma") - 3) * 0.1  # Charisma stat
			reputation += int(round(int(missions[mission_idx].get("rep", 5)) * charisma_mul))
			followers += int(round(int(missions[mission_idx].get("fol", 2)) * charisma_mul))
			wanted = clampi(wanted + int(missions[mission_idx].get("wanted", 0)), 0, 5)
			xp += 40 + int(missions[mission_idx].pay) / 20
			if xp >= level * 120: level += 1; dialogue.text = "LEVEL %d — driving/charisma up. " % level
			if missions[mission_idx].get("target", false):
				targets_exposed = mini(revenge_targets.size(), targets_exposed + 1)
				dialogue.text += "REVENGE: %s exposed — pays in court, assets seized for the people. %d/%d. " % [revenge_targets[targets_exposed-1], targets_exposed, revenge_targets.size()]
			dialogue.text += "Movement: %d followers, rep %d. Syndicate offers hush money — press 1 EXPOSE / 2 TAKE K800." % [followers, reputation]
			choice_pending = true
			Input.start_joy_vibration(0, 0.6, 0.9, 0.35)
			mission_idx += 1
			if mission_idx == 8:
				dialogue.text += " CHAPTERS 1-5 COMPLETE — Daylight ending: %d targets exposed, %d followers. Election Day 2070 (Ch6-10) continues in free-roam jobs; your save carries forward." % [targets_exposed, followers]
			_next_checkpoint(); _save_game("auto"); _sfx("mission_complete")
	# camera follow
	var focus := car.global_position if in_car else player.global_position
	var dist := 13.0 if in_car else 8.0
	var offset := Vector3(sin(cam_yaw)*cos(cam_pitch), sin(cam_pitch), cos(cam_yaw)*cos(cam_pitch)) * dist
	camera.global_position = camera.global_position.lerp(focus + offset + Vector3(0,1.6,0), 0.12) if frames > 2 else focus + offset + Vector3(0,1.6,0)
	camera.look_at(focus + Vector3(0,1.7,0), Vector3.UP)
	var clock_h := int(day_t * 24.0); var clock_m := int(fmod(day_t*24.0,1.0)*60.0)
	hud.text = "LUSAKA 2070 Ch%d K%d %02d:%02d ★%d Heat %.0f Fol %d Rep %d Lv%d %s%s" % [mini(10, mission_idx/2+1), cash, clock_h, clock_m, wanted, heat, followers, reputation, level, weather, (" · %d km/h · Car %d%%" % [int(abs(car_speed)*3.6), int(car_health)]) if in_car else ""]
	if minimap_panel and settings.hud:
		minimap_panel.visible = true
		var mm := func(wp: Vector3) -> Vector2:
			return Vector2(1086+89+clampf(wp.x,-105,105)/105.0*82.0, 16+89+clampf(wp.z,-105,105)/105.0*82.0)
		var hero_wp := car.global_position if in_car else player.global_position
		minimap_dots[0].position = mm.call(hero_wp); minimap_dots[0].color = Color(1,0.85,0.2); minimap_dots[0].visible = true
		if mission_idx < missions.size():
			minimap_dots[1].position = mm.call(missions[mission_idx].pos); minimap_dots[1].color = Color(0.2,1,0.5); minimap_dots[1].visible = true
		for i in range(traffic.size()):
			minimap_dots[2+i].position = mm.call(traffic[i].node.position)
			minimap_dots[2+i].color = Color(0.75,0.8,0.9); minimap_dots[2+i].visible = true
		minimap_dots[10].position = mm.call(police.global_position)
		minimap_dots[10].color = Color(0.3,0.4,1) if wanted>=2 else Color(0.3,0.3,0.4); minimap_dots[10].visible = wanted>=2
		for i in range(11,14): minimap_dots[i].visible = false
	elif minimap_panel:
		minimap_panel.visible = false
		for d in minimap_dots: d.visible = false
	if mission_idx < missions.size():
		var m: Dictionary = missions[mission_idx]
		var d := int((car.global_position if in_car else player.global_position).distance_to(m.pos))
		mission_label.text = "Mission: %s  (%dm, K%d)" % [m.name, d, int(m.pay)]
	if shot and frames == 45:
		loading.visible = false
		if "--screenshot-menu" in OS.get_cmdline_user_args(): menu.visible = true; _refresh_menu()
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png(OS.get_user_data_dir() + "/screenshot.png")
		print("SCREENSHOT_SAVED ", OS.get_user_data_dir() + "/screenshot.png")
		get_tree().quit()
	if demo and frames <= 360 and frames % 2 == 0:
		await RenderingServer.frame_post_draw
		var img2 := get_viewport().get_texture().get_image()
		img2.save_png(OS.get_user_data_dir() + "/frame_%04d.png" % frames)
	if demo:
		if frames == 200: day_t = 0.92; weather = "rain"  # showcase night + rain + headlights
		if frames == 320: weather = "clear"
	if stress_test and frames == 30:
		for i in range(12):
			var rb := RigidBody3D.new(); rb.mass = 8.0; rb.position = Vector3(4+(i%3)*0.85, 1.0+i*0.85, 10)
			var scs := CollisionShape3D.new(); var sbs := BoxShape3D.new(); sbs.size = Vector3(0.8,0.8,0.8); scs.shape = sbs; rb.add_child(scs)
			var smi := MeshInstance3D.new(); var sbm := BoxMesh.new(); sbm.size = Vector3(0.8,0.8,0.8); sbm.material = mat(Color(0.6,0.45,0.3)); smi.mesh = sbm; rb.add_child(smi); add_child(rb)
		car_speed = 24.0; in_car = true; player.visible = false
	if stress_test and frames == 240:
		var finite := is_finite(car.global_position.x) and car.global_position.y > -1.0
		print("STRESS_TEST ", "PASS" if finite else "FAIL", " car=", car.global_position, " speed=", car_speed, " health=", car_health)
		get_tree().quit()
	if physics_test and frames == 30:
		# save/settings roundtrip: mutate -> save -> scramble -> load -> assert -> restore + delete test save
		cash = 1234; paint_idx = 3; _apply_paint(); _apply_character(3, false)
		evidence[0].taken = true; evidence[0].node.visible = false; evidence_found = 1
		weather = "rain"; car.global_position = Vector3(5,0.05,5); car_heading = 1.2
		settings.volume = 0.33; settings.sensitivity = 1.7; settings.traffic = 0.6; _save_settings()
		_save_game("auto")
		cash = 0; paint_idx = 0; _apply_paint(); _apply_character(0, false)
		evidence[0].taken = false; evidence[0].node.visible = true; evidence_found = 0
		weather = "clear"; car.global_position = Vector3(-2,0.05,18); car_heading = 0.0
		settings.volume = 0.8; settings.sensitivity = 1.0; settings.traffic = 1.0
		_load_game(); _load_settings()
		test_save_ok = cash == 1234 and paint_idx == 3 and char_idx == 3 and evidence[0].taken \
			and evidence_found == 1 and weather == "rain" and abs(car_heading - 1.2) < 0.01 \
			and car.global_position.distance_to(Vector3(5,0.05,5)) < 0.1 \
			and abs(float(settings.volume) - 0.33) < 0.01 and abs(float(settings.sensitivity) - 1.7) < 0.05 \
			and abs((slider_rows[2] as HSlider).value - 33.0) < 1.5
		print("SAVE_TEST ", "PASS" if test_save_ok else "FAIL", " cash=", cash, " paint=", paint_idx, " char=", char_idx, " evidence=", evidence_found)
		cash = 0; paint_idx = 0; _apply_paint(); _apply_character(0, false)
		evidence[0].taken = false; evidence[0].node.visible = true; evidence_found = 0
		weather = "clear"; car.global_position = Vector3(-2,0.05,18); car.rotation.y = 0.0; car_heading = 0.0
		settings.volume = 0.8; settings.sensitivity = 1.0; settings.traffic = 1.0; _save_settings(); _sync_settings_ui()
		DirAccess.remove_absolute(OS.get_user_data_dir() + "/lusaka2070_test_save.cfg")  # never delete player save in tests
	if physics_test and frames == 20:
		jump_buffer_t = 0.15  # scripted jump: prove a real arc, not a 1-frame hop
	if physics_test and frames == 150:
		var ok := true; var msgs := []
		for t in traffic + [{"node": car}, {"node": police}]:
			var m: Node3D = t.node.get_meta("model")
			var a := _model_aabb(m, m.global_transform)
			msgs.append("min_y=%.3f" % a.position.y)
			if a.position.y < 0.0 or a.position.y > 0.12: ok = false
		var cmodel: Node3D = car.get_meta("model")
		var drift: float = absf(cmodel.position.y - float(cmodel.get_meta("base_y",0.0)))
		if drift > 0.03: ok = false
		if test_max_jump_y < 0.7: ok = false
		if not player.is_on_floor(): ok = false
		if abs(player.global_position.y - 0.05) > 0.06: ok = false
		if abs(car.global_position.y - 0.05) > 0.06: ok = false
		if mint_faces.size() != 12: ok = false
		if static_colliders < 150: ok = false
		if not test_save_ok: ok = false
		print("PHYSICS_TEST ", "PASS" if ok else "FAIL", " ", " | ".join(msgs),
			" car_y=%.3f player_y=%.3f jump_max_y=%.3f susp_drift=%.4f colliders=%d mint_faces=%d" % [
			car.global_position.y, player.global_position.y, test_max_jump_y, drift, static_colliders, mint_faces.size()])
		get_tree().quit()
	if demo and frames > 370:
		print("DEMO_DONE cash=", cash)
		get_tree().quit()


# ---------- scripted 10-minute playthrough (real gameplay, autopilot inputs) ----------
func _pt_once(key:String) -> bool:
	if pt_flags.has(key): return false
	pt_flags[key] = true; return true

func _pt_drive(delta: float) -> void:
	if not pt_driving:
		car_speed = move_toward(car_speed, 0.0, delta*18.0); return
	var to: Vector3 = pt_drive_target - car.global_position
	var dist := Vector2(to.x, to.z).length()
	var desired := atan2(to.x, to.z)
	var diff := wrapf(desired - car_heading, -PI, PI)
	car_heading += clampf(diff, -2.4*delta, 2.4*delta) * clampf(abs(car_speed)/6.0, 0.45, 1.0)
	var target_speed := clampf(dist * 0.55, 2.8, 16.0)
	if dist < 20.0: target_speed = minf(target_speed, 6.5)
	if dist < 10.0: target_speed = minf(target_speed, 3.8)
	if abs(diff) > 0.7: target_speed = minf(target_speed, 3.5)
	if abs(diff) > 1.6: target_speed = 2.5
	# stuck recovery: reverse out, then re-aim (honest driving, no teleport)
	if car.global_position.distance_to(pt_last_pos) < 0.4 and dist > 6.0:
		pt_stuck_t += delta
	else:
		pt_stuck_t = 0.0
	pt_last_pos = car.global_position
	if pt_stuck_t > 2.5 and pt_stuck_t < 4.5:
		car_speed = move_toward(car_speed, -7.0, delta*16.0); car_heading += delta*0.9; return
	if pt_stuck_t >= 4.5: pt_stuck_t = 0.0
	car_speed = move_toward(car_speed, target_speed, delta*10.0)
	cam_yaw = lerpf(cam_yaw, car_heading + PI, 0.03)

func _pt_nearest_road(v:float) -> float:
	var best := 0.0; var bd := 9999.0
	for r in [-60.0,-30.0,0.0,30.0,60.0]:
		if abs(v-r) < bd: bd = abs(v-r); best = r
	return best

func _pt_goto_mission() -> void:
	if mission_idx < missions.size():
		var target: Vector3 = missions[mission_idx].pos
		var rx := _pt_nearest_road(car.global_position.x)
		var rz := _pt_nearest_road(target.z)
		pt_route = [Vector3(rx,0,car.global_position.z), Vector3(rx,0,rz), Vector3(target.x,0,rz), target]
		pt_drive_target = pt_route[0]; pt_driving = true
		pt_best_dist = 9999.0; pt_no_progress = 0.0

func _pt_update(delta: float) -> void:
	pt_t += delta
	var t := pt_t
	if pt_quit > 0.0 and t >= pt_quit:
		print("PT_QUIT_EARLY t=%.1f wall_ms=%d mission=%d" % [t, Time.get_ticks_msec(), mission_idx]); get_tree().quit(); return
	if int(t) % 30 == 0 and _pt_once("log%d" % int(t)):
		print("PT t=%.0f fps=%.1f mission=%d cash=%d wanted=%d day=%.2f weather=%s pos=%s" % [t, Engine.get_frames_per_second(), mission_idx, cash, wanted, day_t, weather, str(car.global_position if in_car else player.global_position)])
	# 0-6 loading (handled above) · 6-20 character select cycle
	if t >= 6.0 and t < 20.0 and char_select.visible:
		if t < 18.2:
			var idx := mini(4, int((t - 6.0) / 2.4))
			if idx != char_idx: _highlight_character(idx)
		if t >= 18.2 and _pt_once("char_back"): _highlight_character(0)
		if t >= 19.4 and _pt_once("char_confirm"): _confirm_character()
		return
	if t < 20.0: return
	# 20-50 menu tour: every page, settings sliders move
	if t < 50.0:
		if _pt_once("menu_open"):
			menu.visible = true; get_tree().paused = true
		var pages := ["MAIN","STORY","MAP","MISSIONS","CHARACTER","INVENTORY","BUSINESSES","SETTINGS","SAVE / LOAD","CREDITS"]
		var pi := mini(9, int((t - 20.0) / 3.0))
		if menu_page != pages[pi]:
			menu_page = pages[pi]; _refresh_menu(); _sfx("ui_click")
		if menu_page == "SETTINGS":
			var ph := fmod(t, 3.0)
			_apply_setting(1, 0.5 + 0.4*sin(ph*2.1))   # volume
			_apply_setting(2, 0.5 + 0.3*sin(ph*1.7))   # sensitivity
			_apply_setting(5, 0.5 + 0.4*cos(ph*1.3))   # traffic
			if _pt_once("settle_settings"):
				_apply_setting(0, 0.5); _apply_setting(1, 0.8); _apply_setting(2, 0.5); _apply_setting(5, 0.5)
		if t >= 49.6 and _pt_once("menu_close"):
			menu.visible = false; get_tree().paused = false
			dialogue.text = "Settings saved. Pa Lusaka 2070 — let's play."
		return
	# 50-75 on foot: run, camera sweep, talk, phone, radio
	if t < 75.0:
		if t < 58.0: pt_input_dir = Vector3(0,0,-1); cam_yaw = lerpf(cam_yaw, 0.0, 0.02)
		elif t < 64.0: pt_input_dir = Vector3(-0.7,0,-0.7); cam_yaw += delta*0.25
		elif t < 68.0: pt_input_dir = Vector3.ZERO; cam_yaw += delta*0.5
		else: pt_input_dir = Vector3(0.4,0,0.9)
		if t >= 64.2 and _pt_once("talk"):
			dialogue.text = "Grace (offline): Chileshe, the clinic queue is still long. Mr Phiri deserved better — expose them."
		if t >= 68.2 and _pt_once("phone"):
			dialogue.text = "Phone — Naledi: evidence safe. Targets exposed %d/%d. Weather %s." % [targets_exposed, revenge_targets.size(), weather]
		if t >= 71.0 and _pt_once("radio"):
			dialogue.text = "Radio Lusaka: traffic + truth headlines. Vale denies everything — again."
			if audio_players.has("radio_music"): audio_players.radio_music.play()
		if t >= 74.0 and _pt_once("to_car"):
			player.global_position = car.global_position + Vector3(2.0,0.3,0); pt_input_dir = Vector3.ZERO
		return
	# 75-80 enter car
	if t < 80.0:
		if _pt_once("enter_car"):
			in_car = true; player.visible = false; pt_last_pos = car.global_position
			dialogue.text = "In the car. WASD drive, Space brake, E exit. Mission 1: Grace clinic."
			_pt_goto_mission()
		return
	# 80-505 missions by autopilot driving; choices/business/cosmetics/save as they unlock
	if t < 505.0:
		if choice_pending and _pt_once("choice%d" % mission_idx):
			choice_pending = false; reputation += 15; followers += 25; wanted = clampi(wanted+1,0,5)
			dialogue.text = "CHOICE: EXPOSED the bribe. Movement surges; syndicate frames you (+wanted)."
		if cash >= 1000 and businesses.is_empty() and _pt_once("buy_biz"):
			cash -= 1000; businesses.append({"name":"Market stall","income":12})
			dialogue.text = "Bought: Market stall (K1000, +K12/min, honest wages). Buy back the streets."
		if cash >= 900 and paint_idx == 0 and t > 300.0 and _pt_once("cosmetic"):
			cash -= 300; paint_idx = (paint_idx + 1) % paint_colors.size(); _apply_paint()
			dialogue.text = "Paint fitted: %s (K300). No loot boxes, no pay-to-win." % paint_names[paint_idx]
		if t >= 240.0 and _pt_once("save"): _save_game("manual"); dialogue.text = "Saved — checkpoint written (F5)."
		if t >= 360.0 and _pt_once("hud_off"):
			settings.hud = false; hud.visible = false; mission_label.visible = false
		if t >= 375.0 and _pt_once("hud_on"):
			settings.hud = true; hud.visible = true; mission_label.visible = true
		# advance road-grid route; retarget whenever a mission completes
		if pt_route.size() > 1 and Vector2(car.global_position.x,car.global_position.z).distance_to(Vector2(pt_drive_target.x,pt_drive_target.z)) < 4.5:
			pt_route.pop_front(); pt_drive_target = pt_route[0]
		var final_dist := 9999.0
		if mission_idx < missions.size():
			var mp: Vector3 = missions[mission_idx].pos
			final_dist = Vector2(car.global_position.x,car.global_position.z).distance_to(Vector2(mp.x,mp.z))
		if final_dist < pt_best_dist - 1.0:
			pt_best_dist = final_dist; pt_no_progress = 0.0
		else:
			pt_no_progress += delta
		if pt_no_progress > 12.0 and final_dist > 5.0:
			# anti-stuck vehicle reset to nearest intersection (standard open-world feature)
			car.global_position = Vector3(_pt_nearest_road(car.global_position.x), 0.05, _pt_nearest_road(car.global_position.z))
			car_speed = 0.0; pt_no_progress = 0.0; pt_best_dist = 9999.0
			dialogue.text = "Vehicle reset to the road (anti-stuck). Revenge continues."
			_pt_goto_mission()
		if mission_idx < missions.size() and pt_route.is_empty():
			_pt_goto_mission()
		if mission_idx >= missions.size():
			pt_drive_target = Vector3(0,0,-60) if int(t/40.0) % 2 == 0 else Vector3(0,0,60); pt_driving = true
		return
	# 505-560 night finale: force dusk->night, final drive, recap menus, credits
	if _pt_once("finale"):
		day_t = 0.86; weather = "clear"
		dialogue.text = "Night pa Lusaka 2070. Headlights on. The corrupt sleep badly now."
		pt_drive_target = Vector3(0,0,60); pt_driving = true
	if t >= 530.0 and t < 548.0:
		if _pt_once("recap_open"): menu.visible = true; get_tree().paused = true; pt_driving = false
		var rpages := ["CHARACTER","MISSIONS","STORY","BUSINESSES","SETTINGS","CREDITS"]
		var rpi := mini(5, int((t - 530.0) / 3.0))
		if menu_page != rpages[rpi]: menu_page = rpages[rpi]; _refresh_menu(); _sfx("ui_click")
	if t >= 548.0 and _pt_once("recap_close"):
		menu.visible = false; get_tree().paused = false
		dialogue.text = "LUSAKA 2070 — 10-minute playthrough complete. Targets exposed %d/%d · K%d · %d followers. Every corrupt name pays." % [targets_exposed, revenge_targets.size(), cash, followers]
		pt_drive_target = Vector3(0,0,-60); pt_driving = true
	if t >= 559.0 and _pt_once("pt_done"):
		print("PLAYTHROUGH_DONE t=%.1f mission=%d cash=%d followers=%d targets=%d wanted=%d" % [t, mission_idx, cash, followers, targets_exposed, wanted])
		get_tree().quit()


func _pt_cap_lod(n:Node) -> void:
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		if g.visibility_range_end > 65.0:
			g.visibility_range_end = 65.0
			g.visibility_range_end_margin = 8.0
			g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for c in n.get_children(): _pt_cap_lod(c)

func _pt_world_visible(v:bool) -> void:
	# opaque menu/loading/select screens: skip 3D draw on software renderer
	for c in get_children():
		if c is Node3D and c != camera: (c as Node3D).visible = v


func _process(_delta: float) -> void:
	if playthrough and pt_frames_dir != "" and not pt_capturing:
		pt_capturing = true
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_jpg(pt_frames_dir + "/frame_%05d.jpg" % pt_frame_idx, 0.68)
		pt_frame_idx += 1
		pt_capturing = false
