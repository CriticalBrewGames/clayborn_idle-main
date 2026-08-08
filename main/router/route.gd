class_name Route
extends Resource

enum CachePolicy {
	KEEP_IF_PROCESSING,
	ALWAYS_FREE,
	ALWAYS_KEEP,
}

enum RouteType {
	SCENE,
	POPUP,
	CHROME,
}

@export var id: StringName
## Packed presenter+UI (chrome/content) or packed PopupUi→InjectableScene→content (popups).
@export var scene: PackedScene
## Optional. Runtime popup assembly metadata; also applied to packed popups for title/size/name.
@export var popup_describer: PopupDescriber
@export var deps: Array[StringName] = []
@export var aliases: Array[StringName] = []
@export var route_type: RouteType
@export var cache_policy: CachePolicy = CachePolicy.KEEP_IF_PROCESSING
## Optional. Runtime presenter+UI mount via SceneFactory.mount_ui — unused when `scene` is already packed.
@export var presenter: Script

var is_popup: bool:
	get:
		return route_type == RouteType.POPUP

var is_chrome: bool:
	get:
		return route_type == RouteType.CHROME
