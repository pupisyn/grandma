-- EASY SETTINGS for Grandma's Been Weird Lately (version 4). Change numbers here, not in the big scripts.
local Config = {}

Config.MaxPlayers = 4
Config.Countdown = 12 -- seconds once someone steps in a portal
Config.FullCountdown = 4 -- seconds once a portal is full

-- MOVEMENT
Config.WalkSpeed = 12
Config.SprintSpeed = 20
Config.CrouchSpeed = 6.5
Config.TiredSpeed = 8.5
Config.StaminaSeconds = 5 -- how long you can sprint
Config.StaminaRefill = 9 -- seconds to fill back up
Config.TiredSeconds = 3 -- worn out for this long if you run right out

-- HOW HARD EACH PORTAL IS
-- chase/rush/stroll: Grandma's speeds. hide: seconds you can hold your breath. capture: seconds to save a friend.
-- callEvery: seconds between numbers. visit: how long she looks for you. cage: seconds the cage holds her. escape: seconds to get out.
-- breather: after she loses you, seconds she wanders off for. see / hear: how far she can see you, and hear you running.
-- grab: seconds before a Regular can grab somebody again. stagger: seconds a thrown ball slows you.
Config.Modes = {
	NORMAL = { chase = 11, rush = 16, stroll = 6, notes = 3, balls = 4, regulars = 1, wrongClues = 2, vote = 90, escape = 80, cage = 24, hide = 24, capture = 100, ability = 15, callEvery = 100, visit = 20, breather = 24, see = 40, hear = 28, grab = 25, stagger = 0.9, reward = 1 },
	HARD = { chase = 12.8, rush = 20, stroll = 7, notes = 4, balls = 5, regulars = 2, wrongClues = 1, vote = 75, escape = 65, cage = 17, hide = 16, capture = 80, ability = 11, callEvery = 80, visit = 28, breather = 16, see = 50, hear = 38, grab = 16, stagger = 1.3, reward = 1.6 },
	NIGHTMARE = { chase = 14.5, rush = 24, stroll = 8, notes = 4, balls = 5, regulars = 4, wrongClues = 1, vote = 55, escape = 52, cage = 12, hide = 11, capture = 60, ability = 8, callEvery = 65, visit = 38, breather = 9, see = 60, hear = 50, grab = 10, stagger = 1.7, reward = 2.5 },
}

-- BUTTONS (the in-game money. You earn it by playing, it is never real money)
Config.StartingButtons = 150
Config.ReviveCost = 120
Config.RevivesPerRun = 1
Config.Pay = { task = 15, perfectTask = 15, bingo = 40, rescue = 40, callItem = 20, secretGoal = 60, minute = 4, escape = 150, ending = 60 }
Config.SpeedrunMinutes = 15

-- BADGES: make each badge on Creator Hub, then paste its id over the 0.
-- The game tracks them without an id too.
Config.Badges = {
	{ key = "CleanGetaway", name = "Clean Getaway", how = "Everyone escapes", id = 0 },
	{ key = "Martyr", name = "The Martyr", how = "Stay behind so your friends can escape", id = 0 },
	{ key = "Family", name = "One of the Family", how = "Take the empty seat", id = 0 },
	{ key = "CageBreaker", name = "Cage Breaker", how = "Burn the cage", id = 0 },
	{ key = "RedHanded", name = "Caught Red-Handed", how = "Let Grandma win", id = 0 },
	{ key = "Perfectionist", name = "Perfectionist", how = "Finish every task in a run with no mistakes", id = 0 },
	{ key = "Nightmare", name = "Nightmare Survivor", how = "Escape on Nightmare", id = 0 },
	{ key = "Speedrunner", name = "Speedrunner", how = "Escape in under 15 minutes", id = 0 },
	{ key = "NoRevives", name = "No Revives Needed", how = "Escape without buying a revive", id = 0 },
	{ key = "Hero", name = "Hero", how = "Free a friend from the cellar cage", id = 0 },
	{ key = "LoneSurvivor", name = "Lone Survivor", how = "Escape on your own", id = 0 },
	{ key = "FullLedger", name = "Full Ledger", how = "Find every call item", id = 0 },
	{ key = "StormChaser", name = "Storm Chaser", how = "Escape during a thunderstorm", id = 0 },
}

