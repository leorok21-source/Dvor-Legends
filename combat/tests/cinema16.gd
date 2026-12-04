extends SceneTree
func _initialize():
	var data=preload("res://scripts/data.gd").new()
	var specials=preload("res://scripts/specials.gd")
	var moves=preload("res://scripts/moves.gd")
	var finishes=preload("res://scripts/finishers.gd")
	assert(data.HEROES.size()>=47 and data.fighters.size()==data.HEROES.size())
	for id in range(32,42):
		assert(moves.for_style(id).size()>3)
		assert(finishes.moves(id).size()>1)
		assert(load("res://assets/fighters/face%d.png"%id)!=null)
		for variant in range(3):
			assert(specials.variant_sequence(id,variant).size()>0)
			assert(not data.Looks.look(id,variant+4).is_empty())
	print("CINEMA16 OK")
	quit()
