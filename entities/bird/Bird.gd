extends RigidBody2D

enum State {
	Ready,
	Drag,
	Release,
}

@onready var arrow_sprite: Sprite2D = $ArrowSprite
@onready var debug_label: Label = $DebugLabel
@onready var kick_sound: AudioStreamPlayer2D = $KickSound
@onready var launch_sound: AudioStreamPlayer2D = $LaunchSound

var _state: State = State.Ready
var _start: Vector2 = Vector2.ZERO
var _drag_start: Vector2 = Vector2.ZERO
var _dragged_vector: Vector2 = Vector2.ZERO
var _arrow_scale_x: float = 0.0

#region Inheritance

func _ready() -> void:
	_setup()


func _setup() -> void:
	arrow_sprite.hide()
	
	_arrow_scale_x = arrow_sprite.scale.x
	_start = position


func _physics_process(delta: float) -> void:
	_update_debug_label()

#endregion

#region Class Methods

func _start_dragging() -> void:
	arrow_sprite.show()
	
	_drag_start = get_global_mouse_position()

#endregion

#region State

func _change_state(new_state: State) -> void:
	if _state == new_state: return
	
	_state = new_state
	
	match _state:
		State.Drag:
			_start_dragging()

#endregion

#region Signals

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("drag") and _state == State.Ready:
		_change_state(State.Drag)


func _on_screen_exited() -> void:
	pass # Replace with function body.


func _on_body_entered(body: Node) -> void:
	pass # Replace with function body.

#endregion

#region Debug

func _update_debug_label() -> void:
	var ds: String = "State:%s Sleeping:%s Freeze:%s\n\
	Drag Start %.1f %.1f\n\
	Dragged Vector%.1f %.1f" % [
		State.keys()[_state], sleeping, freeze,
		_drag_start.x, _drag_start.y,
		_dragged_vector.x, _dragged_vector.y,
	]
	debug_label.text = ds

#endregion
