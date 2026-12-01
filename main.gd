extends Control
# Godot 4.x. Attach to the root Control node (Full Rect). Needs res://questions.json
# Controls: arrow keys / WASD to move, E to interact.
# All graphics are drawn in code, so no image files are needed.

const WALK_RECT := Rect2(40, 200, 1072, 380)
const PLAYER_SIZE := Vector2(40, 60)
const ITEM_SIZE := Vector2(90, 90)
const DOOR_RECT := Rect2(1062, 190, 70, 150)
const DPAD_CENTER := Vector2(130, 490)
const ACT_CENTER := Vector2(1030, 490)
const ALWAYS_SHOW_TOUCH_CONTROLS := false   # set true to preview the touch controls on a computer
const ALLOW_ONE_TYPO := true   # accept one typing mistake in answers of 8+ letters
const SPEED := 270.0
const REACH := 100.0
const SLOTS := [
	Vector2(60, 110), Vector2(270, 110), Vector2(480, 110), Vector2(690, 110), Vector2(900, 110),
	Vector2(130, 270), Vector2(360, 270), Vector2(590, 270), Vector2(820, 270),
	Vector2(230, 410), Vector2(430, 410), Vector2(630, 410), Vector2(830, 410),
]

# ---------- Drawing classes ----------

class Drawable extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _r(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(x, y, w, h), col)

class Backdrop extends Drawable:
	var base := Color("#2b3a55")

	func _draw() -> void:
		var W := 1152.0
		var cyan := Color("#4dd0e1")
		# Back wall
		var wt := base.darkened(0.75)
		var wb := base.darkened(0.4)
		draw_polygon(PackedVector2Array([Vector2(0, 60), Vector2(W, 60), Vector2(W, 262), Vector2(0, 262)]), PackedColorArray([wt, wt, wb, wb]))
		for i in 13:
			draw_line(Vector2(i * 96.0, 62), Vector2(i * 96.0, 258), Color(1, 1, 1, 0.05), 2.0)
		# Space windows
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for wx in [150.0, 530.0, 890.0]:
			draw_rect(Rect2(wx, 96, 170, 96), Color("#040814"))
			for s in 14:
				draw_circle(Vector2(wx + rng.randf_range(6, 164), 96 + rng.randf_range(6, 90)), rng.randf_range(0.7, 1.6), Color(1, 1, 1, rng.randf_range(0.4, 0.9)))
			draw_rect(Rect2(wx, 96, 170, 96), Color(cyan, 0.8), false, 3.0)
			draw_line(Vector2(wx + 85, 96), Vector2(wx + 85, 192), Color(cyan, 0.5), 2.0)
		draw_circle(Vector2(640, 150), 24, Color("#3a6ea5"))
		draw_circle(Vector2(633, 143), 19, Color("#5b9bd5", 0.6))
		# Ceiling light strip
		draw_rect(Rect2(0, 60, W, 8), Color(cyan, 0.7))
		draw_rect(Rect2(0, 68, W, 22), Color(cyan, 0.08))
		# Floor with perspective grid
		var ft := base.darkened(0.55)
		var fb := base.darkened(0.85)
		draw_polygon(PackedVector2Array([Vector2(0, 262), Vector2(W, 262), Vector2(W, 648), Vector2(0, 648)]), PackedColorArray([ft, ft, fb, fb]))
		draw_rect(Rect2(0, 256, W, 8), Color(cyan, 0.35))
		var gc := Color(cyan, 0.16)
		for k in 9:
			var gy := 262.0 + 386.0 * pow(k / 8.0, 1.8)
			draw_line(Vector2(0, gy), Vector2(W, gy), gc, 1.5)
		for i in range(-9, 10):
			draw_line(Vector2(576 + i * 50.0, 262), Vector2(576 + i * 150.0, 648), gc, 1.5)
		# HUD bars
		draw_rect(Rect2(0, 0, W, 60), Color("#050a14"))
		draw_rect(Rect2(0, 58, W, 3), Color(cyan, 0.7))
		draw_rect(Rect2(0, 590, W, 58), Color("#050a14"))
		draw_rect(Rect2(0, 590, W, 2), Color(cyan, 0.7))

class Hero extends Drawable:
	var t := 0.0
	var moving := false
	var facing := 1.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var bob: float = absf(sin(t * 12.0)) * 3.0 if moving else sin(t * 2.0)
		var step: float = sin(t * 12.0) * 4.0 if moving else 0.0
		_ellipse(Vector2(20, 57), 16, 4, Color(0, 0, 0, 0.35))
		_r(11 - step * 0.5, 42, 7, 14, Color("#cfd8dc"))
		_r(22 + step * 0.5, 42, 7, 14, Color("#cfd8dc"))
		_r(10 - step * 0.5, 54, 9, 4, Color("#37474f"))
		_r(21 + step * 0.5, 54, 9, 4, Color("#37474f"))
		var bx := 2.0 if facing > 0.0 else 32.0
		_r(bx, 24 - bob, 6, 16, Color("#90a4ae"))
		_r(8, 22 - bob, 24, 22, Color("#eceff1"))
		_r(8, 33 - bob, 24, 4, Color("#4dd0e1"))
		draw_circle(Vector2(20, 14 - bob), 12, Color("#eceff1"))
		var vx := 20.0 + facing * 3.0 - 7.0
		_r(vx, 8 - bob, 14, 9, Color("#00bcd4"))
		_r(vx + 2, 9 - bob, 5, 2, Color(1, 1, 1, 0.7))

