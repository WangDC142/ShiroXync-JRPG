extends RefCounted
## v6.4 owns only the Rime64 folder. Old slots are read in place, newest game first.
## An explicit test/custom slot is always isolated from the real profiles.
static func sources(parent:String):
	return [parent.path_join("Rime63"),parent.path_join("Rime62"),parent.path_join("Rime61"),parent.path_join("Rime"),parent.path_join("Snowtrail"),parent.path_join("Frostbell")]

static func paths(path:String,standard:String,legacy=""):
	var own=[path,path+".bak"]
	if path!=standard or FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):return own
	var parent=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/").get_base_dir()
	var dirs=sources(parent) if legacy.is_empty() else (legacy if legacy is Array else [legacy])
	var slots=[]
	for directory in dirs:
		var old=directory.path_join(path.get_file())
		slots.append(old)
		slots.append(old+".bak")
	return slots