-- SHOP ("The Lost Property Office"). price = Buttons. unlock = the badge you need instead. shelf = head / back / pet
Config.Shop = {
	{ id = "torch_warm", kind = "torch", name = "Old Torch", price = 0, colour = { 255, 236, 200 }, note = "Smells of the drawer it came from." },
	{ id = "torch_pink", kind = "torch", name = "Sweetpea Torch", price = 100, colour = { 255, 160, 210 }, note = "She grew the colour herself." },
	{ id = "torch_green", kind = "torch", name = "Stew Torch", price = 140, colour = { 160, 255, 150 }, note = "Don't ask what's in the lens." },
	{ id = "torch_blue", kind = "torch", name = "Moonlight Torch", price = 140, colour = { 150, 190, 255 }, note = "Cold and clear." },
	{ id = "torch_teal", kind = "torch", name = "Duck Pond Torch", price = 220, colour = { 90, 240, 220 }, note = "Two little ducks had it last." },
	{ id = "torch_gold", kind = "torch", name = "Brass Band Torch", price = 260, colour = { 255, 190, 80 }, note = "Polished every Sunday." },
	{ id = "torch_violet", kind = "torch", name = "Seance Torch", price = 320, colour = { 190, 120, 255 }, note = "Tuesdays, after bingo." },
	{ id = "torch_white", kind = "torch", name = "Dentist's Torch", price = 420, colour = { 240, 250, 255 }, note = "Open wide." },
	{ id = "torch_red", kind = "torch", name = "Nightmare Torch", unlock = "Nightmare", colour = { 255, 70, 60 }, note = "Still warm." },
	{ id = "hat_party", kind = "hat", shelf = "head", name = "Last Party Hat", price = 80, note = "The streamers haven't stopped." },
	{ id = "hat_beanie", kind = "hat", shelf = "head", name = "Nan's Bobble Hat", price = 120, note = "Knitted two sizes too keen." },
	{ id = "hat_yarnball", kind = "hat", shelf = "pet", name = "Runaway Yarn", price = 160, note = "It follows you. Don't pull it." },
	{ id = "hat_bun", kind = "hat", shelf = "head", name = "Grandma's Bun", price = 200, note = "With her needles still in." },
	{ id = "hat_specs", kind = "hat", shelf = "head", name = "Caller's Spectacles", price = 240, note = "The lenses catch every light." },
	{ id = "hat_bonnet", kind = "hat", shelf = "head", name = "Great Granny Bonnet", price = 280, note = "Frills. So many frills." },
	{ id = "hat_scarf", kind = "hat", shelf = "back", name = "The Endless Scarf", price = 320, note = "Nobody found the other end." },
	{ id = "hat_jar", kind = "hat", shelf = "back", name = "Jar of Buttons", price = 360, note = "One from every coat." },
	{ id = "hat_key", kind = "hat", shelf = "back", name = "Wind-up Child", price = 420, note = "Who keeps winding it?" },
	{ id = "hat_candles", kind = "hat", shelf = "head", name = "Candle Crown", price = 480, note = "Mind your fringe." },
	{ id = "hat_crown", kind = "hat", shelf = "head", name = "Bingo Crown", price = 500, note = "Eyes down, your majesty." },
	{ id = "hat_mask", kind = "hat", shelf = "head", name = "Cracked Doll Face", price = 600, note = "It was smiling when we found it." },
	{ id = "hat_lantern", kind = "hat", shelf = "back", name = "Lamplighter's Pole", price = 650, note = "Swings as you walk." },
	{ id = "hat_raven", kind = "hat", shelf = "pet", name = "Reg's Raven", price = 750, note = "Watches behind you." },
	{ id = "hat_cat", kind = "hat", shelf = "pet", name = "Ghost of Tibbles", price = 850, note = "Purrs. Cold on the neck." },
	{ id = "hat_spider", kind = "hat", shelf = "back", name = "Widow's Legs", price = 950, note = "Eight of them. They practise." },
	{ id = "hat_moth", kind = "hat", shelf = "back", name = "Wardrobe Moth Wings", price = 1100, note = "Fed on a hundred cardigans." },
	{ id = "hat_orbit", kind = "hat", shelf = "pet", name = "Lucky Numbers", price = 1300, note = "They chose you." },
	{ id = "hat_tv", kind = "hat", shelf = "head", name = "Closedown Telly", price = 1500, note = "Programmes have ended." },
	{ id = "hat_rosette", kind = "hat", shelf = "head", name = "First Prize Rosette", unlock = "CleanGetaway", note = "Everyone got out." },
	{ id = "hat_halo", kind = "hat", shelf = "head", name = "Martyr's Halo", unlock = "Martyr", note = "You stayed behind." },
	{ id = "hat_32", kind = "hat", shelf = "back", name = "Seat 32", unlock = "Family", note = "Your chair comes with you." },
	{ id = "hat_ember", kind = "hat", shelf = "head", name = "Ember Crown", unlock = "CageBreaker", note = "What's left of the cage." },
	{ id = "hat_web", kind = "hat", shelf = "back", name = "Yarn Cocoon", unlock = "RedHanded", note = "She never quite let go." },
	{ id = "hat_horns", kind = "hat", shelf = "head", name = "Nightmare Horns", unlock = "Nightmare", note = "Grown, not bought." },
}