class Hearts extends Drawable:
	var lives := 5
	var max_lives := 5

	func set_lives(n: int, m: int) -> void:
		lives = n
		max_lives = m
		queue_redraw()

	func _draw() -> void:
		for i in max_lives:
			var col := Color("#ff4d6d") if i < lives else Color("#3a2a35")
			_heart(Vector2(i * 36.0, 0), 28.0, col)

	func _heart(p: Vector2, s: float, col: Color) -> void:
		draw_circle(p + Vector2(s * 0.3, s * 0.32), s * 0.3, col)
		draw_circle(p + Vector2(s * 0.7, s * 0.32), s * 0.3, col)
		draw_colored_polygon(PackedVector2Array([p + Vector2(s * 0.02, s * 0.42), p + Vector2(s * 0.98, s * 0.42), p + Vector2(s * 0.5, s * 0.95)]), col)

class TouchPad extends Drawable:
	var center := Vector2(130, 490)
	var act_center := Vector2(1030, 490)
	var dir := Vector2.ZERO
	var act_down := false
	var can_act := false

	func set_state(d: Vector2, a: bool, c: bool) -> void:
		if d != dir or a != act_down or c != can_act:
			dir = d
			act_down = a
			can_act = c
			queue_redraw()

	func _draw() -> void:
		var cyan := Color("#4dd0e1")
		var panel := Color(0.02, 0.08, 0.14, 0.45)
		draw_circle(center, 100, panel)
		draw_arc(center, 100, 0, TAU, 48, Color(cyan, 0.6), 3.0)
		for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var on: bool = (v.x != 0.0 and v.x == dir.x) or (v.y != 0.0 and v.y == dir.y)
			var col := Color(cyan, 0.95 if on else 0.4)
			var c: Vector2 = center + v * 62.0
			var p := Vector2(-v.y, v.x)
			draw_colored_polygon(PackedVector2Array([c + v * 22.0, c - v * 14.0 + p * 20.0, c - v * 14.0 - p * 20.0]), col)
		draw_circle(act_center, 62, panel)
		var ac := Color("#69f0ae") if can_act else cyan
		draw_arc(act_center, 62, 0, TAU, 48, Color(ac, 0.9 if (can_act or act_down) else 0.5), 4.0)
		if act_down:
			draw_circle(act_center, 52, Color(ac, 0.35))
		draw_string(ThemeDB.fallback_font, act_center + Vector2(-40, 6), "INTERACT", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color.WHITE)

