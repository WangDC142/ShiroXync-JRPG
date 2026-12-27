extends RefCounted
## One entry is a complete declarative scene. An invalid draft is never executed.
const Sequence=preload("res://程序/演出/sequence.gd")
const Stage=preload("res://程序/演出/stage.gd")
const DIR="res://演出/场次/"
const ORDER=["lesson","moon","letter"]
var books: Dictionary={}
var errors: Array=[]
var draft_error=""
const DRAFT="__preview__"

func read(source:String,file_id:String) -> Dictionary:
	var decoder=JSON.new()
	if decoder.parse(source)!=OK:
		errors.append("%s  第 %s 行  %s"%[file_id,decoder.get_error_line(),decoder.get_error_message()])
		return {}
	var book=decoder.data
	if not book is Dictionary:
		errors.append(file_id+"  需要一份完整的场次")
		return {}
	var why=Sequence.check(book,Stage.Actor.clip_bank(),Stage.Props.NAMES,Stage.SOUNDS)
	if why=="" and file_id!=DRAFT and book.id!=file_id:why="文件名和场次编号不一致"
	for k in ["place","blurb","source"]:
		if not book.get(k,"") is String:why="场次信息格式不正确"
	if why!="":
		errors.append(file_id+"  "+why)
		return {}
	return book

func import_draft(source:String):
	draft_error=""
	if source.length()>262144 or source.strip_edges().is_empty():
		draft_error="请复制一份不超过 26 万字的 JSON 场次"
		return false
	var data=read(source,DRAFT)
	if data.is_empty():
		draft_error=str(errors.pop_back()).replace(DRAFT,"草稿").left(92)
		return false
	data["original_id"]=data.id
	data.id=DRAFT
	data.title="试 · "+data.title
	books[DRAFT]=data
	return true

func reload_all():
	books.clear()
	errors.clear()
	var files=ORDER.duplicate()
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".json") and f.get_basename() not in files:files.append(f.get_basename())
	for id in files:
		var path=DIR+id+".json"
		if not FileAccess.file_exists(path):
			errors.append("找不到场次 "+id)
			continue
		var data=read(FileAccess.get_file_as_string(path),id)
		if not data.is_empty():books[id]=data
	return errors.is_empty()

func from_mark(id:String,mark:String):
	var data=books[id].duplicate(true)
	for i in data.cues.size():
		if data.cues[i]==["mark",mark]:
			data.cues=data.cues.slice(i)
			break
	return data