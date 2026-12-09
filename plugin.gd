@tool
extends EditorPlugin
#! import_show_global DockManager,

## Owned by EditorPanelSingleton, never enabled through a plugin.cfg: the copy serving the singleton
## provides the Tool menu and opens and restores its panel docks, whichever plugin vendored it.
## It sits at the package root so its dock layout folder is "editor_panels" in every copy, and saved docks
## also keep their path relative to it, so they restore from another copy if the saving one is gone.

const PluginSplitPanel = preload("res://addons/_lib/editor_panels/src/plugin_split_panel.gd")

const TOOL_MENU_NAME = "Editor Panels"

enum MenuId { NEW_PANEL }

var dm_instance_manager:DockManager.InstanceManager
var _tool_menu:PopupMenu

func _get_plugin_name() -> String:
	return "Editor Panels"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_base_control().get_theme_icon("Window", &"EditorIcons")


func _enter_tree() -> void:
	_tool_menu = PopupMenu.new()
	_tool_menu.add_item("New Panel", MenuId.NEW_PANEL)
	_tool_menu.id_pressed.connect(_on_tool_menu_id_pressed)
	add_tool_submenu_item(TOOL_MENU_NAME, _tool_menu)

	dm_instance_manager = DockManager.InstanceManager.new(self, true)

func _exit_tree() -> void:
	remove_tool_menu_item(TOOL_MENU_NAME) # frees the submenu
	if dm_instance_manager != null:
		dm_instance_manager.clean_up()


func _on_tool_menu_id_pressed(id:int) -> void:
	match id:
		MenuId.NEW_PANEL:
			new_panel()

func new_panel() -> void:
	var plugin_split_panel = PluginSplitPanel.new()
	var ins = dm_instance_manager.new_freeable_dock_manager(plugin_split_panel, DockManager.DOCK_SLOT_NONE, false)
	ins.allow_scene_reload = true
	ins.window_always_on_top = false
	ins.add_to_tree()