class Prop extends Drawable:
	var icon := "box"
	var tint := Color("#4dd0e1")
	var solved := false
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if icon != "door":
			_ellipse(Vector2(w / 2, h - 4), w * 0.42, 6, Color(0, 0, 0, 0.35))
		match icon:
			"cube": _cube()
			"flask": _flask()
			"tank": _tank()
			"pump": _pump()
			"bottle": _bottle()
			"flame": _flame()
			"puddle": _puddle()
			"pot": _pot()
			"box": _box()
			"cylinder": _cylinder()
			"mirror": _mirror()
			"board": _board()
			"monitor": _monitor()
			"server": _server()
			"plant": _plant()
			"atom": _atom()
			"microscope": _microscope()
			"robot": _robot()
			"door": _door()
			_: _r(20, 20, 50, 60, tint)
		# Small blinking dot: this item can be inspected
		if icon != "door" and not solved:
			draw_circle(Vector2(w - 6, 8), 3.0 + sin(t * 4.0) * 1.0, Color("#4dd0e1", 0.75))
		if solved:
			draw_circle(Vector2(w - 10, 12), 10, Color("#2e7d32"))
			draw_polyline(PackedVector2Array([Vector2(w - 15, 12), Vector2(w - 11, 16), Vector2(w - 5, 8)]), Color.WHITE, 2.5)

	func _cube() -> void:
		draw_colored_polygon(PackedVector2Array([Vector2(18, 38), Vector2(34, 24), Vector2(80, 24), Vector2(64, 38)]), tint.lightened(0.3))
		draw_colored_polygon(PackedVector2Array([Vector2(64, 38), Vector2(80, 24), Vector2(80, 68), Vector2(64, 82)]), tint.darkened(0.3))
		_r(18, 38, 46, 44, tint)
		_r(24, 44, 10, 18, Color(1, 1, 1, 0.25))

	func _flask() -> void:
		var glass := PackedVector2Array([Vector2(38, 14), Vector2(52, 14), Vector2(52, 38), Vector2(76, 80), Vector2(14, 80), Vector2(38, 38)])
		draw_colored_polygon(glass, Color(0.7, 0.9, 1.0, 0.2))
		draw_colored_polygon(PackedVector2Array([Vector2(26.6, 58), Vector2(63.4, 58), Vector2(76, 80), Vector2(14, 80)]), tint)
		var outline := glass.duplicate()
		outline.append(glass[0])
		draw_polyline(outline, Color(0.8, 0.95, 1, 0.9), 2.0)
		for i in 3:
			draw_circle(Vector2(36 + i * 9, 76.0 - fmod(t * 14.0 + i * 8.0, 18.0)), 2, Color(1, 1, 1, 0.6))

	func _tank() -> void:
		_r(12, 22, 66, 58, Color(0.55, 0.85, 1, 0.15))
		_r(14, 40, 62, 38, Color(tint, 0.6))
		var pts := PackedVector2Array()
		for i in 13:
			pts.append(Vector2(14 + i * 5.1, 40 + sin(t * 2.0 + i) * 1.5))
		draw_polyline(pts, Color(1, 1, 1, 0.6), 2.0)
		draw_rect(Rect2(12, 22, 66, 58), Color(0.8, 0.95, 1, 0.85), false, 2.0)
		_r(10, 18, 70, 6, Color("#5b6b7f"))
		_r(16, 80, 6, 8, Color("#5b6b7f"))
		_r(68, 80, 6, 8, Color("#5b6b7f"))

	func _pump() -> void:
		_r(18, 72, 54, 10, Color("#37474f"))
		_r(36, 26, 18, 46, Color("#90a4ae"))
		_r(38, 28, 5, 42, Color(1, 1, 1, 0.3))
		var py := 10.0 + sin(t * 3.0) * 4.0
		_r(43, py, 4, 30, Color("#cfd8dc"))
		_r(30, py - 4, 30, 6, Color("#eceff1"))
		draw_circle(Vector2(66, 50), 10, Color("#263238"))
		draw_circle(Vector2(66, 50), 8, Color("#e0f7fa"))
		draw_line(Vector2(66, 50), Vector2(66, 50) + Vector2.from_angle(-1.0 + sin(t * 2.0) * 0.6) * 7.0, Color("#e53935"), 2.0)

	func _bottle() -> void:
		_r(28, 42, 34, 40, Color(tint, 0.85))
		_r(32, 44, 6, 34, Color(1, 1, 1, 0.3))
		_r(40, 28, 10, 14, Color(0.85, 0.95, 1, 0.6))
		_r(37, 18, 16, 10, Color("#ffd54f"))
		for i in 4:
			var mx := 56.0 + fmod(t * 14.0 + i * 7.0, 26.0)
			var my := 24.0 - i * 3.0 + sin(t * 3.0 + i) * 3.0
			draw_circle(Vector2(mx, my), 2.5, Color(tint, 0.5 - (mx - 56.0) / 60.0))

	func _flame() -> void:
		_r(36, 46, 18, 36, tint)
		_r(26, 80, 38, 6, Color("#8d6e63"))
		_r(44, 38, 2, 8, Color("#333333"))
		var f := sin(t * 9.0) * 2.0
		draw_circle(Vector2(45, 32), 20, Color(1, 0.7, 0.2, 0.08))
		draw_colored_polygon(PackedVector2Array([Vector2(45, 16 + f), Vector2(38, 32), Vector2(45, 40), Vector2(52, 32)]), Color("#ff9800"))
		draw_colored_polygon(PackedVector2Array([Vector2(45, 24 + f), Vector2(41, 34), Vector2(45, 40), Vector2(49, 34)]), Color("#ffee58"))

	func _puddle() -> void:
		_ellipse(Vector2(45, 70), 38, 12, Color(tint, 0.75))
		_ellipse(Vector2(40, 67), 20, 5, Color(1, 1, 1, 0.25))
		var rr := fmod(t * 12.0, 26.0)
		draw_arc(Vector2(45, 70), rr, 0, TAU, 32, Color(1, 1, 1, 0.4 * (1.0 - rr / 26.0)), 1.5)

	func _pot() -> void:
		_r(14, 84, 62, 5, Color("#ff7043"))
		_r(16, 48, 58, 36, tint)
		_r(18, 50, 8, 32, Color(1, 1, 1, 0.2))
		_r(12, 44, 66, 6, Color("#b0bec5"))
		_r(4, 54, 12, 5, Color("#455a64"))
		_r(74, 54, 12, 5, Color("#455a64"))
		for i in 3:
			var sy := 40.0 - fmod(t * 18.0 + i * 12.0, 36.0)
			draw_circle(Vector2(30 + i * 15, sy), 4, Color(1, 1, 1, 0.3))

	func _box() -> void:
		_r(10, 28, 70, 54, Color(0.6, 0.9, 1, 0.12))
		for i in 7:
			var sx := 20.0 + i * 8.0 + sin(t * 2.0 + i * 1.7) * 6.0
			var sy := 50.0 + cos(t * 2.3 + i * 2.1) * 14.0
			draw_circle(Vector2(sx, sy), 7, Color(0.85, 0.85, 0.9, 0.28))
		draw_rect(Rect2(10, 28, 70, 54), Color(0.8, 0.95, 1, 0.85), false, 2.0)

	func _cylinder() -> void:
		_r(28, 30, 34, 52, tint)
		_ellipse(Vector2(45, 30), 17, 9, tint.lightened(0.2))
		_r(28, 52, 34, 6, Color(1, 1, 1, 0.85))
		_r(32, 32, 5, 48, Color(1, 1, 1, 0.2))
		_r(41, 12, 8, 12, Color("#b0bec5"))
		_r(36, 10, 18, 4, Color("#cfd8dc"))

	func _mirror() -> void:
		_r(14, 10, 62, 76, Color("#37474f"))
		_r(20, 16, 50, 64, tint)
		_r(20, 16, 50, 32, Color(1, 1, 1, 0.18))
		draw_line(Vector2(36, 18), Vector2(22, 56), Color(1, 1, 1, 0.5), 4.0)
		for i in 6:
			draw_circle(Vector2(30 + (i * 13) % 36, 26 + i * 9 + fmod(t * 3.0 + i, 5.0)), 2.5, Color(1, 1, 1, 0.7))

	func _board() -> void:
		_r(22, 66, 6, 20, Color("#455a64"))
		_r(62, 66, 6, 20, Color("#455a64"))
		_r(6, 12, 78, 56, Color("#0d1b2a"))
		draw_rect(Rect2(6, 12, 78, 56), Color("#4dd0e1"), false, 2.0)
		for i in 5:
			_r(14, 22 + i * 9, 30.0 + (i * 17) % 38, 3, Color(0.8, 0.95, 1, 0.7))

	func _monitor() -> void:
		_r(38, 64, 14, 12, Color("#455a64"))
		_r(24, 76, 42, 6, Color("#455a64"))
		_r(8, 14, 74, 50, Color("#263238"))
		_r(12, 18, 66, 42, Color("#021016"))
		var pts := PackedVector2Array()
		for i in 34:
			pts.append(Vector2(14 + i * 1.8, 39 + sin(t * 3.0 + i * 0.45) * 10.0))
		draw_polyline(pts, Color("#00e5ff"), 2.0)

	func _server() -> void:
		_r(22, 8, 46, 76, Color("#1c2833"))
		draw_rect(Rect2(22, 8, 46, 76), Color("#4dd0e1", 0.6), false, 2.0)
		for i in 5:
			var ry := 14.0 + i * 14.0
			_r(26, ry, 38, 10, Color("#263645"))
			var on := int(t * 2.0 + i * 1.3) % 2 == 0
			draw_circle(Vector2(32, ry + 5), 2.5, Color("#69f0ae") if on else Color("#1b5e20"))
			_r(40, ry + 3, 20, 4, Color(1, 1, 1, 0.15))

	func _plant() -> void:
		var sw := sin(t * 1.5) * 2.0
		for a in [-1.0, -0.4, 0.3, 1.0]:
			var tip := Vector2(45 + a * 26 + sw, 14 + absf(a) * 14)
			draw_colored_polygon(PackedVector2Array([Vector2(40, 62), tip, Vector2(50, 62)]), Color("#2e7d32").lightened(absf(a) * 0.2))
		draw_colored_polygon(PackedVector2Array([Vector2(30, 60), Vector2(60, 60), Vector2(56, 84), Vector2(34, 84)]), Color("#eceff1"))
		_r(28, 58, 34, 5, Color("#4dd0e1"))

	func _atom() -> void:
		_r(32, 78, 26, 6, Color("#455a64"))
		var c := Vector2(45, 44)
		for k in 3:
			var rot := k * PI / 3.0 + t * 0.4
			var pts := PackedVector2Array()
			for i in 33:
				var a := TAU * i / 32.0
				pts.append(c + Vector2(cos(a) * 30.0, sin(a) * 11.0).rotated(rot))
			draw_polyline(pts, Color("#4dd0e1", 0.7), 1.5)
			var ea := t * 2.0 + k * 2.1
			draw_circle(c + Vector2(cos(ea) * 30.0, sin(ea) * 11.0).rotated(rot), 3.5, Color("#ffeb3b"))
		draw_circle(c, 8, Color("#ff7043"))
		draw_circle(c, 5, Color("#ffccbc"))

	func _microscope() -> void:
		_r(20, 76, 50, 8, Color("#37474f"))
		_r(50, 30, 8, 48, Color("#546e7a"))
		draw_colored_polygon(PackedVector2Array([Vector2(24, 16), Vector2(34, 10), Vector2(54, 44), Vector2(44, 50)]), Color("#cfd8dc"))
		draw_circle(Vector2(29, 13), 5, Color("#263238"))
		_r(22, 60, 32, 5, Color("#78909c"))
		_r(38, 50, 6, 10, Color("#90a4ae"))
		draw_circle(Vector2(38, 72), 4.0 + sin(t * 3.0), Color("#fff59d", 0.7))

	func _robot() -> void:
		var bob := sin(t * 3.0) * 1.5
		draw_circle(Vector2(34, 80), 7, Color("#263238"))
		draw_circle(Vector2(56, 80), 7, Color("#263238"))
		_r(16, 44 + bob, 10, 22, Color("#78909c"))
		_r(64, 44 + bob, 10, 22, Color("#78909c"))
		_r(26, 40 + bob, 38, 34, Color("#90a4ae"))
		_r(32, 48 + bob, 26, 10, Color("#263238"))
		draw_circle(Vector2(38, 53 + bob), 2.5, Color("#69f0ae"))
		draw_circle(Vector2(45, 53 + bob), 2.5, Color("#ffeb3b"))
		draw_circle(Vector2(52, 53 + bob), 2.5, Color("#ff5252"))
		_r(30, 16 + bob, 30, 24, Color("#cfd8dc"))
		var glow := 0.6 + 0.4 * sin(t * 4.0)
		draw_circle(Vector2(39, 28 + bob), 4, Color("#00e5ff", glow))
		draw_circle(Vector2(51, 28 + bob), 4, Color("#00e5ff", glow))
		draw_line(Vector2(45, 16 + bob), Vector2(45, 8 + bob), Color("#cfd8dc"), 2.0)
		draw_circle(Vector2(45, 7 + bob), 3, Color("#ff5252"))

	func _door() -> void:
		var w := size.x
		var h := size.y
		_r(0, 0, w, h, Color("#1a2433"))
		_r(6, 6, w / 2 - 6, h - 12, Color("#37474f"))
		_r(w / 2, 6, w / 2 - 6, h - 12, Color("#37474f"))
		_r(w / 2 - 1, 6, 2, h - 12, Color("#0d1117"))
		for i in 4:
			draw_line(Vector2(10, 20 + i * 30), Vector2(w / 2 - 4, 30 + i * 30), Color(1, 0.85, 0.2, 0.35), 3.0)
			draw_line(Vector2(w / 2 + 4, 30 + i * 30), Vector2(w - 10, 20 + i * 30), Color(1, 0.85, 0.2, 0.35), 3.0)
		_r(w / 2 - 10, h / 2 - 14, 20, 28, Color("#0d1117"))
		draw_circle(Vector2(w / 2, h / 2 - 6), 3, Color("#ff5252") if sin(t * 4.0) > 0.0 else Color("#4a1515"))
		for i in 3:
			_r(w / 2 - 6, h / 2 + 2 + i * 5, 12, 3, Color(1, 1, 1, 0.35))
		draw_rect(Rect2(0, 0, w, h), Color("#4dd0e1"), false, 3.0)

