extends Node2D

# Different ways the clock can determine its starting time.
enum StartTimeMode {
	SYSTEM_TIME, # Uses the computer's current system time.
	RANDOM_TIME, # Starts at a random time.
	FIXED_TIME,  # Starts at a manually specified fixed time.
	OFFSET_TIME, # Uses system time plus an offset.
}

## Speed multiplier for time progression.
## 1.0 = normal speed
## 2.0 = twice as fast
## -1.0 = runs backwards
@export var time_scale := 1.0

## Determines how the clock initializes its time.
@export var start_time := StartTimeMode.SYSTEM_TIME

# Settings used for FIXED_TIME or OFFSET_TIME modes.
@export_group("Fixed or Offset Start Time")

## Hour adjustment or fixed hour value.
@export_range(-11, 11) var start_hour := 0

## Minute adjustment or fixed minute value.
@export_range(0, 59) var start_minute := 0

## Second adjustment or fixed second value.
@export_range(0, 59) var start_second := 0

# Stores total elapsed time in seconds.
var seconds := 0.0

# References to the clock hand nodes.
@onready var second_arm := $SecondArm as Node2D
@onready var minute_arm := $MinuteArm as Node2D
@onready var hour_arm := $HourArm as Node2D


func _ready() -> void:
	
	# RANDOM_TIME mode:
	# Picks a random time between 0 and 12 hours (43200 seconds).
	if start_time == StartTimeMode.RANDOM_TIME:
		seconds = randf_range(0.0, 43200.0)
	
	else:
		
		# SYSTEM_TIME or OFFSET_TIME:
		# Load the current computer system time.
		if start_time != StartTimeMode.FIXED_TIME:
			var current_time := Time.get_time_dict_from_system()
			
			# Convert hours, minutes, and seconds into total seconds.
			seconds = float(
					current_time.second +
					current_time.minute * 60 +
					current_time.hour * 3600
			)
		
		# FIXED_TIME or OFFSET_TIME:
		# Apply custom time values or offsets.
		if start_time != StartTimeMode.SYSTEM_TIME:
			seconds += start_second + start_minute * 60 + start_hour * 3600


func _process(delta: float) -> void:
	
	# Advance the clock every frame based on delta time.
	seconds += delta * time_scale

	# Rotate the second hand.
	# TAU = full circle in radians (equivalent to 360 degrees).
	second_arm.rotation = fmod(seconds, 60.0) * TAU / 60.0

	# Rotate the minute hand.
	minute_arm.rotation = fmod(seconds / 60.0, 60.0) * TAU / 60.0

	# Rotate the hour hand.
	hour_arm.rotation = fmod(seconds / 3600.0, 12.0) * TAU / 12.0
