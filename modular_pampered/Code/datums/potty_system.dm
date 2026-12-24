#ifndef UNCONSCIOUS
#define UNCONSCIOUS 2
#endif

/datum/preference/toggle/potty_system
	category = PREFERENCE_CATEGORY_CHARACTER_BASICS
	savefile_key = "potty_system_enabled"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = TRUE // Set to FALSE if you want it opt-in by default


/datum/preference/toggle/potty_system/apply_to_human(mob/living/carbon/human/target, value)
	var/datum/component/continence/C = target.GetComponent(/datum/component/continence)
	if(C)
		C.enabled = value
		C.sync_condition_hud(target, C.get_worn_underwear(target))

/// Trait placeholders — swap these names to match your codebase's trait defines
#ifndef TRAIT_POTTY_TRAINED
#define TRAIT_POTTY_TRAINED "potty_trained"
#endif
#ifndef TRAIT_INCONTINENT
#define TRAIT_INCONTINENT "incontinent"
#endif

/datum/component/continence
	/// Master toggle synced from Character Setup preferences
	var/enabled = TRUE

	/// Current fill levels (0 to max)
	var/bladder = 0
	var/max_bladder = 100
	var/bowel = 0
	var/max_bowel = 100

	/// Fill rates per second
	var/bladder_rate = 0.8
	var/bowel_rate = 0.4

	/// Awareness / potty training level (100 = full control, 0 = none)
	var/continence = 100
	var/accident_count = 0
	var/diaper_use_count = 0

	/// Prevent warning spam
	var/warned_bladder_low = FALSE
	var/warned_bladder_high = FALSE
	var/warned_bowel_low = FALSE
	var/warned_bowel_high = FALSE

	/// Ensures sleep wake-up check only rolls once per full bladder/bowel cycle
	var/sleep_wake_rolled_bladder = FALSE
	var/sleep_wake_rolled_bowel = FALSE

	/// Voluntary action buttons
	var/datum/action/innate/use_bladder/bladder_action
	var/datum/action/innate/use_bowel/bowel_action

	/// HUD condition indicator (defined in diaper_hud.dm)
	var/obj/screen/diaper_condition/condition_hud

/datum/component/continence/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/carbon/human/owner = parent
	RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	RegisterSignal(owner, COMSIG_MOB_LOGIN, PROC_REF(on_login))

	if(owner.client?.prefs)
		enabled = owner.client.prefs.read_preference(/datum/preference/toggle/potty_system)

	// Apply starting trait adjustments
	if(HAS_TRAIT(owner, TRAIT_INCONTINENT))
		continence = 0
	else if(HAS_TRAIT(owner, TRAIT_POTTY_TRAINED))
		continence = 100

	// Grant voluntary verbs/actions
	bladder_action = new(owner, src)
	bladder_action.Grant(owner)
	bowel_action = new(owner, src)
	bowel_action.Grant(owner)

	sync_condition_hud(owner, get_worn_underwear(owner))

/datum/component/continence/Destroy(force)
	QDEL_NULL(bladder_action)
	QDEL_NULL(bowel_action)

	if(condition_hud)
		if(parent)
			var/mob/living/carbon/human/owner = parent
			owner.client?.screen -= condition_hud
		QDEL_NULL(condition_hud)

	return ..()

/datum/component/continence/proc/on_login(datum/source)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/owner = parent
	if(owner)
		sync_condition_hud(owner, get_worn_underwear(owner))