# ---------- Game state ----------

var rooms: Array = []
var room_index := 0
var room: Dictionary = {}
var items: Array = []   # each: {node, name, kind, q, solved, desc}
var digits := {}        # item index -> number found
var near_item := -1
var popup_open := false

# Lives, timer and scoring (all adjustable at the top of questions.json)
var max_lives := 5
var lives := 5
var wrong_count := 0
var elapsed := 0.0
var running := false
var par_seconds := 600.0
var heart_points := 200
var time_points := 3
var completion_points := 500
var flash_alpha := 0.0
var hearts: Hearts
var timer_label: Label
var flash_rect: ColorRect
var close_btn: Button
var touch_pad: TouchPad
var touch_ui := false
var touches := {}   # finger index -> {zone, pos}

var world: Control
var hero: Hero
var hud: Label
var prompt: Label
var popup: PanelContainer
var popup_title: Label
var popup_text: Label
var popup_box: VBoxContainer
var popup_feedback: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# Scale the 1152x648 game to fit any screen (e.g. iPads)
	var win := get_window()
	win.content_scale_size = Vector2i(1152, 648)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	touch_ui = ALWAYS_SHOW_TOUCH_CONTROLS or DisplayServer.is_touchscreen_available()
	if OS.has_feature("web") and not touch_ui:
		# iPhones, iPads and Android browsers: detect them so touch controls show from the start
		var mob = JavaScriptBridge.eval("(/iPhone|iPad|iPod|Android/i.test(navigator.userAgent) || navigator.maxTouchPoints > 1)")
		touch_ui = bool(mob)
	var f := FileAccess.open("res://questions.json", FileAccess.READ)
	if f == null:
		_show_error("Could not open res://questions.json.\n\nCheck that the file is named exactly questions.json (all lowercase) and that *.json is listed in Project > Export > Resources > 'Filters to export non-resource files/folders'. Then export again.")
		return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY or not data.has("rooms"):
		_show_error("questions.json was found but could not be read.\n\nThere is probably a typing mistake in it, such as a missing comma or quote mark.")
		return
	rooms = data["rooms"]
	max_lives = int(data.get("lives", 5))
	par_seconds = float(data.get("par_seconds", 600))
	heart_points = int(data.get("heart_points", 200))
	time_points = int(data.get("time_points_per_second", 3))
	completion_points = int(data.get("completion_points", 500))
	world = Control.new()
	world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(world)
	hud = Label.new()
	hud.position = Vector2(40, 5)
	hud.z_index = 1500
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_color", Color("#7fe9ff"))
	add_child(hud)
	hearts = Hearts.new()
	hearts.position = Vector2(560, 16)
	hearts.z_index = 1500
	add_child(hearts)
	timer_label = Label.new()
	timer_label.position = Vector2(880, 5)
	timer_label.size = Vector2(232, 50)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	timer_label.z_index = 1500
	timer_label.add_theme_font_size_override("font_size", 20)
	timer_label.add_theme_color_override("font_color", Color("#7fe9ff"))
	add_child(timer_label)
	prompt = Label.new()
	prompt.position = Vector2(40, 604)
	prompt.z_index = 1500
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.add_theme_color_override("font_color", Color("#d6f7ff"))
	add_child(prompt)
	touch_pad = TouchPad.new()
	touch_pad.center = DPAD_CENTER
	touch_pad.act_center = ACT_CENTER
	touch_pad.z_index = 1400
	touch_pad.visible = touch_ui
	add_child(touch_pad)
	flash_rect = ColorRect.new()
	flash_rect.size = Vector2(1152, 648)
	flash_rect.color = Color(1, 0, 0, 0)
	flash_rect.z_index = 1800
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)
	_build_popup()
	_new_game()

