extends SceneTree
## Writes each people's bonus into src/rules.gd in the words made from its rule in src/gifts_data.gd. Run it after changing CIVS there.
func _init():
 var G = load("res://src/gifts.gd")
 var R = load("res://src/rules.gd")
 var text = FileAccess.get_file_as_string("res://src/rules.gd")
 for i in R.CIVS.size(): text = text.replace(JSON.stringify(R.CIVS[i][3]), JSON.stringify(G.words("CIVS", i)))
 FileAccess.open("res://src/rules.gd", FileAccess.WRITE).store_string(text)
 quit()
