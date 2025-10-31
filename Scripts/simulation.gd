extends Node

signal playing_changed(new_val:bool)
var playing : bool = true 
func pause():
	playing = false
	playing_changed.emit(playing)
func play():
	playing = true
	playing_changed.emit(playing)