func _show_error(msg: String) -> void:
	push_error(msg)
	var bg := ColorRect.new()
	bg.color = Color("#1a0f14")
	bg.size = Vector2(1152, 648)
	add_child(bg)
	var l := Label.new()
	l.text = msg
	l.position = Vector2(60, 120)
	l.size = Vector2(1030, 400)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color("#ff8a80"))
	add_child(l)

# ---------- Room setup ----------

func _load_room(i: int) -> void:
	room_index = i
	room = rooms[i]
	digits.clear()
	items.clear()
	near_item = -1
	for c in world.get_children():
		world.remove_child(c)
		c.queue_free()

	var bd := Backdrop.new()
	bd.base = Color(String(room["color"]))
	bd.size = Vector2(1152, 648)
	bd.z_index = -10
	world.add_child(bd)

	var slots: Array = SLOTS.duplicate()
	slots.shuffle()
	var qs: Array = room["questions"]
	for n in qs.size():
		_add_item(qs[n]["item"], qs[n]["icon"], String(qs[n].get("color", "#4dd0e1")), slots.pop_back(), ITEM_SIZE, "question", n, "")
	_add_item(room["hint_item"], room.get("hint_icon", "board"), "#4dd0e1", slots.pop_back(), ITEM_SIZE, "hint", -1, "")
	for d in room.get("distractors", []):
		if slots.is_empty():
			break
		_add_item(d["item"], d["icon"], String(d.get("color", "#4dd0e1")), slots.pop_back(), ITEM_SIZE, "info", -1, d["description"], int(d.get("heal", 0)))
	_add_item("Door", "door", "#4dd0e1", DOOR_RECT.position, DOOR_RECT.size, "door", -1, "")

	hero = Hero.new()
	hero.size = PLAYER_SIZE
	hero.position = Vector2(80, 300)
	world.add_child(hero)
	_update_hud()

