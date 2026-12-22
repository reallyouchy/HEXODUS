extends Node
const PATH = "user://hexodus.log"
const LIMIT = 2000
var lines = PackedStringArray()
var context = "startup"
var errors = 0
var source: WeakRef
var last_action = ""
var guard = Mutex.new()
var sink = ErrorSink.new()

class ErrorSink extends Logger:
 var report: Callable
 func _log_error(fn: String, file: String, line: int, code: String, reason: String, _notify: bool, kind: int, _trace: Array[ScriptBacktrace]) -> void:
  if kind != Logger.ERROR_TYPE_WARNING:
   report.call("%s:%d %s %s %s" % [file, line, fn, code, reason])

func _enter_tree():
 if FileAccess.file_exists(PATH):
  lines = FileAccess.get_file_as_string(PATH).split("\n", false).slice(-LIMIT)
 sink.report = capture
 OS.add_logger(sink)
 write("start")

func _exit_tree():
 OS.remove_logger(sink)

func action(sim, label):
 guard.lock()
 source = weakref(sim)
 last_action = label
 context = "turn %d player %d | %s" % [sim.turn, sim.active, label]
 write(context)
 if OS.has_feature("web") and label in ["title", "Setup", "arrive", "turn ready"]: print("HEXODUS | ", context)
 guard.unlock()

func capture(msg):
 guard.lock()
 errors += 1
 var sim = source.get_ref() if source and Thread.is_main_thread() else null
 var where = "turn %d player %d | %s" % [sim.turn, sim.active, last_action] if sim else context
 var line = where + " | ERROR " + msg
 write(line)
 if OS.has_feature("web"):
  JavaScriptBridge.get_interface("console").error(line)
 guard.unlock()

func write(msg):
 lines.append(Time.get_datetime_string_from_system() + " " + msg.replace("\n", " "))
 if lines.size() > LIMIT: lines.remove_at(0)
 var f = FileAccess.open(PATH, FileAccess.WRITE)
 if f: f.store_string("\n".join(lines))

func recent():
 guard.lock()
 var tail = "\n".join(lines.slice(-50))
 guard.unlock()
 return tail
