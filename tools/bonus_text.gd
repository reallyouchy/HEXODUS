extends SceneTree
## Writes each people's creed and bonus into src/rules.gd in the words made from its rule in src/gifts_data.gd. Run it after changing CIVS there.
func _init():
 var G = load("res://src/gifts.gd")
 var C = load("res://src/creeds.gd")
 var R = load("res://src/rules.gd")
 var text = FileAccess.get_file_as_string("res://src/rules.gd")
 for i in R.RULERS.size(): text = text.replace(JSON.stringify(R.RULERS[i][3]), JSON.stringify("%s. %s" % [C.text(i), G.words("CIVS", i)]))
 FileAccess.open("res://src/rules.gd", FileAccess.WRITE).store_string(text)
 quit()
