extends "res://code/control.gd"

func key(k:Key)->void:
	match k:
		KEY_ESCAPE:
			cancel()
			show_help=false
			zoom=1.
			yaw=0.
			pitch=0.
		KEY_H,KEY_TAB:
			cancel()
			show_help=not show_help
		KEY_M:
			muted=not muted
			AudioServer.set_bus_mute(0,muted)
		KEY_F:
			var win:Window=get_window()
			win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		KEY_V:ui_off=not ui_off
		KEY_R:get_tree().reload_current_scene.call_deferred()
		KEY_C:
			if not show_help and lock<=0. and knocks.is_empty():resume()
		KEY_SPACE:
			if not show_help and lock<=0.:flip()