-- SECRET ROLES
Config.Roles = {
	{ key = "Handyman", text = "Handyman: your mistakes on tasks don't make a noise." },
	{ key = "Runner", text = "Runner: you can sprint for longer." },
	{ key = "Nurse", text = "Nurse: freeing friends is quicker for you." },
	{ key = "Mouse", text = "Mouse: Grandma has to be closer to notice you." },
	{ key = "Bookworm", text = "Bookworm: call items and diary pages glow for you." },
	{ key = "Favourite", text = "Grandma's Favourite: your number gets called less." },
}
Config.Goals = {
	{ key = "tasks", need = 3, text = "Finish 3 tasks yourself" },
	{ key = "nohide", need = 1, text = "Escape without ever hiding" },
	{ key = "items", need = 2, text = "Find 2 call items" },
	{ key = "rescue", need = 1, text = "Free a friend from the cage", team = true },
	{ key = "pages", need = 2, text = "Find 2 diary pages" },
}

-- THE LEDGER: 16 call items. Find them over many runs to learn Grandma's story
Config.Ledger = {
	{ 1, "Kelly's Eye", "A glass eye in a teacup. It follows you round the room." },
	{ 2, "One Little Duck", "A tin duck. Scratched underneath: for my Mabel, 1911." },
	{ 4, "Knock at the Door", "A brass door knocker. The house it came from burned down with nobody inside." },
	{ 7, "Lucky", "A rabbit's foot. The rabbit was very old, the label says. Older than the village." },
	{ 8, "Garden Gate", "A gate key. The sweetpeas are planted in rows of six feet." },
	{ 9, "Doctor's Orders", "A prescription from 1932. For Mabel: do not let her get hungry." },
	{ 10, "Number Ten", "A photo of the first bingo night. Mabel looks exactly the same age." },
	{ 11, "Legs Eleven", "Knitted stockings, far too long for anybody." },
	{ 13, "Unlucky for Some", "Thirteen buttons on a string, each from a different coat." },
	{ 21, "Key of the Door", "A birthday card. It says twenty-one again, love from all of us downstairs." },
	{ 22, "Two Little Ducks", "Two more tin ducks. They face away from the wall now. They didn't before." },
	{ 27, "Gateway to Heaven", "A hymn sheet. Every word has been changed to a number." },
	{ 30, "Dirty Gertie", "Gertie's name badge. She was the caller before Mabel ate the job." },
	{ 31, "Get Up and Run", "Dot Pellow's shoe. Only the one." },
	{ 32, "Buckle My Shoe", "A chair tag that has never been used. It has your name on it, in pencil." },
	{ 90, "Top of the Shop", "The last ball from the first cage. It is warm, and it hums." },
}
Config.Pages = {
	"They think I choose the numbers. The cage chooses. I only read them out.",
	"I was a caller once, a girl of nineteen. I called my own number. I am still paying for it.",
	"The sweetpeas like it when we sing. So do the ones under them.",
	"Five balls, in the right order, and the cage turns on whoever stands inside it. Even me.",
	"If somebody burned it, properly burned it, I think I could finally sleep.",
}

-- FONTS
Config.TitleFont = "rbxasset://fonts/families/RomanAntique.json"
Config.BodyFont = "rbxasset://fonts/families/SpecialElite.json"

-- VOICES (Roblox text to speech). voice 2 = British woman, voice 1 = British man
Config.Voices = {
	Grandma = { voice = "2", pitch = -2, speed = 0.85 },
	["Grandma?"] = { voice = "2", pitch = -5, speed = 0.75, creepy = true },
	["The Thing"] = { voice = "2", pitch = -8, speed = 0.72, creepy = true, layered = true },
	Brenda = { voice = "2", pitch = 3, speed = 1.05 },
	["Mr Whitlock"] = { voice = "1", pitch = -2, speed = 0.95 },
	["Mr Whitlock (radio)"] = { voice = "1", pitch = -2, speed = 0.95, radio = true },
	Reg = { voice = "1", pitch = -7, speed = 0.65, creepy = true },
	Dot = { voice = "2", pitch = -4, speed = 0.7, creepy = true },
	Maureen = { voice = "2", pitch = 2, speed = 1.12 },
	Clive = { voice = "1", pitch = -4, speed = 0.9 },
	["Grandma (tannoy)"] = { voice = "2", pitch = -2, speed = 0.82, radio = true },
}

