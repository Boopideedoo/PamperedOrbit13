/obj/item/clothing/mask/pacifier
	name = "Pacifier"
	desc = "A pacifier with a nipple to suckle on. Makes you sound like a toddler."
	icon = 'modular_pampered/icons/clothing/pacifier.dmi'
	worn_icon = 'modular_pampered/icons/clothing/pacifier_worn.dmi'

	icon_state = "pink_paci"
	worn_icon_state = "pink_paci_worn"
	inhand_icon_state = "pink_paci"
	slot_flags = ITEM_SLOT_MASK
	w_class = WEIGHT_CLASS_TINY
	var/modifies_speech = TRUE

/obj/item/clothing/mask/pacifier/Initialize(mapload, param_color)
	. = ..()
	var/static/list/dmi_colors = list("pink", "blue", "green", "yellow", "orange", "purple", "red", "grey")
	if(!param_color || !(param_color in dmi_colors))
		param_color = pick(dmi_colors)
	icon_state = "[param_color]_paci"
	worn_icon_state = "[param_color]_paci_worn"
	inhand_icon_state = "[param_color]_paci"

/obj/item/clothing/mask/pacifier/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_MASK && modifies_speech)
		RegisterSignal(user, COMSIG_MOB_SAY, PROC_REF(handle_pacitalk))

/obj/item/clothing/mask/pacifier/dropped(mob/user)
	. = ..()
	UnregisterSignal(user, COMSIG_MOB_SAY)

/obj/item/clothing/mask/pacifier/proc/handle_pacitalk(datum/source, list/speech_args)
	SIGNAL_HANDLER
	if(!modifies_speech)
		return

	var/message = speech_args[SPEECH_MESSAGE]
	if(!message || message[1] == "*")
		return

	var/list/words = splittext(message, " ")
	var/list/indices = list()
	for(var/i in 1 to words.len)
		indices += i

	for(var/i in 1 to round(words.len / 3))
		if(!indices.len)
			break
		var/idx = pick(indices)
		indices -= idx
		var/word = words[idx]
		if(findtext(word, "*") || findtext(word, ";") || findtext(word, ":"))
			continue
		if(length(word) > 3)
			words[idx] = copytext(word, 1, 2) + "..."

	message = words.Join(" ")
	message = replacetext(message, "want to", "wanna")
	message = replacetext(message, "bottle", "baba")
	message = replacetext(message, "diaper", "diapey")
	message = replacetext(message, "water", "wawa")
	message = replacetext(message, "what", "wuh")
	message = replacetext(message, "when", "wen")
	message = replacetext(message, "okay", "okee")
	message = replacetext(message, "with", "wiff")
	message = replacetext(message, "yeah", "yuh")
	message = replacetext(message, "nah", "nuh")
	message = replacetext(message, "but", "buh")
	message = replacetext(message, "my", "muh")
	message = replacetext(message, "the ", "da ")
	message = replacetext(message, "ally ", "awy ")
	message = replacetext(message, " no ", " nuh ")
	message = replacetext(message, " yes ", " yuh ")
	message = replacetext(message, "that", "dat")
	message = replacetext(message, "then", "den")
	message = replacetext(message, "this", "dis")
	message = replacetext(message, "th ", "f ")
	message = replacetext(message, "tt", "dd")
	message = replacetext(message, "ou", "oo")
	message = replacetext(message, "l", "w")
	message = replacetext(message, "r", "w")
	speech_args[SPEECH_MESSAGE] = lowertext(message)
