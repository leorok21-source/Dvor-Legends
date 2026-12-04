extends RefCounted

const LATEST={
47:preload("res://assets/crew19/h47.webp"),
48:preload("res://assets/crew19/h48.webp"),
49:preload("res://assets/crew19/h49.webp"),
50:preload("res://assets/crew19/h50.webp"),
51:preload("res://assets/crew19/h51.webp"),

	26:preload("res://assets/fighters/face26.png"),
	27:preload("res://assets/fighters/face27.png"),
	28:preload("res://assets/fighters/face28.png"),
	29:preload("res://assets/fighters/face29.png"),
	30:preload("res://assets/fighters/face30.png"),
	31:preload("res://assets/fighters/face31.png"),
	32:preload("res://assets/fighters/face32.png"),
	33:preload("res://assets/fighters/face33.png"),
	34:preload("res://assets/fighters/face34.png"),
	35:preload("res://assets/fighters/face35.png"),
	36:preload("res://assets/fighters/face36.png"),
	37:preload("res://assets/fighters/face37.png"),
	38:preload("res://assets/fighters/face38.png"),
	39:preload("res://assets/fighters/face39.png"),
	40:preload("res://assets/fighters/face40.png"),
	41:preload("res://assets/fighters/face41.png"),
}

static func texture(id:int)->Texture2D:
	if LATEST.has(id):return LATEST[id]
	return load("res://assets/fighters/face%d.png"%id)