/datum/component/continence/proc/on_life(datum/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(!enabled)
		return

	var/mob/living/carbon/human/owner = parent
	if(owner.stat == DEAD)
		return

	var/rate_mult = (owner.stat == UNCONSCIOUS) ? 0.6 : 1.0
	bladder = min(max_bladder, bladder + (bladder_rate * rate_mult * seconds_per_tick))
	bowel = min(max_bowel, bowel + (bowel_rate * rate_mult * seconds_per_tick))

	// Dynamic trait overrides
	if(HAS_TRAIT(owner, TRAIT_INCONTINENT))
		continence = 0

	check_warnings(owner)

	// Bladder full check
	if(bladder >= max_bladder)
		if(owner.stat == UNCONSCIOUS && !sleep_wake_rolled_bladder)
			sleep_wake_rolled_bladder = TRUE
			if(prob(continence))
				owner.SetSleeping(0)
				to_chat(owner, span_userdanger("You jolt awake desperately needing to pee!"))
				return
		trigger_release(owner, is_bowel = FALSE, voluntary = FALSE)

	// Bowel full check
	if(bowel >= max_bowel)
		if(owner.stat == UNCONSCIOUS && !sleep_wake_rolled_bowel)
			sleep_wake_rolled_bowel = TRUE
			if(prob(continence))
				owner.SetSleeping(0)
				to_chat(owner, span_userdanger("You jolt awake desperately needing to go!"))
				return
		trigger_release(owner, is_bowel = TRUE, voluntary = FALSE)

/datum/component/continence/proc/check_warnings(mob/living/carbon/human/owner)
	if(owner.stat == UNCONSCIOUS)
		return

	// Low threshold (60%) — only reliable when continence >= 70
	if(bladder >= 60 && !warned_bladder_low)
		warned_bladder_low = TRUE
		if(continence >= 70 && prob(continence))
			to_chat(owner, span_notice("You start to feel like you need to pee."))

	if(bowel >= 60 && !warned_bowel_low)
		warned_bowel_low = TRUE
		if(continence >= 70 && prob(continence))
			to_chat(owner, span_notice("Your stomach gives a gentle rumble."))

	// High threshold (85%) — unreliable once continence drops
	if(bladder >= 85 && !warned_bladder_high)
		warned_bladder_high = TRUE
		if(prob(continence))
			to_chat(owner, span_warning("You really need to find a toilet!"))

	if(bowel >= 85 && !warned_bowel_high)
		warned_bowel_high = TRUE
		if(prob(continence))
			to_chat(owner, span_warning("You really need to go right now!"))

/datum/component/continence/proc/trigger_release(mob/living/carbon/human/owner, is_bowel = FALSE, voluntary = FALSE, used_toilet = FALSE)
	if(is_bowel)
		bowel = 0
		warned_bowel_low = FALSE
		warned_bowel_high = FALSE
		sleep_wake_rolled_bowel = FALSE
	else
		bladder = 0
		warned_bladder_low = FALSE
		warned_bladder_high = FALSE
		sleep_wake_rolled_bladder = FALSE

	// Clean toilet use restores awareness slightly
	if(used_toilet)
		if(!HAS_TRAIT(owner, TRAIT_INCONTINENT))
			continence = min(100, continence + 2)
		to_chat(owner, span_notice("You feel relieved."))
		sync_condition_hud(owner, get_worn_underwear(owner))
		return

	var/obj/item/under = get_worn_underwear(owner)
	var/is_diaper = is_absorbent_underwear(under)

	// Continence decay
	if(!HAS_TRAIT(owner, TRAIT_INCONTINENT))
		if(owner.stat == UNCONSCIOUS)
			accident_count++
			continence = max(0, continence - 15)
		else if(voluntary && is_diaper)
			diaper_use_count++
			continence = max(0, continence - 5)
		else
			accident_count++
			continence = max(0, continence - 12)

	// Messaging & item/turf hooks
	if(is_diaper)
		// Hook your diaper wetness/messiness var increment here
		if(owner.stat != UNCONSCIOUS)
			to_chat(owner, span_warning("Your [under.name] feels warmer..."))
	else
		var/turf/T = get_turf(owner)
		if(T)
			if(is_bowel)
				new /obj/effect/decal/cleanable/poop_accident(T)
			else
				new /obj/effect/decal/cleanable/pee_accident(T)

		if(under)
			if(owner.stat != UNCONSCIOUS)
				to_chat(owner, span_userdanger("You couldn't hold it—your [under.name] is soaked!"))
		else if(owner.stat != UNCONSCIOUS)
			to_chat(owner, span_userdanger("You couldn't hold it!"))

	sync_condition_hud(owner, under)

/datum/component/continence/proc/sync_condition_hud(mob/living/carbon/human/owner, obj/item/under)
	if(!owner || !owner.client || !owner.hud_used)
		return

	var/is_diaper = is_absorbent_underwear(under)
	if(!enabled || !is_diaper)
		if(condition_hud)
			owner.client.screen -= condition_hud
			QDEL_NULL(condition_hud)
		return

	if(!condition_hud)
		condition_hud = new()
		owner.client.screen |= condition_hud

	// Pull your diaper's actual wetness/messiness vars here
	condition_hud.sync_state(wetness_tier = 0, mess_tier = 0)

/// Returns whatever underwear item the mob is wearing (diaper, pull-up, or regular undies).
/// Swap `owner.w_uniform` if your fork uses a dedicated underwear slot.
/datum/component/continence/proc/get_worn_underwear(mob/living/carbon/human/owner)
	if(owner.w_uniform)
		return owner.w_uniform
	return null

/// Return TRUE for diapers or pull-ups so they absorb and track `diaper_use_count` differently from regular undies.
/datum/component/continence/proc/is_absorbent_underwear(obj/item/under)
	if(!under)
		return FALSE
	// Swap/expand these typepaths to match your diaper and pull-up items
	return istype(under, /obj/item/clothing/under/diaper)

// --- Voluntary Verb / Action Buttons ---

/datum/action/innate/use_bladder
	name = "Use Bladder"
	desc = "Relieve your bladder where you are."
	button_icon_state = "default"
	var/datum/component/continence/comp

/datum/action/innate/use_bladder/New(Target, datum/component/continence/C)
	. = ..()
	comp = C

/datum/action/innate/use_bladder/Activate()
	if(!comp || !comp.enabled || !ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	if(comp.bladder < 15)
		to_chat(H, span_notice("You don't need to pee right now."))
		return
	comp.trigger_release(H, is_bowel = FALSE, voluntary = TRUE, used_toilet = FALSE)

/datum/action/innate/use_bowel
	name = "Use Bowel"
	desc = "Relieve your bowels where you are."
	button_icon_state = "default"
	var/datum/component/continence/comp

/datum/action/innate/use_bowel/New(Target, datum/component/continence/C)
	. = ..()
	comp = C

/datum/action/innate/use_bowel/Activate()
	if(!comp || !comp.enabled || !ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	if(comp.bowel < 15)
		to_chat(H, span_notice("You don't need to go right now."))
		return
	comp.trigger_release(H, is_bowel = TRUE, voluntary = TRUE, used_toilet = FALSE)
