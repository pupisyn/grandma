-- EVERYTHING YOU CAN WEAR: what it's called, how rare it is and where it comes from. Also the cases, their odds and the daily shelf.
-- Buttons are only ever earned by playing. They are never sold for Robux, and neither is anything in here. Please keep it that way:
-- if Buttons (or cases) ever cost real money, Roblox's rules for paid random items apply.
local C = {}
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

-- how rare. price = on the daily shelf. back = Buttons you get if a case gives you one you've already got
C.Rarity = {
	common = { key = "common", name = "Common", order = 1, colour = rgb(170, 186, 204), price = 120, back = 40 },
	uncommon = { key = "uncommon", name = "Uncommon", order = 2, colour = rgb(88, 206, 120), price = 260, back = 80 },
	rare = { key = "rare", name = "Rare", order = 3, colour = rgb(74, 150, 255), price = 600, back = 180 },
	epic = { key = "epic", name = "Epic", order = 4, colour = rgb(186, 92, 255), price = 1400, back = 420 },
	legendary = { key = "legendary", name = "Legendary", order = 5, colour = rgb(255, 176, 48), price = 3500, back = 1000 },
	house = { key = "house", name = "FULL HOUSE", order = 6, colour = rgb(255, 56, 88), back = 4000 }, -- ultra rare. Never on the shelf
}
C.Order = { "common", "uncommon", "rare", "epic", "legendary", "house" }
C.Slots = { { "skin", "Skins" }, { "head", "Heads" }, { "back", "Backs" }, { "pet", "Followers" }, { "trail", "Trails" }, { "torch", "Torches" }, { "emote", "Emotes" } }

-- { id, rarity, name, note, more }. more.from = "free", "hard", "nightmare" or "badge" (with badge = its key).
-- more.cover = "hat" (flattens your hair) or "all" (hides it). more.full = the skin covers your whole head, so heads don't show
local function list(slot, rows)
	local out = {}
	for _, r in rows do
		local item = { id = r[1], slot = slot, rarity = r[2], name = r[3], note = r[4] }
		for k, v in r[5] or {} do item[k] = v end
		table.insert(out, item)
	end
	return out