func _add_item(item_name: String, icon: String, tint: String, pos: Vector2, item_size: Vector2, kind: String, q: int, desc: String, heal: int = 0) -> void:
	var p := Prop.new()
	p.icon = icon
	p.tint = Color(tint)
	p.position = pos
	p.size = item_size
	p.z_index = int(pos.y + item_size.y)
	world.add_child(p)
	var l := Label.new()
	l.text = item_name
	l.size = Vector2(item_size.x + 40, 20)
	l.position = Vector2(-20, item_size.y + 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color("#d6f7ff"))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	p.add_child(l)
	items.append({"node": p, "name": item_name, "kind": kind, "q": q, "solved": false, "desc": desc, "heal": heal, "used": false})

func _update_hud() -> void:
	var found := ""
	for d in digits.values():
		found += str(d) + "  "
	hud.text = "%s\nNumbers found: %s" % [room["name"], found]
	hearts.set_lives(lives, max_lives)
	timer_label.text = "Time %s\nWrong answers: %d" % [_fmt_time(elapsed), wrong_count]

# ---------- Movement and interaction ----------

func _process(delta: float) -> void:
	if hero == null:
		return
	if running:
		elapsed += delta
	if flash_alpha > 0.0:
		flash_alpha = maxf(0.0, flash_alpha - delta * 1.5)
		flash_rect.color.a = flash_alpha
	_update_hud()
	touch_pad.visible = touch_ui and not popup_open
	if popup_open:
		hero.moving = false
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		dir.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		dir.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		dir.y += 1
	var td := _touch_dir()
	if td != Vector2.ZERO:
		dir = td
	hero.moving = dir != Vector2.ZERO
	if dir.x != 0.0:
		hero.facing = signf(dir.x)
	hero.position += dir.normalized() * SPEED * delta
	hero.position.x = clampf(hero.position.x, WALK_RECT.position.x, WALK_RECT.end.x - PLAYER_SIZE.x)
	hero.position.y = clampf(hero.position.y, WALK_RECT.position.y, WALK_RECT.end.y - PLAYER_SIZE.y)
	hero.z_index = int(hero.position.y + PLAYER_SIZE.y)
	_update_near()
	touch_pad.set_state(dir, _act_down(), near_item >= 0)

func _update_near() -> void:
	var pc := hero.position + PLAYER_SIZE / 2
	near_item = -1
	var best := REACH
	for i in items.size():
		var n: Control = items[i]["node"]
		var d := pc.distance_to(n.position + n.size / 2)
		if d < best:
			best = d
			near_item = i
	if near_item >= 0:
		prompt.text = ("Tap INTERACT to inspect: " if touch_ui else "Press E to inspect: ") + String(items[near_item]["name"])
	else:
		prompt.text = "Move with the D-pad" if touch_ui else "Move: arrow keys or WASD"

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not touch_ui:
			touch_ui = true   # first touch: show the on-screen controls
		if event.pressed and not popup_open:
			var p: Vector2 = event.position
			if p.distance_to(DPAD_CENTER) < 120.0:
				touches[event.index] = {"zone": "dpad", "pos": p}
			elif p.distance_to(ACT_CENTER) < 75.0:
				touches[event.index] = {"zone": "act", "pos": p}
				if near_item >= 0:
					_interact(near_item)
		elif not event.pressed:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		if touches.has(event.index):
			touches[event.index]["pos"] = event.position

func _touch_dir() -> Vector2:
	for k in touches:
		var t: Dictionary = touches[k]
		if t["zone"] == "dpad":
			var d: Vector2 = t["pos"] - DPAD_CENTER
			var l := d.length()
			if l < 18.0:
				return Vector2.ZERO
			var v := Vector2.ZERO
			if absf(d.x) > 0.38 * l:
				v.x = signf(d.x)
			if absf(d.y) > 0.38 * l:
				v.y = signf(d.y)
			return v
	return Vector2.ZERO

func _act_down() -> bool:
	for k in touches:
		if touches[k]["zone"] == "act":
			return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if pin_mode and event is InputEventKey and event.pressed and not event.echo:
		var ch := ""
		if event.keycode >= KEY_0 and event.keycode <= KEY_9:
			ch = str(event.keycode - KEY_0)
		elif event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
			ch = str(event.keycode - KEY_KP_0)
		elif event.keycode == KEY_BACKSPACE:
			ch = "Delete"
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			ch = "Unlock"
		if ch != "":
			_pin_button(ch)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if popup_open or near_item < 0:
			return
		_interact(near_item)

func _interact(i: int) -> void:
	var it: Dictionary = items[i]
	match it["kind"]:
		"question":
			_ask(i)
		"hint":
			_open_popup(it["name"], room["hint"])
		"info":
			_info(i)
		"door":
			_door()

# ---------- Popup ----------