-- MUSIC AND SOUNDS, all from Roblox's official free library
Config.Music = {
	lobby = { id = 140021816582186, volume = 0.45 },
	hall = { id = 100810087982282, volume = 0.3, oldRadio = true },
	bingo = { id = 128461791428388, volume = 0.25, oldRadio = true },
	uneasy = { id = 120217749813511, volume = 0.5 },
	dark = { id = 138890398994853, volume = 0.55 },
	cellar = { id = 139743346356072, volume = 0.6 },
	vote = { id = 77167530528657, volume = 0.5 },
	chase = { id = 80586845389169, volume = 0.6 },
}
Config.Ambience = {
	lobby = { id = 9112764023, volume = 0.35 },
	house = { id = 9112853422, volume = 0.2 },
	yard = { id = 9112853422, volume = 0.55 },
	cellar = { id = 9119807233, volume = 0.25 },
}
Config.Sounds = {
	engine = 9112768547, windowRain = 9112857056, fire = 9112780462,
	stinger = 1846887425, stab = 9038129814, roar = 9113985604, thunder = 9113169432, creak = 9120838961,
	door = 9114145395, tap = 9125655083, gavel = 9125574134, hiss = 9119302862, heartbeat = 9043365842,
	floorCreak = 9114493410, boards = 9120833128, house = 9114838645, static = 9119584901, crunch = 9114127338,
	chair = 9118635823,
	-- for the minigames
	pour = 9119950062, zap = 9119583983, clink = 9114598442, squeal = 9120336825, dial = 9118725333, plop = 9126182087, bell = 9114058992, rip = 9113836102,
}
-- MADE FOR THIS GAME: Grandma's own animations
Config.Anims = {
	elderIdle = 845397899, elderWalk = 845403856, elderRun = 845386501,
	zombieIdle = 616158929, zombieWalk = 616168032, sit = 2506281703,
	monsterRun = 107098199914706, lunge = 128275238473079, throw = 104526907838319, transform = 79202949834063,
}

-- HOW BIG EVERYBODY IS (studs, floor to top of head)
Config.Size = { kid = 3.8, kidEye = 3.4, villager = 6, grandma = 7, trueForm = 9 }

-- >>> CHARACTERS
-- <<< CHARACTERS

-- >>> ANIMATOR
-- <<< ANIMATOR

-- >>> BRAIN
Config.Brain = {
	touch = 10, -- this close she knows you're there, even behind her
	notice = 0.9, -- seconds she stops and turns her head when she first spots you
	stalkFor = 3.5, -- seconds of walking at you before she runs
	gasp = 0.6, -- the breath before the run
	runFor = 5, -- seconds of running before she slows to a walk again
	search = 5.2, -- seconds she looks round where she lost you
	closetSeconds = { NORMAL = 6, HARD = 7.5, NIGHTMARE = 9 }, -- how long the closet heartbeat lasts
}
-- <<< BRAIN

-- >>> BODY
-- <<< BODY

-- >>> ITEMS
Config.Items = { torchSeconds = 150, bangSeconds = 12, inhalerReach = 14, stunSeconds = 10 } -- how long a battery lasts, and what a good bang gets you
-- <<< ITEMS

-- >>> STATIONS
-- <<< STATIONS

-- >>> TEAM
-- <<< TEAM

-- >>> STORY
-- <<< STORY