end
local HAT, ALL, FULL = { cover = "hat" }, { cover = "all" }, { full = true }
local sets = {
	list("skin", {
		{ "skin_pyjamas", "common", "Bedtime Blues", "Everybody starts in their pyjamas.", { from = "free" } },
		{ "skin_jam", "common", "Jam Tarts", "Hearts all over. So sweet. So sticky." },
		{ "skin_dots", "common", "Dotty", "After Dot. She'd have loved these." },
		{ "skin_school", "common", "Morwen Primary", "Late. Very late." },
		{ "skin_mac", "common", "Yellow Mac", "It's only a bit of rain." },
		{ "skin_dungarees", "common", "Dungarees", "Two pockets. One has something in it." },
		{ "skin_kit", "common", "Sunday League", "Number 32. There's always a space on the team." },
		{ "skin_jumper", "common", "Nan's Jumper", "It's a sheep. She did her best." },
		{ "skin_gown", "common", "Dressing Gown", "For creeping about at three in the morning." },
		{ "skin_bobble", "common", "Wrapped Up Warm", "You'll thank her later." },
		{ "skin_chef", "uncommon", "Tiny Cook", "Don't ask what's in the stew." },
		{ "skin_pirate", "uncommon", "Cabin Boy", "The leg's a real one. Just not his." },
		{ "skin_detective", "uncommon", "Little Inspector", "Thirty-one missing. One very nice old lady." },
		{ "skin_fire", "uncommon", "Fire Brigade", "Turned up in 1931. Found nothing to put out." },
		{ "skin_caretaker", "uncommon", "Mini Whitlock", "Keys for every door but one." },
		{ "skin_bee", "uncommon", "Bumble", "Buzzes when you're nervous." },
		{ "skin_ladybird", "uncommon", "Ladybird", "Fly away home. No, really. Fly." },
		{ "skin_frog", "uncommon", "Pond Life", "Warm. Damp. Happy." },
		{ "skin_bunny", "uncommon", "Flopsy", "Good ears. You'll hear her coming." },
		{ "skin_dino", "rare", "Dinosaur Onesie", "Rawr means help." },
		{ "skin_shark", "rare", "Eaten By A Shark", "Getting better already." },
		{ "skin_scarecrow", "rare", "Scarecrow", "The crow isn't scared. The crow is in charge." },
		{ "skin_skeleton", "rare", "Glow Bones", "Lovely bone structure." },
		{ "skin_astronaut", "rare", "Space Cadet", "In space, no one can call your number." },
		{ "skin_knight", "rare", "Sir Colander", "The whole kitchen, against one old lady." },
		{ "skin_ninja", "rare", "Quiet As A Mouse", "You didn't see anything." },
		{ "skin_vampire", "rare", "Little Count", "One! One bingo ball! Ha ha ha!" },
		{ "skin_mummy", "rare", "Loo Roll Mummy", "Nobody can find the end." },
		{ "skin_bingo", "rare", "Eighty-Eight", "Rolls downhill beautifully." },
		{ "skin_red", "rare", "Little Red", "Off to Grandma's with a basket. What could go wrong?" },
		{ "skin_ghost", "epic", "Under The Sheet", "Who's under there? ...Nobody's under there.", FULL },
		{ "skin_diver", "epic", "Deep Sea Kid", "The cellar floods, you know.", FULL },
		{ "skin_tin", "epic", "Tin Toy", "Wind it up and stand well back." },
		{ "skin_plague", "epic", "Plague Doctor", "The doctor will see you now. Through the walls." },
		{ "skin_teddy", "epic", "Mr Buttons", "Loved to bits. Mostly to bits." },
		{ "skin_doll", "epic", "Dropped Doll", "There's something in there, and it's awake." },
		{ "skin_yarn", "epic", "Unravelled", "She started knitting you in 1931." },
		{ "skin_jack", "epic", "Jack In The Box", "Pop goes the... don't turn the handle." },
		{ "skin_candle", "epic", "Night Light", "Don't blow it out." },
		{ "skin_toadstool", "epic", "Toadstool", "Glows a bit. That's probably fine." },
		{ "skin_wolf", "epic", "What Big Eyes", "All the better to see you with, my dear." },
		{ "skin_jelly", "epic", "Wibble", "Set in the fridge overnight. It was dark in there." },
		{ "skin_mabel", "legendary", "Mini Mabel", "Watch your eyes when you run." },
		{ "skin_lava", "legendary", "Volcano Child", "Do NOT hug." },
		{ "skin_galaxy", "legendary", "Made Of Night", "Two planets, one child, no bedtime." },
		{ "skin_gold", "legendary", "Solid Gold", "Heavier than it looks." },
		{ "skin_telly", "legendary", "Saturday Night Telly", "Three channels. You won't like channel three.", FULL },
		{ "skin_shadow", "legendary", "Your Own Shadow", "It's been behind you the whole time." },
		{ "skin_clock", "legendary", "Grandfather Clock", "Tells the right time. It's later than you think.", FULL },
		{ "skin_wardrobe", "legendary", "Something In The Wardrobe", "The best hiding place is a wardrobe. Be the wardrobe.", FULL },
		{ "skin_32", "house", "Number Thirty-Two", "The empty chair was always yours." },
		{ "skin_dollhouse", "house", "The Little House", "Look in the windows. She's in.", FULL },
		{ "skin_thing", "house", "The Thing, Junior", "She's so proud of you." },
		{ "skin_fuse", "epic", "Blown Fuse", "Did somebody fix the fuse box with their fingers?", { from = "hard" } },
		{ "skin_storm", "legendary", "Storm Chaser", "Brings its own weather.", { from = "hard" } },
		{ "skin_cage", "legendary", "Cage Breaker", "The balls are still going round in there.", { from = "hard" } },
		{ "skin_nightmare", "legendary", "Sleep Tight", "Don't let the bed bugs bite. Or this.", { from = "nightmare" } },
		{ "skin_sweetpea", "legendary", "Sweetpea", "They grow lovely in the cellar.", { from = "nightmare" } },
		{ "skin_31", "house", "Thirty-One Souls", "One button from every coat. They all say hello.", { from = "nightmare", full = true } },
	}),
	list("head", {
		{ "hat_party", "common", "Last Party Hat", "The streamers haven't stopped." },
		{ "hat_beanie", "common", "Nan's Bobble Hat", "Knitted two sizes too keen.", HAT },
		{ "head_bow", "common", "Great Big Bow", "You've been gift wrapped." },
		{ "head_cap", "common", "Backwards Cap", "Down with the kids.", HAT },
		{ "head_daisy", "common", "Daisy Chain", "She loves me, she loves me not..." },
		{ "hat_bun", "uncommon", "Grandma's Bun", "With her needles still in.", HAT },
		{ "hat_specs", "uncommon", "Caller's Spectacles", "The lenses catch every light." },
		{ "hat_bonnet", "uncommon", "Great Granny Bonnet", "Frills. So many frills.", HAT },
		{ "head_topper", "uncommon", "Undertaker's Topper", "He won't be needing it.", HAT },
		{ "head_cosy", "uncommon", "Tea Cosy", "Keeps your brain at a nice drinking temperature.", HAT },
		{ "head_plunger", "uncommon", "Direct Hit", "We've tried pulling.", HAT },
		{ "head_propeller", "uncommon", "Propeller Cap", "Run faster. Go on. Faster.", HAT },
		{ "hat_candles", "rare", "Candle Crown", "Mind your fringe." },
		{ "head_headphones", "rare", "Bingo FM", "All the numbers, all night long." },
		{ "head_pumpkin", "rare", "Pumpkin Head", "Grown in the vegetable patch. Fed on what?", ALL },
		{ "head_antlers", "rare", "Fairy Light Antlers", "Batteries not included. Batteries not needed." },
		{ "head_cake", "rare", "Birthday Tomorrow", "Happy ninetieth. Again.", HAT },
		{ "head_fishbowl", "rare", "Goldfish Bowl", "They keep asking who you are." },
		{ "head_hen", "rare", "Broody", "Don't get up. She's sitting.", HAT },
		{ "hat_crown", "epic", "Bingo Crown", "Eyes down, your majesty." },
		{ "hat_mask", "epic", "Cracked Doll Face", "It was smiling when we found it." },
		{ "head_teapot", "epic", "Short And Stout", "Here is your handle. Here is your spout. Here she is.", HAT },
		{ "head_jellyfish", "epic", "Night Jelly", "It breathes when you do.", HAT },
		{ "head_cuckoo", "epic", "Cuckoo", "On the hour. And whenever it feels like it.", HAT },
		{ "head_lighthouse", "epic", "Lighthouse", "To keep things away. Or bring them in.", HAT },
		{ "hat_tv", "legendary", "Closedown Telly", "Programmes have ended.", ALL },
		{ "head_eye", "legendary", "She's Watching", "It never blinks. It blinked!", HAT },
		{ "head_blueflame", "legendary", "Crown Of Cold Fire", "Burns at minus thirty-one.", HAT },
		{ "head_carousel", "house", "The Last Carousel", "Still turning. Still full. Still nobody on it.", HAT },
		{ "head_blackhole", "house", "Where Buttons Go", "So THAT'S where they went." },
		{ "hat_rosette", "rare", "First Prize Rosette", "Everyone got out.", { from = "badge", badge = "CleanGetaway" } },
		{ "hat_halo", "epic", "Martyr's Halo", "You stayed behind.", { from = "badge", badge = "Martyr" } },
		{ "hat_ember", "epic", "Ember Crown", "What's left of the cage.", { from = "badge", badge = "CageBreaker", cover = "hat" } },
		{ "hat_horns", "legendary", "Nightmare Horns", "Grown, not bought.", { from = "badge", badge = "Nightmare" } },
		{ "head_siren", "rare", "Flood Warning", "MOVE TO HIGHER GROUND.", { from = "hard", cover = "hat" } },
		{ "head_rod", "epic", "Lightning Rod", "Somebody has to stand in the middle of the field.", { from = "hard", cover = "hat" } },
		{ "head_teeth", "rare", "The Tooth Fairy", "She paid for every one of them.", { from = "nightmare", cover = "hat" } },
		{ "head_peekaboo", "epic", "Guess Who", "Cold hands. Very cold hands.", { from = "nightmare" } },
	}),
	list("back", {
		{ "back_satchel", "common", "School Satchel", "Three books, none of them returned." },
		{ "back_teddy", "common", "Piggyback Ted", "He watches your back. It's his job." },
		{ "back_brolly", "common", "Grandad's Brolly", "Never seen it open. Don't want to." },
		{ "back_balloon", "uncommon", "One Red Balloon", "It was tied to the gate, waiting for you." },
		{ "back_snail", "uncommon", "Snail Shell", "Nobody's home." },
		{ "back_needles", "uncommon", "Big Needles", "For big jumpers." },
		{ "hat_scarf", "rare", "The Endless Scarf", "Nobody found the other end." },
		{ "hat_jar", "rare", "Jar of Buttons", "One from every coat." },
		{ "hat_key", "rare", "Wind-up Child", "Who keeps winding it?" },
		{ "hat_lantern", "rare", "Lamplighter's Pole", "Swings as you walk." },
		{ "back_batwings", "rare", "Attic Wings", "There were more up there before." },
		{ "back_quilt", "rare", "Patchwork Cape", "Every patch was somebody's favourite." },
		{ "hat_spider", "epic", "Widow's Legs", "Eight of them. They practise." },
		{ "back_band", "epic", "One Kid Band", "The worst possible thing to wear while hiding." },
		{ "back_jetpack", "epic", "Hairdryer Jetpack", "Three speeds: warm, hot, gone." },
		{ "back_coffin", "epic", "Room For One More", "Knock knock." },
		{ "back_paper", "epic", "Paper Angel", "Keep away from the damp. And the scissors." },
		{ "hat_moth", "legendary", "Wardrobe Moth Wings", "Fed on a hundred cardigans." },
		{ "back_clockwings", "legendary", "Clockwork Wings", "Flies for exactly eight minutes." },
		{ "back_tentacles", "legendary", "Something In My Bag", "It ate my homework." },
		{ "back_phoenix", "house", "Firebird", "You can't burn what's already on fire." },
		{ "hat_32", "epic", "Seat 32", "Your chair comes with you.", { from = "badge", badge = "Family" } },
		{ "hat_web", "rare", "Yarn Cocoon", "She never quite let go.", { from = "badge", badge = "RedHanded" } },
		{ "back_blown", "rare", "Inside Out", "There goes the umbrella.", { from = "hard" } },
		{ "back_generator", "legendary", "Storm In A Suitcase", "The fuse box could have used one of these.", { from = "hard" } },
		{ "back_hands", "legendary", "Grandma's Got You", "She's right behind you. Always.", { from = "nightmare" } },
	}),
	list("pet", {
		{ "pet_duck", "common", "One Little Duck", "Number two. Never far behind." },
		{ "pet_mouse", "common", "Cellar Mouse", "Knows all the holes in the walls." },
		{ "hat_yarnball", "uncommon", "Runaway Yarn", "It follows you. Don't pull it." },
		{ "pet_towel", "uncommon", "Tea Towel Ghost", "Died doing the drying up." },
		{ "pet_toast", "uncommon", "Runaway Toast", "Always lands butter side up. Unnatural." },
		{ "hat_raven", "rare", "Reg's Raven", "Watches behind you." },
		{ "pet_frog", "rare", "King Of The Pond", "Would like his crown polishing." },
		{ "pet_bat", "rare", "Attic Bat", "Hangs about." },
		{ "pet_teapot", "rare", "Walking Teapot", "It ran away from the kitchen. Wouldn't you?" },
		{ "hat_cat", "epic", "Ghost of Tibbles", "Purrs. Cold round the ankles." },
		{ "pet_ufo", "epic", "Biscuit Tin From Mars", "Take me to your custard cream." },
		{ "pet_dolly", "epic", "Dolly", "Where's the rest of you, Dolly?" },
		{ "hat_orbit", "legendary", "Lucky Numbers", "They chose you." },
		{ "pet_dragon", "legendary", "Kettle Dragon", "Boils in eleven seconds." },
		{ "pet_mabel", "house", "Pocket Grandma", "She's knitting something. It's your size." },
		{ "pet_spark", "epic", "Ball Lightning", "Came in through the keyhole. Won't leave.", { from = "hard" } },
		{ "pet_hand", "epic", "The Other Hand", "On the one hand, it's very helpful...", { from = "nightmare" } },
	}),
	list("trail", {
		{ "trail_mud", "common", "Muddy Slippers", "All over her clean floor." },
		{ "trail_flour", "common", "Flour Feet", "Somebody's been in the pantry." },
		{ "trail_crumbs", "common", "Biscuit Crumbs", "So you can find your way back." },
		{ "trail_petals", "uncommon", "Sweetpeas", "Pretty. Don't look where they come from." },
		{ "trail_bubbles", "uncommon", "Bath Night", "Behind the ears as well." },
		{ "trail_leaves", "uncommon", "Always Autumn", "It's always October somewhere." },
		{ "trail_ink", "uncommon", "Dabber Feet", "Splat. Splat. Splat." },
		{ "trail_buttons", "rare", "Hole In My Pocket", "They're not real ones. Don't get excited." },
		{ "trail_hearts", "rare", "Soppy", "Yuck." },
		{ "trail_snow", "rare", "Cold Feet", "Second thoughts about the cellar?" },
		{ "trail_stars", "epic", "Stardust", "Make a wish. Make it quick." },
		{ "trail_balls", "epic", "Runaway Numbers", "Somebody left the cage open." },
		{ "trail_echo", "epic", "A Moment Ago", "You were there. And there. And there." },
		{ "trail_fire", "legendary", "Hot Foot", "Ooh. Ow. Ooh. Ow." },
		{ "trail_rainbow", "legendary", "After The Storm", "There's no gold at the end. We checked." },
		{ "trail_gold", "house", "Everything You Touch", "Careful who you hug." },
		{ "trail_lightning", "epic", "Struck Twice", "It does, actually.", { from = "hard" } },
		{ "trail_hands", "legendary", "They Want You Back", "Don't stop walking.", { from = "nightmare" } },
	}),
	list("torch", {
		{ "torch_warm", "common", "Old Torch", "Smells of the drawer it came from.", { from = "free", colour = { 255, 236, 200 } } },
		{ "torch_pink", "common", "Sweetpea Torch", "She grew the colour herself.", { colour = { 255, 160, 210 } } },
		{ "torch_green", "common", "Stew Torch", "Don't ask what's in the lens.", { colour = { 160, 255, 150 } } },
		{ "torch_blue", "common", "Moonlight Torch", "Cold and clear.", { colour = { 150, 190, 255 } } },
		{ "torch_lemon", "common", "Lemon Drop Torch", "Makes your eyes water.", { colour = { 255, 244, 120 } } },
		{ "torch_teal", "uncommon", "Duck Pond Torch", "Two little ducks had it last.", { colour = { 90, 240, 220 } } },
		{ "torch_gold", "uncommon", "Brass Band Torch", "Polished every Sunday.", { colour = { 255, 190, 80 } } },
		{ "torch_bonfire", "uncommon", "Bonfire Night Torch", "Crackles a bit.", { colour = { 255, 150, 70 }, effect = "fire" } },
		{ "torch_violet", "rare", "Seance Torch", "Tuesdays, after bingo.", { colour = { 190, 120, 255 } } },
		{ "torch_white", "rare", "Dentist's Torch", "Open wide.", { colour = { 240, 250, 255 } } },
		{ "torch_party", "epic", "School Disco Torch", "Every colour there is, one after another.", { colour = { 255, 120, 220 }, effect = "party" } },
		{ "torch_wish", "legendary", "Shooting Star Torch", "Gold, then silver, then gone.", { colour = { 255, 226, 150 }, effect = "wish" } },
		{ "torch_red", "legendary", "Nightmare Torch", "Still warm.", { from = "badge", badge = "Nightmare", colour = { 255, 70, 60 } } },
		{ "torch_storm", "rare", "Sheet Lightning Torch", "One... two... three...", { from = "hard", colour = { 170, 214, 255 }, effect = "storm" } },
		{ "torch_heart", "rare", "Somebody's Heartbeat", "Whose is it, though?", { from = "nightmare", colour = { 255, 60, 80 }, effect = "heart" } },
	}),
	list("emote", { -- (what they do is in GrandmaEmotes)
		{ "emote_wave", "common", "Coo-ee!", "Give us a wave, then.", { from = "free" } },
		{ "emote_point", "common", "It Was Them", "Never you. Always them." },
		{ "emote_laugh", "common", "Fit Of Giggles", "The worst time. The very worst time." },
		{ "emote_cheer", "common", "Hip Hip", "Somebody got a line." },
		{ "emote_dance", "uncommon", "Village Disco", "Every other Saturday. Bring your own pop." },
		{ "emote_dance2", "uncommon", "Two Left Feet", "And one of them isn't yours." },
		{ "emote_dance3", "uncommon", "Conga For One", "It'll catch on." },
		{ "emote_gran", "rare", "Ooh, Me Back", "You do a very good her. Too good." },
		{ "emote_tea", "rare", "Nice Cup Of Tea", "There's always time. There isn't, but there is." },
		{ "emote_sleep", "rare", "Forty Winks", "Sleep tight. Don't let the... you know." },
		{ "emote_dab", "rare", "The Dabber", "Eyes down, arms up." },
		{ "emote_house", "epic", "HOUSE!", "The most annoying noise in the hall." },
		{ "emote_haunt", "epic", "Not All There", "You're fine. You're just a bit floaty." },
		{ "emote_tantrum", "epic", "Not Fair", "One number off. ONE." },
		{ "emote_thing", "legendary", "Down On All Eights", "She's been giving you lessons." },
		{ "emote_fireworks", "legendary", "Bonfire Night", "Stand well back. No, further." },
		{ "emote_ride", "house", "The Last Bus Home", "All aboard. There's only room for you." },
		{ "emote_lightning", "epic", "Struck Thrice", "Hold still. Arms up. Perfect.", { from = "hard" } },
		{ "emote_hands", "legendary", "Dragged Under", "They only want to show you something.", { from = "nightmare" } },
		{ "emote_bow", "legendary", "Take A Bow", "You've seen every way it ends.", { from = "badge", badge = "AllEndings" } },
		{ "emote_torment", "house", "Eyes Down", "Nobody beats her. You beat her.", { from = "badge", badge = "Torment" } },
	}),
}
C.Items, C.byId = {}, {}
for _, set in sets do
	table.sort(set, function(a, b) local x, y = C.Rarity[a.rarity].order, C.Rarity[b.rarity].order if (a.from == "free") ~= (b.from == "free") then return a.from == "free" end if x ~= y then return x < y end return a.id < b.id end)
	for _, item in set do table.insert(C.Items, item) C.byId[item.id] = item end