func _build_popup() -> void:
	popup = PanelContainer.new()
	popup.position = Vector2(236, 100)
	popup.custom_minimum_size = Vector2(680, 0)
	popup.z_index = 2000
	popup.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#0a1424", 0.96)
	sb.border_color = Color("#4dd0e1")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	popup.add_theme_stylebox_override("panel", sb)
	add_child(popup)
	var m := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + s, 20)
	popup.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	popup_title = Label.new()
	popup_title.add_theme_font_size_override("font_size", 26)
	popup_title.add_theme_color_override("font_color", Color("#7fe9ff"))
	v.add_child(popup_title)
	popup_text = Label.new()
	popup_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	popup_text.custom_minimum_size = Vector2(640, 0)
	popup_text.add_theme_font_size_override("font_size", 20)
	v.add_child(popup_text)
	popup_box = VBoxContainer.new()
	popup_box.add_theme_constant_override("separation", 8)
	v.add_child(popup_box)
	popup_feedback = Label.new()
	popup_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	popup_feedback.custom_minimum_size = Vector2(640, 0)
	v.add_child(popup_feedback)
	close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(_close_popup)
	v.add_child(close_btn)

func _open_popup(title: String, text: String, closable: bool = true) -> void:
	popup_open = true
	pin_mode = false
	kb_mode = false
	popup.position.y = 100
	popup.visible = true
	close_btn.visible = closable
	popup_title.text = title
	popup_text.text = text
	popup_feedback.text = ""
	_clear_box()
	popup.reset_size.call_deferred()

func _clear_box() -> void:
	for c in popup_box.get_children():
		popup_box.remove_child(c)
		c.queue_free()

func _close_popup() -> void:
	popup.visible = false
	popup_open = false
	pin_mode = false
	kb_mode = false

# ---------- Questions ----------

func _ask(i: int) -> void:
	var it: Dictionary = items[i]
	if it["solved"]:
		_open_popup(it["name"], "Already solved. The number from here is %d." % digits[i])
		return
	var q: Dictionary = room["questions"][it["q"]]
	_open_popup(it["name"], q["prompt"])
	if q["type"] == "mcq":
		for k in q["options"].size():
			var b := Button.new()
			b.text = q["options"][k]
			b.pressed.connect(_on_mcq.bind(i, k, b))
			popup_box.add_child(b)
	elif touch_ui:
		_build_keyboard(i)
	else:
		var le := LineEdit.new()
		le.placeholder_text = "Type your answer"
		le.text_submitted.connect(func(_t): _on_fill(i, le))
		popup_box.add_child(le)
		var sb := Button.new()
		sb.text = "Submit"
		sb.pressed.connect(_on_fill.bind(i, le))
		popup_box.add_child(sb)
		le.grab_focus()

func _on_mcq(i: int, k: int, b: Button) -> void:
	var q: Dictionary = room["questions"][items[i]["q"]]
	if k == int(q["answer"]):
		_correct(i)
	else:
		if _wrong():
			return
		b.disabled = true
		popup_feedback.text = "Not quite. You lost a heart!"

func _on_fill(i: int, le: LineEdit) -> void:
	_check_fill(i, le.text, le)

func _check_fill(i: int, text: String, le: LineEdit = null) -> void:
	var q: Dictionary = room["questions"][items[i]["q"]]
	if _fill_correct(text, q["answers"]):
		_correct(i)
		return
	if _wrong():
		return
	popup_feedback.text = "Not quite. You typed \"%s\". You lost a heart!" % text.strip_edges()
	if le != null:
		le.text = ""
		le.grab_focus()
	elif kb_mode:
		kb_entry = ""
		_refresh_kb()

func _norm(s: String) -> String:
	var re := RegEx.new()
	re.compile("[^\\p{L}\\p{N} ]")
	var t := re.sub(s.to_lower(), "", true)
	return " ".join(t.split(" ", false))

func _stem(s: String) -> String:
	if s.length() > 3 and s.ends_with("s") and not s.ends_with("ss"):
		return s.left(s.length() - 1)
	return s

func _edit_distance(a: String, b: String) -> int:
	var prev: Array = []
	for j in b.length() + 1:
		prev.append(j)
	for i in a.length():
		var cur: Array = [i + 1]
		for j in b.length():
			var cost := 0 if a[i] == b[j] else 1
			cur.append(mini(mini(cur[j] + 1, prev[j + 1] + 1), prev[j] + cost))
		prev = cur
	return prev[b.length()]

func _fill_correct(text: String, answers: Array) -> bool:
	# Ignores capitals, spaces and punctuation; accepts singular/plural; allows one typo in answers of 8+ letters
	var g := _norm(text)
	if g == "":
		return false
	for a in answers:
		var t := _norm(String(a))
		if g == t or _stem(g) == _stem(t):
			return true
		if ALLOW_ONE_TYPO and t.length() >= 8 and _edit_distance(g, t) <= 1:
			return true
	return false

func _correct(i: int) -> void:
	var q: Dictionary = room["questions"][items[i]["q"]]
	var d := int(q["digit"])
	items[i]["solved"] = true
	digits[i] = d
	(items[i]["node"] as Prop).solved = true
	_clear_box()
	popup.position.y = 100
	var big := Label.new()
	big.text = "Number found: %d" % d
	big.add_theme_font_size_override("font_size", 40)
	big.add_theme_color_override("font_color", Color("#69f0ae"))
	popup_box.add_child(big)
	popup_feedback.text = "Correct! " + String(q["explanation"])
	_update_hud()
	popup.reset_size.call_deferred()

# ---------- Door and PIN ----------

func _correct_pin() -> String:
	var ds: Array = []
	for q in room["questions"]:
		ds.append(int(q["digit"]))
	ds.sort()
	if room["rule"] == "descending":
		ds.reverse()
	var s := ""
	for d in ds:
		s += str(d)
	return s

var kb_mode := false
var kb_entry := ""
var kb_label: Label
var kb_item := -1

