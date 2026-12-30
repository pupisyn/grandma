-- EASY SETTINGS for Grandma's Been Weird Lately (version 4). Change numbers here, not in the big scripts.
local Config = {}

Config.MaxPlayers = 4
Config.FullCountdown = 5 -- the bus goes this many seconds after EVERYBODY on it has pressed READY
Config.ReadyPatience = 60 -- everybody else has been ready for this long? Then whoever isn't gets put off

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
-- ears: how sharp her hearing is once she's blind (1 = normal). heartbeat: she can hear yours from this far, even if you're standing still.
-- sniffFor: how long she sniffs about when she knows you're near. debuffs: how many bad things you start with, instead of one good one.
Config.Modes = {
	NORMAL = { ears = 0.85, sniffFor = 3.4, chase = 12.8, rush = 17.5, stroll = 6.5, notes = 3, balls = 4, regulars = 1, wrongClues = 2, vote = 90, escape = 80, cage = 24, hide = 24, capture = 100, ability = 15, callEvery = 100, visit = 20, breather = 24, see = 40, hear = 28, grab = 25, stagger = 0.9, reward = 1 },
	HARD = { ears = 1, sniffFor = 4, chase = 14.4, rush = 21, stroll = 7.5, notes = 4, balls = 5, regulars = 2, wrongClues = 1, vote = 75, escape = 65, cage = 17, hide = 16, capture = 80, ability = 11, callEvery = 80, visit = 28, breather = 16, see = 50, hear = 38, grab = 16, stagger = 1.3, reward = 1.6 },
	NIGHTMARE = { ears = 1.2, sniffFor = 5, chase = 15.8, rush = 25, stroll = 8.5, notes = 4, balls = 5, regulars = 4, wrongClues = 1, vote = 55, escape = 52, cage = 12, hide = 11, capture = 60, ability = 8, callEvery = 65, visit = 38, breather = 9, see = 60, hear = 50, grab = 10, stagger = 1.7, reward = 2.5 },
	-- nobody is meant to beat this one
	TORMENT = { ears = 1.6, sniffFor = 6.5, heartbeat = 6, debuffs = 3, chase = 17, rush = 29, stroll = 11, notes = 4, balls = 5, regulars = 7, wrongClues = 1, vote = 32, escape = 40, cage = 6, hide = 6.5, capture = 32, ability = 4.5, callEvery = 42, visit = 55, breather = 4, see = 85, hear = 75, grab = 5, stagger = 2.5, reward = 6 },
}
Config.ModeOrder = { "NORMAL", "HARD", "NIGHTMARE", "TORMENT" }
-- TORMENT gives you three of these instead of a secret role
Config.Debuffs = {
	{ key = "Asthma", text = "Asthma: you're out of breath in half the time." },
	{ key = "HeavyFeet", text = "Heavy feet: your footsteps are half as loud again." },
	{ key = "Butterfingers", text = "Butterfingers: you keep dropping things." },
	{ key = "NightBlind", text = "Night blind: the dark is darker, and torches are weaker." },
	{ key = "WeakHeart", text = "Weak heart: you can't hide for as long, and it won't stop pounding." },
	{ key = "OddSocks", text = "Odd socks: you walk slower." },
	{ key = "Unlucky", text = "Unlucky: your number comes up far more often." },
	{ key = "CottonWool", text = "Cotton wool: you can't hear her coming." },
	{ key = "Jitters", text = "The jitters: your hands won't keep still." },
	{ key = "Wheeze", text = "A wheeze: you make a noise even when you're standing still." },
}

