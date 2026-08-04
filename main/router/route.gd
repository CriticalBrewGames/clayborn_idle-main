class_name Route
extends Resource

enum CachePolicy {
	KEEP_IF_PROCESSING,
	ALWAYS_FREE,
	ALWAYS_KEEP,
}

@export var id: StringName
@export var scene: PackedScene
@export var deps: Array[StringName] = []
@export var aliases: Array[StringName] = []
@export var cache_policy: CachePolicy = CachePolicy.KEEP_IF_PROCESSING
