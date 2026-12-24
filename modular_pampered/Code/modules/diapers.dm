/obj/item/clothing/under/diaper
	name = "diaper"
	desc = "A protective garment."
	icon = 'modular_pampered/icons/incontinence/diaper.dmi'
	icon_state = "plain"
	w_class = WEIGHT_CLASS_NORMAL

	// Sprite / state configuration (matches your DMI naming)
	var/state_prefix = "plain"
	var/has_clean_state = FALSE
	var/has_under_state = FALSE
	var/can_full_state = TRUE

	// Runtime mess/capacity tracking (wire into your metabolism/leakage proc later)
	var/wetness = 0
	var/messiness = 0
	var/wet_threshold = 50
	var/mess_threshold = 50
	var/full_threshold = 100
	var/leaking = FALSE

/obj/item/clothing/under/diaper/proc/get_state_suffix()
	if(can_full_state && (wetness >= full_threshold || messiness >= full_threshold))
		return "_full"
	if(messiness >= mess_threshold)
		return "_messy"
	if(wetness >= wet_threshold)
		return "_wet"
	if(has_clean_state)
		return "_clean"
	if(has_under_state)
		return "_under"
	return ""

/obj/item/clothing/under/diaper/update_icon(updates = ALL, ...)
	. = ..()
	var/target_state = "[state_prefix][get_state_suffix()]"
	if(target_state in icon_states(icon))
		icon_state = target_state
	else if(state_prefix in icon_states(icon))
		icon_state = state_prefix



/obj/item/clothing/under/diaper/pullup
	name = "pull-up"
	state_prefix = "pullup"
	has_clean_state = TRUE
	can_full_state = FALSE

/obj/item/clothing/under/diaper/underwear
	name = "training underwear"
	state_prefix = "under"
	has_under_state = TRUE
	can_full_state = FALSE

// --- Standard Diapers

/obj/item/clothing/under/diaper/plain
	state_prefix = "plain"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/fish
	name = "fish diaper"
	state_prefix = "fish"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/skunk
	name = "skunk diaper"
	state_prefix = "skunk"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/template
	name = "template diaper"
	state_prefix = "template"
	can_full_state = FALSE

/obj/item/clothing/under/diaper/template/thick
	name = "thick template diaper"
	state_prefix = "template_thick"
	can_full_state = FALSE

/obj/item/clothing/under/diaper/camo
	name = "camo diaper"
	state_prefix = "camo"
	can_full_state = FALSE

/obj/item/clothing/under/diaper/jeans
	name = "jeans diaper"
	state_prefix = "jeans"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/princess
	name = "princess diaper"
	state_prefix = "princess"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/replica
	name = "replica diaper"
	state_prefix = "replica"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/nt
	name = "Nanotrasen diaper"
	state_prefix = "nt"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/hefter
	name = "Hefter diaper"
	state_prefix = "hefter"
	can_full_state = TRUE

/obj/item/clothing/under/diaper/hefter/alt
	name = "Hefter diaper"
	state_prefix = "hefter_alt"
	can_full_state = TRUE

// --- Department Diapers

/obj/item/clothing/under/diaper/department
	abstract_type = /obj/item/clothing/under/diaper/department
	can_full_state = FALSE // Flip per subtype if its DMI has *_full

/obj/item/clothing/under/diaper/department/sec
	name = "security diaper"
	state_prefix = "sec"

/obj/item/clothing/under/diaper/department/supply
	name = "supply diaper"
	state_prefix = "supply"

/obj/item/clothing/under/diaper/department/engineering
	name = "engineering diaper"
	state_prefix = "engineering"

/obj/item/clothing/under/diaper/department/atmos
	name = "atmospherics diaper"
	state_prefix = "atmos"

/obj/item/clothing/under/diaper/department/med
	name = "medical diaper"
	state_prefix = "med"

/obj/item/clothing/under/diaper/department/service
	name = "service diaper"
	state_prefix = "service"

/obj/item/clothing/under/diaper/department/hydroponics
	name = "hydroponics diaper"
	state_prefix = "hydroponics"

/obj/item/clothing/under/diaper/department/science
	name = "science diaper"
	state_prefix = "science"

/obj/item/clothing/under/diaper/department/miner
	name = "miner diaper"
	state_prefix = "miner"

/obj/item/clothing/under/diaper/department/miner/thick
	name = "thick miner diaper"
	state_prefix = "miner_thick"

/obj/item/clothing/under/diaper/department/ashwalker
	name = "ashwalker diaper"
	state_prefix = "ashwalker"

/obj/item/clothing/under/diaper/department/space
	name = "space diaper"
	state_prefix = "space"

// --- Misc Diapers

/obj/item/clothing/under/diaper/power_game
	name = "power game diaper"
	state_prefix = "power_game"

/obj/item/clothing/under/diaper/starkiss
	name = "Starkiss diaper"
	state_prefix = "starkiss"

/obj/item/clothing/under/diaper/sm
	name = "SM diaper"
	state_prefix = "sm"

/obj/item/clothing/under/diaper/wind
	name = "wind diaper"
	state_prefix = "wind"

/obj/item/clothing/under/diaper/classics
	name = "classic diaper"
	state_prefix = "classics"

/obj/item/clothing/under/diaper/swaddle
	name = "swaddle"
	state_prefix = "swaddles"

/obj/item/clothing/under/diaper/bee
	name = "bee diaper"
	state_prefix = "bee"