-- BUTTONS (the in-game money. You earn it by playing, it is never real money)
Config.StartingButtons = 150
Config.ReviveCost = 120
Config.RevivesPerRun = 1
Config.Pay = { task = 15, perfectTask = 15, bingo = 40, rescue = 40, callItem = 20, secretGoal = 60, minute = 4, escape = 150, ending = 60 }
Config.SpeedrunMinutes = 15
Config.Pay.newEnding = 150 -- the first time you find each one
-- EVERY WAY IT CAN END. (The gallery in the village shows ??? until you've found it.) good = did you get out? film = how long its film is
Config.Endings = {
	{ key = "clean", title = "Clean Escape", good = true, words = "Everyone's on the bus. Nobody looks back.", how = "Get EVERYBODY out of the hall and onto the bus." },
	{ key = "some", title = "Not Everyone Got Out", good = true, words = "There are empty seats on the bus. She has the rest.", how = "Escape, but leave somebody behind." },
	{ key = "caught", title = "Caught", good = false, words = "A full house for Grandma.", how = "Let her get every last one of you." },
	{ key = "sacrifice", title = "The Sacrifice", good = true, film = 18, words = "One of you held the lever. The rest of you got home.", how = "Hold the cage shut yourself while the others get away." },
	{ key = "burn", title = "Burn It Down", good = true, film = 20, words = "The cage is ash. Somewhere, a girl of nineteen finally falls asleep.", how = "Find all five diary pages, the matches and the petrol. Then light the great cage with her in it." },
	{ key = "family", title = "Join the Family", good = false, film = 18, words = "Thirty-two. That's everybody. Eyes down.", how = "Eat a biscuit in Grandma's room. Then sit in the empty chair." },
	{ key = "early", title = "No, Thank You", good = true, film = 26, together = true, words = "You got straight back on the bus. Best thing anybody's ever done in St Morwen.", how = "Don't knock. ALL get back on the bus, and sit tight for thirty-one seconds." },
	{ key = "sleep", title = "Sleep Tight", good = false, film = 26, together = true, words = "You did as you were told. She's ever so proud of you.", how = "It's 3:07 in the morning. Everybody go back to sleep." },
	{ key = "winner", title = "First Prize", good = false, film = 27, together = true, words = "You won! And you collected your prize. It fits perfectly.", how = "Win the bingo. Then go and collect your prize in the dining room, with everybody there to see." },
	{ key = "quiet", title = "Quiet As Mice", good = true, film = 26, words = "She never heard a thing. She's still listening.", how = "Once she's blind, never ONCE let her come running. Everybody gets out, and nobody's ever taken." },
	{ key = "mended", title = "Good As New", good = true, film = 38, words = "She could see again. And the first thing she saw was what she'd done.", how = "Find both halves of her glasses. Mend them in the sewing room. Put them back on her when she's in the cage." },
	{ key = "house", title = "HOUSE!", good = true, film = 38, words = "Nobody has ever beaten Grandma at her own game. Until tonight.", how = "Escape on TORMENT." },
}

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
	{ key = "Torment", name = "HOUSE!", how = "Escape on TORMENT", id = 0 },
	{ key = "AllEndings", name = "That's All, Folks", how = "Find every ending", id = 0 },
}

-- SHOP: every skin, hat, follower, trail and torch, and what's in the cases, is in GrandmaCosmetics
Config.Cosmetics = require(script.Parent:WaitForChild("GrandmaCosmetics"))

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
	You = { voice = "2", pitch = 9, speed = 1.15 },
	["Everybody on the coach"] = { voice = "2", pitch = -5, speed = 0.7, creepy = true, layered = true },
	["Grandma (tannoy)"] = { voice = "2", pitch = -2, speed = 0.82, radio = true },
	["The wireless"] = { voice = "1", pitch = 1, speed = 0.95, radio = true },
	["The numbers"] = { voice = "2", pitch = 4, speed = 0.62, radio = true },
	["The newsreel"] = { voice = "1", pitch = 3, speed = 1.05, radio = true },
	["The cat"] = { voice = "2", pitch = 10, speed = 1.1 }, -- (it isn't really a cat)
}

