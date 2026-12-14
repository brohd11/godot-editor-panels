#! namespace EditorPanels class Singleton
class_name EditorPanelSingleton
extends "res://addons/_lib/singleton/src/singleton_base.gd" #! ext Singletons.Base

const PluginSplitPanel = preload("res://addons/_lib/editor_panels/src/plugin_split_panel.gd")
const PluginTabContainer = preload("res://addons/_lib/editor_panels/src/plugin_tab_container.gd")
const EditorPanelsPlugin = preload("res://addons/_lib/editor_panels/plugin.gd")

const UObject = preload("uid://3ris0kamdyic") #! resolve UtilR.Objects.UObject
const UFile = preload("uid://bqfy5cvhth0m1") #! resolve UtilR.Files.UFile

#! gdp-strip-cast PE_STRIP_CAST_SCRIPT, PluginSplitPanel, EditorPanelSingleton
const PE_STRIP_CAST_SCRIPT = preload("res://addons/_lib/editor_panels/src/panel_singleton.gd")
static func get_singleton_name() -> String:
	return "EditorPanelSingleton"

static func get_instance() -> EditorPanelSingleton:
	return _get_instance(PE_STRIP_CAST_SCRIPT)

static func instance_valid() -> bool:
	return _instance_valid(PE_STRIP_CAST_SCRIPT)

static func call_on_ready(callable, print_err:bool=true):
	_call_on_ready(PE_STRIP_CAST_SCRIPT, callable, print_err)

static func register_panel(_name:String, path:String, params:Dictionary={}) -> void:
	register_panel_data(create_registry_data(_name, path, params))

static func create_registry_data(_name:String, path:String, params:Dictionary={}) -> Dictionary:
	return {
		"name": _name,
		"path": path,
		"params": params
	}

static func register_panel_data(data:Dictionary) -> void:
	var instance = get_instance()
	var _name = data.get("name")
	if instance._panel_data.has(_name):
		print("Path already registered in EditorPanelSingleton Panels: %s" % _name)
		return
	instance._panel_data[_name] = data

static func unregister_panel(_name:String):
	var instance = get_instance()
	if instance._panel_data.has(_name):
		instance._panel_data.erase(_name)
		return
	print("Path not registered in EditorPanelSingleton Panels: %s" % _name)

static func get_registered_panels(show_hidden:=false):
	var instance = get_instance()
	var current_control_instances = instance.get_instanced_panels_and_tabs()
	var data = instance._panel_data
	var formatted_data = {}
	for panel_name in data.keys():
		var panel_data = data.get(panel_name)
		var _name = panel_data.get("name")
		var path = panel_data.get("path")
		var params = panel_data.get("params", {})
		if not show_hidden:
			var unique = params.get(Params.UNIQUE, false)
			if unique and path in current_control_instances:
				continue
		_name = _get_unique_name(_name, formatted_data.keys())
		formatted_data[_name] = {
			"path":path
		}
	
	return formatted_data

static func register_tab(_name:String, path:String, params:Dictionary={}) -> void:
	register_tab_data(create_registry_data(_name, path, params))

static func register_tab_data(data:Dictionary) -> void:
	var instance = get_instance()
	var _name = data.get("name")
	if instance._tab_data.has(_name):
		print("Path already registered in EditorPanelSingleton Tabs: %s" % _name)
		return
	instance._tab_data[_name] = data

static func unregister_tab(_name:String):
	var instance = get_instance()
	if instance._tab_data.has(_name):
		instance._tab_data.erase(_name)
		return
	print("Path not registered in EditorPanelSingleton Tabs: %s" % _name)

static func get_registered_tabs(show_hidden:=false):
	var instance = get_instance()
	var current_control_instances = instance.get_instanced_panels_and_tabs()
	var data = instance._tab_data
	var formatted_data = {}
	for panel_name in data.keys():
		var panel_data = data.get(panel_name)
		var _name = panel_data.get("name")
		var path = panel_data.get("path")
		var params = panel_data.get("params", {})
		if not show_hidden:
			var unique = params.get(Params.UNIQUE, false)
			if unique and path in current_control_instances:
				continue
		_name = _get_unique_name(_name, formatted_data.keys())
		formatted_data[_name] = {
			"path":path
		}
	
	return formatted_data

static func register_layout(_name:String, layout, icon=null) -> void:
	var instance = get_instance()
	if instance._layout_data.has(_name):
		print("Name already registered in EditorPanelSingleton Layouts: %s" % _name)
		return
	instance._layout_data[_name] = {
		"layout": layout,
		"icon":icon
	}

static func unregister_layout(_name:String):
	var instance = get_instance()
	if instance._layout_data.has(_name):
		instance._layout_data.erase(_name)
		return
	print("Name not registered in EditorPanelSingleton Layouts: %s" % _name)

static func get_registered_layouts():
	var instance = get_instance()
	return instance._layout_data

static func get_layout(_name:String):
	var instance = get_instance()
	if instance._layout_data.has(_name):
		return instance._layout_data.get(_name)
	else:
		print("Name not registered in EditorPanelSingleton Layouts: %s" % _name)

#^ registry keys: layouts save the key next to the path, so a panel whose saved path is gone
#^ (its plugin was removed or replaced) can come back from whatever is registered under that key.
#^ Static and on fields every version has, so an older copy's instance still answers.

