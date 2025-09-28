extends RigidBody2D

enum State {
	Ready,
	Drag,
	Release,
}

const DRAG_LIM_MIN = Vector2(-60, 0)
const DRAG_LIM_MAX = Vector2(0, 60)
const IMPULSE_MULT: float = 20.0
const IMPULSE_MAX: float = 1200.0
const PREDICTION_TIME: float = 0.5
const PREDICTION_STEPS: int = 15


var DEFAULT_GRAVITY: Vector2 = ProjectSettings.get_setting("physics/2d/default_gravity") * \
	ProjectSettings.get_setting("physics/2d/default_gravity_vector")
var DEFAULT_LINEAR_DUMP: float = ProjectSettings.get_setting("physics/2d/default_linear_damp")

@onready var arrow_sprite: Sprite2D = $ArrowSprite
@onready var debug_label: Label = $DebugLabel
@onready var kick_sound: AudioStreamPlayer2D = $KickSound
@onready var launch_sound: AudioStreamPlayer2D = $LaunchSound
@onready var stretch_sound: AudioStreamPlayer2D = $StretchSound
@onready var trajectory: Line2D = $Trajectory

var _state: State = State.Ready
var _start: Vector2 = Vector2.ZERO
var _drag_start: Vector2 = Vector2.ZERO
var _dragged_vector: Vector2 = Vector2.ZERO
var _arrow_scale_x: float = 0.0

#region Inherited

func _ready() -> void:
	_setup()


func _setup() -> void:
	arrow_sprite.hide()
	
	_arrow_scale_x = arrow_sprite.scale.x
	_start = position
	
	


func _physics_process(delta: float) -> void:
	_update_state()
	
	_update_debug_label()


func _unhandled_input(event: InputEvent) -> void:
	if _state == State.Drag and event.is_action_released("drag"):
		call_deferred("_change_state", State.Release)

#endregion

#region Class Methods

func _die() -> void:
	SignalHub.on_bird_died.emit()
	
	queue_free()


func _start_dragging() -> void:
	arrow_sprite.show()
	
	_drag_start = get_global_mouse_position()


func _handle_dragging() -> void:
	var dragged: Vector2 = get_global_mouse_position() - _drag_start
	dragged = dragged.clamp(DRAG_LIM_MIN, DRAG_LIM_MAX)
	
	var diff: Vector2 = dragged - _dragged_vector
	if diff.length() > 0 and stretch_sound.playing == false:
		stretch_sound.play()
	
	_dragged_vector = dragged
	
	position = _start + _dragged_vector
	
	_update_arrow_scale_and_rotation()
	_draw_trajectory()


func _update_arrow_scale_and_rotation() -> void:
	var impl_len: float = get_dragged_impulse_vector().length()
	var perc: float = clamp(impl_len / IMPULSE_MAX, 0.0, 1.0)
	
	var new_scale: float = lerp(_arrow_scale_x, _arrow_scale_x * 2, perc)
	arrow_sprite.scale = Vector2(new_scale, new_scale)
	
	arrow_sprite.rotation = (_start - position).angle()


func _start_release() -> void:
	_clear_trajectory()
	
	arrow_sprite.hide()
	launch_sound.play()
	freeze = false
	
	apply_central_impulse(get_dragged_impulse_vector())


func _update_state() -> void:
	match _state:
		State.Drag:
			_handle_dragging()


func _change_state(new_state: State) -> void:
	if _state == new_state: return
	
	_state = new_state
	
	match _state:
		State.Ready:
			pass
		State.Drag:
			_start_dragging()
		State.Release:
			_start_release()

func get_dragged_impulse_vector() -> Vector2:
	return _dragged_vector * -IMPULSE_MULT


func _clear_trajectory() -> void:
	trajectory.clear_points()


func _draw_trajectory() -> void:
	_clear_trajectory()
	
	var current_position = position
	var current_velocity = get_dragged_impulse_vector()
	
	var time_step = PREDICTION_TIME / PREDICTION_STEPS
	for i in range(PREDICTION_STEPS):
		current_velocity += DEFAULT_GRAVITY * time_step
		current_velocity *= 1.0 - DEFAULT_LINEAR_DUMP * time_step

		current_position += current_velocity * time_step

		trajectory.add_point(current_position - position)

#endregion

#region Signals

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("drag") and _state == State.Ready:
		_change_state(State.Drag)


func _on_screen_exited() -> void:
	_die()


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