-- Roblox's speech filter won't say these two, so she says something close. (What you read on the screen doesn't change.)
Config.SayInstead = { ["There's always room at Mabel's"] = "There's always a seat at Mabel's", ["Garden [Gg]ate"] = "At the Gate", ["Buckle [Mm]y [Ss]hoe"] = "Do Up Your Shoe" }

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
	stinger = 1846887425, stab = 9038129814, roar = 9113985604, creak = 9120838961,
	door = 9114145395, tap = 9125655083, gavel = 9125574134, hiss = 9119302862, heartbeat = 9043365842,
	floorCreak = 9114493410, boards = 9120833128, house = 9114838645, static = 9119584901, crunch = 9114127338,
	chair = 9118635823,
	-- for the minigames
	pour = 9119950062, zap = 9119583983, clink = 9114598442, squeal = 9120336825, dial = 9118725333, plop = 9126182087, bell = 9114058992, rip = 9113836102,
}
-- THUNDER. crack = right on top of you, roll = further off. A different one each time: { sound, how many seconds in the bang starts }
Config.Thunder = {
	crack = { { 9116282544, 1.62 }, { 9116282791, 1.88 }, { 9116282875, 1.02 } },
	roll = { { 9120016037, 0.15 }, { 9120016021, 0.15 }, { 9120016256, 0 }, { 9120018873, 0.55 }, { 9120020523, 0.85 } },
}
Config.Sounds.camera, Config.Sounds.horn, Config.Sounds.motor, Config.Sounds.smash, Config.Sounds.snap = 9113692684, 9114661388, 9116978711, 9120369181, 9120965777
Config.Sounds.wind, Config.Sounds.thunder = 9125742262, 9120016037
Config.Sounds.band, Config.Sounds.musicbox, Config.Sounds.polaroid = 1840740814, 1839911004, 9117733986
-- (version 7) somebody at the door, breath in your ear, her glasses, her bones, the dinner gong, a torch, and bits for the traps
Config.Sounds.knock, Config.Sounds.knock2, Config.Sounds.knock3 = 9120918417, 9120918534, 9120918492
Config.Sounds.breath, Config.Sounds.breath2 = 9113586280, 9113585730
Config.Sounds.glassCrack, Config.Sounds.bones, Config.Sounds.bones2 = 9118762653, 9113542694, 9113542363
Config.Sounds.gong, Config.Sounds.switch, Config.Sounds.splinter, Config.Sounds.flutter = 9114630450, 9116283749, 9120801590, 9113975462
Config.Sounds.ratchet, Config.Sounds.relay, Config.Sounds.canister = 9118044710, 9118138689, 9113704798
-- how much to turn up the quiet recordings (measured: this makes them all about as loud as each other)
Config.Boost = {
	[9120838961] = 7, [9114493410] = 10, [9114838645] = 6, [9118635823] = 5, [9114145395] = 5, [9120833128] = 5, [9126182087] = 12, [9114598442] = 3, [9114058992] = 3.4,
	[9112857056] = 7, [9112764023] = 10, [9114684005] = 3, [9114011338] = 8, [9114244977] = 6, [9112853422] = 1.6, [9114127338] = 2.5, [9118725333] = 1.7, [9125574134] = 1.6,
	[9119583983] = 2.6, [9119584901] = 2, [9112768547] = 2, [9119807233] = 1.5, [9113985604] = 1.6, [9125742262] = 2,
	[9116282544] = 1.15, [9116282791] = 1.2, [9120016037] = 1.35, [9120016021] = 2.3, [9120016256] = 2.1, [9120018873] = 2.1, [9120020523] = 2,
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
	notice = 0.75, -- seconds she stops and turns her head when she first spots you
	memory = 2, -- seconds she still knows where you are after you've gone round a corner
	stalkFor = 2.8, -- between runs: seconds of quick walking while she gets her breath back
	runFor = 5.5, -- seconds of running before she slows down again
	hunt = 1.2, -- number hunts: how much faster than her usual chase she walks
	huntStalk = 2.2, huntRun = 4.2, -- number hunts: the same two
	creep = 0.5, -- how often she sneaks up if you haven't seen her
	hunches = { NORMAL = 2, HARD = 3, NIGHTMARE = 4, TORMENT = 7 }, -- how many more places she looks once she's lost you
	sniff = { NORMAL = 0.3, HARD = 0.5, NIGHTMARE = 0.7, TORMENT = 1 }, -- how often she looks inside, if she's right beside where you're hiding
	sniffReach = 12,
	closetSeconds = { NORMAL = 6, HARD = 7.5, NIGHTMARE = 9, TORMENT = 13 }, -- how long the closet heartbeat lasts
}
-- <<< BRAIN

