extends RefCounted

static func direction(event: InputEvent) -> Vector2i:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		if not key.pressed or key.echo:
			return Vector2i.ZERO
		if key.keycode in [KEY_LEFT, KEY_A] or key.physical_keycode in [KEY_LEFT, KEY_A]:
			return Vector2i.LEFT
		if key.keycode in [KEY_RIGHT, KEY_D] or key.physical_keycode in [KEY_RIGHT, KEY_D]:
			return Vector2i.RIGHT
		if key.keycode in [KEY_UP, KEY_W] or key.physical_keycode in [KEY_UP, KEY_W]:
			return Vector2i.UP
		if key.keycode in [KEY_DOWN, KEY_S] or key.physical_keycode in [KEY_DOWN, KEY_S]:
			return Vector2i.DOWN
	elif event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		if not button.pressed:
			return Vector2i.ZERO
		match button.button_index:
			JOY_BUTTON_DPAD_LEFT:
				return Vector2i.LEFT
			JOY_BUTTON_DPAD_RIGHT:
				return Vector2i.RIGHT
			JOY_BUTTON_DPAD_UP:
				return Vector2i.UP
			JOY_BUTTON_DPAD_DOWN:
				return Vector2i.DOWN
	elif event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(motion.axis_value) < 0.55:
			return Vector2i.ZERO
		match motion.axis:
			JOY_AXIS_LEFT_X:
				return Vector2i.RIGHT if motion.axis_value > 0.0 else Vector2i.LEFT
			JOY_AXIS_LEFT_Y:
				return Vector2i.DOWN if motion.axis_value > 0.0 else Vector2i.UP
	return Vector2i.ZERO

static func is_confirm(event: InputEvent) -> bool:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		return key.pressed and not key.echo and (key.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] or key.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE])
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		return button.pressed and button.button_index == JOY_BUTTON_A
	return false

static func is_back(event: InputEvent) -> bool:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		return key.pressed and not key.echo and (key.keycode in [KEY_ESCAPE, KEY_BACKSPACE] or key.physical_keycode in [KEY_ESCAPE, KEY_BACKSPACE])
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		return button.pressed and button.button_index == JOY_BUTTON_B
	return false

static func is_pause(event: InputEvent) -> bool:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		return key.pressed and not key.echo and (key.keycode in [KEY_ESCAPE, KEY_P] or key.physical_keycode in [KEY_ESCAPE, KEY_P])
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		return button.pressed and button.button_index == JOY_BUTTON_START
	return false

static func is_toggle_auto(event: InputEvent) -> bool:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		return key.pressed and not key.echo and (key.keycode in [KEY_TAB, KEY_F] or key.physical_keycode in [KEY_TAB, KEY_F])
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		return button.pressed and button.button_index == JOY_BUTTON_Y
	return false

static func is_tab(event: InputEvent) -> bool:
	if not event is InputEventKey:
		return false
	var key: InputEventKey = event as InputEventKey
	return key.pressed and not key.echo and (key.keycode == KEY_TAB or key.physical_keycode == KEY_TAB)