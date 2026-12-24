// diaper_hud.dm — UI/HUD condition indicator for diaper/pull-up state

/obj/screen/diaper_condition
	name = "Diaper Condition"
	icon = 'modular_pampered/icons/incontinence/diapercondition.dmi' // match repo icon root
	icon_state = "clean"
	screen_loc = ui_inventory // swap to your HUD/alert slot define (e.g., ui_health / custom HUD anchor)
	mouse_opacity = MOUSE_OPACITY_ICON

/obj/screen/diaper_condition/proc/sync_state(wetness_tier = 0, mess_tier = 0)
	// Swap these state names to match what's actually inside diapercondition.dmi
	if(mess_tier >= 2)
		icon_state = "messed_heavy"
	else if(mess_tier >= 1)
		icon_state = "messed"
	else if(wetness_tier >= 2)
		icon_state = "wet_heavy"
	else if(wetness_tier >= 1)
		icon_state = "wet"
	else
		icon_state = "clean"