-- >>> BODY
-- <<< BODY

-- >>> ITEMS
-- how long a battery lasts. When it's flat you can bang the torch: each bang gets you a bit less, and after the last one it's dead until you find a battery
Config.Items = { torchSeconds = 150, bangs = { 12, 10, 8, 6, 4 }, inhalerReach = 14, stunSeconds = 10 }
-- PACK YOUR BAG: spend Buttons at the bus and start with one of these. Two at most. (They're all lying about in the hall too, if you look.)
Config.BagSize = 2
Config.Bag = {
	{ kind = "torch", price = 60, name = "Torch", text = "It gets dark later. It gets very dark." },
	{ kind = "battery", price = 30, name = "Spare battery", text = "For when banging it stops working." },
	{ kind = "inhaler", price = 140, name = "Inhaler", text = "One puff in her face and she's no use to anybody for ten seconds." },
	{ kind = "marbles", price = 70, name = "Bag of marbles", text = "Throw them. They make a racket, and if she treads on them, over she goes." },
	{ kind = "alarm", price = 80, name = "Wind-up alarm clock", text = "Wind it, leave it, run. She'll go and see what it is." },
	{ kind = "popper", price = 50, name = "Party popper", text = "BANG, right in her face. It buys you a second or two." },
	{ kind = "toffee", price = 45, name = "Treacle toffee", text = "Run without getting tired, for a little while." },
	{ kind = "slippers", price = 100, name = "Fluffy slippers", text = "Half as noisy, for the rest of the night." },
	{ kind = "cardigan", price = 160, name = "Spare cardigan", text = "If she grabs you while you're holding it, she gets the cardigan." },
	{ kind = "hairpin", price = 110, name = "Hairpin", text = "Opens the cage in one go. Then it snaps." },
}
-- UPGRADES: bought once, yours for good. cost = what each level costs
Config.Upgrades = {
	{ key = "lungs", name = "Big Lungs", text = "Run for longer", each = "+12% stamina", cost = { 120, 220, 380, 600, 900 } },
	{ key = "legs", name = "Quick Legs", text = "Move faster", each = "+1.5% speed", cost = { 150, 280, 460, 720, 1100 } },
	{ key = "heart", name = "Brave Heart", text = "Wriggle out of her grip", each = "+1 heart a game (not in TORMENT)", cost = { 500, 1500 } },
	{ key = "soles", name = "Soft Soles", text = "Quieter feet", each = "-7% noise", cost = { 120, 220, 380, 600, 900 } },
	{ key = "breath", name = "Deep Breath", text = "Hide for longer", each = "+12% hiding time", cost = { 100, 180, 320, 500, 760 } },
	{ key = "battery", name = "Fresh Batteries", text = "Your torch lasts longer", each = "+15% battery", cost = { 80, 150, 260, 420, 640 } },
	{ key = "fingers", name = "Nimble Fingers", text = "Quick, quiet hands", each = "-15% fuss", cost = { 140, 300, 560 } },
	{ key = "piggy", name = "Piggy Bank", text = "Earn more Buttons", each = "+5% Buttons", cost = { 200, 380, 640, 980, 1500 } },
}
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
Config.Scares = { first = 32, every = { 18, 34 }, door = 0.2, lunge = 0.25 } -- seconds before the first, seconds between them, how often there's somebody behind a door at night, and how often she jumps out instead of only looking
-- the loud ones: all together, for when she jumps out at you
Config.Jump = { { 1846887425, 0.9 }, { 1843035239, 1 }, { 9117323076, 0.9 }, { 9113985604, 0.8, 1.5 } }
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
function Config.item(id) return Config.Cosmetics.item(id) end

return Config