end
function C.item(id) return C.byId[id] end
function C.rarity(item) return C.Rarity[item.rarity] end
C.FREE = { skin = "skin_pyjamas", torch = "torch_warm" } -- what you wear when you've taken everything off

---------------------------------------------------------------- CASES. The odds are per cent, and every case adds up to exactly 100
C.Cases = {
	{ id = "tin", name = "Biscuit Tin", price = 150, daily = true, note = "A bit of everything. It never has biscuits in it.", odds = { common = 54, uncommon = 28, rare = 13, epic = 4, legendary = 0.9, house = 0.1 }, colour = rgb(70, 120, 190) },
	{ id = "suitcase", name = "Unclaimed Suitcase", price = 400, slots = { skin = true }, note = "Skins only. Left on the 18:31.", odds = { common = 18, uncommon = 38, rare = 28, epic = 12.5, legendary = 3, house = 0.5 }, colour = rgb(150, 96, 56) },
	{ id = "handbag", name = "Grandma's Handbag", price = 400, slots = { head = true, back = true, pet = true, trail = true, torch = true, emote = true }, note = "Heads, backs, followers, trails, torches and emotes. Don't let her catch you.", odds = { common = 18, uncommon = 38, rare = 28, epic = 12.5, legendary = 3, house = 0.5 }, colour = rgb(150, 40, 60) },
	{ id = "cage", name = "The Great Cage", price = 1800, note = "Only the good stuff. Spin it and see.", odds = { rare = 52, epic = 34, legendary = 12, house = 2 }, colour = rgb(206, 168, 88) },
	{ id = "storm", name = "Storm Crate", crate = "storm", from = "hard", note = "Washed up after the flood. Nothing in here comes from anywhere else.", how = "Escape on HARD to win one", short = "Win them on HARD", odds = { rare = 52, epic = 34, legendary = 14 }, colour = rgb(70, 160, 220) },
	{ id = "nightmare", name = "Nightmare Crate", crate = "nightmare", from = "nightmare", note = "It was on the end of your bed. Nothing in here comes from anywhere else.", how = "Escape on NIGHTMARE to win one", short = "Win them on NIGHTMARE", odds = { rare = 46, epic = 33, legendary = 18, house = 3 }, colour = rgb(190, 30, 50) },
}
C.PITY = 40 -- open this many cases without a Legendary, and the next one is
C.CRATE_PITY = 8
function C.case(id) for _, c in C.Cases do if c.id == id then return c end end return nil end
-- everything that can come out of a case: { rarity = { item, item... } }
function C.inside(case)
	local out = {}
	for _, item in C.Items do
		if case.odds[item.rarity] and (case.from and item.from == case.from or not case.from and not item.from) and (not case.slots or case.slots[item.slot]) then
			out[item.rarity] = out[item.rarity] or {}
			table.insert(out[item.rarity], item)
		end
	end
	return out
