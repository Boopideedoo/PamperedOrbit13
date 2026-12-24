// accident_effects.dm — Floor decals and visual effects for continence accidents

/obj/effect/decal/cleanable/pee_accident
	name = "puddle"
	desc = "Well the janitor may need another mop."
	icon = 'modular_pampered/icons/incontinence/accidents.dmi' // match to your repo's icon root
	icon_state = "peepee" // swap to exact pee state inside accidents.dmi
	layer = BELOW_OBJ_LAYER

/obj/effect/decal/cleanable/poop_accident
	name = "mess"
	desc = "Eww someone didnt make it to the potty!"
	icon = 'modular_pampered/icons/incontinence/poop.dmi' // match to your repo's icon root
	icon_state = "pooplogmed" // fallback state
	layer = BELOW_OBJ_LAYER
	var/static/list/log_states = list(
		"pooplogmed", // swap to your 3 log states in poop.dmi
		"pooplogsmall",
		"pooplogbig",
	)
	var/static/list/stain_states = list(
		"stains", // swap to your 2 stain states in poop.dmi
		"hyper-stains",
	)

/obj/effect/decal/cleanable/poop_accident/Initialize(mapload)
	. = ..()
	var/list/all_states = log_states + stain_states
	if(length(all_states))
		icon_state = pick(all_states)
