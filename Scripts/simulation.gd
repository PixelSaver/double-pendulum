extends Node

# Playing
signal playing_changed(new_val:bool)
var playing : bool = false
func pause_play():
	playing = !playing
	playing_changed.emit(playing)

# Simulation
var sim_fps : float = 120
signal step_sim
func step_simulation():
	step_sim.emit()
