class_name TorchLight
extends PointLight2D
## Warm (or magic) light pool from the kit's dithered light textures, flickering like a flame.
## Additive: it tints the ground and anyone walking through it. Put one under every lantern, torch, brazier,
## forge and lit window. colour presets: fire, candle, necro (green), arcane (blue), shadow (purple).

@export_enum("fire", "candle", "necro", "arcane", "shadow") var preset := "fire"
@export var base_energy := 0.55
@export var flicker := true

const COLOURS := {"fire": Color(1.0, 0.62, 0.28), "candle": Color(1.0, 0.85, 0.55), "necro": Color(0.43, 1.0, 0.54),
	"arcane": Color(0.35, 0.78, 1.0), "shadow": Color(0.76, 0.49, 1.0)}
var _t := 0.0


func _ready() -> void:
	if texture == null:
		var light_texture_path := "res://addons/MedievalTownKit/fx/lights/light_iso_192x96.png"
		if ResourceLoader.exists(light_texture_path):
			texture = load(light_texture_path)
		else:
			push_warning("Town Kit light texture is not included in this repository copy; assign a light texture to use TorchLight.")
	color = COLOURS[preset]
	energy = base_energy
	blend_mode = Light2D.BLEND_MODE_ADD
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if not flicker:
		return
	_t += delta
	if _t > 0.12:
		_t = 0.0
		energy = base_energy * randf_range(0.82, 1.05)