-- >>> SCARES
-- creepier music: licensed library (APM, Pro Sound Effects). Layers play underneath the main tune of each part.
Config.Music.musicbox = { id = 1839911004, volume = 0.3 } -- "Nursery Crime": a sour music box
Config.Music.drone = { id = 9114244977, volume = 0.3 } -- shrieky low drone
Config.Music.sub = { id = 1838623179, volume = 0.55 }
Config.Music.reveal = { id = 1838623179, volume = 0.6 }
Config.Music.wrong = { id = 100810087982282, volume = 0.3, oldRadio = true, speed = 0.82 }
Config.Music.good = { id = 140021816582186, volume = 0.45 }
Config.Music.sad = { id = 1839911004, volume = 0.4, speed = 0.8 }
Config.Music.bad = { id = 9114244977, volume = 0.55, speed = 0.8 }
Config.Layers = { -- tune = { { layer, how much of its volume, speed } }
	bingo = { { "drone", 0.25, 1 } },
	uneasy = { { "musicbox", 0.6, 0.85 } },
	dark = { { "drone", 0.9, 0.9 }, { "musicbox", 0.35, 0.7 } },
	cellar = { { "drone", 1, 0.75 } },
	vote = { { "musicbox", 0.8, 0.9 } },
	chase = { { "drone", 1.3, 1.25 } },
	sub = { { "drone", 0.8, 0.8 }, { "musicbox", 0.4, 0.6 } },
	wrong = { { "musicbox", 0.8, 0.75 } },
}
Config.Scares = { first = 45, every = { 28, 55 } }
-- THE MUSIC PACK: each mood has several tunes. A different one plays each time, and it moves on after a while.
-- All from Roblox's licensed library (APM, Pro Sound Effects and friends). { id, volume, speed, oldRadio }
Config.MoodSeconds = 130
Config.Tracks = {
	title = { { 1839911004, 0.5, 0.88 }, { 9044407196, 0.5, 0.82 } }, -- Grandma's parlour, behind the title
	ride = { { 1840964272, 0.3, 0.95 }, { 1838966711, 0.28 } }, -- the last bus
	lobby = { { 140021816582186, 0.45 }, { 1840020935, 0.4 }, { 9044407196, 0.45 } },
	hall = { { 100810087982282, 0.3, 1, true }, { 1840740814, 0.25, 1, true }, { 9046324138, 0.25, 1, true }, { 1845667093, 0.3, 1, true } },
	bingo = { { 128461791428388, 0.25, 1, true }, { 1840740814, 0.18, 0.92, true } },
	uneasy = { { 120217749813511, 0.5 }, { 1840964272, 0.45 }, { 9046800161, 0.45 } },
	dark = { { 138890398994853, 0.55 }, { 1838966711, 0.45 }, { 1842083079, 0.5 } },
	cellar = { { 139743346356072, 0.6 }, { 9114244977, 0.35, 0.85 }, { 1842083079, 0.55, 0.8 } },
	sub = { { 1838623179, 0.55 }, { 1845769877, 0.45, 0.8 }, { 9044407196, 0.45, 0.72 } },
	chase = { { 80586845389169, 0.6 }, { 1845185016, 0.55 }, { 1840867567, 0.55 } },
	vote = { { 77167530528657, 0.5 }, { 9045136320, 0.4 } },
	footsteps = { { 9044407196, 0.45, 1.08 }, { 9045136320, 0.3, 0.8 } },
	night = { { 1839911004, 0.3, 0.82 }, { 9042637704, 0.45, 0.8 }, { 9038281134, 0.45, 0.85 } },
	good = { { 1838926651, 0.45 }, { 9042589035, 0.45 } },
	bad = { { 9114244977, 0.55, 0.8 }, { 1845185016, 0.45, 0.6 } },
	sad = { { 9043538930, 0.45 }, { 1841650098, 0.45 } },
}
Config.Tracks.wrong = { { 100810087982282, 0.3, 0.82, true }, { 1840740814, 0.3, 0.7, true } }
Config.Tracks.reveal, Config.Tracks.dining = Config.Tracks.sub, Config.Tracks.sub
Config.Stingers = { 1846887425, 9038129814, 9039981895, 1847057393 }
Config.Chatter = { { 9114684005, 0.5 }, { 9114011338, 0.35 } }
-- <<< SCARES

-- >>> LOBBY
-- <<< LOBBY

-- an animation by name. Until the proper one has been made it borrows the nearest thing
local BORROW = {
	granIdle = "elderIdle", granWalk = "elderWalk", granRun = "elderRun", granLook = "elderIdle", granPeek = "elderIdle", granReach = "lunge", granCall = "elderIdle", granLaugh = "elderIdle", granNotice = "elderIdle",
	thingIdle = "zombieIdle", thingWalk = "zombieWalk", thingRun = "monsterRun", thingRoar = "transform", thingSearch = "zombieIdle", thingReach = "lunge",
	sitIdle = "sit", sitTea = "sit", sitKnit = "sit", sitClap = "sit", sitDoze = "sit", sitChat = "sit", sitCard = "sit", sitWave = "sit",
	standIdle = "elderIdle", standChat = "elderIdle", standSweep = "elderIdle", standPour = "elderIdle", walkOld = "elderWalk", regularWalk = "zombieWalk", regularStill = "zombieIdle",
	kidSit = "sit", kidCower = "sit",
}
function Config.anim(name)
	local id = Config.Anims[name] or Config.Anims[BORROW[name] or ""]
	return id and Config.asset(id) or nil
end
function Config.asset(id) return "rbxassetid://" .. string.format("%d", id) end
function Config.item(id) for _, s in Config.Shop do if s.id == id then return s end end return nil end

return Config
