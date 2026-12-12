class_name CropData
extends Resource
## Data definition for a multi-stage 3D farm crop.

@export var id: String = ""
@export var display_name: String = ""
@export var seed_id: String = ""
@export var seed_cost: int = 10
@export var sell_price: int = 20
@export var days_to_grow: int = 2
@export var regrows: bool = false
@export var regrow_days: int = 2
@export var unlock_zone: int = 1
@export var stage_paths: Array[String] = []
@export var harvested_mesh_path: String = ""
@export var crop_scale: Vector3 = Vector3.ONE
@export var stage_y_offsets: Array[float] = [0.0, 0.0, 0.0, 0.0]
@export var cluster_count: int = 1
@export var stamina_restore: int = 4
@export var description: String = ""
