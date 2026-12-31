class_name Job
extends Resource
## One voyage: where it is, what to fetch, what it pays, and what it can be sold for.


@export var zone: String = ""
@export var title: String = ""
@export var cargo: String = ""
@export var pay: int = 0
@export var trades: PackedStringArray = PackedStringArray()
var holder: String = ""