end
-- roll it. rng = a Random. sure = only Legendary or better
function C.roll(case, rng, sure)
	local pool, total = C.inside(case), 0
	for r, w in case.odds do if pool[r] and (not sure or C.Rarity[r].order >= 5) then total += w end end
	local at = rng:NextNumber() * total
	for _, r in C.Order do
		local w = case.odds[r]
		if w and pool[r] and (not sure or C.Rarity[r].order >= 5) then
			at -= w
			if at <= 0 then return pool[r][rng:NextInteger(1, #pool[r])] end
		end
	end
	local best for _, r in C.Order do if pool[r] and case.odds[r] then best = pool[r] end end
	return best[#best]
end

---------------------------------------------------------------- TODAY'S SHELF: the same for everybody, new at midnight (UTC)
function C.day(now) return math.floor((now or os.time()) / 86400) end
function C.untilNext(now) return 86400 - math.floor(now or os.time()) % 86400 end
local shelf = {}
function C.daily(day)
	if shelf.day == day then return shelf.list end
	local rng = Random.new(day * 7919 + 31)
	local byRarity, used, list = {}, {}, {}
	for _, item in C.Items do if not item.from and item.rarity ~= "house" then byRarity[item.rarity] = byRarity[item.rarity] or {} table.insert(byRarity[item.rarity], item) end end
	local function put(rarity, slot)
		local options = {}
		for _, item in byRarity[rarity] do if not used[item.id] and (not slot or item.slot == slot) then table.insert(options, item) end end
		if #options == 0 then return end
		local item = options[rng:NextInteger(1, #options)]
		used[item.id] = true
		table.insert(list, { item = item, price = C.Rarity[rarity].price })
	end
	put(rng:NextNumber() < 0.4 and "legendary" or "epic", "skin") -- the star of the window is always a skin
	put(rng:NextNumber() < 0.25 and "legendary" or "epic")
	put("rare") put("rare") put("uncommon") put("uncommon") put("common") put("common")
	local bargains = { rng:NextInteger(2, 4), rng:NextInteger(5, 8) }
	for _, i in bargains do
		local e = list[i]
		if e then e.was = e.price e.off = rng:NextInteger(2, 4) * 10 e.price = math.floor(e.price * (100 - e.off) / 1000) * 10 end
	end
	shelf.day, shelf.list = day, list
	return list
end
function C.onShelf(day, id) for _, e in C.daily(day) do if e.item.id == id then return e end end return nil end

-- where does it come from? (for things you haven't got)
function C.source(item, badges)
	if item.from == "hard" then return "Storm Crate: escape on HARD" end
	if item.from == "nightmare" then return "Nightmare Crate: escape on NIGHTMARE" end
	if item.from == "badge" then for _, b in badges or {} do if b.key == item.badge then return "Badge: " .. b.how end end return "A badge" end
	if item.rarity == "house" then return "Cases only. Good luck." end
	return item.slot == "skin" and "Biscuit Tin, Suitcase, Great Cage, or today's shelf" or "Biscuit Tin, Handbag, Great Cage, or today's shelf"
end
return C