## Meta set on a control instanced from the registry, holding its key.
const META_REGISTRY_KEY = &"editor_panels_key"

static func get_panel_path(key:String) -> String:
	return _get_registry_path(get_instance()._panel_data, key)

static func get_tab_path(key:String) -> String:
	return _get_registry_path(get_instance()._tab_data, key)

## Registry key whose path is the same file as path, or "".
static func find_panel_key(path:String) -> String:
	return _find_registry_key(get_instance()._panel_data, path)

static func find_tab_key(path:String) -> String:
	return _find_registry_key(get_instance()._tab_data, path)

## The control's key: the meta set when it was instanced from the registry, else a lookup by its file.
static func get_control_key(control:Object, is_tab:bool) -> String:
	if not is_instance_valid(control):
		return ""
	if control.has_meta(META_REGISTRY_KEY):
		return control.get_meta(META_REGISTRY_KEY)
	var path = UObject.get_object_file_path(control)
	return find_tab_key(path) if is_tab else find_panel_key(path)

## Instance path, tagging the result with key when one is given.
static func instance_registered(path:String, key:String=""):
	var control = UObject.instance_scene_or_script(path)
	if control is Object and key != "":
		control.set_meta(META_REGISTRY_KEY, key)
	return control

## File to load for a saved entry: its uid, then its path, then whatever is registered under key; "" if none.
static func resolve_saved_path(uid:String, path:String, key:String, is_tab:bool) -> String:
	var saved = _resolve_saved_file(uid, path)
	if saved != "":
		return saved
	var reg_path = get_tab_path(key) if is_tab else get_panel_path(key)
	if reg_path != "" and FileAccess.file_exists(reg_path):
		return UFile.uid_to_path(reg_path) if reg_path.begins_with("uid://") else reg_path
	return ""

## True when the saved file is gone and its key is not registered (yet): plugins may still be registering.
static func saved_key_pending(uid:String, path:String, key:String, is_tab:bool) -> bool:
	if key == "" or _resolve_saved_file(uid, path) != "":
		return false
	var registry = get_instance()._tab_data if is_tab else get_instance()._panel_data
	return not registry.has(key)

static func _resolve_saved_file(uid:String, path:String) -> String:
	if uid != "" and FileAccess.file_exists(uid):
		return UFile.uid_to_path(uid)
	if path != "" and FileAccess.file_exists(path):
		return path
	return ""

static func _get_registry_path(registry:Dictionary, key:String) -> String:
	if key == "" or not registry.has(key):
		return ""
	return registry[key].get("path", "")

static func _find_registry_key(registry:Dictionary, path:String) -> String:
	if path == "":
		return ""
	var uid = UFile.path_to_uid(path)
	for key in registry.keys():
		var reg_path:String = registry[key].get("path", "")
		if reg_path == path or UFile.path_to_uid(reg_path) == uid:
			return key
	return ""

static func _get_unique_name(_name:String, current_names:Array):
	var count = 1
	var _new_name = _name
	while _new_name in current_names:
		_new_name = _name + "(%s)" % count
		count += 1
	return _new_name

static func register_split_panel_instance(split_panel):
	var instance = get_instance()
	instance._split_panel_instances.append(split_panel)

static func unregister_split_panel_instance(split_panel):
	var instance = get_instance()
	instance.clean_split_panel_instances()
	instance._split_panel_instances.erase(split_panel)

static func get_split_panel_instances():
	var instance = get_instance()
	instance.clean_split_panel_instances()
	return instance._split_panel_instances

static func get_split_panel_ancestor(node:Node):
	var panel_instances = get_split_panel_instances()
	for inst:Node in panel_instances:
		if inst.is_ancestor_of(node):
			return inst

func clean_split_panel_instances():
	var valid = []
	for ins in _split_panel_instances:
		if is_instance_valid(ins):
			valid.append(ins)
	_split_panel_instances = valid

func get_instanced_panels_and_tabs():
	var instances = []
	for inst:PluginSplitPanel in _split_panel_instances:
		for panel:PluginSplitPanel.MoveablePanel in inst.get_panels():
			var content = panel.get_control()
			instances.append(UObject.get_object_file_path(content))
			# Duck-typed: content may come from another package's vendored PluginTabContainer.
			if content.has_method("get_all_tab_controls"):
				for tab in content.get_all_tab_controls():
					instances.append(UObject.get_object_file_path(tab))
	return instances


@warning_ignore_start("unused_private_class_variable")
var _layout_data:= {}
var _panel_data:= {}
var _tab_data:= {}
@warning_ignore_restore("unused_private_class_variable")
var _split_panel_instances:= []
var _panels_plugin:EditorPlugin


func _ready() -> void:
	_register_panels.call_deferred()
	_setup_plugin.call_deferred()

## The Tool menu and the panel docks belong to this copy's plugin, living as long as the singleton.
func _setup_plugin():
	if is_instance_valid(_panels_plugin) or not Engine.is_editor_hint():
		return
	_panels_plugin = EditorPanelsPlugin.new()
	add_child(_panels_plugin)

func _register_panels():
	register_panel("Plugin Tabs", PluginTabContainer.get_scene_path())

func _get_ready_bool() -> bool:
	return is_node_ready()


class Params:
	const UNIQUE = &"UNIQUE"
