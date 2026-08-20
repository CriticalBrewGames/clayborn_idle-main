## DEPRECATED: Popups now use the default route Resorurce
## Runtime popup assembly metadata (window + content PackedScene).
## Prefer packed PopupUi scenes on Route.scene when the pairing is fixed;
## keep this for shell/content chosen at runtime.
class_name PopupDescriber extends Resource

@export var popup_title: String = "DEFAULT_POPUP_NAME"
@export var popup_name: StringName
@export var content: PackedScene

@export var size: Vector2 = Vector2(250, 250)
@export var position: Vector2 = Vector2(0.25, 0.25)