func _build_keyboard(i: int) -> void:
	# On-screen keyboard for touch devices (phone keyboards are unreliable in browsers)
	kb_mode = true
	kb_item = i
	kb_entry = ""
	popup.position.y = 30
	kb_label = Label.new()
	kb_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kb_label.add_theme_font_size_override("font_size", 30)
	kb_label.add_theme_color_override("font_color", Color("#7fe9ff"))
	popup_box.add_child(kb_label)
	for r in ["1234567890", "QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]:
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 5)
		popup_box.add_child(hb)
		for ch in r:
			hb.add_child(_kb_button(ch, 56))
		if r == "ZXCVBNM":
			hb.add_child(_kb_button("Del", 80))
	var last := HBoxContainer.new()
	last.alignment = BoxContainer.ALIGNMENT_CENTER
	last.add_theme_constant_override("separation", 5)
	popup_box.add_child(last)
	last.add_child(_kb_button("Space", 240))
	last.add_child(_kb_button("Submit", 160))
	_refresh_kb()

func _kb_button(label: String, w: float) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 42)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(_kb_press.bind(label))
	return b

func _kb_press(label: String) -> void:
	if label == "Del":
		kb_entry = kb_entry.left(kb_entry.length() - 1)
	elif label == "Submit":
		_check_fill(kb_item, kb_entry)
		return
	elif kb_entry.length() < 30:
		kb_entry += " " if label == "Space" else label.to_lower()
	_refresh_kb()

func _refresh_kb() -> void:
	kb_label.text = kb_entry + "_"

var pin_mode := false
var pin_entry := ""
var pin_label: Label

func _door() -> void:
	_open_popup("Locked door", "Enter the 6-digit PIN code.")
	pin_mode = true
	pin_entry = ""
	pin_label = Label.new()
	pin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pin_label.add_theme_font_size_override("font_size", 40)
	pin_label.add_theme_color_override("font_color", Color("#7fe9ff"))
	popup_box.add_child(pin_label)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	popup_box.add_child(grid)
	for label in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Delete", "0", "Unlock"]:
		var b := Button.new()
		b.text = label
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(110, 50)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_pin_button.bind(label))
		grid.add_child(b)
	_refresh_pin()

func _pin_button(label: String) -> void:
	if label == "Delete":
		pin_entry = pin_entry.left(pin_entry.length() - 1)
	elif label == "Unlock":
		_check_pin()
		return
	elif pin_entry.length() < 6:
		pin_entry += label
	_refresh_pin()

func _refresh_pin() -> void:
	var shown := PackedStringArray()
	for i in 6:
		shown.append(pin_entry[i] if i < pin_entry.length() else "_")
	pin_label.text = "  ".join(shown)

func _check_pin() -> void:
	if pin_entry.length() < 6:
		popup_feedback.text = "Enter all 6 digits first."
		return
	if pin_entry == _correct_pin():
		_close_popup()
		if room_index + 1 < rooms.size():
			_load_room(room_index + 1)
			_open_popup("Door unlocked!", "You enter: " + String(room["name"]))
		else:
			_win()
	else:
		if _wrong():
			return
		pin_entry = ""
		_refresh_pin()
		popup_feedback.text = "Wrong code. You lost a heart!"

# ---------- Lives, timer, score ----------

func _new_game() -> void:
	lives = max_lives
	wrong_count = 0
	elapsed = 0.0
	running = true
	_close_popup()
	_load_room(0)

func _fmt_time(t: float) -> String:
	var secs := int(t)
	return "%02d:%02d" % [floori(secs / 60.0), secs % 60]

func _flash(col: Color) -> void:
	flash_alpha = 0.35
	flash_rect.color = Color(col, flash_alpha)

func _wrong() -> bool:
	# Costs one heart. Returns true if that ended the game.
	lives -= 1
	wrong_count += 1
	_flash(Color(1, 0.1, 0.1))
	if lives <= 0:
		_game_over()
		return true
	return false

func _info(i: int) -> void:
	var it: Dictionary = items[i]
	var text: String = it["desc"]
	var heal: int = it["heal"]
	if heal > 0:
		if it["used"]:
			text += "\n\nThe healing pad here is used up."
		elif lives >= max_lives:
			text += "\n\nYou spot a faint glowing pad, but your hearts are already full. Maybe come back later?"
		else:
			var gain := mini(heal, max_lives - lives)
			lives += gain
			it["used"] = true
			text += "\n\nYou found a hidden healing pad! +%d heart(s)." % gain
			_flash(Color(0.2, 1, 0.4))
	_open_popup(it["name"], text)

func _add_play_again() -> void:
	var again := Button.new()
	again.text = "Play again"
	again.pressed.connect(_new_game)
	popup_box.add_child(again)

func _game_over() -> void:
	running = false
	_open_popup("Out of hearts!", "You ran out of hearts.\nTime: %s\nWrong answers: %d\nScore: 0" % [_fmt_time(elapsed), wrong_count], false)
	_add_play_again()

func _win() -> void:
	running = false
	var time_bonus := int(maxf(0.0, par_seconds - elapsed) * time_points)
	var heart_bonus := lives * heart_points
	var total := completion_points + heart_bonus + time_bonus
	var text := "Time: %s\nHearts left: %d / %d\nWrong answers: %d\n\nScore: %d\n(Completion %d + Hearts %d + Time bonus %d)" % [
		_fmt_time(elapsed), lives, max_lives, wrong_count, total, completion_points, heart_bonus, time_bonus]
	_open_popup("You escaped!", text, false)
	_add_play_again()
