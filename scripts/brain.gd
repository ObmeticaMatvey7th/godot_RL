class_name Brain
extends RefCounted
## Самообучение противников. У каждого вида врагов своя таблица ценности тактик (Q-обучение):
## враг смотрит на обстановку, выбирает тактику, получает награду за урон герою и штраф за полученный урон.
## Отдельно копится модель привычек игрока: на какой доле замаха он уклоняется. Опыт сохраняется между походами.
const FILE := "user://brain.json"
const ACT := ["press","bait","flank","wait","retreat","late","combo"]
const NAMES := {"press":"натиск","bait":"обманный замах","flank":"заход со спины","wait":"ловля ошибки","retreat":"отход","late":"задержка удара","combo":"серия ударов"}
const NS := 60 # дистанция 3 × действие героя 5 × своё здоровье 2 × союзники 2
const NA := 7
const ALPHA := 0.16
const GAMMA := 0.55
const PRI := [0.10, 0.0, 0.05, 0.03, -0.06, 0.02, 0.06] # исходный нрав
static var q := {} # вид -> PackedFloat32Array(NS * NA)
static var n := {} # вид -> сколько решений принято
static var dodge := {"m": 0.0, "v": 0.04, "n": 0} # через сколько секунд после начала замаха герой уклоняется
static var boss := {} # "владыка:комбинация" -> [доля попаданий, показов]
static var on := true
static var dirty := false
static func table(k: String) -> PackedFloat32Array:
	if not q.has(k):
		var t := PackedFloat32Array(); t.resize(NS * NA); 
		for s in NS: for a in NA: t[s * NA + a] = PRI[a]
		q[k] = t; n[k] = 0
	return q[k]
## Обстановка -> номер состояния
static func sense(e: Foe, tg: Actor, dist: float, rg: float) -> int:
	var d := 0 if dist < rg else (1 if dist < rg + 3.0 else 2); var p := 0; var pl = G.pl
	if tg == pl: p = 1 if pl.state in ["attack","skill"] else (2 if pl.state in ["dodge","parry"] or pl.since_dodge < 0.6 else (3 if pl.stam < pl.max_stam * 0.25 else (4 if pl.state == "hit" else 0)))
	var al := 0
	for o in G.w.enemies: if o != e and o is Foe and o.aggro and o.position.distance_squared_to(e.position) < 36.0: al = 1; break
	return ((d * 5 + p) * 2 + (0 if e.hp > e.max_hp * 0.45 else 1)) * 2 + al
static func pick(k: String, s: int) -> int:
	if not on: return [0, 0, 0, 2, 6].pick_random()
	var t := table(k); var eps := maxf(0.10, 0.34 - float(n[k]) * 0.0012)
	if randf() < eps: return randi() % NA
	var b := 0; for a in NA: if t[s * NA + a] + randf() * 0.02 > t[s * NA + b]: b = a
	return b
static func learn(k: String, s: int, a: int, r: float, s2: int) -> void:
	if not on: return
	var t := table(k); var mx := 0.0
	if s2 >= 0: mx = -1e9; for i in NA: mx = maxf(mx, t[s2 * NA + i])
	var i := s * NA + a; t[i] += ALPHA * (clampf(r, -2.0, 2.0) + GAMMA * mx - t[i]); q[k] = t; n[k] += 1; dirty = true
## Игрок уклонился через sec секунд после начала замаха
static func saw_dodge(sec: float) -> void:
	if not on: return
	var c := clampf(1.0 / (float(dodge.n) + 1.0), 0.06, 1.0); var d := sec - float(dodge.m); dodge.m += d * c; dodge.v = lerpf(float(dodge.v), d * d, c); dodge.n = int(dodge.n) + 1; dirty = true
## Насколько растянуть замах, чтобы удар пришёлся на конец уклонения
static func late_wind(base: float) -> float:
	if int(dodge.n) < 4: return base * randf_range(1.15, 1.45)
	return clampf(float(dodge.m) + 0.46 + randf_range(-0.04, 0.07), base * 0.85, base * 1.85)
static func boss_score(bi: int, c: int) -> float: return float(boss.get("%d:%d" % [bi, c], [0.5, 0])[0]) if on else 0.5
static func boss_result(bi: int, c: int, hit: bool) -> void:
	if not on: return
	var k := "%d:%d" % [bi, c]; var o: Array = boss.get(k, [0.5, 0]); boss[k] = [lerpf(float(o[0]), 1.0 if hit else 0.0, 0.25), int(o[1]) + 1]; dirty = true
static func total() -> int:
	var s := 0
	for k in n: s += int(n[k])
	return s
## Тактика, ценность которой выросла сильнее всего
static func favorite(k: String) -> String:
	var t := table(k); var bb := -1; var bg := 0.05
	for a in NA:
		var g := 0.0
		for s in NS: g += t[s * NA + a] - PRI[a]
		if g > bg: bg = g; bb = a
	return NAMES[ACT[bb]] if bb >= 0 else "ещё не определилась"
static func save() -> void:
	if not dirty or G.testing: return
	var o := {}; for k in q: o[k] = Array(q[k])
	var f := FileAccess.open(FILE, FileAccess.WRITE); if f == null: return
	f.store_string(JSON.stringify({"v":1, "q":o, "n":n, "dodge":dodge, "boss":boss, "on":on})); f.close(); dirty = false
static func restore() -> void:
	if G.testing or not FileAccess.file_exists(FILE): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)); if not d is Dictionary: return
	for k in d.get("q", {}): var a := PackedFloat32Array(d.q[k]); if a.size() == NS * NA: q[k] = a; n[k] = int(d.n.get(k, 0))
	dodge = d.get("dodge", dodge); boss = d.get("boss", {}); on = d.get("on", true)
static func reset() -> void: q = {}; n = {}; dodge = {"m": 0.0, "v": 0.04, "n": 0}; boss = {}; dirty = true; save()
