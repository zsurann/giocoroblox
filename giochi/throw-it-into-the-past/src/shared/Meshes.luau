--!strict
-- Generato da art/build.mjs: non modificarlo a mano. Ogni pezzo è { tinta, centro xyz, taglia xyz, movimenti? }.

export type Piece = { any }
local Meshes = {
	mark = 10,
	assets = { { id = 111518042025967, models = { "lotus", "lotus_grandpa", "lotus_pirate", "lotus_castle", "lotus_pharaoh", "lotus_ice", "lotus_dino", "lotus_lava", "lotus_space" } }, { id = 109654706709063, models = { "hourglass", "hourglass_grandpa", "hourglass_pirate", "hourglass_castle", "hourglass_pharaoh", "hourglass_ice", "hourglass_dino", "hourglass_lava", "hourglass_space" } }, { id = 127038509978249, models = { "crown", "crown_grandpa", "crown_pirate", "crown_castle", "crown_pharaoh", "crown_ice", "crown_dino", "crown_lava", "crown_space" } }, { id = 138791027141814, models = { "butterfly", "butterfly_grandpa", "butterfly_pirate", "butterfly_castle", "butterfly_pharaoh", "butterfly_ice", "butterfly_dino", "butterfly_lava", "butterfly_space" } }, { id = 93801214128557, models = { "sword", "sword_grandpa", "sword_pirate", "sword_castle", "sword_pharaoh", "sword_ice", "sword_dino", "sword_lava", "sword_space" } }, { id = 87201184876812, models = { "world", "world_grandpa", "world_pirate", "world_castle", "world_pharaoh", "world_ice", "world_dino", "world_lava", "world_space" } }, { id = 81580148853703, models = { "carousel", "carousel_grandpa", "carousel_pirate", "carousel_castle", "carousel_pharaoh", "carousel_ice", "carousel_dino", "carousel_lava", "carousel_space" } }, { id = 109860853747654, models = { "orrery", "orrery_grandpa", "orrery_pirate", "orrery_castle", "orrery_pharaoh", "orrery_ice", "orrery_dino", "orrery_lava", "orrery_space" } }, { id = 130006634706098, models = { "musicbox", "musicbox_grandpa", "musicbox_pirate", "musicbox_castle", "musicbox_pharaoh", "musicbox_ice", "musicbox_dino", "musicbox_lava", "musicbox_space" } }, { id = 89855151938560, models = { "genie", "genie_grandpa", "genie_pirate", "genie_castle", "genie_pharaoh", "genie_ice", "genie_dino", "genie_lava", "genie_space" } }, { id = 116824255426594, models = { "dragon", "dragon_grandpa", "dragon_pirate", "dragon_castle", "dragon_pharaoh", "dragon_ice", "dragon_dino", "dragon_lava", "dragon_space" } }, { id = 134892949842749, models = { "mask", "mask_grandpa", "mask_pirate", "mask_castle", "mask_pharaoh", "mask_ice", "mask_dino", "mask_lava", "mask_space" } }, { id = 138025670899683, models = { "balloon", "balloon_grandpa", "balloon_pirate", "balloon_castle", "balloon_pharaoh", "balloon_ice", "balloon_dino", "balloon_lava", "balloon_space" } }, { id = 80060117193149, models = { "train", "train_grandpa", "train_pirate", "train_castle", "train_pharaoh", "train_ice", "train_dino", "train_lava", "train_space" } }, { id = 77757821448445, models = { "lighthouse", "lighthouse_grandpa", "lighthouse_pirate", "lighthouse_castle", "lighthouse_pharaoh", "lighthouse_ice", "lighthouse_dino", "lighthouse_lava", "lighthouse_space" } }, { id = 77702685028624, models = { "ship", "ship_grandpa", "ship_pirate", "ship_castle", "ship_pharaoh", "ship_ice", "ship_dino", "ship_lava", "ship_space" } }, { id = 100007398073013, models = { "lotus_viking", "sword_viking", "carousel_viking", "dragon_viking", "hourglass_viking", "musicbox_viking", "crown_viking", "lighthouse_viking", "butterfly_viking", "balloon_viking", "mask_viking", "world_viking", "train_viking", "ship_viking", "orrery_viking", "genie_viking" } }, { id = 104734720360634, models = { "lotus_samurai", "sword_samurai", "carousel_samurai", "dragon_samurai", "hourglass_samurai", "musicbox_samurai", "crown_samurai", "lighthouse_samurai", "butterfly_samurai", "balloon_samurai", "mask_samurai", "world_samurai", "train_samurai", "ship_samurai", "orrery_samurai", "genie_samurai" } }, { id = 97082863540403, models = { "lotus_atlantis", "sword_atlantis", "carousel_atlantis", "dragon_atlantis", "hourglass_atlantis", "musicbox_atlantis", "crown_atlantis", "lighthouse_atlantis", "butterfly_atlantis", "balloon_atlantis", "mask_atlantis", "world_atlantis", "train_atlantis", "ship_atlantis", "orrery_atlantis", "genie_atlantis" } }, { id = 82617242434400, models = { "lotus_neon", "sword_neon", "carousel_neon", "dragon_neon", "hourglass_neon", "musicbox_neon", "crown_neon", "lighthouse_neon", "butterfly_neon", "balloon_neon", "mask_neon", "world_neon", "train_neon", "ship_neon", "orrery_neon", "genie_neon" } }, { id = 87121819094371, models = { "lotus_robot", "sword_robot", "carousel_robot", "dragon_robot", "hourglass_robot", "musicbox_robot", "crown_robot", "lighthouse_robot", "butterfly_robot", "balloon_robot", "mask_robot", "world_robot", "train_robot", "ship_robot", "orrery_robot", "genie_robot" } }, { id = 79402016809939, models = { "lotus_mars", "sword_mars", "carousel_mars", "dragon_mars", "hourglass_mars", "musicbox_mars", "crown_mars", "lighthouse_mars", "butterfly_mars", "balloon_mars", "mask_mars", "world_mars", "train_mars", "ship_mars", "orrery_mars", "genie_mars" } }, { id = 85634960947368, models = { "lotus_end", "sword_end", "carousel_end", "dragon_end", "hourglass_end", "musicbox_end", "crown_end", "lighthouse_end", "butterfly_end", "balloon_end", "mask_end", "world_end", "train_end", "ship_end", "orrery_end", "genie_end" } }, { id = 122548350306172, models = { "lawn", "crater", "arch" } }, { id = 129393460011799, models = { "plinth", "egg", "egg_cracks", "drop", "thread", "crystal", "crystal_deep", "shard", "chunk", "kite", "star", "spark", "accretion", "dial", "hand_long", "hand_short", "pane", "cracks_1", "cracks_2", "cracks_3", "house", "tower", "pine", "town", "fissures" } }, { id = 82602129940272, models = { "era_grandpa", "era_pirate", "era_castle", "era_pharaoh", "era_ice", "era_dino", "era_lava", "era_space", "gate_ring" } }, { id = 140699554278148, models = { "icon_book", "icon_trade", "icon_codes", "icon_missions", "icon_top", "icon_rebirth", "icon_golden", "icon_reach", "icon_luck", "icon_cash", "icon_auto", "icon_gift", "icon_friends", "icon_museum" } }, { id = 78675169369760, models = { "sun_core", "sun_flames", "sun_rays", "moon", "corona_a", "corona_b", "corona_c", "flare", "trilith", "glyphs", "halo_ring", "tile", "crane", "crane_wing", "fold_peak", "fold_snow", "fan", "leaf_fold", "bill", "phoenix", "phoenix_tail", "wing_in_r", "wing_in_l", "wing_mid_r", "wing_mid_l", "wing_out_r", "wing_out_l", "feather", "blaze", "ash", "embers", "chalet", "door_l", "door_r", "bird", "bird_jaw", "bird_wing", "spring", "bell", "cog", "cart", "cart_wheel", "rails", "cloche", "pinecone", "great_wave", "waterline", "shaft", "swirl", "foam_ring", "shell_half", "fish", "fish_tail", "whale", "whale_tail", "coral", "ruin" } }, { id = 113428369920552, models = { "visitor_grandpa", "visitor_pirate", "visitor_castle", "visitor_pharaoh", "visitor_ice", "visitor_dino", "visitor_lava", "visitor_space", "visitor_samurai", "visitor_viking", "visitor_atlantis", "visitor_neon", "visitor_robot", "visitor_mars", "visitor_end" } }, { id = 98654789104058, models = { "pedestal_eclipse", "lift_cab", "lift_gate", "lift_rail", "forge", "capsule_pit", "capsule_pod", "capsule_lid", "stratum", "cave_lamp", "rope_stand", "gift_shop" } }, { id = 133185648878436, models = { "icon_forge", "icon_capsule", "icon_lift", "icon_visitor", "icon_heart", "icon_companion", "icon_style", "icon_tree" } }, { id = 106301554718181, models = { "era_viking", "era_samurai", "era_atlantis", "era_neon", "era_robot", "era_mars", "era_end" } }, { id = 76529930726167, models = { "land_isle", "land_step", "land_islet", "land_ledge", "land_bounce", "land_gate", "time_shard", "grow_grandpa", "grow_castle", "grow_samurai", "grow_atlantis", "grow_lava", "grow_space", "grow_pirate", "grow_pharaoh", "grow_viking", "grow_ice", "grow_dino", "nook_grandpa", "nook_pirate", "nook_castle", "nook_viking", "nook_samurai", "nook_pharaoh", "nook_atlantis", "nook_ice", "nook_dino", "nook_lava", "nook_space" } }, { id = 105768964751779, models = { "pal_ticktock", "pal_parrot", "pal_dragonet", "pal_raven", "pal_scarab", "pal_mammoth", "pal_raptor", "pal_nebula", "train_engine", "train_car", "train_station", "giant_longneck", "giant_mammoth", "giant_starwhale" } }, { id = 90885774205874, models = { "pal_kitsune", "pal_seahorse", "pal_salamander" } }, { id = 135460752387556, models = { "pal_hologato", "pal_boltpup", "pal_martian", "pal_eternal" } }, { id = 88348727242477, models = { "ahead_a", "ahead_b", "ahead_c", "ahead_disc", "ahead_swirl", "grow_neon", "grow_robot", "grow_mars", "grow_end", "nook_neon", "nook_robot", "nook_mars", "nook_end", "icon_way" } }, { id = 123357385793613, models = { "stall", "lamp", "festoon", "tree", "board", "clocktower", "bench", "fountain", "orb" } }, { id = 78326236280364, models = { "pedestal_plain", "pedestal_amber", "pedestal_crystal", "pedestal_cosmic", "pedestal_paradox", "column", "banner", "finial", "beam", "rotunda" } }, { id = 86046134085015, models = { "portal_base", "portal_a", "portal_b", "portal_c", "portal_swirl", "portal_disc" } }, { id = 102532585448002, models = { "bag_1", "bag_2", "bag_3", "bag_4", "bag_5" } }, { id = 103637744499432, models = { "bag_6" } }, { id = 133437443933168, models = { "tent_pole", "tent_awning", "tent_top", "tent_flags" } }, { id = 103852167702145, models = { "voyage_ship", "voyage_dock", "voyage_chest", "voyage_lid", "icon_voyage" } }, { id = 117600539258341, models = { "guardian_face", "guardian_eyes", "guardian_brow", "guardian_jaw", "guardian_left", "guardian_right" } }, { id = 124450546704442, models = { "time_hand" } }, { id = 82246573037677, models = { "sky_1", "sky_2", "sky_3", "sky_4" } }, { id = 97012780648034, models = { "owner_halo", "owner_dial", "owner_shard_1", "owner_shard_2", "owner_shard_3", "owner_plinth", "icon_owner" } }, { id = 111539749728398, models = { "icon_shop", "icon_menu", "icon_pets", "icon_season", "icon_train", "icon_bag", "icon_settings", "icon_lock", "icon_check", "icon_fire", "icon_rocket", "icon_gem", "icon_star", "icon_crown", "icon_power", "icon_bolt", "icon_infinity", "icon_paradox", "icon_potion_cash", "icon_potion_luck", "icon_world_luck", "icon_trail", "icon_cash_1", "icon_cash_2", "icon_cash_3", "icon_medal_1", "icon_medal_2", "icon_medal_3", "icon_comet", "icon_statue", "icon_clock", "icon_vase", "icon_train_car", "icon_stop", "icon_sprout", "icon_target", "icon_vip" } } } :: { { id: number, models: { string } } },
	names = {
		lotus_grandpa = "Ticktock Nectar",
		lotus_pirate = "Pearl Buccaneer",
		lotus_castle = "Ruby Rose Keep",
		lotus_pharaoh = "Dawn Scarab",
		lotus_ice = "Snow Swan",
		lotus_dino = "Sproutasaurus",
		lotus_lava = "Firebird Bloom",
		lotus_space = "Moonbeam Garden",
		hourglass_grandpa = "Tick Tock Twins",
		hourglass_pirate = "Kraken Curse",
		hourglass_castle = "Rosebell Keep",
		hourglass_pharaoh = "Scarab Sunrise",
		hourglass_ice = "Snowdrop Slide",
		hourglass_dino = "Hatchling Hollow",
		hourglass_lava = "The Ember Maw",
		hourglass_space = "Stardust Express",
		crown_grandpa = "Midnight Chimes",
		crown_pirate = "Kraken King",
		crown_castle = "Roseheart Keep",
		crown_pharaoh = "Sunwing Diadem",
		crown_ice = "Aurora Antlers",
		crown_dino = "Hatchling Highness",
		crown_lava = "Emberhorn",
		crown_space = "Saturn Moonrise",
		butterfly_grandpa = "Ticktock Tilly",
		butterfly_pirate = "Captain Flutter",
		butterfly_castle = "Rosette Royale",
		butterfly_pharaoh = "Sunrise Scarab",
		butterfly_ice = "Aurora Lace",
		butterfly_dino = "Jungle Hatchling",
		butterfly_lava = "Cinder Queen",
		butterfly_space = "Orbit Dreamer",
		sword_grandpa = "Pendulum Edge",
		sword_pirate = "Kraken Cutlass",
		sword_castle = "Roseheart Oath",
		sword_pharaoh = "Blade of Sunrise",
		sword_ice = "Snowbell Saber",
		sword_dino = "Raptor Hatch",
		sword_lava = "Cinder Cyclops",
		sword_space = "Nova Eclipse",
		world_grandpa = "Ticktock Town",
		world_pirate = "Kraken Cove",
		world_castle = "Cloudbell Keep",
		world_pharaoh = "Sun Jackal",
		world_ice = "Polar Pebble",
		world_dino = "Ferny First Steps",
		world_lava = "Emberwing",
		world_space = "Cosmic Whiskers",
		carousel_grandpa = "Tick Tock Trot",
		carousel_pirate = "Reef Carousel",
		carousel_castle = "Rosewing Palace",
		carousel_pharaoh = "Sun Cat Parade",
		carousel_ice = "Penguin Peaks",
		carousel_dino = "Hatchling Grove",
		carousel_lava = "Ember Imp Inferno",
		carousel_space = "Saturn Starliners",
		orrery_grandpa = "Around the Clock",
		orrery_pirate = "Kraken Tide",
		orrery_castle = "Roseglass Keep",
		orrery_pharaoh = "Khepri Sunrise",
		orrery_ice = "Frostmoon Vale",
		orrery_dino = "Jurassic Junior",
		orrery_lava = "Doomrock Rising",
		orrery_space = "Midnight Gravity",
		musicbox_grandpa = "Jazzy Tux",
		musicbox_pirate = "Captain Octave",
		musicbox_castle = "Rosette Waltz",
		musicbox_pharaoh = "Sun Pup Sonata",
		musicbox_ice = "Frostwing Lullaby",
		musicbox_dino = "Bongo Hatchling",
		musicbox_lava = "Firebird Fanfare",
		musicbox_space = "Moonbeam Purr",
		genie_grandpa = "Midnight Hoot",
		genie_pirate = "Captain Inky",
		genie_castle = "Rosewing Keep",
		genie_pharaoh = "Anubis Sunrise",
		genie_ice = "Frosttail Wish",
		genie_dino = "Amber Hatchling",
		genie_lava = "Phoenix Spark",
		genie_space = "Purrnova",
		dragon_grandpa = "Tick Tock Tinker",
		dragon_pirate = "Captain Cherry",
		dragon_castle = "Rosekeep Ruby",
		dragon_pharaoh = "Sunny Sphinx",
		dragon_ice = "Frostwing",
		dragon_dino = "Mango Hatchling",
		dragon_lava = "Cinderheart",
		dragon_space = "Pillow Comet",
		mask_grandpa = "Tick Tock Tux",
		mask_pirate = "Captain Calamari",
		mask_castle = "Royal Riddle",
		mask_pharaoh = "Sunset Jackal",
		mask_ice = "Aurora Masquerade",
		mask_dino = "Amber Tricera",
		mask_lava = "Ember Grin",
		mask_space = "Nebula Flutter",
		balloon_grandpa = "Tick Tock Express",
		balloon_pirate = "Skyhigh Buccaneer",
		balloon_castle = "Queen of Hearts",
		balloon_pharaoh = "Sunwing Ra",
		balloon_ice = "Polar Post",
		balloon_dino = "Tricera Treetop",
		balloon_lava = "Caldera King",
		balloon_space = "Starberry Orbit",
		train_grandpa = "Tick Tock Limited",
		train_pirate = "Kraken Cannonball",
		train_castle = "Rosebell Express",
		train_pharaoh = "Sphinx Sunliner",
		train_ice = "Polar Tusk",
		train_dino = "Hatchling Choo Choo",
		train_lava = "Magma Mole",
		train_space = "Milky Way Flyer",
		lighthouse_grandpa = "Ticktock Harbor",
		lighthouse_pirate = "Kraken Rock",
		lighthouse_castle = "Heartlight Tower",
		lighthouse_pharaoh = "Beacon of the Nile",
		lighthouse_ice = "Penguin Passage",
		lighthouse_dino = "Bronto Bay",
		lighthouse_lava = "Emberfang Light",
		lighthouse_space = "Starlight Station",
		ship_grandpa = "Ticktock Belle",
		ship_pirate = "Bottled Kraken",
		ship_castle = "Swan Queen",
		ship_pharaoh = "Solar Scarab",
		ship_ice = "Narwhal Express",
		ship_dino = "Jurassic Drift",
		ship_lava = "Cinder Corsair",
		ship_space = "Starlight Voyager",
		lotus_viking = "Fjordlight Lotus",
		sword_viking = "Ravenfall",
		carousel_viking = "Drakkar Fair",
		dragon_viking = "Pip the Bold",
		hourglass_viking = "Sands of Dawn",
		musicbox_viking = "Midnight Minuet",
		crown_viking = "Jarl of the Pines",
		lighthouse_viking = "Fjordfire Beacon",
		butterfly_viking = "Aurora Clockwing",
		balloon_viking = "Cloud Ram",
		mask_viking = "Raven Revel",
		world_viking = "Firefly Fjord",
		train_viking = "Thunder Express",
		ship_viking = "Bottled Saga",
		orrery_viking = "Nine Skies",
		genie_viking = "The Wish Smith",
		lotus_samurai = "Koi Pearl Bloom",
		sword_samurai = "Dawn Petal Edge",
		carousel_samurai = "Silkfin Festival",
		dragon_samurai = "Mochi Thunder",
		hourglass_samurai = "Sakura Seconds",
		musicbox_samurai = "Lucky Paw Waltz",
		crown_samurai = "Suncrest Shogun",
		lighthouse_samurai = "Firefly Keep",
		butterfly_samurai = "Fluttering Fans",
		balloon_samurai = "Daruma Sky Ride",
		mask_samurai = "Kitsune Whisper",
		world_samurai = "Snow on Fuji",
		train_samurai = "Ember Rail",
		ship_samurai = "Crimson Gale",
		orrery_samurai = "Moon Bunny Orbit",
		genie_samurai = "Wish of the Wind",
		lotus_atlantis = "Pearl of Dawn",
		sword_atlantis = "Breaker of Tides",
		carousel_atlantis = "Seahorse Waltz",
		dragon_atlantis = "Bubblescale",
		hourglass_atlantis = "Coral Countdown",
		musicbox_atlantis = "Clamshell Chimes",
		crown_atlantis = "Empress of Foam",
		lighthouse_atlantis = "Beacon of Triton",
		butterfly_atlantis = "Lagoon Swallowtail",
		balloon_atlantis = "Jellyjoy Express",
		mask_atlantis = "The Manta Masque",
		world_atlantis = "Drowned Sun Palace",
		train_atlantis = "Whale Whistle",
		ship_atlantis = "Sails of Pearl",
		orrery_atlantis = "Reef in Orbit",
		genie_atlantis = "King of the Current",
		lotus_neon = "Pixelheart Bloom",
		sword_neon = "Arcade Thunder",
		carousel_neon = "Sky Taxi Spin",
		dragon_neon = "Kickflip Kiwi",
		hourglass_neon = "Data Drip",
		musicbox_neon = "Bunny Bass",
		crown_neon = "Skyline Royalty",
		lighthouse_neon = "Midnight Expressway",
		butterfly_neon = "Circuit Swallowtail",
		balloon_neon = "Meow Metro",
		mask_neon = "Fox After Dark",
		world_neon = "Sunset Snow Rush",
		train_neon = "Voltline Rocket",
		ship_neon = "Bottle Regatta",
		orrery_neon = "Orbit Arcade",
		genie_neon = "DJ Wishwave",
		lotus_robot = "Honeyvolt Bloom",
		sword_robot = "Thunderplug",
		carousel_robot = "Rocket Roundabout",
		dragon_robot = "Pixel Puff",
		hourglass_robot = "Battery Rewind",
		musicbox_robot = "Bunny Beatbox",
		crown_robot = "King Kilowatt",
		lighthouse_robot = "Crablight Cove",
		butterfly_robot = "Circuit Flutter",
		balloon_robot = "Skywhale Express",
		mask_robot = "Fox Frequency",
		world_robot = "Snowcode Station",
		train_robot = "Turbo Toot",
		ship_robot = "Bytewind Voyager",
		orrery_robot = "Cosmo Command",
		genie_robot = "Wishware 3000",
		lotus_mars = "Eden Hatchling",
		sword_mars = "Red Mesa Ranger",
		carousel_mars = "Saucer County Fair",
		dragon_mars = "Comet Scout",
		hourglass_mars = "Phobos Sandfall",
		musicbox_mars = "Little Green Waltz",
		crown_mars = "Dawn of Two Moons",
		lighthouse_mars = "Ares Landing Light",
		butterfly_mars = "Sun Sail Skipper",
		balloon_mars = "Tangerine Airlift",
		mask_mars = "Valles Sky Fox",
		world_mars = "First Spring on Mars",
		train_mars = "Dustbug Express",
		ship_mars = "Scarlet Dune Clipper",
		orrery_mars = "Rover Moon Lab",
		genie_mars = "Wish Pod Zuzu",
		lotus_end = "Last Dawn Lotus",
		sword_end = "Midnight Verdict",
		carousel_end = "Eternity Parade",
		dragon_end = "Ticktock Hatchling",
		hourglass_end = "The Missing Second",
		musicbox_end = "Swan Mirror",
		crown_end = "Queen of Tomorrows",
		lighthouse_end = "Beacon of Forever",
		butterfly_end = "Prism Hour Moth",
		balloon_end = "Celestial Regatta",
		mask_end = "Masque of Echoes",
		world_end = "Stairway to Dawn",
		train_end = "Last Stop Express",
		ship_end = "Bottled Horizon",
		orrery_end = "Orbit of Infinity",
		genie_end = "Keeper of Wishes",
	} :: { [string]: string },
	stars = {} :: { [string]: { number } }, -- xyz in fila, dal basso in alto
	models = {} :: { [string]: { Piece } },
}
local S, M: any = Meshes.stars, Meshes.models
S.lotus_grandpa = {0.9,0.2,0,-0.6,0.6,2.1,1.6,0.6,-1.6,-1.4,0.7,0,2,0.7,1.1,-0.6,0.7,-2.2,1.7,2,-0.2,-2.7,2.1,-0.1,-1.2,2.1,2.2,0.6,2.6,2.4,0.9,2.6,-2.1,-1.2,2.8,-2,-1.8,3.1,1,1.7,3.2,1,3.1,3.3,0,1.9,3.4,-1.1,-3,3.6,0,-1.5,3.7,-0.4,0.6,3.8,-0.3,0,3.8,1.4,0.8,4.6,-2.1,-0.5,4.7,-1.2,0,4.8,-3.6,-2.7,4.9,-2.3,2.5,5.1,-2.1,-2,5.3,-0.6,3.3,5.3,0.6,-3.3,5.3,0.6,-0.5,5.4,0.9,-1.5,5.6,2.9,1.5,5.6,2.9,-1,5.8,-2.3,1.4,5.9,1.2,2.2,6,-0.7,0.5,6.1,-1,0,6.9,0.4,-1.5,7.4,0.7,0,8.3,-0.5}
S.lotus_pirate = {0,0,0,-2.3,0.4,1.3,1.9,0.4,1.3,-2.1,0.7,-1.9,3.3,0.9,0.2,1.7,1,-0.6,1.7,1,-2.6,0.6,1,3,-0.4,1.1,-2.9,-1.1,1.3,2.4,-2.3,1.3,-0.2,0.3,2,-1,-1,2,0.5,1.4,2.3,1.1,-3.6,2.4,0,2.8,2.6,-0.1,-1.3,2.8,-1.3,0.2,3.3,0.1,-0.6,3.6,1.6,0,3.7,-3.3,1.9,3.8,-0.5,2.5,3.9,-2.1,-2.5,3.9,-2.1,3.1,4.2,0.6,-3.1,4.2,0.6,1.4,4.5,2.7,1.5,4.5,1,-1.8,4.6,-0.8,0.9,4.7,-2.2,-0.9,4.7,-2.2,0.7,5,-0.4,-0.9,5.2,0.5,-0.5,5.7,2.1,2.1,6.2,0,1.3,6.6,1.7,-0.2,6.8,-0.2,-0.5,7,-2.1,-1.9,7,0.9}
S.lotus_castle = {-2.1,0,1.2,0,0,0,-1.2,0,-2.1,-2.9,0.1,-1.6,3.3,0.1,-1.2,2,0.4,1.2,0,0.5,2.2,0.5,0.6,-2.4,1.5,0.6,-0.6,-2.2,1.4,-0.2,-1.2,1.4,1.8,2,2,0,-1,2.1,-1.8,2.8,2.3,-1.5,1.2,2.4,-1.5,1.2,2.7,2.1,-2.1,2.7,1.2,-0.1,2.7,0.2,2.7,3.4,-0.5,-3,3.5,-0.7,-0.6,3.5,1.8,0,3.7,-2.6,-1.6,3.8,-1.6,1.9,3.9,-1.6,-1.4,4.4,0.4,1.3,4.5,2.7,-1.3,4.5,2.7,1.4,4.6,0.9,0.5,4.9,-0.7,0,5.1,1.8,-2.4,5.5,-0.9,2.4,5.5,-0.9,1.1,6.2,0.2,-0.9,6.2,-0.1,3.8,7,-1,-3.8,7,-0.9,0,7.3,-1.3,0,7.3,0.9}
S.lotus_pharaoh = {0,0,0,1.6,0,0.9,1.6,0.2,-0.9,-0.9,0.2,-1.6,-1.6,0.2,0.9,0,0.2,1.8,0.8,0.9,0.5,-0.9,0.9,-0.5,-2.8,1.3,-0.1,2.8,1.3,0.1,0.2,1.4,1.4,-0.1,1.7,-1.3,-1.2,2,0,1.3,2,-0.4,-2.4,2.4,0.3,-0.7,2.5,1.2,0.4,2.7,0.6,-3.5,2.8,0.1,3.5,2.8,0.1,-0.5,3.1,-2,1,3.1,-1.8,-1,3.3,-0.5,0.3,3.3,-0.5,1.8,3.3,0.8,-2.2,3.3,-1.1,2.2,3.3,-1.1,0.2,3.4,1.6,-2.1,3.5,0.7,-0.9,3.7,2.1,-0.2,4.1,0.5,-3.4,4.2,-0.2,3.4,4.2,-0.2,1.1,4.6,-0.3,-1.1,4.6,-0.3,0,5.2,-0.5,1.1,5.9,-0.4,-1.1,5.9,-0.4,0,6.6,-0.5}
S.lotus_ice = {2.1,0,-2.6,0,0.1,0,-1.3,0.1,2,3.3,0.2,0,0,0.2,-3.3,-2.9,0.2,-1.7,1.7,0.2,2.9,0,0.2,3.3,2.9,0.2,1.7,-1.7,0.2,-2.9,-3.1,0.3,0.5,1.2,0.9,1.5,-1.3,1.2,0.2,1.9,1.5,-1.4,-0.9,1.6,-1.9,-2.3,1.7,2.3,0,1.8,2.4,1.9,2.2,0.7,-2.6,2.4,0.3,-0.2,2.7,-0.1,0.1,3.5,-2.5,-2.2,3.8,-1.5,2.2,3.8,-1.5,-1.7,3.9,2.3,2.3,3.9,0.3,0.5,4.1,-0.8,0.9,4.1,2,-1.5,4.1,-2.8,-0.8,5,-0.2,-3.1,5.1,4,1.5,5.2,-1.9,1.2,5.6,-0.3,-1.8,5.6,2.9,-0.5,5.7,-2.4,1.5,5.9,1.9,-2.2,6,1.1,-1.5,6.7,-0.5,0,7.6,-0.6}
S.lotus_dino = {0,0,0,1.3,0,1,1.3,0,-1,-2,1.1,2.3,2.6,1.1,-1.5,-1,1.1,-2.9,2,1.1,2.3,3,1.1,0.5,0,1.1,3,-2.2,1.2,-0.1,0.5,1.9,-1.7,-1.2,1.9,-1.3,0.7,2,1.1,-0.4,2.8,0,-0.6,2.9,1.9,-1.4,2.9,-3.5,1.4,2.9,-3.5,-3.4,3.2,-1.5,-2.6,3.3,0.2,3.2,3.3,-1.4,1.6,3.4,-0.1,3.4,3.5,1.3,-1.5,3.6,-1.7,0.8,3.6,2.8,-1.4,3.7,3.3,0,4.1,-2.8,-0.8,4.5,0.1,1.9,4.6,1.6,-1.9,4.6,1.6,1.7,4.9,-1.5,-2,5.2,-0.7,0.8,5.4,0.2,-2,6.3,0.9,0,6.5,1.8,0.4,6.6,-2.1,1.7,6.6,1.4,-0.8,7.4,0,1.6,8.4,-0.2}
S.lotus_lava = {0,0,0,0.5,0.1,-1.8,-0.5,0.1,1.8,1.3,0.1,1.3,2.4,0.1,-2.5,-2.4,0.1,2.5,1,0.1,3.3,-1,0.1,-3.3,3.4,0.1,0.8,-3.4,0.1,-0.8,-1.3,0.1,-1.3,-2.5,0.2,0.7,2.3,0.6,-0.7,-1.5,1.4,1.7,-1.9,1.5,-0.4,0.2,2.1,-1.3,0.6,2.1,1.8,1.9,2.3,0,-1.6,2.9,-2.2,-1.3,3,1.2,0,3.1,-2.8,2.5,3.5,-1,0.5,3.6,0.7,2.5,3.7,0.6,-2.5,3.7,-1,1.6,3.7,-2.4,0,3.8,2.5,-2.5,4.4,0.6,-0.2,4.4,-0.9,1.6,4.5,2,-2.9,5.4,-0.9,2.7,5.4,-0.7,1.2,5.5,0,-1.4,5.6,0.1,0,6.8,0,1.4,7,-0.9,-2.7,8,-1.4,2.7,8,-1.4}
S.lotus_space = {0,0,0,2.2,0.2,0,0,0.2,2.3,1,0.3,-1.7,-1.7,0.3,1,1.6,0.4,1.6,-0.5,0.5,-2,-2,0.8,-1.3,1.1,1.4,-0.3,-3.1,1.7,-1.2,0,1.8,-2.6,2.3,1.9,1,2.3,1.9,-1.5,-0.5,2,-0.1,-1.8,2.1,1.5,0,2.1,1.6,1.2,2.3,2.9,-2.1,2.5,-0.5,-1.3,2.5,3,0.8,2.7,-1.5,1.9,2.8,-0.2,-3.7,3.1,-0.6,0.7,3.6,0.5,-1,3.8,1.1,-1,3.9,-1,0,4.2,2.6,-2.6,4.4,-1.2,0.7,4.4,-1.3,2.4,4.5,-1,1.4,4.9,0.1,-0.2,5.2,0.2,-1.5,5.4,-0.5,0,5.6,-2.4,-1.7,5.7,1.7,1.7,5.7,1.7,-2.9,6,-0.6,1.3,6.7,-0.6,-0.9,7.1,-1.2}
S.hourglass_grandpa = {-2.4,0.3,-0.4,2.4,0.3,-0.4,0.6,0.4,0,-1.1,0.7,0.3,0,1.2,1.8,1.4,1.5,-1,-1.4,1.5,-1,0,1.6,-1.8,1.4,2.2,0.5,-1.4,2.2,0.5,3.2,2.3,0,-3.1,2.4,-0.2,0,2.5,0.9,-0.4,2.7,-0.6,-2.8,3.7,-0.4,-3.8,3.8,0.5,2.1,3.9,0.2,0,4,0.1,3.8,4,0.5,-1.9,4,0.5,0.4,5,-1.2,0,5.1,1.3,-1.5,5.3,-0.9,2.9,5.4,-0.2,1.5,5.7,0.8,-3,5.7,0.3,1.7,6.5,-1,-2.8,6.6,-0.9,0,6.7,-1.9,-0.6,6.7,1.8,0.6,6.7,0.1,-2.3,7,1.2,-1,7.1,-0.2,2,7.2,1.1,1.6,7.7,-0.3,-3,7.9,-0.1,3,7.9,0,0.3,8.3,0.2}
S.hourglass_pirate = {0,0,-2.8,1.5,0,2.3,-2.1,0,-1.8,2.7,0,0.4,2.1,0,-1.8,-2.6,0.3,0.9,-0.9,0.7,2.6,0,0.9,0,3.1,1.7,-1.1,0,1.9,-1.6,-1.6,1.9,0,-0.5,1.9,1.5,1.5,2.3,0.9,-2.9,2.5,-1.2,-3.1,2.8,0.6,3.2,3,0.5,0,3.7,0.1,2.3,4.2,-1.5,-2.6,4.4,-1.2,-3.3,4.7,0.9,3.3,4.7,0.8,1.2,4.8,0.4,-0.8,4.8,-1.1,0,5.1,1.5,0.9,5.1,-1.2,-1.6,5.9,-0.1,1.2,6.2,1.6,0,6.2,-1.9,1.4,6.3,0,-1.2,6.4,1.6,0.1,7.5,1.9,-2.3,7.5,1.3,2.7,7.7,1.3,-2.8,7.7,-1.1,2.8,7.7,-1.1,1,7.9,0.4,-0.8,8.2,0.8,0,8.3,-0.8}
S.hourglass_castle = {0,0,2.1,-2.5,0,-0.6,2.5,0,-0.6,-1.6,0,0.6,0,0.3,0,1.6,0.4,1,0,0.7,-2.3,2.6,0.9,0.2,1.2,1,-1.3,-1.2,1,-1.3,-0.4,1.1,1.2,-0.3,1.6,-0.6,-1.7,1.6,0.6,-2.4,1.6,-0.6,1,1.8,0.6,2.2,2.4,-0.6,2.2,2.4,0.7,0,2.7,0.1,-2.6,3.4,-0.2,2.6,3.5,0,0.3,3.5,-1,-1.1,3.6,-0.7,1.3,3.7,0.8,-0.6,3.8,0.9,-2,4.4,0.8,1.3,4.6,-0.8,-2,4.7,-0.6,2.6,4.8,0.2,0,4.9,1.6,0,5,-1.6,0.7,5,0.4,-0.6,5.1,0,0,6,-0.8,-2.2,6,0,2,6.1,0,0.6,6.3,0.2,-0.9,6.6,0.3,0.6,8.4,0}
S.hourglass_pharaoh = {-2.1,0,-2.1,2.1,0,2.1,-2.1,0,2.1,2.1,0.3,-2.1,0,0.7,0,-1.1,0.7,-0.8,-2,0.7,0.3,0,0.9,1.8,0,0.9,-1.8,1.8,0.9,0,-1.1,1.7,0.8,0.8,1.7,-1.1,-1.3,2,-0.8,1.1,2.1,0.7,-3,2.5,0.1,3,2.5,-0.1,1.8,2.6,-0.4,0,3.2,0.1,1.8,3.7,0.4,-1.8,3.9,-0.2,-3.7,4,0.1,3.7,4,-0.1,0.3,4.1,-1,0,4.3,1.2,1.6,5.1,0.5,1.5,5.2,-0.9,-1.4,5.2,1,-0.6,5.4,-1.7,-1.7,5.4,-0.6,0.9,5.5,1.5,-3.5,5.5,-0.1,3.5,5.5,0.1,0,5.9,0,0.7,6.1,-1.1,-0.2,6.2,1.4,-1.2,6.7,0,1.2,6.7,0,0,7.7,0}
S.hourglass_ice = {0,0,-2.4,-2.1,0,-1.2,2.1,0,-1.2,1.2,0,2.1,1.8,0.6,0.3,-3,0.6,1.5,3,0.6,1.5,0,1,0,1,1,-1.7,-1,1,-1.7,-1,1.1,1.4,-1.8,1.1,0,0,1.2,2.8,2.7,1.9,-1,1.4,2,0.8,-2.5,2.1,-1.1,1.2,2.5,-1.3,0.7,2.6,-2.7,-1.8,2.8,-2.2,-2.8,3.2,0.5,0,3.3,0.1,-1.2,3.6,2.6,1.3,3.8,2.5,-1.1,4.2,-1.2,1.4,4.4,0.8,-1.1,4.5,0.8,2.8,4.5,0.3,0.9,4.5,-0.7,1.9,4.9,-2.1,-0.7,5.3,-2.8,-2.7,5.4,-1,0.5,5.7,1.6,1.8,5.8,0,-2.4,5.9,1.6,0.2,6.2,-0.7,-1.6,6.2,-0.1,-0.4,6.9,0.9,0,8.4,0}
S.hourglass_dino = {0,0,-2.5,1.9,0,1.5,2.4,0,-0.5,-2.6,0.3,0.6,-1.2,0.3,2.4,0,0.7,0,-2.1,0.8,-1.6,0.7,1.2,2.3,0.8,1.7,-1.1,-0.8,1.7,-1.1,-1.2,1.9,0.9,2.5,1.9,-1.4,-2.5,1.9,1.4,2.6,2,0.8,0.8,2.1,0.4,-2.5,2.8,-0.3,0,3.3,0.1,1.7,3.9,-0.9,-1.6,4.1,1.1,0.4,4.3,-1.1,-1.4,4.5,-0.8,0,4.6,1.3,1.1,4.6,0.4,1.5,5.4,1.8,1.5,5.4,-1.8,-3.1,5.4,-0.9,3.1,5.4,-0.9,-1.6,5.5,0.5,-3,5.7,0.9,0,5.8,-1.8,-0.2,5.8,-0.2,-1.8,6.3,-0.7,2.8,6.3,0.7,-0.7,6.4,1.3,1.1,6.4,0,0.5,7.3,1.1,-0.2,7.4,-1.3,0,8.4,0}
S.hourglass_lava = {0,-0.1,-2.5,1.4,-0.1,2,-2.3,-0.1,0.8,2.3,-0.1,-0.8,0,0,0,1.4,0.1,-2,-0.7,0.6,2.2,-1.9,0.7,-1.4,2.6,0.8,0.9,0.9,1.5,-1.3,1.2,1.6,0.8,-1.2,1.7,0.4,-0.7,1.7,-1,-2.4,2,-0.5,3.3,2.4,0,-3.2,3.1,0,0,3.2,0.1,3.1,3.9,0,0.7,4.3,-1,-1.2,4.3,-1.2,-1.2,4.3,1.2,1.9,4.9,-0.1,0.9,4.9,1.3,-1.7,5.3,0.1,0,6.2,-2.1,0,6.2,2.1,2.8,6.3,-0.1,0,6.3,0,1.9,6.6,1.5,1.9,6.6,-1.5,-1.9,6.7,-1.8,-1.9,6.7,1.8,-1.2,7.2,-0.2,2.6,7.8,0,-2.6,7.8,0,-0.6,8,-1.6,-1.1,8,1.3,0,8.3,0}
S.hourglass_space = {0.4,0,-1.4,-0.8,0.2,1.5,1.6,0.2,-0.4,1,0.2,1.4,-1.6,0.2,0.5,-0.9,0.2,-1.3,-0.2,0.4,0,-2.8,0.8,1.3,-1.3,1.1,-0.3,0.9,1.1,0,-3.1,1.3,-0.4,-1.5,1.3,0.8,-1.5,1.3,2.7,-0.3,1.5,0.9,-0.3,1.8,-1,0,1.9,3.4,-2.7,2,-2,2.4,2.2,0.1,-2.5,2.6,0,-1.5,2.8,-3.1,0,2.9,0.1,1.5,2.9,2.7,2.4,3.5,0,2.1,3.5,1.6,1,3.6,-0.3,-0.1,3.9,-3.6,3.2,4.1,2.3,-2.3,4.2,0,-0.7,4.2,-0.6,1.5,4.2,0.6,0.7,4.2,-1.2,3.1,4.4,0.4,1.5,4.5,-2.6,0,4.5,1.2,2.7,4.6,-1.3,1.1,5.1,0,-1.3,5.1,0,0,5.5,0}
S.crown_grandpa = {0,0,0,-0.6,0,-3,2.5,0.2,-2.5,3.5,0.4,0.9,-0.9,0.4,3.5,-3.1,0.4,1.8,1.8,0.4,3.1,0.9,0.4,-3.5,-3.2,0.5,-1.3,-1.1,0.7,1.5,-1.5,0.7,-1.1,0.6,0.7,1.7,2.2,1.1,-0.7,-3.3,1.7,0,-1.7,1.8,2.8,1.1,2,-3.1,-1.1,2,-3.2,0.1,2.2,3.8,1.9,2.3,1.9,-2.6,2.3,1.5,-2.6,2.6,-1.9,3.1,2.9,0.1,-3.3,3.4,0,-1.7,3.5,2.8,1.5,3.7,3.5,2.4,3.8,-2.4,-0.3,4,3.6,0.1,4.4,-3.1,3.2,4.5,0,1.1,4.8,-1.5,-2,4.9,1.8,2,4.9,2,-0.1,5.1,-0.1,-1.5,5.1,-1.8,-2.4,5.2,0.1,-0.2,5.3,1.9,1.9,5.4,0.1,-0.5,7.2,0}
S.crown_pirate = {0,0,0,-2.4,0,0.7,2,0.2,-2.3,3.1,0.2,0,-1.7,0.4,2.6,-0.2,0.4,-3.1,-3,0.4,-0.8,0.5,0.6,3,2.4,0.6,2,-2.4,0.6,-2,-1.2,1.2,0.3,-2.3,1.3,1.3,1.6,1.4,0.6,-0.7,1.6,3.2,0.2,1.9,2,-2.8,1.9,-0.1,0,1.9,-2.4,2.5,2,-0.8,1.4,2.4,2.8,-1.7,2.5,1.7,-1.6,2.5,-2.2,-1.8,2.8,0.3,1.7,2.9,-2.3,2.8,3.1,0.9,-0.4,3.1,3.7,0.4,3.4,1.1,0,3.5,-2.9,-2.5,3.5,-0.8,-3.1,3.7,0.9,-1.3,3.9,2.6,0.9,4.1,2.7,1.9,4.2,-0.5,-0.8,4.3,-1.7,-1.5,4.4,1.1,1.5,5.1,1.2,3.2,5.1,0.4,-2.9,5.3,0.2,0.8,5.4,-1.7}
S.crown_castle = {0,0,0,-3.2,0.3,0,1.8,0.3,2.7,-2.3,0.4,2.3,-2.3,0.4,-2.3,0,0.4,3.3,3.3,0.5,0.9,0.9,0.5,-3.3,2.9,0.5,-1.7,1.3,0.9,0.5,-0.3,1.2,-1.9,1.9,2.1,-2.3,-1.5,2.4,1.9,-2.9,2.5,-0.8,1.6,2.6,3.2,-0.4,3,4.2,-0.7,3.4,-2.7,2.7,3.4,0.7,0,3.6,2.4,-2.3,3.6,3.5,2.3,3.8,-2.3,-2.8,3.9,1.1,-2.4,4,-2.1,-0.3,4.1,0.7,1.6,4.4,1.9,2.1,4.7,3.7,-1.4,4.7,1.9,0.7,5,-0.9,0,5.4,2.9,0.7,5.5,0.9,0,5.6,-2.9,2.9,5.6,0,-2.7,5.7,-0.1,-2.1,6.1,-2.1,2.1,6.3,2.1,-2.1,6.3,2.1,2,6.4,-1.9,0,6.8,0}
S.crown_pharaoh = {0,0,0,2.6,0,-1.5,0,0.1,-3,-3,0.1,0,0,0.2,2.8,2.2,0.6,0,1.5,0.9,2.7,1.5,1,-2.6,-2.1,1.2,-2.1,2.6,1.2,1.5,-2.6,1.2,1.5,-1,1.5,2.1,0.3,2.2,3.7,-2,2.3,3.2,2.2,2.4,3.2,1,2.6,-2.1,2.3,2.6,-0.4,-0.8,2.6,-2.2,1,2.6,1.7,-1.9,2.6,-0.5,-1.9,3.8,1.9,-2,3.8,-2.1,2.6,3.9,-1.5,0,3.9,-2.9,1.9,4,1.9,-3,4.2,0.3,3,4.2,0.4,0,4.4,3,-2.5,4.4,3.5,2.5,4.4,3.5,1.6,4.5,-2.7,1.1,5.3,3.6,0,5.5,-3.5,3,5.5,-1.7,-3,5.5,1.7,3,5.5,1.7,-2.8,5.6,-1.6,0,6.7,3.5}
S.crown_ice = {0,0,0,1.7,0,-1.5,-1.7,0,-1.5,0,0.4,3,2.7,0.4,1.2,-2.7,0.4,1.2,3,0.4,-0.4,-3,0.4,-0.4,-0.8,0.4,-2.9,0.8,0.4,-2.9,1.1,0.9,1.7,-1,1.1,1.6,0,1.8,-2.7,1.6,1.8,-1.8,-1.6,1.8,-1.8,-2.4,1.9,0.8,1.8,2,0.7,0.3,2.4,2,2.9,2.5,-0.7,-2.9,2.5,-0.7,-2.3,3,2.1,2.3,3,2.1,-2.7,3.6,0.6,1.7,3.7,-2.4,-1.7,3.7,-2.4,0,3.9,3.4,1,3.9,2.1,2.6,4.6,0.5,0,4.9,-3.1,-1.7,5,2,-2.3,5.5,-1.3,2.3,5.5,-1.3,1.7,5.7,2.1,-2.6,5.7,0.4,-3.8,5.7,1.4,3.8,5.7,1.4,0,5.8,2.9,0.9,5.9,-2.5}
S.crown_dino = {0,0,0,2.4,0,-0.6,-2.3,0.3,1.8,-0.5,0.6,-2.6,0.5,0.6,2.3,2.8,0.8,1.3,-3.1,1,-1.2,2.8,1.4,-2,1.4,1.4,-3.2,-1.7,1.5,3.1,-1.3,1.6,-0.7,1.3,1.6,0.8,2.9,1.6,-0.2,-3.6,1.7,0.8,0,1.7,3.7,-0.8,2.2,1.4,-2,2.3,-2.4,1.5,2.6,2.3,0.6,2.7,-0.5,-3.1,3,-0.9,1.8,3.2,-2.7,-0.3,3.2,-3,-1.8,3.3,2.4,3,3.3,-1.1,-2.7,3.8,0.9,2.7,3.8,0.9,1,4,1.3,-0.6,4.1,-0.1,0,4.6,2.4,0,4.6,-1.6,-1.6,4.9,-1.4,1.9,5.3,-1.4,0.5,5.6,-0.1,1.6,6.1,1.6,-1.5,6.1,1.6,1.6,6.9,-0.8,-1.6,6.9,-0.8,0,7.3,-0.8}
S.crown_lava = {0,0,0,2.3,0,-0.4,0,0.2,1.6,1.5,0.4,2.6,1.7,0.4,-2.5,-2.4,0.4,-1.7,-1.1,0.4,2.7,-0.5,0.4,-2.8,-2.2,0.4,0.8,1.6,0.9,1.1,0,1.4,3.3,-0.4,1.8,-1.5,-2.1,1.9,-0.6,2.8,1.9,1.1,-0.5,2,1.2,1.4,2.1,-0.3,1.6,2.3,-2.7,-3.3,2.4,0.8,1,2.5,1.8,-1.6,2.6,-2.7,2.8,2.8,-1.6,0,3.2,3.3,-2.3,3.2,3,2.3,3.2,3,0.2,3.4,0,-1.9,3.4,1.5,0,3.6,-3.1,3.7,3.6,1,-2.6,4.1,-1.5,-3,4.4,0.5,-0.8,4.7,0.5,-1.3,4.7,2,-0.7,4.9,-2.3,3,5.1,0.4,0,5.7,2.3,0.7,6.1,-2.3,-0.1,6.1,0,-2.9,6.3,0.4}
S.crown_space = {0,0,0,-0.7,0.2,-2.7,-0.7,0.2,2.7,1.4,0.2,-2.5,1.4,0.2,2.5,-2.5,0.2,1.4,2.5,1.4,-1.4,2.8,1.4,0.7,-2.8,1.8,-1,0.5,1.9,2.7,-1.2,2,-2.5,1.2,2,-2.5,-1.2,2.1,3.4,2,2.5,2,3,3.1,-1,-2.7,3.2,1.3,0,3.3,-3.2,1.5,3.5,3.4,3,3.7,0.7,-2.1,3.8,-2.3,1.9,4.1,-2.6,-0.8,4.2,3.6,-0.1,4.5,0.9,-0.6,5,-0.8,-3.4,5.2,-0.7,3.2,5.2,-1.4,-2.2,5.4,2.7,-0.2,5.5,-3.6,-1.6,5.8,0.4,1,5.9,-0.8,-1.3,6,-2.2,0,6.2,3.6,2.2,6.7,2.8,0.6,6.7,1.5,1.2,6.9,-3.3,-3.4,6.9,0.6,2.7,7,0.6,-0.5,7.5,0}
S.butterfly_grandpa = {2.4,0,0,-1.7,0,-1.2,-2.3,0,0.7,0,0,0,1.7,0.2,-1.2,-0.3,0.3,1.8,-0.6,0.4,-1.8,1.5,0.5,1.2,-1.5,0.8,1,0.6,1.1,-1.8,0.1,1.4,0.7,-0.4,1.5,-0.7,-1.8,1.7,0,1.4,1.7,0,0.9,1.8,1.8,-0.9,1.8,1.4,2.1,3,0.2,0,3.1,0.5,-2,3.1,0,1.3,3.8,-0.1,-2.9,4.1,-0.1,2.9,4.1,-0.1,-1.2,4.2,0.3,0,4.6,-0.4,0.2,5,0.7,-3.1,5.6,-0.7,3.2,5.6,-0.3,0.1,5.8,-0.5,-1.6,5.8,-0.5,1.8,5.9,-0.5,-0.3,6,0.5,1,6.8,-0.4,-1,6.8,-0.1,-3.6,7.1,-0.7,3.6,7.1,-0.7,0.1,7.1,0.4,-2,7.4,-0.5,2,7.4,-0.5}
S.butterfly_pirate = {0.9,0,-2.3,-2.3,0,0.9,2.4,0,0,1.6,0.1,1.9,-2.4,0.1,-0.7,0,0.3,0,-1.1,0.3,2.4,-0.7,0.3,-2,2.1,0.4,-1.3,0.4,0.4,2.5,2.6,1,1.2,-0.7,1.1,-0.9,0.6,1.1,0.9,-2,1.1,-1.7,-1.4,1.3,0.7,-2.8,1.5,-0.6,-0.2,1.7,2,2.5,2,-0.5,0,2,0,0.1,2.1,-1.4,1.6,2.1,1.2,-2.3,2.4,0.4,1.4,2.6,-1.2,-1.5,2.6,-1.1,1.8,3.4,-0.1,0,3.4,0.5,-1.4,4.1,0.3,1,4.6,0.3,-2.7,4.8,-0.4,2.7,4.8,-0.4,0.1,5.3,-0.5,-3.4,6.1,-0.5,3.4,6.1,-0.5,1.9,6.7,-0.7,-2,6.8,-0.1,0,7.3,0.1,-3.8,7.7,-0.8,3.8,7.7,-0.8}
S.butterfly_castle = {0,0,-1.9,0,0,1.9,1.1,0.4,1.5,0,0.4,0,-1.2,0.5,1.2,1.9,0.8,0,-1.9,0.8,0,1.2,0.9,-1.2,-1.2,0.9,-1.2,0,1.2,1.6,0,1.5,-0.3,1.1,1.6,-0.2,-0.9,1.6,1.3,0.9,1.6,1.3,-0.2,1.6,-1.6,-1.1,1.6,-0.2,0,2,0.7,-1.4,3,0.2,1.4,3,0.2,0,3.6,0.4,-1.1,4.4,-0.3,1.3,4.4,0.2,-2.6,4.5,-0.4,2.6,4.5,-0.4,0.1,5.1,-0.4,-0.1,5.5,0.6,-0.9,5.6,-0.1,1.2,5.8,0.1,-1.8,6.2,-0.8,1.8,6.3,-0.8,0,6.6,0.3,-1,6.7,0.1,-2.7,7,-0.9,2.7,7,-0.9,1.1,7.6,-0.6,-1.1,7.6,-0.6,-2.3,8.3,-0.9,2.3,8.3,-0.9}
S.butterfly_pharaoh = {2.1,0,0,0,0,0,-2.1,0.2,0,0,0.2,2.1,0.3,0.6,-2.1,1.6,0.8,0.3,-0.3,0.8,-1.4,-1.6,1,0.3,-0.3,1,1.6,0.3,1.1,0.9,-0.9,1.3,-0.3,1.1,1.3,-0.3,0.3,1.3,-1.1,0,1.4,0,1.1,2.2,0,0,2.4,0.3,1.9,2.5,-0.2,-1.7,2.6,-0.1,1.4,3,0.3,-0.8,3.1,-0.2,-2.6,3.6,-0.4,2.6,3.6,-0.4,0.4,3.7,0.2,1.5,4,0,-1.8,4,-0.1,-0.7,4.1,0,2.4,4.5,-0.2,-3.6,4.7,-0.4,3.6,4.7,-0.4,0.2,4.8,-0.2,1.5,5,-0.3,-2.1,5,-0.3,-0.9,5.3,0.2,2.7,5.3,-0.8,0.9,5.5,0.1,0,5.8,0.2,-3.3,6.2,-0.5,3.3,6.2,-0.5}
S.butterfly_ice = {0.8,0,-2.1,-2.2,0,0.4,1.4,0,1.7,0,0,0,2.2,0.2,-0.4,-2.1,0.2,-0.9,-0.8,1,2.2,-1.6,1,-1.8,1.7,1,-1.5,2.2,1,1,-0.1,1,-2.3,0.8,1,2.2,-0.7,1.1,0.5,1.7,1.8,-0.3,-0.2,1.9,-0.8,0.5,1.9,1.4,-1.7,2.1,0.6,-2,3,-0.4,2.2,3.1,0,0,3.3,0.5,-2.8,4,-0.8,2.9,4.1,-0.6,1.4,4.2,0.3,-1.4,4.5,0.2,0.2,5,-0.4,-3.3,5.9,-1.3,3.4,5.9,-1.1,1.8,6,-1,-2.1,6.1,-0.3,0,7,0,-2.3,7,-1.3,2.5,7.1,-0.7,-3.6,7.2,-1.6,3.6,7.2,-1.4,-1.2,7.8,-0.8,1.2,7.8,-0.8,-2.9,8.2,-1.3,2.9,8.2,-1.3}
S.butterfly_dino = {0.5,0,-1.7,1.8,0,-0.3,0.1,0.2,0.6,-0.9,0.3,-0.5,-2,0.4,0.9,0.5,0.5,-0.5,1.9,0.6,1.5,-2.3,0.6,-0.7,-1.1,0.6,2.2,0.5,0.6,2.4,-1.3,0.6,-2.1,1.8,0.6,-1.6,0.9,1.1,0.4,0.2,1.4,-1.4,-1.1,1.6,-0.9,-1,1.6,1,0.6,1.7,1.3,1.3,1.8,-0.6,0,2,-0.2,-1.2,2.7,0.2,1.2,2.8,0.1,0,3.1,0.5,-2.6,3.9,0,2.6,3.9,0,1.1,4,0.5,-1.1,4.4,0.4,1.6,4.6,-0.5,0.2,4.7,-0.4,-0.2,5,0.7,-3.5,5.2,-0.7,3.5,5.2,-0.7,-1.8,5.7,-0.3,1.8,5.7,-0.3,0,6.4,-0.1,-2.2,6.9,-0.2,2.2,6.9,-0.2,-3.3,6.9,-0.7,3.3,6.9,-0.7}
S.butterfly_lava = {0,0,-2.3,-2.2,0,0.7,2.2,0,0.7,-1.3,0,-1.9,2.2,0,-0.7,-1.3,0,1.9,1.2,0,1.7,1,0.2,-1.3,-1.6,0.2,-0.5,0,0.3,0,0,0.8,2.6,1.1,1.2,1.4,-2,1.3,-1.3,1.9,1.3,-1.5,-1,1.4,1.3,-0.4,1.8,-0.8,1,1.9,-0.2,2.4,2.2,0.8,-2.4,2.2,0.8,0,2.2,-2.6,-3.2,2.9,-0.1,0.5,2.9,-0.9,0,3.1,0.5,-1.6,3.7,-0.2,3.5,4,-0.2,1.6,4.1,0.2,-3.4,4.3,-0.4,0.2,4.9,-0.4,1.3,5.2,-0.4,-1.4,5.3,0.1,-0.3,5.8,0.5,2.4,5.9,-0.2,-3.3,6.4,-0.5,0.4,6.6,-0.2,2.1,7.2,-0.9,-1.3,7.3,-0.7,3.7,7.7,-0.8,-3,8.3,-1}
S.butterfly_space = {-1.8,0,-0.8,1.4,0,-1.4,0,0,-2.2,1.9,0,1.1,-1.9,0,1.1,0,0.7,2.1,0.8,1.2,-2.5,-0.5,1.2,-2.2,0,1.3,0.5,2.2,1.3,0.6,-2.7,1.4,0.5,1.5,1.4,-0.8,-1.4,1.6,-0.9,1.8,1.6,2,-1.4,1.6,1.6,0,1.8,-0.9,-1,2.1,0.2,-2.3,2.9,-0.1,0,3.1,0.4,1.7,3.1,-0.2,-3,4.2,-0.2,3,4.2,-0.2,-1.4,4.2,0.2,1.6,4.9,0.1,0.2,4.9,-0.4,-1,5.6,0.2,-3.3,5.9,-0.8,3.1,5.9,-0.3,1.7,5.9,-1.2,-2.7,6.2,0.6,-1.4,6.3,-1,3,6.6,-1.4,0,6.7,0.6,2.1,6.9,0.7,1.1,7,-0.4,-3.5,7.5,-0.7,3.5,7.5,-0.7,-2,7.7,-0.6}
S.sword_grandpa = {0,0,0,-2.2,0,1.3,1.3,0,2.2,2.2,0,-1.3,-1.3,0,-2.2,0,0.4,2.6,0,0.4,-2.6,2.6,0.4,0,-2.6,0.4,0,-1.2,0.7,1.9,2,0.7,1.2,1.6,1,-1.6,-1.6,1,-1.6,1.5,1,-0.2,0.1,1.1,1.6,-0.5,1.2,-0.3,-1.1,1.5,0.8,-2.1,1.5,0.2,1,1.5,0.8,1.3,2.3,-0.2,-1.2,2.3,-0.2,0,2.4,-0.7,0,2.4,0.7,-2.3,3.1,0.1,2.3,3.1,0.1,-0.7,3.8,0.1,0.6,3.8,-0.2,0,4.9,0.6,-1.5,4.9,0.4,1.5,4.9,0.4,0,5.2,-0.6,-0.9,6,0.1,0.7,6.1,-0.2,0,6.2,0.7,-2.3,6.5,-0.1,2.3,6.5,-0.1,-0.2,7.1,-0.2,0.2,8.4,0}
S.sword_pirate = {2.6,0,-0.7,-2.6,0,0.7,0,0,0,1.3,0,-2.3,0,0.4,2.9,0,0.4,-2.9,-2.1,0.4,-2.1,-2.1,0.4,2.1,-2.8,0.4,-0.8,2,0.5,1.6,0.2,0.7,1.4,2,0.9,0.2,-0.7,1.1,0,3.1,1.4,0.6,1.8,1.5,-1.1,-1.2,1.6,1.2,-2.9,1.6,1,-0.1,1.9,0.8,-1.6,1.9,-0.4,0,2,-0.5,1.2,2.1,0.9,1.1,2.5,-0.3,-1.8,2.6,-1.9,-2.7,3.1,0.2,2.7,3.1,0.2,1.5,3.1,-1.8,-1.8,3.6,-1,1.5,3.7,-0.5,-0.8,3.7,-0.2,0.4,4.3,-0.2,-0.2,5.1,0.9,-1.7,5.2,0,0.3,5.8,-0.2,-1.1,6.1,-0.3,-3,6.2,-0.1,-1,6.6,1.3,0.5,7,-0.2,-1.5,8.3,0}
S.sword_castle = {0,0,0,1.5,0,-2.1,-2.4,0,-0.8,0,0.4,2.7,-1.6,0.4,-2.2,-1.6,0.6,1.9,0.4,0.7,-2.4,2.5,0.8,0.1,1.8,0.9,1.8,2.2,0.9,-1.3,0,1,1.4,-2.5,1.1,0.2,-1,1.3,-0.8,1,1.3,-0.8,1,1.7,0.7,-1,1.7,0.7,0,2,-2.3,0,2,2.3,-1.8,2.5,1.6,2.2,2.6,-1.2,2.2,2.6,1.2,-2.2,2.6,-1.2,1,2.6,-0.6,-1,2.6,-0.6,0,2.8,0.5,1.3,4.1,0.7,1.5,4.1,-1,-1.5,4.1,1,-0.6,4.1,-0.2,-2.3,4.8,0.2,2.8,5,0,0.2,5.5,-0.5,-1,5.6,0.4,1.2,5.7,0.7,2.2,6.8,0.3,0.2,6.9,0.2,-1.6,7.1,0.1,0.2,8.4,-0.3}
S.sword_pharaoh = {0,0,0,1.9,0,-1.9,-1.2,0.3,-1.6,1.7,0.3,1.7,-1.7,0.3,1.7,0,0.5,-1.6,-1.6,0.5,-0.4,1.6,0.5,-0.4,-1.5,0.5,0.8,1.5,0.5,0.8,0,0.6,1.6,1.2,0.6,-1.6,-0.9,1.2,0.6,1,1.2,1,0,1.3,-0.5,-0.9,1.7,-0.9,0.9,1.7,-0.9,0.1,2.1,0.2,0.3,2.8,-0.5,1.9,3,0.2,-2.1,3.1,0.2,0,3.1,0.7,-0.8,3.3,-0.2,1,3.5,-0.1,0,3.8,-0.4,2.5,3.9,0.1,-2.4,4.1,-0.1,-1.3,4.5,-0.2,-0.1,4.7,0.2,1.4,4.9,-0.3,2.4,5.2,0,-0.9,5.3,0.4,0.6,5.9,0.1,-1.5,6.1,0.2,2,6.1,-0.1,-0.5,6.2,-0.3,1.4,7.2,0.2,0,7.2,-0.2}
S.sword_ice = {0,0,0,-1.6,0,-1.6,2.5,0.3,0,-2.5,0.3,0,1.8,0.3,-1.8,-1.8,0.3,1.8,1.3,0.3,2.2,0,0.3,2.5,0,0.7,-1.4,0.7,0.7,1.2,-1.4,0.7,-0.4,-0.7,0.8,0.7,1,0.8,0,0.2,0.9,-2.7,-2.5,0.9,-1.1,-1.7,1.5,-1.7,1.7,1.5,1.7,2.5,1.5,0.5,-1.5,1.6,1.4,1.1,1.6,-1.5,2.3,2.1,-1.1,-2.6,2.1,-0.5,0.2,2.2,-0.1,-1.1,2.4,0,2.4,2.7,0.8,-2.4,2.7,0.8,1.2,3.1,-0.1,-0.3,3.2,0.6,-0.7,3.7,-0.4,-2.2,4,0.1,0.6,4.1,0.5,2.3,4.4,-0.1,-1.2,4.7,0,1.5,5.3,0,-0.3,5.4,-0.2,1.1,6.6,0,-1,7,0,0,8.4,0.1}
S.sword_dino = {-1.8,0,1,0,0,0,2.3,0.3,0,1.6,0.3,1.6,1.1,0.3,-0.5,0,0.3,-1.3,-1.2,0.4,-2.1,-2.3,0.4,-0.6,0,0.4,2.3,1.2,0.4,-2,-0.5,0.4,1.1,0.6,1.4,1,1.7,1.4,0.3,-0.8,1.6,0.4,0.2,1.6,-0.6,2.2,1.7,-1.1,-1.5,1.8,1.9,-1.3,1.8,-0.9,-0.1,1.8,2,2.4,2,1.2,-2.2,2.1,0.4,0.9,2.7,-0.4,0,3.1,1.8,-1.4,3.1,1.8,-1.2,3.2,0.6,2,3.4,-0.8,-0.1,3.5,-0.8,1,4.5,-0.4,2.3,4.9,-1,-1.2,5.2,-0.8,1.1,5.9,-1.7,1.1,5.9,0.4,0,5.9,-0.6,3.1,5.9,-0.6,1.9,6,-0.4,0.9,6.9,-0.7,-1,6.9,-0.7,1.4,8.3,-0.7}
S.sword_lava = {0.4,0,-2.6,-2.5,0,-0.8,1,0,0.8,1.4,0,-1.2,-1.4,0,1.5,-1.7,0,-2,-0.1,0,-1.3,0,0.1,0,2.3,0.2,1.2,2.6,0.4,-0.1,0,0.5,2.3,-1.5,0.7,-0.1,1.4,0.9,2.3,0.7,1.2,-1.9,1.2,1.2,-0.3,-0.6,1.3,-2.1,-2.3,1.3,1.4,-0.7,1.5,1.3,-2.7,1.6,-0.4,-0.4,1.6,-0.3,1.6,1.7,1,1.8,1.8,-1.5,2.9,2,-0.4,-1.9,2.2,-1.6,-2.4,2.6,1.1,1.6,2.8,0.3,-2.2,3.3,0,0.4,3.5,-0.3,-0.8,3.7,0.3,2.4,3.8,0,-1.5,5,0.1,1.5,5.1,-0.2,0,5.3,-1.1,0,5.3,1.1,-2.5,6.5,0,2.2,6.6,0.1,0.3,6.7,0.1,0.1,8.4,0}
S.sword_space = {0.8,0,-1.4,1.4,0,0.8,0,0,0,1.6,0,-0.4,-2.1,0.3,-0.6,-1.1,0.3,-1.9,0,0.3,2.1,-1.5,0.3,1.5,3.1,0.5,-0.2,2,0.7,1.9,0.7,0.9,1.3,-0.7,1,0.5,-0.2,1.3,-1.1,2,1.4,-2,1.2,1.4,0.2,-2.4,1.5,1.5,0,1.8,-2.8,-1.9,2,-1.9,-2.8,2.1,0,-0.2,2.9,0.3,1.7,3.1,0.4,0.4,3.2,-1,-2.3,3.3,0.5,-1.3,4.1,-0.3,-2.9,4.4,0.1,2.9,4.4,0.1,0.6,4.6,-0.1,1,4.9,1.2,-0.7,5.2,0.3,-1.5,5.2,-0.7,-0.5,5.5,-1.5,1.7,5.6,0.3,0,5.7,1.6,0.5,6,0.2,-1.7,6.3,0.3,1.4,6.6,-0.8,-1,7.1,1.2,0,8.4,-0.1}
S.world_grandpa = {0,0,0,2,0.2,-2,-2,0.2,2,2.8,0.4,0.8,0.7,0.5,2.7,-3.2,0.5,-0.2,-1,0.9,-2.4,0,1.6,1.3,2.4,1.7,-0.7,-1,1.9,-0.4,1.9,2,0.9,-1.8,2.3,1.6,1.2,2.4,-1.5,-1.3,2.6,-2,3.3,3.2,0.4,0.8,3.5,2.9,0.8,3.6,0.6,-2.6,3.7,-1.6,-1.1,3.8,0.3,2.2,4.2,2,-0.3,4.3,-3,-3,4.5,0,2.2,4.6,-2,0.3,4.7,-1.4,-0.3,4.8,2.9,2.8,5,0.5,-2.1,5.4,2.2,1.2,5.5,2.4,-0.5,5.6,0.3,-0.6,6,-2.3,-2.9,6.4,-0.9,1.1,6.6,-1.4,0.2,6.6,1.7,3.2,6.7,-0.4,1.5,7.4,0.9,-2.1,7.5,0.9,-1.6,7.5,-0.9,-0.3,8.3,0.1}
S.world_pirate = {0,0,0,-2.1,0,0.6,-1.9,0,-1.1,1.7,0.2,-1.7,0,0.2,2.4,1.7,0.2,1.1,-0.8,0.8,-2,-3.1,0.8,-0.8,1,1.2,-0.4,3.2,1.4,1.1,0.7,1.6,1.7,-1.6,1.7,0.9,-0.4,2,-0.7,0.2,2,-2.2,-3.8,2.2,-0.2,-2.3,2.2,-0.5,2,2.5,-1.2,-0.7,2.5,2.3,2.3,2.8,0.9,3.6,2.8,-0.1,0.5,2.8,0.7,-2.3,2.9,0.9,0.7,3.1,2.4,0.2,3.5,-0.7,-0.2,3.6,-2.5,-1.4,3.6,-0.1,-3.6,3.7,-0.3,1.9,3.9,-1.7,-1.5,4.1,-2,1.4,4.1,0,-1.8,4.6,1.8,3.1,4.6,0.1,1,4.6,2,-0.5,5.1,-1.8,1.1,5.2,-2,-1.7,5.3,0.3,0.1,5.6,1.4,0.4,5.7,-0.1}
S.world_castle = {-1.9,0,0.5,0,0,0,1.9,0,-0.5,0,0.2,2.3,-1.2,0.3,-2,0.6,0.3,-2.2,3.7,0.7,0.1,-0.6,1.1,1.1,1.7,1.2,1,1.5,1.3,-1.5,-1.6,1.4,-0.3,-0.2,1.4,-1.2,-3.8,1.5,0.2,0.6,1.6,1.8,1.5,2.1,-0.2,0.4,2.2,0.6,3.7,2.3,0.1,-0.6,2.3,2.1,-2.2,2.6,0.8,1,2.7,-2.1,0.6,2.8,2.3,-0.8,2.8,-0.6,-2,3,-1.3,2.3,3.1,-0.5,0.8,3.2,-0.6,-0.2,3.3,-2.4,1.8,3.3,1.6,-0.7,3.3,0.9,-0.2,3.8,2.3,-1.7,4.3,1.7,1.2,4.4,-2,-1.9,4.5,-0.7,1.8,4.5,-0.7,0.3,4.5,0.1,1.5,4.8,1,-0.5,4.8,-1.7,0.1,5.2,1.3,-0.5,6.5,-0.3}
S.world_pharaoh = {1,0,-2.5,1,0,2.5,0,0,0,2.5,0,-1,-2.5,0,1,-2.5,0,-1,-1.1,0.2,-2.5,2.5,0.2,1.1,-1.1,0.2,2.5,1.8,0.6,0,-3.3,1,-0.4,-1.7,1.2,-1,-1.2,1.2,1.5,0.2,1.3,-1.6,3.8,1.5,-0.1,0.7,1.8,1.6,1.3,2,-0.3,-0.6,2.3,2.2,-1,2.4,-2.1,-2.2,2.7,0.9,-0.9,2.7,-0.1,1.1,2.7,-2.1,2.7,2.9,0.2,-2.1,3.1,-1.3,0.7,3.3,0.8,1.8,3.5,1.6,1,3.6,-0.7,-0.2,3.7,2.4,-0.6,3.9,-0.8,-1.7,4.4,1.7,0.1,4.5,0.3,-1.9,4.5,-0.8,1.9,4.7,-0.7,1,4.7,-2,-0.5,4.9,-1.8,1.5,5,0.9,-1.3,5.3,0.5,0.1,5.3,1.4}
S.world_ice = {2.1,-0.2,1.3,0.3,-0.2,-2.4,2.2,0,-1.3,0,0,0,-1.3,0,2.2,-1.6,0,-1.8,-2.8,0.3,0,0.5,1.3,-1.1,-2.1,1.3,1.2,0.7,1.4,2.5,-0.7,1.4,-2.5,2.2,1.5,1.5,-2.1,1.6,-1.2,-3.4,1.7,0.1,1.7,1.9,0,-0.7,2.1,1.3,3.4,2.6,0.4,1.7,2.6,-2,-3.3,2.7,-1.1,3.3,2.7,-1.1,-2.5,2.8,0.8,0,3.1,0,1.8,3.2,2.1,0.3,3.7,2.8,-1.4,3.9,0,2,3.9,-0.1,-0.1,3.9,-2.8,-2.3,4.3,-1.5,-0.1,4.7,1,1.8,5,1.6,-1.9,5,2,-0.5,5,-1.1,1.4,5.2,-2.3,-2.1,5.5,0.3,1.7,5.9,-0.2,0.6,6.1,-1.3,0.9,6.1,1.3,0,6.5,0}
S.world_dino = {-0.6,0,-2.3,0,0,0,2.7,0.2,0,-1.9,0.4,0.8,0.7,0.4,2.6,1.8,0.6,1.4,-1.4,0.7,2.7,2.3,0.8,-2.6,-3.3,1,-0.9,0.3,1,-3.5,-1.7,1.4,-1.7,3.3,1.4,1.7,1.1,1.6,0,3.1,1.6,-1.1,-3.1,1.9,2.1,0.5,2.1,-1.5,-1,2.4,1.2,1.4,2.5,2.8,-2.5,2.6,-0.5,-0.6,2.7,3.2,-2.6,2.8,-2.4,-0.3,2.8,-3.3,2.6,2.9,1,3.2,3.2,-0.8,0.7,3.3,1.3,-0.8,3.4,-0.8,1.4,3.4,-2.1,-2.8,4.1,0,2.1,4.2,1.9,-0.7,4.3,0.8,1.5,4.5,-0.3,-0.3,4.6,2.8,-2,5.1,2.1,-2.3,5.4,-0.9,-0.6,5.6,-2.1,1.2,5.9,-2.2,1.8,5.9,1.1,-0.1,6,0.3}
S.world_lava = {-1.8,-0.1,-0.4,-0.7,-0.1,-2.1,0,0,0,0,0.1,2.7,1.9,0.1,-1.9,2.6,0.1,0.7,-2,0.2,1.9,0.7,0.2,-2.7,-3.2,0.8,-0.3,1.7,0.9,-0.4,-2.3,1.1,0.7,1.2,1.4,1.8,-1.8,1.5,-1.1,0.6,1.5,-1.9,3.7,1.5,-0.1,-0.8,2.2,0.9,2.1,2.5,-1.3,0.8,2.5,0.6,-0.7,2.5,2.4,0.2,2.5,-0.8,-1.1,2.6,-2.3,2.4,2.8,0.9,-3.4,3.1,0.2,3.4,3.1,-0.2,0.7,3.1,2.6,1.2,3.2,-2.3,-1.6,3.2,-0.2,-0.2,3.7,-2.6,0,4,-0.3,0,4.2,1.5,2.5,4.4,-0.2,-1.8,4.7,1.9,-2.1,4.9,-0.9,1.1,5.1,-2.2,-0.5,5.4,-1.9,1.6,5.4,1,0,5.7,0,0.1,5.8,1.5}
S.world_space = {0,0,0,-1.4,0.1,0.8,0.4,0.1,-1.5,1.4,0.2,-0.4,-1.4,0.3,-0.8,0,0.4,1.6,1.9,0.5,-1.9,-2.7,0.5,0,1.4,0.8,2.4,-0.9,1,-2.1,2.4,1.1,0.4,-1.6,1.3,2.5,-0.3,1.5,-0.7,0,1.8,3.2,-3.4,1.9,-0.6,-0.5,2.1,0.9,1.4,2.2,0.6,-1,2.5,-2,-2.7,2.5,-2.1,-2.1,2.6,0.9,0.6,2.7,2.2,1,2.7,-2.1,-2,2.8,-0.7,0.5,3,-0.2,2.3,3.2,-0.4,2.4,3.3,2.5,-1.6,3.6,-3,1,3.8,1.2,-0.7,4.1,0.4,-1.6,4.2,1.7,-1.9,4.3,-0.7,0,4.4,-3.2,3.1,4.6,0.4,1.3,4.7,-0.1,1.6,4.9,-2.5,2.7,4.9,-1.1,0.1,5.2,1.3,-0.8,5.3,-0.7}
S.carousel_grandpa = {0,0,0,2,0,2,1.5,0,-2.3,-2,0,2,-2.6,0,-1.1,3,0.2,-0.6,-3,0.7,0.6,-0.6,0.7,3,-1.7,0.7,-2.6,0,0.9,-1.8,1.5,0.9,-0.9,3.3,2,0.3,1.8,2.3,1.5,1.3,2.3,-2.6,-2.2,2.5,2.4,-0.3,2.5,2.3,-1.9,2.8,-0.6,-0.4,2.9,-1.8,-3.4,3,-0.1,2.6,3.7,0.8,-0.6,4.2,3.2,-1.8,4.2,-2.7,3.4,4.4,-0.6,1.1,4.4,3.2,-3.4,4.5,0.7,0,4.5,0,-2.4,4.8,2.4,-3.1,4.8,-1.3,0.7,4.8,-3.4,2.4,4.8,-2.4,2.4,4.9,2.4,0.4,5.4,-1.6,1.5,5.4,0.6,-1.3,5.4,-1,0.2,5.4,1.6,-0.7,6.4,0.6,0.8,6.9,-0.6,-0.1,8.4,0}
S.carousel_pirate = {0,0,0,-2.7,0.2,1.6,-1.6,0.2,-2.7,3.1,0.2,0,2.3,0.2,2.3,2.3,0.2,-2.3,0.6,0.6,-3,-2.8,0.7,-1.6,0.7,0.8,3.1,-0.9,1.7,2.8,-3.4,1.8,-0.5,2.9,1.9,-0.1,0.2,2.2,-2.7,2.2,2.4,-2.2,-1.6,2.5,-1.6,1.1,2.5,1.4,2.6,3.4,0.8,-0.9,3.5,2.5,2.4,4.3,2.5,-0.3,4.6,0,-2.7,4.6,-2.7,-2.7,4.6,2.7,-0.1,4.7,3.8,2.7,4.7,-2.6,3.7,4.7,0.1,-1.5,4.7,1.4,-3.7,4.8,0,0,5,-3.6,-1,5.3,-1.5,0.2,5.3,2.1,1.1,5.4,-1.4,1.4,6.1,0.9,-2,6.9,0.8,-1.2,7.2,-1.6,1.7,7.6,-1.8,2.5,7.6,0.1,0.3,8.1,-0.9,0.4,8.2,1}
S.carousel_castle = {0,0,0,-3,0.2,-1,1,0.2,-3,-1.8,0.3,-2.7,-3.1,0.3,0.9,3,0.4,-1.2,0.2,0.4,3.2,2.6,0.7,1.9,-1.9,0.7,2.6,0.9,0.8,-1.3,0.9,0.8,1.3,-1.6,1.6,-1.5,-3.3,2,-0.3,3.3,2,0.3,1.6,2.7,-3.3,-1.6,2.7,3.3,0,2.7,1.9,-0.4,2.8,-1.9,2,3,-1.6,-1.8,3.1,-0.6,2.2,3.1,2,3.3,4.1,0,-2.4,4.4,2.4,-3.3,4.5,-0.4,-2.1,4.5,-2.6,0,4.6,-3.5,0.2,4.7,-0.3,1.2,4.9,2.9,2.2,4.9,-2.2,-0.7,4.9,3.3,2.8,4.9,1.8,0,6.4,-0.9,-0.2,6.5,0.9,-3.1,7,0,-0.2,7,-2.9,2.9,7.2,0,0,7.2,2.9,0.2,8.4,-0.3}
S.carousel_pharaoh = {-2.5,0,2.5,-2.6,0.2,-1.6,2.4,0.2,-2.4,-3.4,0.2,0,2.8,0.3,1,0.6,0.3,-2.9,1.8,0.5,2.6,-1.2,0.5,-2.8,3,0.5,-0.8,0,0.6,3,0,0.7,0,-1.4,1.8,2.5,1.8,1.9,1.4,0.8,2.1,-2.2,-2,2.3,-0.3,2.7,2.4,-0.1,-0.2,2.7,1.7,-1.7,3.6,-1.2,0.6,3.9,0,3,4.2,1.4,1,4.4,3.1,-1,4.4,-3.1,1.4,4.5,-3,3.1,4.5,-1.2,-2.9,4.5,-1.7,-1.7,4.5,2.9,-3.2,4.5,0.9,-1.7,5.4,-0.7,-0.7,5.4,1.7,1.9,5.4,-0.8,1.7,5.5,0.7,0.7,5.5,-1.7,0,6,0,-1.7,6.4,0.8,1.6,7,-0.6,0,7.8,0,2.6,8.4,-1.2,-2.6,8.4,1.2}
S.carousel_ice = {0,0,0,-2.6,0.1,1.8,2.6,0.1,-1.8,2.2,0.2,2.2,-2.2,0.2,-2.2,0,0.4,3.5,3.5,0.4,0,0,0.4,-3.5,-3.5,0.4,0,-0.1,1.9,2.2,0.1,1.9,-2.2,-1.8,2.1,2.7,1.8,2.1,-2.7,-1.7,2.2,-1.6,1.7,2.2,1.6,2.9,2.5,0.2,-2.9,2.5,-0.2,0,4.2,3,0,4.2,-3,2.1,4.2,-2.1,-2.1,4.2,2.1,2.1,4.2,2.1,-2.1,4.2,-2.1,-3.3,4.7,0,3.3,4.7,0,0,4.7,0,1.2,5.3,2.8,0,5.8,1.8,-2.2,6.5,2.2,2.2,6.5,2.2,2.2,6.5,-2.2,-2.2,6.5,-2.2,0,6.5,-3.1,1.8,6.7,0.1,-1.8,6.7,0.1,0.2,7,-1.1,0,7.4,2.4,0,8.4,0}
S.carousel_dino = {0,0,0,0.6,0,-2.8,-1.8,0,2.2,-2.9,0.1,0.7,1.3,0.2,2.7,2.9,0.2,-0.7,-1.6,0.5,-2.7,2.3,0.5,-2.2,2.6,0.6,1.3,-1.4,1.4,2.9,0.3,1.4,-1.9,-2.7,1.5,-1.1,1.5,2.1,-2.8,2.3,2.3,1.5,-2.5,2.6,2.6,-1,2.7,-1.9,3.4,2.9,0,-3.3,3,0.2,0,3.1,1.8,0.4,3.3,-2.2,0,4.6,0,-1.6,4.7,-3.3,0,4.7,3.7,3.6,4.7,-0.8,-0.9,4.7,2.3,-1.5,4.7,0.6,0.9,4.9,2.4,1.7,4.9,-0.9,1.3,5.3,-2.7,-2.3,5.3,1.9,-2.9,5.3,-0.7,2.4,5.4,1.9,2.7,5.4,0.3,-0.7,5.9,-1.5,0,6,1.7,-1.2,6.3,0.4,1.2,6.7,-0.1,-0.8,7.9,0.3}
S.carousel_lava = {-3.2,0,0.1,2.9,0,1.5,-2.4,0.4,-2.4,-2.4,0.4,2.4,0.4,0.6,-0.2,0.2,0.7,-3.4,2.8,0.7,-1.8,1.8,0.7,2.8,0,0.7,2.9,-1.4,0.9,0.8,2.6,1.6,0.6,-2.9,2.2,-0.4,0.5,2.2,-2.2,1.4,2.6,1.7,-0.4,2.7,2.3,-2.3,2.9,2.5,2.3,2.9,-2.5,-1.3,3,-1.9,3.5,3,-0.1,-2.8,4.3,-1.9,0,4.4,3.1,0.3,4.5,0.5,-3.4,4.6,-0.1,3,4.6,1.6,1,4.8,-3.1,3,4.8,-1.4,-1,4.8,-2.5,-1.6,5.5,1.1,1.9,5.5,0.1,-1.7,5.5,-0.8,-1.9,5.7,3.2,1.8,6,3.2,-1.9,6.2,-3.2,3.7,6.2,0,-0.1,6.3,-1.4,0.7,7.1,1.1,-1.4,8.1,0.8,1.4,8.3,-0.8}
S.carousel_space = {0,0,0,-0.7,0,1.9,-1.9,0,-0.7,2.5,0.3,0.7,0.7,0.3,-2.5,-2.2,0.3,1.3,1.3,0.3,2.2,-1.3,0.3,-2.2,2.2,0.3,-1.3,0.8,0.5,-1.1,-1.2,0.7,0.3,-2.1,1.7,-1,-0.3,1.8,2.2,1.4,1.9,0.5,0.7,2,-1.3,0,3.4,-2.6,2.3,3.4,1.3,0.6,3.4,2.3,-1.7,3.4,-1.7,0,3.4,0.2,-2.4,3.5,1.1,1,3.5,-0.8,-2.5,3.7,-0.5,-1.3,3.7,2.3,2.3,3.8,-1.3,2.8,4,0.1,1.4,4,-2.5,1.6,4.6,2.4,-1.1,4.7,-2.7,1.5,4.9,0.3,-0.3,5,-1.4,0,5.1,2.8,-2.4,5.1,-1.5,-1.2,5.5,0.2,-2.6,5.5,0.2,-2,5.5,1.9,0,5.5,1.2,0.5,6.6,-0.1}
S.orrery_grandpa = {1.4,0,-1.1,1.7,0,0.9,-1.7,0,1.2,-1.7,0.3,-0.6,-0.2,0.4,-1.4,-0.1,0.5,1.5,0.9,1.3,1.1,-2.2,1.6,1.2,2.2,1.9,1.2,-2.2,1.9,-1.2,-0.6,1.9,-1.5,1.6,2.2,-1.1,0,2.3,1.4,0.5,2.4,0.1,-0.3,3.4,-0.2,1.6,3.5,0.1,-1.5,3.6,0.1,-3.3,4.3,-0.2,-0.6,4.3,1.4,1,4.5,-1.2,-2.2,4.5,2.1,-1.5,4.5,-0.9,-0.5,4.7,-1.7,0.5,4.8,1.7,-1.6,4.9,-2.7,0.5,5,3.1,1.4,5,0.8,3.7,5,-0.3,2.1,5.2,2.3,1.2,5.4,-2.8,2.9,5.6,-1.1,1.3,6,-0.7,-2,6.1,0.1,3.7,6.1,0.7,-0.3,6.2,-1.4,-0.2,6.2,1.4,-0.7,7.3,0,0.8,7.4,-0.1}
S.orrery_pirate = {-0.8,0,-2.9,2.9,0,-0.8,-2.9,0,0.8,-2.6,0,-1.5,1.5,0.1,-1.2,-1.2,0.1,0.3,1.4,0.2,0.3,1.8,0.3,2,0,0.6,2.8,-1.9,0.6,2.5,1.2,1.1,-2.4,-1.3,1.1,-1.5,0,1.2,-0.2,-2.3,1.3,1.3,2.3,1.6,1.2,-1,1.7,2.8,1.6,2,-0.2,-2,2.3,0.3,-3.6,2.3,0.5,3.5,2.3,0.3,0.4,2.4,2.8,-0.2,3,0.1,1.2,3.6,1.7,-0.4,3.7,1.9,1.4,3.9,0.2,3.6,4,0.6,-3.7,4,0.6,-0.1,4.2,-1.3,-1.7,4.3,1.2,1.5,4.5,-1.5,-1.9,4.6,-0.4,-1.2,5.1,-1.7,-0.1,5.5,0.5,-3.5,5.5,-0.2,3.5,5.7,0,1.9,6.2,-0.1,-2.2,6.5,0.2,0,8.2,0}
S.orrery_castle = {2.9,0,-0.5,-2.3,0,-1.1,-2.8,0,0.7,1.9,0,1.6,0,0,0,1.7,0,-2.4,0,0.5,2.6,-1.5,0.6,2.1,-0.5,0.6,-2.4,2.2,1.3,0.6,-2.1,1.8,-1.8,1.5,1.8,-1,3.1,1.8,-1.3,0.5,1.9,-2.4,-2.3,2,1.7,0.8,2.3,2.3,-0.8,2.3,2.6,-0.7,2.4,0.1,2.8,2.4,1.6,3,3.4,-1.8,-3.3,3.4,-1.1,1.8,3.9,0.2,-2.3,4.4,1.1,-1.9,4.5,-1.6,-0.6,4.5,-0.2,0.3,4.6,1.9,3.4,5,0,-3.2,5,-0.2,-0.3,5.3,-1.9,1.9,5.5,0.9,2.3,5.6,-1.1,-2.3,6,-1.3,0.6,6.1,0,-3,6.7,0,3,6.7,0,-1.1,6.8,-0.2,1.7,7.9,0,0,8.4,0}
S.orrery_pharaoh = {1.9,0,-1.9,1.8,0.1,0,0,0.1,1.8,-1.8,0.1,0.9,0,0.2,-2,-2,0.2,-0.9,1.8,0.4,1.8,-0.9,1,1.1,0.2,1.1,-0.2,-0.9,1.1,-1.3,0.4,1.1,1.3,1.2,1.1,-1.2,-1.9,1.2,0.2,2.6,1.4,-0.3,-3.3,1.9,0.2,3.4,2.2,0.3,0,2.2,1,1.6,2.3,0.4,-1.5,2.4,-0.3,2.6,2.8,-0.4,0.4,2.8,-0.4,-0.3,3.3,0.6,-3.3,3.7,0.3,3.4,3.7,-0.3,-1.3,3.8,0,-1.5,4.2,1.4,0.7,4.4,0.3,-0.4,4.6,-0.8,0,4.6,2.1,-2.3,4.8,-0.2,1.5,4.9,1.6,-1.4,5,-1.5,-0.1,5.3,1,0,5.6,-2.3,1.5,5.6,0.1,1.5,5.7,-1.4,0.4,5.8,-0.4,-0.7,6.2,0.1}
S.orrery_ice = {-1.7,0,-2,0,0,0,1.1,0,1.9,-2.6,0.1,0.5,2.6,0.2,-0.5,-1.7,0.4,2,-0.5,0.7,1.2,-0.1,0.8,-2.8,1.9,0.8,-2,0,0.8,2.6,-1.2,1,-0.7,1.7,1.2,1.5,1.7,1.4,-0.7,0.2,1.7,0,-2.4,1.7,0.1,-2.2,1.8,-1.4,-0.4,1.8,-1.5,-1.5,1.9,1.3,2.5,2.3,-1.4,1.8,2.5,0.3,0,2.7,2.6,-1.9,3.2,-1.3,-1.8,3.6,0.3,0,3.6,0.4,1.4,3.7,1.9,-3.3,3.9,-0.7,2.7,4,0.4,1.4,4.1,0.3,1.8,4.3,-1.2,-0.6,4.5,2.1,0.3,4.7,-1.6,-2.1,4.8,-1.4,-1.2,5.5,0.5,0.8,5.6,0.4,-2.4,6.2,-0.7,-1.2,6.3,-1.4,1.1,7,-0.7,-0.2,7.3,-1.3}
S.orrery_dino = {0,0,0,-1.8,0,-1.5,2.5,0.4,1.1,-2.7,0.4,-0.4,2.7,0.4,-0.4,0,0.5,2.6,0.7,0.5,-2,-1.5,0.7,2.1,1.4,0.7,-0.4,2.2,0.9,-1.6,1.5,0.9,2.3,-0.7,1,-0.9,0.1,1,1.1,-2.7,1.1,0.9,-0.4,1.4,-2.8,-3,1.7,-2.2,-1,1.9,1.2,3.2,1.9,-1.4,-2.1,2,-0.6,1.1,2.2,1.2,3.3,2.2,-0.1,1.4,2.3,-0.6,-0.3,2.8,-0.4,-2.8,3.6,1,-1,3.7,1.1,-2.2,4,-0.5,1.5,4.1,-0.3,3.7,4.4,-0.5,2.9,4.5,0.9,1.7,4.7,1.8,-2.4,4.9,1.6,0.6,5.1,-0.9,-0.1,5.1,1.3,2.7,5.2,-1.7,-2.6,5.3,0.3,1.4,5.9,-2,-0.8,6,-0.3,1.5,6.2,0.2}
S.orrery_lava = {1.8,-0.1,0,-0.6,-0.1,-1.7,-2.9,0.1,-1.2,0,0.4,3,0.2,0.5,-3.6,2.4,0.5,-2.1,0,0.5,0,-2.4,0.8,1.5,2.3,0.8,2.3,-1.9,0.8,-2.9,-1,1.5,0.9,3.2,1.5,0.6,-3.5,1.7,0.4,0,1.7,-2.1,-1.5,1.8,2.6,-1.2,2.1,-0.8,1.3,2.2,-0.9,0,2.9,1.3,3.6,3.4,-0.2,-3.4,3.8,-0.2,-2.3,4,2.2,-1.4,4.1,0,1.5,4.2,0.6,0,4.2,-1.6,-0.8,5.2,1.7,1.6,5.3,2.5,2.6,5.3,1.1,1.8,5.5,-0.9,-3.3,5.5,-1.1,-1.5,5.7,-2.6,0.1,6.2,-1.5,0.7,6.3,1.4,-1.6,6.5,-0.4,2.7,6.9,0.5,-0.6,7,2.6,0.4,7.2,0,2.3,7.4,2.2,0.8,7.8,-2.6}
S.orrery_space = {0,0,0,-0.6,0,-2.4,2.4,0.1,0,-2.2,0.2,-0.4,1.7,0.2,1.7,0,0.5,2.2,-1,0.5,1.1,0.5,1.1,-2.7,1.7,1.2,-1.3,-2.3,1.2,1.4,-1.7,1.4,-1.9,0.1,1.6,-1.1,-1,2,0.4,1.1,2,0.7,-1.9,3.2,1.9,-0.3,3.2,-0.7,0.1,3.3,0.7,-2.8,3.3,0.6,-0.1,3.4,3.3,2.6,3.6,-1,-3.6,3.8,-0.8,1.4,4.1,0.5,-2.3,4.4,-2.1,2,4.4,2.4,-0.5,4.5,1.5,-1.8,4.6,0.1,0.9,4.8,-1.3,-0.9,5.3,-2.9,2.4,5.4,1,-0.5,5.8,-0.9,0.6,5.8,0.8,1.3,6.1,-2.5,2.1,6.1,-0.9,3.5,6.3,0.2,-2,6.4,0.8,-2,6.4,-0.8,2,7.2,0.8,1,7.5,-0.8}
S.musicbox_grandpa = {1.8,0,1.3,2.5,0.4,-1.9,-2.5,0.4,1.9,-1.9,0.6,-1.4,2.2,0.8,-0.1,0,1,-1.8,1.5,1,2.3,1.4,1.2,-1.7,-1.4,1.2,1.7,3.4,1.3,0,-0.1,1.4,2.1,-2.3,1.6,0.3,2.4,1.9,-1.9,-2.4,1.9,-1.9,2.5,2.1,2,-2.5,2.1,2,-1.2,2.2,-0.9,1.1,2.2,1.3,0.6,2.3,-0.4,-0.6,2.3,0.8,2.1,3.5,0.4,0.8,3.6,0.2,-2.1,3.8,0.8,-0.5,3.8,0.2,-1.3,3.8,-2.1,0.3,4,1.6,1.2,4.6,0.7,-1.2,4.7,0.9,0.6,4.7,-0.4,-2,4.8,-0.2,1.9,5.4,0,-1.5,5.4,-1.3,-0.6,5.4,0,-3.1,5.4,-1.1,0.6,5.7,1.1,-0.2,6.6,-0.4,-2.3,6.7,-1.9,-1.1,7.1,-1.4}
S.musicbox_pirate = {2.9,0,-2,-2.9,0,2,-2,0.4,-2,2.9,0.4,2,-0.2,0.5,2.5,1.3,0.9,1.9,4,1.7,-0.1,-3,1.8,2.1,0,2,-1.4,2.1,2.1,0.4,1.9,2.1,-1.8,-1.2,2.1,1.1,-2.8,2.3,-2.9,-2.7,2.5,0.2,-0.3,2.6,-3.6,0.7,2.7,2.2,-1.6,3.2,-1.1,-1.9,3.3,-4,2.8,3.4,-3.9,0.9,3.5,-0.1,3,3.6,1.6,2.8,3.8,-2.3,-3.3,3.9,1.4,0.3,4.1,-4.3,-0.9,4.4,1.9,-2.8,4.8,-3.7,-1.5,4.9,0.1,0,5.1,-1.1,1.5,5.3,0.9,1.9,5.4,-3.2,0,5.8,0.5,-2.5,6.1,-0.9,-3.4,6.2,1.1,3.4,6.2,1.1,1.8,6.4,-1,-1.3,6.5,1.9,0.4,7.1,2.1,-0.6,7.2,-1.3}
S.musicbox_castle = {0,0,-3.3,0,0,0,0,0.5,3.1,-2.6,0.8,1.3,-2.4,0.8,-2,2.4,0.8,-2,2.4,0.8,2,-1.6,0.8,2.5,4.2,1.3,0,-3.4,1.6,0,2,1.7,-0.2,-1.6,1.8,-0.4,0,1.8,-3.2,0,1.8,0.5,0.5,2.1,-1.2,-0.5,2.1,2.2,1.2,3.3,1,-3,3.3,-0.6,-1.1,3.3,-2.4,-0.7,3.4,-0.5,1.6,3.6,-2.4,2.9,3.6,-0.5,1.1,3.7,-0.5,-1.2,3.8,1.4,0,4.5,-2,1.4,5.1,1,-2.8,5.3,-0.1,0.1,5.5,-0.1,1.2,5.6,-2.4,-2.4,5.7,-2.1,-0.8,6,-2.6,2.7,6,-1.1,2.3,6.5,1.5,-1.7,6.6,1.4,0.5,7,0.8,0,7.3,-2.1,-2.4,7.7,-0.7,2.4,7.7,-0.7}
S.musicbox_pharaoh = {1.9,0,-1.9,2.3,0,0,-1.8,0,0,0,0,1.8,-1.4,0.1,-1.9,1.8,0.3,1.8,-1.8,0.3,1.8,0.4,0.6,-1.6,1.4,0.6,-1,-0.7,0.7,1.5,1.4,0.9,0.3,0,0.9,0,-0.9,1.1,-0.9,0.7,1.1,1.1,-1.1,1.1,0.7,0.9,1.4,-0.5,2.1,1.5,-0.4,-2.3,1.8,-0.5,0.5,2,-1.6,-0.5,2.1,0.6,-1.3,2.4,-0.9,-0.3,2.4,-0.4,1.7,2.4,-0.8,0.6,2.6,-0.3,0.1,2.9,1.3,-0.5,3.1,-1.6,-1.1,3.1,0,0.9,3.3,-1.4,2,3.6,-0.9,-2,3.6,-0.9,0.8,3.7,0.2,0,3.7,-0.6,-0.3,4.3,0.4,2,4.4,0.4,-1,4.4,-1.4,-2.1,4.5,0.2,0.5,4.7,-1.4,0.9,5,0.4}
S.musicbox_ice = {0,0,0,1.6,0,-0.9,-1.6,0,0.9,0.9,0,1.6,-1.4,0.3,-2.4,0,0.3,-2.8,2.8,0.3,0,0,0.5,2.6,1.6,0.6,-2.5,-2.5,0.6,-1.2,-2.9,1,0.6,-1.8,1,2.1,3.8,1.3,0,2.1,1.5,1.8,2.1,1.5,-0.9,0,1.6,-2.1,0.4,1.7,0.7,-1.1,1.8,-0.6,-1.8,2.6,0.7,-0.8,2.8,1.7,-2.9,2.9,-1.7,1.3,3,1,-1.3,3.2,-3,0.5,3.3,-0.4,0.4,3.3,-3.3,2.5,3.4,0,2.7,3.8,-2.2,-1.5,3.9,-0.1,-3.3,4.4,-0.9,1,4.4,1.4,2.9,4.6,-0.9,-2.5,4.8,-2.5,-0.4,4.9,1.3,0.9,5.1,-3.5,-0.9,5.1,-3.5,2.4,6.2,-0.1,-0.3,6.2,1.9,-2.4,6.8,0}
S.musicbox_dino = {0,0,0,0.7,0.5,-2.3,1.6,0.5,-0.9,-0.9,0.5,-1.6,-1.8,0.5,0.5,1.3,0.5,1.3,2.7,0.5,2,0,0.7,2.3,-3.1,0.8,-1.6,0,0.9,-3.7,-3.2,0.9,1.9,3.2,0.9,-1.9,-1.7,1.4,2.9,-1.7,1.4,-2.9,4,1.8,0,-0.5,1.9,-0.7,2.3,1.9,0.7,2.5,1.9,-0.7,1.3,2,-2.2,1.3,2,2.2,-2.5,2,0,0.8,2.4,0,-0.8,2.7,1.3,0.2,3.4,2.4,-0.7,3.4,-1.5,1.6,3.5,-1.2,1.1,4.3,1.2,0.6,4.3,-0.5,3,4.4,1.3,-3.1,4.5,1,-0.9,4.7,0.8,1.8,4.9,-1.4,0.1,5.5,1.6,-1.6,5.8,-1,0.7,5.9,0.1,1.6,6.8,-1.1,-0.7,6.9,1.1,0.3,7.5,-0.9}
S.musicbox_lava = {0,0,0,1.7,0,2.3,-1.5,0.4,-1.9,-1.6,0.4,1.9,3.7,0.4,0,0,0.5,2.5,1.9,0.6,0.6,-2.8,0.8,0,2.2,1.3,-1.9,2.3,1.5,1.9,-0.2,1.5,-3.1,-1.9,2.1,2.6,0.7,2.1,3.2,-1.5,2.1,0.4,-0.4,2.3,1.7,-1.9,2.4,-1.6,0.8,2.4,-1.6,0.3,2.9,0.2,2.4,3,-0.7,-2.8,3.1,1.3,2.4,3.2,1.5,0.5,3.9,1.8,-2.7,4,-1.2,-1.3,4.3,0.8,3.3,4.6,0.4,-3.3,4.6,0.4,-1.1,4.8,-1.6,1.7,4.8,-1.9,1.1,4.9,0.1,-1.5,5.8,0.2,2.4,5.9,0.8,0.3,5.9,-2,0,6,1.3,-1.3,6.4,-1.8,-2.5,7.5,0.4,2.5,7.5,0.4,0.2,7.6,0,0,7.6,-2}
S.musicbox_space = {2.5,0,-0.7,0,0,0,1.3,0,-2.2,-1.3,0,2.2,-2.5,0,0.7,-2.4,0.3,-0.7,-1.3,0.3,-2.2,0,0.5,2.2,-2.3,1.1,-1.8,2.4,1.2,1.9,-2.4,1.2,1.9,-0.8,1.3,3,4,1.3,0,0,1.3,-3.1,-2.9,1.6,0,0.3,1.7,1,2.1,1.7,0,-1.1,1.8,-1.9,-0.4,1.9,-0.4,2,2.3,-1.5,-2.3,2.3,-1.2,0,2.4,2.2,-1.7,2.5,0.4,0.8,2.8,-0.6,-0.6,3.5,0.2,-1.6,3.5,1.5,-2.5,3.7,0.4,1.1,3.7,0.5,2.4,4.2,-0.5,-0.7,4.6,1.8,-1.8,4.7,-0.6,-0.1,5.1,-0.5,0.3,5.6,0.9,3,5.8,0.2,-2.2,6,0.4,-1.2,6,-0.6,1.4,6.6,0.4,-0.2,7.1,-0.4}
S.genie_grandpa = {0,0,0,-1,0,-1.2,-0.7,0,1.4,1.6,0.2,0,-1.5,0.2,0.3,0.6,0.6,1.8,0.7,0.7,-1.8,2.7,1.4,-0.3,-2.9,1.4,0.1,-1.6,1.5,-1.2,-1.5,1.6,1.1,1.3,1.8,1,1.3,1.8,-1,3.7,2.3,0.8,3.7,2.3,-0.8,-0.4,2.4,-1.8,-0.1,2.4,1.8,-2,2.8,-0.1,0,3.1,0,2,3.3,0.3,4,3.9,0.3,-0.4,4.3,1,-2.4,4.4,0.3,2.5,4.5,-0.2,0.8,4.9,-0.7,-1,5.3,-0.5,1.1,5.3,1.2,-2.5,6,-0.2,2.6,6,0,-0.7,6,1.6,-0.3,6.2,-1.4,1.2,6.8,0.4,-1.3,7,-0.8,0.6,7.2,-1.1,0.2,7.3,1.3,-1.1,8,0.7,-0.4,8.2,-0.9,0.6,8.4,0.3}
S.genie_pirate = {0,0,0,1.9,0,-0.3,-1.9,0,0.3,1.4,0.6,-1.9,-1.4,0.6,-1.9,1.4,0.6,1.9,-1.4,0.6,1.9,-2.9,1.3,0.1,2.8,1.3,0.1,0,1.7,-1.6,0,1.7,1.7,0,2.7,0.2,-1.9,2.7,0.2,2.4,3.1,0.1,1.6,3.1,-1.9,-1.6,3.1,-1.9,1.8,3.3,1.9,-1.6,3.3,1.9,0.9,3.9,0.7,-0.8,4.1,-0.8,3.9,4.1,0.4,-2.9,4.4,0.4,-0.9,4.5,0.7,0.8,4.7,-0.7,2.4,5.3,0.6,0.6,5.5,1.4,-2.9,5.7,-0.8,-1.1,5.8,-1,2.5,6.4,-0.8,-0.8,6.5,1.3,0.4,6.6,-1.5,0.9,6.9,0,2.4,7.1,1.2,-2.2,7.5,1.2,-2.2,7.5,-1.2,-1,7.7,0,0.5,8,1.3,0.2,8.2,-1.2}
S.genie_castle = {0,0,0,1.2,0,1.2,0,0,-1.7,-1.2,0,1.2,0,0.4,1.4,1,0.4,-1,-1.2,0.7,-1.2,-2.4,0.9,0.1,2.7,1.1,-0.1,-1.3,1.3,1.3,-0.3,1.8,-1.8,1.4,1.8,-0.6,1.2,1.9,1.2,-2.1,2.5,-0.2,-0.7,2.5,0.6,3.1,2.8,-0.3,1.5,3.3,-0.2,-3,3.8,0.3,-0.2,4,-0.3,4,4.2,0.4,1.1,4.5,0.6,-1.3,4.5,0.8,-1.6,4.8,-0.5,0.3,4.9,1.7,0,5.2,-1.3,3.3,5.3,-0.3,0.1,5.4,0.2,-2.8,5.5,-0.4,1.9,5.5,-0.4,-0.7,5.8,1.5,-1.2,6,-1,-1.4,6.4,0.5,0.5,6.7,1.1,-3.4,7.1,-0.5,3.4,7.1,-0.3,1.5,7.2,-0.4,-1.4,7.6,-0.5,0,7.9,-0.6}
S.genie_pharaoh = {1.5,0,-1.5,0,0,0,1.4,0.3,1.4,-1.4,0.3,1.4,1.8,1.4,0,-1.6,1.4,-0.5,1.2,1.6,-1.4,-3,1.6,0.1,-1.2,1.7,-1.6,1.4,1.8,1.4,0.1,1.8,-2.1,3.6,2,0.1,-1.8,2,1,-0.1,2.1,2.1,-0.3,2.4,-0.3,-3,3.1,0.3,1.1,3.1,0.2,2.7,3.3,-0.4,-0.6,3.6,0.9,-1.2,3.8,-0.7,0,4.1,-1.4,0.8,4.2,1,-1.4,4.5,0.4,1.7,4.6,-0.6,0,4.8,0,3.3,4.8,0.3,-0.2,5.1,2,0,5.4,-1.6,-1.3,5.4,-1.2,1.2,5.7,0.4,-1.6,5.7,0,1.2,5.9,-1.2,0.4,6,1.4,-0.9,6.2,1.2,0.2,7,-0.6,-0.1,7.4,1.4,-1.7,8.1,-0.4,1.8,8.1,0}
S.genie_ice = {0,0,0,1.3,0,0.8,1.4,0.2,-0.8,-1,0.2,1.4,-0.3,0.3,-1.9,-1.7,0.3,0,2.6,1.2,-0.1,-1.2,1.4,-1,1.4,1.4,1,1.1,1.6,-0.5,0.5,1.6,-1.9,-2.8,1.8,0.2,0,1.9,1.9,-0.2,2.3,0.2,2.7,2.8,0.2,1.3,3.2,0.3,-0.7,3.6,0.9,-0.9,3.6,-0.9,2.3,3.7,-0.8,0.6,3.7,-1,-2.2,3.8,0.3,3.7,3.9,0.4,-1.8,4.4,-1.9,3.5,4.7,-0.9,-3.4,4.7,-1.3,-0.2,4.9,1.5,1.4,5.1,-1.7,1.8,5.1,0.2,0.2,5.2,-0.3,-1.3,5.8,-0.4,0,6.2,1.1,-2.3,6.3,-2.1,2.8,6.4,-1.1,0.9,6.9,0.3,1.7,7,-1.8,-1.5,7.4,0.2,-1.9,8,-1.4,1.7,8.3,-1.4}
S.genie_dino = {0,0,0,1.4,0.3,-1.2,-1.4,0.3,-1.2,1.5,0.6,0.2,-1.4,0.6,1.6,1.3,0.6,1.6,0,0.6,2.1,2.7,1.2,0.1,-2.7,1.3,-0.2,0,1.5,-1.9,1.2,1.9,-0.2,-1.1,1.9,-1.1,0.5,2,1.4,-1.3,2.1,0.4,0,2.4,0.2,-2.9,2.8,0,2.5,3,-0.3,0.8,3.5,-0.7,1.1,3.6,0.7,-0.4,3.8,1,-2.3,4,0.2,3.7,4.2,0.2,-1,4.2,-0.4,1.4,4.8,0.2,0.5,4.8,-0.9,0,5,0.5,-2,5.3,-0.5,0.7,5.5,1.6,-1.1,5.5,1.3,-0.6,5.6,-0.9,2,6.1,-0.7,0,6.7,0.2,0.9,6.9,-1.1,-2.3,6.9,-0.7,-1,7.1,-1.1,-1.1,7.3,1.7,1.1,7.3,1.7,0,8,-0.9}
S.genie_lava = {-1.3,-0.1,-1.8,-1.3,-0.1,1.8,2.1,-0.1,-0.7,1.3,-0.1,1.7,0.6,0,-1.7,0,0,0,-1.2,0.8,0.7,-2.5,0.9,0.1,-1.2,1.4,-1,1.8,1.5,0.7,0,1.6,2.3,1.5,1.6,-1.1,3.7,2.1,0.1,-0.7,2.1,0.5,0.8,2.3,-2.1,0,2.3,-0.8,-2.1,2.5,-0.2,-0.8,2.6,-2.2,-1.4,2.8,1.7,2.6,3.5,-0.4,-3,3.5,0.4,1.1,3.5,0.5,-0.8,4.2,0.4,0.2,4.4,-0.7,4,4.5,0.3,2.7,5,-0.5,1.2,5.2,0.8,-1.6,5.5,-1.2,1.2,5.6,-0.8,-3.2,6.2,-0.9,0,6.2,1.3,-0.1,6.2,-0.4,-1.8,6.4,0.5,3.3,6.4,-1,1.9,6.6,0.3,0.2,7.9,-0.4,3.3,8,-1.3,-3.3,8,-1.3}
S.genie_space = {0,0,0,-1.5,0.2,-0.5,1,0.2,-1.3,1.7,0.2,0.3,0.6,0.3,2.8,-1.1,0.3,2.6,-2.4,0.4,0.9,2,0.4,2,2.6,0.7,-1.1,-2,0.9,-1.9,0.6,1,-2.8,2.9,1.7,0.2,-0.3,2,1.6,-1.3,2,0.2,0.2,2.2,-1.3,1.4,2.2,0.4,-3,2.2,-0.2,3.4,3.1,-0.1,1.4,3.5,-0.6,-0.4,3.6,-0.2,1,4.1,1,-2.4,4.3,0.3,-0.8,4.4,1.1,0.4,4.6,-1.1,3.3,4.7,0.4,1.9,5,-0.1,0.3,5.4,2,-0.7,5.5,-0.3,0.4,6,-1.8,-3.1,6.1,-0.5,-1.3,6.2,1.5,1.4,6.6,1,2.4,6.8,-0.6,0,7,1.8,-1.9,7.3,0,-0.2,7.5,0.4,3.4,7.7,0.2,1.5,8,-0.4}
S.dragon_grandpa = {0,0,0,-2.2,0,1.1,1.5,0,-1.9,0,0.2,2.4,2.4,0.2,0,-1.1,0.2,-2.2,1.9,0.2,1.5,-2.1,0.5,-0.5,0.2,0.8,-2.2,-0.8,1,0.8,1.3,1.3,-0.2,-0.3,1.6,-1,1.9,1.7,-2,1,1.8,1.2,-0.5,1.9,2,2.7,2.1,-1,-1.2,2.2,0.4,-2.4,2.6,-1.1,1.4,2.8,-0.6,2.6,2.8,0.2,-0.7,2.9,-0.8,3.8,3.1,-1.3,0.1,3.2,-1.9,0.2,3.5,0.5,-0.1,3.6,2.2,2.2,3.8,-1.1,-1.4,4,-0.6,-1.3,4,1.1,-3.5,4.1,-1.1,1.6,4.2,0.1,1.1,4.3,1.6,2.9,5,-1.2,-0.8,5.1,1.9,0.1,5.1,-0.9,1.8,5.4,-0.5,-1.5,5.6,0.5,0.5,5.7,1.5,0.8,6.7,-0.6}
S.dragon_pirate = {0,0.1,-1.2,1.1,0.1,0.8,-1.8,0.2,-1.4,2.6,0.2,0,2,0.4,-1.5,-2.8,0.4,0,-1.7,0.4,1.6,0.6,0.4,2,0,0.7,0,2.7,0.9,1.3,-1.6,0.9,0,1.6,1.2,0.1,0,1.4,-1.9,-3,1.4,0.8,-1.3,1.6,-1.6,1.4,1.7,-1.5,0.8,1.9,1.3,-0.8,2,1.7,-3.3,2.3,-1.1,3.4,2.4,-1.1,-1.5,2.5,-0.7,3,2.5,0.7,1.1,2.8,-0.6,-0.4,3.2,0.2,-0.1,3.2,2.2,1.2,3.4,1.6,-3.7,3.7,-1.2,2.5,3.8,-0.9,-2,4.2,0.4,-0.3,4.4,1.3,1.5,4.8,0.1,-0.2,4.8,-1,1.1,4.8,1.5,-1.8,5.2,2.1,2.4,5.3,1.2,-0.5,5.9,0.2,0.5,6.3,1.6,2.8,6.3,0.1}
S.dragon_castle = {0,0,0,-0.9,0,1.6,0,0,-1.8,1.6,0,-0.9,-1.8,0.2,0,1.5,0.6,0.9,-1,1.4,1.6,0,1.4,2.5,-0.9,1.4,-1.3,1,1.5,-1,0,1.8,0.6,-1.8,1.9,0.7,1.5,2.5,0.5,-1.2,2.9,0.1,-0.7,2.9,1.5,-1.2,2.9,-1.1,0.7,2.9,1.5,0.3,3.1,-1.8,1.3,3.2,-0.7,0,3.4,0.1,-2.8,3.5,-1.1,2.8,3.5,-1.1,0.2,4.2,-0.8,1.2,4.3,1,0.1,4.3,1.9,-3.7,4.6,-1.2,3.7,4.6,-1.2,-1.1,4.7,-0.8,-1.7,4.8,0.3,1.5,4.8,-0.3,-0.8,4.9,1.2,0.5,5.5,0.8,2,5.7,-1,-2,5.7,-0.9,1,6,-0.4,3.3,6.3,-1.1,-0.3,6.4,-0.3,-3.3,6.4,-1.1}
S.dragon_pharaoh = {-2.3,0,2.3,2.3,0,-2.3,2.3,0.3,2.3,-1.2,0.3,-2.2,2.1,0.3,0,-0.6,0.3,2.2,0.6,0.3,-2.2,-2.1,0.6,0,0.9,1,2,0.3,1.2,-0.7,0,1.2,0.9,-1.3,1.3,1.3,2.4,1.5,-1.5,0.6,1.7,-2.2,1.5,1.7,0.4,-1.2,1.9,-0.1,2.7,2.3,-0.3,-3.4,2.5,-1.5,1.4,2.9,-1,3.7,3.2,-1.3,0,3.2,0.8,2.1,3.3,0.7,-2,3.3,1.2,-0.3,3.3,-1,-2.2,3.8,-0.9,-3.6,4,-1.1,1.2,4.1,1.5,-0.1,4.2,2.3,1.7,4.6,-0.6,-1.2,5.1,0.3,1.2,5.4,0.8,-2.9,5.4,-1.1,3,5.4,-0.9,0.2,5.6,-1.2,-0.2,5.6,1.4,-1.5,6.5,-0.7,1.6,6.5,-0.5,0,7,0.3}
S.dragon_ice = {0,0,0,-1.4,0,-0.8,0.9,0.2,1.8,2,0.2,0.2,0.1,0.4,-1.9,-1.2,0.6,1.9,1.8,0.6,-1.3,-2.1,1,0.3,0,1.2,1.3,-1.5,1.2,-1.7,1.7,1.8,1.2,0,2.1,0,1.3,2.8,-1.6,-1.3,2.9,1.2,1.2,2.9,-0.2,-0.9,3.4,-0.5,0.4,3.5,1.5,-2.2,3.9,-1.8,2,4.2,0.4,2.1,4.3,-1.2,-1.8,4.5,0.2,-0.8,4.5,1.5,0.4,4.7,-1.6,0.6,5.2,2.1,-2.3,5.2,-1,-0.5,5.2,-0.2,3.5,5.4,-1.4,1.7,6,-0.4,-3.4,6.2,-1.3,0.2,6.4,-0.8,1.1,6.4,1.1,-0.7,6.6,1.4,-1.7,6.6,-0.6,3.2,7,-1.1,-2.7,7.8,-0.9,-0.9,7.9,0.3,1.3,8,-0.2,-2.3,8.3,0.5}
S.dragon_dino = {0,0,0,-1.2,0,-1.1,-1.9,0.1,0.9,1.1,0.1,1.8,2.1,0.1,-0.3,0.6,0.3,-2.1,-0.5,0.9,1.2,-2,1.1,-0.4,2.8,1.2,0.3,0,1.2,2.8,-1.3,1.2,2.5,1.3,1.2,-0.8,-1.7,1.2,-1.9,-0.3,1.4,-1.6,1,2.1,1.9,-2.3,2.2,1.3,1,2.4,0.5,-1,2.4,-0.5,-0.7,2.5,1.5,2.4,2.6,-0.8,-2.4,2.6,-0.9,0.5,2.7,-1.6,2.7,3,1.2,-2.7,3.4,0.3,0.6,3.6,2.2,0.2,3.7,-0.3,3.7,3.8,-1.1,-3.7,3.8,-1.2,-0.8,4.1,1.6,1.4,4.1,1,-1.2,4.4,0,1.4,4.9,-0.2,0.1,5.6,0,-1.1,5.6,1.7,-2.4,5.8,0.3,1.2,5.9,1.2,1.7,6.3,-0.6,-0.5,7,-0.1}
S.dragon_lava = {0,0,0,1.3,0.1,0.4,-1.4,0.1,1.3,-2.4,0.3,0.1,1.4,0.3,-1.9,2.3,0.3,-0.3,0.1,0.3,-2.3,0.3,0.4,2.3,-2,0.4,-1.2,-1.1,1,-1.9,1.7,1.3,1.2,0,1.5,0.9,-1.1,1.5,-0.2,0.8,1.5,-0.3,-1.1,1.7,1.9,1.3,2,-1.8,2.6,2.1,-0.8,1.3,2.7,-0.6,0.7,2.7,1.1,0,2.7,-0.9,-0.7,2.9,1.4,2.1,3.1,0.7,-2.1,3.2,-0.8,-1.5,3.8,0.6,-0.6,4,-0.6,-0.2,4.1,1.7,1.6,4.2,-0.4,3.6,4.2,-1.1,-3.6,4.3,-1,1.2,4.3,1.1,-1.8,5.3,-0.8,2,5.3,-0.8,-0.3,5.5,-0.9,0.1,5.6,0.8,-1.8,5.6,0.6,3.1,6,-0.9,-3.1,6,-1.1,1.4,6.1,-0.1}
S.dragon_space = {0.2,0.1,-0.6,-0.5,0.3,1.1,-2.1,0.5,2.4,1.6,0.6,0.6,-1.7,0.6,0,-3.3,0.7,0.4,0,0.9,3.3,0.8,1.1,-1.8,0.8,1.1,1.8,-2.7,1.3,-1.9,2.7,2.1,2,-2.3,2.2,0.5,-1.3,2.3,1.7,-1.4,2.3,-1.7,-0.6,2.4,-3.2,2.8,2.5,0.2,1,2.9,-3.1,1.1,3,2.1,2.3,3.1,-2.2,-2.2,3.3,-0.7,0.5,3.3,-1,2.5,3.8,1.2,-0.1,3.8,0.7,-2.6,4,1.2,-1.1,4.3,2.1,-0.4,4.5,-1.2,1.6,4.8,0.4,-3.3,5.2,0.4,-1.9,5.2,-1.4,-0.9,5.3,0,-3.4,5.6,-1.2,0.9,5.9,-1.7,3.3,6.2,-0.7,-2.7,6.9,-1.4,1.2,7.1,-0.4,-0.5,7.1,-1.2,3.2,8.3,-0.4,0.9,8.4,-1.8}
S.mask_grandpa = {0,0,0,0,0,-2.3,2.2,0,-0.5,1.8,0.3,1.4,0,0.3,2.3,-2.1,0.5,0,-1.5,0.9,1.6,-1.5,0.9,-1.6,1.5,0.9,-1.6,0.9,1.3,0.1,-0.4,2.2,0.2,2.1,2.3,0.3,-2.1,2.3,0.3,-1,3.2,-2.4,0.1,3.6,1.9,-2.4,3.9,0.6,1.5,4,0.3,1.1,4.1,-2.7,-2.2,4.4,-1.6,-0.3,4.5,-2.1,-0.7,4.8,1.1,2.8,5.2,-1,2.5,5.2,1.2,0.7,5.5,2.6,-1.4,5.8,-2.7,-2,5.8,1.8,0,5.9,-0.2,-2.9,6,-0.2,2,6.3,-0.2,0.5,6.3,-2.2,1.1,6.4,1.4,-1.5,6.4,-1.1,-0.4,7.2,2,2.1,7.5,-1.2,2.1,7.6,0.8,-0.2,7.9,-2.2,-1.4,8,0.8,-1.4,8.2,-1.2}
S.mask_pirate = {2.4,0,0,0,0,0,0.9,0,-2.2,-2.2,0.2,-0.2,-1.3,0.3,1.2,1.8,0.4,1.4,0,0.4,2.5,-1,0.4,-2.3,2.8,1.5,-0.3,-2.8,1.5,-0.3,-1.3,1.7,2,1,1.7,1.7,-1.6,1.9,-1.1,1,2.1,-0.9,2.8,2.1,1.4,-3,2.1,1,-1.3,2.4,0.8,2.9,3.2,-0.7,0.1,3.2,0.9,-3.2,3.7,-0.6,-1.8,3.7,0.7,1.8,3.7,0.7,0.8,3.9,-0.9,-1.3,4,-1.1,3,4.4,-0.1,-0.7,5.2,0.7,0.9,5.6,0.8,2.4,5.6,0.2,-0.1,5.7,-0.8,0.4,5.8,-2.2,-2.9,5.8,0,2,5.8,-1.4,-1.4,6.1,-1.8,0.3,6.3,2.3,-1.2,6.8,0.9,0,7,-0.1,1.9,7.1,-0.3,3.2,8.1,-0.3}
S.mask_castle = {-1.9,0,1.6,1.9,0,-1.6,0,0.4,1.6,-1.8,0.4,-0.9,1.9,0.4,1.6,0,0.9,-1.8,1.8,1.3,0,0,1.5,0,-1.4,2.3,-2.4,0,2.3,2.8,2.3,2.4,-1.5,2.3,2.4,1.5,-2.8,2.4,-0.2,2.8,2.5,0,-2.3,2.6,1.4,-0.5,2.7,0.9,1,3,0.1,-0.8,3.3,-0.4,0.6,3.4,-2.3,-1.6,4,0.8,2.5,4.2,0.1,0,4.2,1.1,2.3,4.5,-1.6,-2.6,4.5,-0.4,-1.3,4.6,-2.7,0,4.8,-2,1.2,5.3,-2.6,-1.3,5.7,0.9,1.3,5.8,0.8,-0.5,6.1,-1,3.5,6.2,-0.2,-3.5,6.3,0,0,6.5,0.7,0.9,6.6,-1,2.3,7.4,-0.8,-0.9,7.4,0,-2.4,7.6,-0.5,0.8,8.1,-0.3}
S.mask_pharaoh = {-2.4,0,1.7,2.4,0,-1.7,2.4,0.4,1.7,0,0.7,1.5,1.7,1,0.2,-1.7,1.1,-1.5,-3.2,1.1,0.4,3.2,1.1,-1.5,3.3,1.3,0.2,1.6,1.4,-1.4,-3.3,1.6,-1.4,-1.7,1.7,0.1,0,2.1,-1.6,0.7,2.3,2,0,2.5,0.3,3,2.6,-1.3,1.7,2.9,0.6,-2.2,3.1,-1.5,-0.8,3.1,1.8,-1.4,3.1,0.5,1.2,3.2,-1.9,2.9,3.6,0.1,-2.8,3.9,0.1,0,4,-2.8,0,4.3,0.6,2,4.6,-1.7,-1.6,4.7,-2,-1.4,4.8,0.9,1.8,5,0.5,0,5.4,-1.9,-2,5.6,-0.3,-0.1,6.1,0.4,1.1,6.7,0.4,1.3,6.8,-0.9,-1.3,6.8,-0.9,0,7.8,0,-2.2,8.2,-0.8,2.2,8.2,-0.2}
S.mask_ice = {0,0,0,1.8,0,-1,2,0,0.4,1.1,0.1,1.9,0,0.1,-2.2,-2,0.4,1.2,-2.1,0.5,-1.2,1,1.4,-1.8,2.1,1.4,0.9,2.1,1.4,-0.9,-0.3,1.4,-2.2,-0.9,1.6,0.8,0,1.9,2.3,-0.4,2.1,-0.8,0.6,2.1,0.6,-1.9,2.6,-0.1,1.9,2.6,-0.1,-0.8,2.7,-2.1,-0.5,3.2,0.9,3.1,3.4,-0.8,-3.1,3.4,-1.1,1.4,3.7,0.6,0,3.7,-2.2,-1.7,3.9,0.5,1.4,4.1,-1.2,-1,4.2,-0.7,0.3,4.3,-0.1,2.5,4.5,-0.2,-1.1,4.5,-2,-0.4,5.1,1,-2.2,5.2,0.2,-3.7,5.2,-0.8,3.7,5.2,-0.5,1.7,5.5,0.4,0,6.5,1,2.4,6.8,-0.5,-2.4,6.8,-0.2,0,7.3,-0.3}
S.mask_dino = {0,0,0,-0.5,0,-1.9,1,0,-1.7,2.1,0.2,0,-2.1,0.2,0,-1,0.6,1.1,1,0.6,1.2,0,0.7,2.5,0.6,1.2,-2.8,2,1.3,-2.3,-2.5,1.3,1.7,2.5,1.3,1.7,-2,1.3,-2.3,-1.5,1.6,-0.4,0,1.8,-1.3,1.3,1.8,0,3.3,2.2,-0.8,-3.3,2.2,-0.8,0.7,2.3,1.9,-0.6,2.4,0.8,-2,3,-0.8,1.7,3.1,-1.5,1.8,3.3,0.6,0,3.7,2.9,0,4,-1,-3.8,4.1,-0.8,3.8,4.1,-0.8,-1.5,4.1,0.7,1.7,4.9,1.1,0,5.3,0.9,1.8,5.9,-0.6,-1.8,5.9,-0.6,-3.3,6,-0.8,0,6.1,-1.5,1.9,6.2,1.9,-1.9,6.2,1.9,1.9,7.4,-0.8,0,7.9,-0.8}
S.mask_lava = {-0.5,0.2,-1.2,-2,0.2,1.3,1.2,0.2,0.7,1.7,0.2,2.3,0,0.3,2.5,2.7,0.4,-0.9,0,0.4,-2.9,2.8,0.4,0.9,-1.7,1,-2.2,-3.1,1.3,-0.3,1.6,1.3,-2.3,-0.5,1.7,1,1.7,1.9,2.8,-2.9,1.9,1.4,1.2,2,0.5,2.9,2.3,1.3,-0.9,2.5,-3.1,-0.4,2.6,-0.5,-1.7,2.7,2.7,2.4,3,-0.7,-1.8,3.5,-0.8,1.8,3.6,1.5,0.1,3.8,0.8,3.8,4.6,-0.3,-1.8,4.6,0.6,-1.9,5.1,-1.7,-3.4,5.2,-0.4,0.8,5.4,-1.6,1.7,5.5,0.6,0,5.7,1.1,-1.1,6.1,-0.4,2.8,6.1,-1.3,0.5,6.6,-0.3,-2.7,6.7,-1.2,1.6,7.5,-1,3,7.6,0,-2.7,7.9,0.3,0,8.2,-0.8}
S.mask_space = {0,0,0,-1.9,0.4,1.1,-2.1,0.5,-0.6,1.2,0.7,1.1,0.1,0.8,2.4,-1.1,0.8,-1.9,1.4,0.8,-0.8,0,0.9,-2.2,-1.2,1.1,-0.9,2.1,1.3,0,0,1.5,0.9,-1.2,2.1,0.6,-2.5,2.2,-0.9,2.5,2.2,-0.9,1,2.3,0.5,-0.7,2.5,-1.8,-0.4,2.9,0.6,-2.8,3.1,0.4,2.8,3.1,0.4,-2.2,3.3,-0.5,0,3.4,-1.9,-1.4,3.4,-1.3,1.4,3.4,-1.3,-1.4,3.5,0.4,2.2,3.5,-0.5,1.4,3.6,0.5,0,4.1,0.8,-3,4.5,-0.6,3,4.6,-0.6,1.7,4.6,-0.4,-1.7,4.6,-0.4,0.8,4.9,0.3,-0.8,5,0.3,-2.4,5.6,-0.2,2.4,5.6,-0.2,0,5.6,0.9,-3.6,5.7,-0.5,3.6,5.7,-0.5}
S.balloon_grandpa = {1,0.2,-1,-1,0.2,-1,-1.4,0.2,0.9,-0.2,1.2,0.9,1.4,1.4,0.9,-1.4,1.6,-0.9,1.2,2.7,-0.8,-0.2,2.9,0.6,-1.1,3.6,-1,1.1,3.6,1,-1.5,3.6,0.4,0.3,4,-2.5,1.8,4.1,-0.5,1.1,4.5,2.5,-1.1,4.5,2,2.9,4.5,1.2,-2.9,4.5,-1.2,3,4.8,-1,-3.1,4.9,0.6,-1.4,5,-2.5,-0.1,5.2,2.9,1.4,5.3,-2.5,0,5.5,-2.8,1.9,5.6,1.5,-1.7,5.7,1.6,3.1,5.9,0,1.1,6.2,2.5,-3,6.3,0.2,-0.6,6.6,2.5,-0.3,6.7,-2,-1.7,6.7,-0.5,1.3,6.7,-1.3,-1.3,6.9,1,0.2,7.2,-0.8,0.8,7.2,0.6,1.2,8.4,-0.3,-0.9,8.4,0.7,-0.3,8.5,-1.1}
S.balloon_pirate = {-1.3,0.2,-0.8,1.6,0.4,0.8,0.7,0.8,-1,-0.5,1.2,0.9,-2.4,1.8,0.8,-2.4,1.9,-0.9,1.1,2.1,0.7,2.2,2.2,-0.8,0,2.9,-0.2,-1,3.1,2.3,0.8,3.2,-2.3,2.6,3.3,1.1,1.1,3.3,2.6,-2.9,3.7,-1.2,-1.2,4.1,-2.8,-2.8,4.1,1.2,-0.9,4.2,0.6,1,4.3,0.8,-0.5,4.4,-1.2,1.8,4.8,-1.2,0,5,2.1,0.5,5.6,-0.4,-1.5,5.8,-0.6,1.6,6,1.2,0.7,6.1,-2.2,-1.2,6.4,1.6,-2.8,6.7,0,2.3,7.2,0,-0.4,7.3,-2.5,-3,7.3,-1.5,-2.9,7.3,1.6,-1.3,7.4,-1,0.3,7.4,2.5,0,7.5,0,1,7.7,-1.5,2.7,7.7,-1.7,2.7,7.7,1.7,-0.9,8,1.2}
S.balloon_castle = {1.2,0.2,-0.4,-1.4,0.2,-0.1,0,0.5,-0.7,0,0.8,0.7,-0.8,1.5,-0.5,1.4,1.5,0.3,-0.1,2.7,0.4,1.6,3,0.4,1.1,3.6,-1.1,-0.8,3.6,-1.5,-1.1,3.6,1.1,0,3.6,2.5,2.6,3.7,-0.3,-2.2,3.9,0,1.8,4.3,1,0.2,4.5,-2.7,1.1,4.5,2.3,-1,4.9,-2.5,-1.4,5,1.4,-1.6,5.1,-1.4,3.4,5.1,-0.1,2.1,5.1,0,-2.2,5.2,0,1.5,5.2,-1.5,-3.4,5.2,0,-0.8,5.4,2.6,-0.3,5.7,-1.8,0.7,5.8,2.3,1.4,6.2,0,-1.4,6.2,0,-0.8,6.2,1.1,0.8,6.2,1.1,0.8,6.2,-1.1,0,6.5,0,0,7.4,1.1,0,7.5,-1,1,7.5,0,-1,7.5,0}
S.balloon_pharaoh = {-1,0.2,0.6,0.5,0.7,0.9,-0.1,0.7,-0.7,1.8,0.7,-0.5,-1.8,0.7,-0.5,1.7,1.1,0.7,-2.1,1.8,0.2,-1.2,2.3,-0.6,1.1,2.3,-0.6,-0.1,2.4,0.5,-3,2.7,-0.1,3,2.7,0.1,-1.4,3.4,0.1,0,3.4,-1.3,-0.5,3.8,1.9,1,3.8,1.3,1.4,4.2,-0.1,1.2,4.2,-1.6,2.6,4.2,0.1,-2.5,4.2,0.1,-0.8,4.2,-2,-1.5,4.7,-1,0.1,4.7,-2.6,3.7,4.8,-0.1,-3.7,4.8,0.1,0,4.9,0.9,-0.6,5.2,2.1,0.9,5.2,2,1.8,5.3,-0.6,1.7,5.5,0.6,-1.4,5.5,1,0.9,6.1,-1.1,-0.8,6.1,-1.2,-1.4,6.1,-0.1,-3.4,6.2,-0.1,3.4,6.2,0.1,0.4,6.5,0.7,-0.2,7.8,-0.1}
S.balloon_ice = {-0.5,0.2,0.8,-1.6,0.2,-0.8,1.7,0.3,0.6,0.5,0.7,-0.7,1.9,0.9,-0.8,0.5,1.2,0.7,-1.3,1.4,0.7,-0.1,2.3,0.1,1.2,2.6,-0.7,1.2,2.9,1,-0.5,2.9,-1.1,-0.7,3.1,1.6,3.4,3.3,-0.1,-3.2,3.5,-0.3,-1.6,3.7,-0.9,-0.3,3.9,0.2,-1.5,4,0.8,0.2,4,2.4,1.4,4,-0.8,-0.3,4,-2.1,-3.8,4,1.6,2.1,4.3,1.1,-2.2,4.7,1.6,1.2,4.8,2,1.9,5,0,-0.6,5.1,2.2,1.4,5.1,-1.5,0.1,5.2,1,-2.3,5.5,-0.6,-1.4,6,1.6,1.4,6,1.6,2.5,6,-0.3,0.3,6.1,-1.7,-1.2,6.1,-1.3,-0.2,6.5,1.5,-1.5,6.9,0.2,1.6,7.1,-0.1,0,7.3,0}
S.balloon_dino = {0,0.2,0.9,0,0.2,-0.9,1.3,1.1,-0.7,-1.3,1.1,-0.7,-0.9,1.1,1.1,0.2,1.7,0.4,-1.2,2.4,0.8,0,2.6,-1,-1.4,2.8,-0.6,0.3,3.2,1.4,0.9,3.6,-0.1,-0.8,3.8,2.4,-2.4,4,-0.8,2.4,4,-0.8,1,4.1,2.4,-0.6,4.2,-0.2,-1.7,4.4,1.3,1.7,4.8,1.2,0.7,4.9,-0.8,0.3,5,1.2,0,5.2,2.6,-3.4,5.2,-0.6,3.4,5.2,-0.6,2.2,5.2,-1.3,-0.4,5.3,-1.7,-1.9,5.4,-0.6,-1,5.8,1.1,1.1,6.1,-0.3,-1,6.6,-0.2,0.2,6.6,1,-3,6.9,-0.6,3,6.9,-0.6,1.6,7.2,1.9,-1.6,7.2,1.9,1.1,7.2,-1.3,0,8.1,-0.6,-1.7,8.2,-0.6,1.7,8.2,-0.6}
S.balloon_lava = {-0.3,0.3,-0.8,0.9,0.8,0.5,-1,1.2,0.7,0.6,1.4,-0.9,0,2.4,0.5,0,2.8,-1.1,-1.2,2.9,0,1.3,3.1,0.3,-1.3,3.7,-1.3,-0.5,3.7,1.8,1.5,3.9,-1,1.4,3.9,1.4,0.6,4.3,-2,-0.8,4.5,-2.4,-1.7,4.5,1.1,-1.9,4.6,-0.4,1.8,5.1,0,1.5,5.3,-2,1.5,5.4,2,-1.5,5.5,-1.5,3.2,5.5,0,0,5.5,-2.6,-3.3,5.6,-0.2,-2,5.7,0.5,0,5.7,2.5,1,6.3,1,-0.8,6.3,0,0,6.3,-1.3,-0.5,6.4,1.4,1.5,7,-1.2,-3,7,0,3,7,0,0,7.3,0.4,-0.5,7.6,-1.1,-1.1,7.7,1.6,2.1,7.7,1.1,1.2,8.1,-0.3,0.1,8.7,0}
S.balloon_space = {1.6,0.7,0.5,-1.7,0.8,-0.6,1,0.8,-1.4,0,0.8,1.8,-0.6,0.8,-1.7,-1.4,0.8,1,-0.5,1.7,0.3,0.8,2.9,0.5,0,3,-0.8,-1.3,3.4,-0.2,-0.2,3.6,1.5,1.4,4,-0.8,-3.3,4.1,1.2,0.4,4.2,-2,-2.3,4.3,2.7,-2.8,4.5,-1.1,2.2,4.6,0.3,-0.6,4.8,3.6,-1.3,4.9,1.8,-2.2,5,0.4,-1.7,5.1,-3.2,0.9,5.1,2.1,-0.5,5.4,-2.4,1.7,5.7,3.2,1.9,5.9,1,0.6,5.9,-3.6,1.1,5.9,-1.9,-1.9,6.1,1.3,3,6.2,1.9,-2,6.2,-0.6,2.3,6.4,-2.7,3.5,6.5,0.1,1.9,6.8,-0.3,-0.7,6.8,1.8,-0.1,6.9,-1.9,1,6.9,1.5,-0.9,7.3,-0.4,0,8.6,-0.1}
S.train_grandpa = {-2.6,0,2.7,-1.4,0,-1.7,1.8,0,0.3,-0.2,0.2,-3.6,2.5,0.2,-2.2,0.9,0.2,3.7,-2,0.2,0.5,1,0.6,1.8,-1,0.7,3.4,-1.5,1.1,-0.6,-1.9,1.2,1.7,1.5,1.4,0.5,2.1,1.5,-1.4,-0.6,1.7,0.6,0.6,1.8,-0.9,-0.4,2,-2.7,1.5,2.1,-2.7,-0.2,2.2,3.2,0.8,2.4,1.3,-1.1,2.7,-0.6,-1.9,2.8,2.3,1,2.9,0,-1.3,3,0.9,1.9,3.1,-1.8,-0.9,3.6,-1.9,-0.8,3.8,2.8,0.1,3.8,-0.6,0.8,3.8,-2.7,-0.6,4.2,-3.2,1.5,4.2,0,-0.5,4.4,1.2,2.1,4.8,-2.6,0.4,4.8,-1.6,-1.2,4.8,-0.7,-0.3,5.4,2.4,1.3,5.9,-1.4,-0.4,5.9,-1.8,-0.4,6.7,1.1}
S.train_pirate = {0,0,0,0.6,0,2.4,-0.9,0.2,3.3,1.6,0.2,1.3,-1.8,0.4,0,1.2,0.4,-2.8,-0.1,0.4,-2.8,-1.5,0.4,1.5,-1.5,0.4,-1.6,2.2,0.5,-0.6,-2.8,1.1,1.6,-1.4,1.2,-3,1.2,1.4,0.8,1.8,1.5,2.5,-0.2,1.6,2,-0.5,1.6,0.6,-0.9,1.7,-0.9,1.6,1.8,-2,-1.1,2,3.1,0.1,2.2,-2.7,-1.5,2.5,1.7,1.1,2.5,-0.6,-0.8,2.8,-1.8,1.9,3.1,1.9,0.5,3.2,0.8,-2.5,3.2,0.8,-0.8,3.5,3.1,1.8,3.5,-1.7,0.6,3.5,-2.5,0.2,3.5,-0.5,-1.2,3.9,-0.8,-0.6,4.3,-3,1.3,4.4,0,-0.9,4.6,1.4,0.1,5.4,-1.1,1.9,6.1,-0.7,0.4,6.8,-1.1,-1,6.8,-1.5}
S.train_castle = {-2.6,0,2.8,2.7,0.1,-2.8,0.8,0.4,3.7,0.8,0.5,1.7,-0.9,0.7,2.8,2,0.8,-1.6,-1.3,0.8,-1,1.7,1.2,-0.1,-0.7,1.4,-3.1,-1.9,1.4,1,-0.2,1.8,0.7,-2.2,1.9,2.6,-1,2.2,-0.6,1.9,2.3,-1.3,0.6,2.5,3.6,1.6,2.5,-2.9,0.1,2.6,-3.1,1.4,2.8,0.1,0.3,2.9,-1,-1.3,2.9,3.3,0.8,3.2,1.6,-1.2,3.2,0.4,-0.9,3.2,-2.1,0,3.6,2.9,-1,4,1.9,0.2,4,-3,0.3,4.3,0.1,2.1,4.7,-1.3,-1.4,4.7,-1.3,0.1,5.2,-1.1,-1,5.5,1.2,-0.3,5.5,2.5,0.2,6,-2.4,-1,6.2,-1.6,1.6,6.2,-1,-0.4,6.8,0.9,0.6,7.6,-1.7,-1,8.3,-2.1}
S.train_pharaoh = {2.1,0,-2.8,-2.1,0,2.8,1.4,0.1,3.2,0.9,0.4,1.6,1.5,0.4,-1.4,-1.4,0.6,-0.1,-0.2,0.8,2.5,-1.4,0.8,1.5,1.4,0.9,0.1,-1,0.9,-2.2,1.1,1.4,2.9,-0.4,1.7,0.6,1.5,1.8,-1.7,-1.1,1.9,2.7,0.9,2.2,-0.3,-0.7,2.2,-1,1.1,2.3,1.2,0.9,2.7,2.9,-0.3,2.8,-2.6,-2.4,2.9,0.4,-0.7,3.2,0.5,-0.4,3.2,3.4,2.6,3.4,0.8,0.1,3.4,1.9,0,3.5,-0.5,1.3,3.8,-1.1,-1,3.8,-1.3,-1.5,4,2.7,0.8,4,2.9,1.6,4.1,-2.7,-1,4.1,-2.7,0.2,4.4,-1.5,0.2,4.5,0.9,-2.9,4.7,-0.2,2.8,4.7,0.5,-1.1,5.5,1.3,0.2,6,-1.5,0.6,6.1,1.5}
S.train_ice = {-1.3,0,0.5,0.5,0,2.5,1.1,0.1,0.7,1.3,0.1,-0.7,1.9,0.1,-2,-0.5,0.1,-3.1,-2,0.2,2.3,-1.7,0.7,-0.5,-1.2,0.8,-2,1,1.1,1.6,-1.7,1.2,1.2,1.9,1.4,-1.1,0.5,1.5,-0.4,-1.3,1.5,4.2,0.3,1.6,2.7,-2.4,1.8,3,-0.1,1.9,-3,1.3,2.1,-2.5,-0.7,2.3,-1.8,-1.1,2.4,0.4,-0.5,2.4,1.9,0.7,2.4,1,-2.2,3,1.9,0.9,3,2.7,0.1,3.2,-0.4,-0.8,3.3,3.1,1.5,3.4,-0.1,0.7,3.4,-2.5,-0.1,3.9,1.4,-1.3,4.2,-0.6,2.1,4.2,-2.4,-0.3,4.3,-3.1,-0.9,4.3,-1.8,1.7,4.3,-1.2,0.4,4.3,-1.4,-1.1,4.9,1.3,0.4,6,-1.5,-0.4,6.2,1.5}
S.train_dino = {2.1,0,-2.5,-1,0.1,-2.7,-1.4,0.1,0.6,1.4,0.1,0.7,0.8,0.2,3.1,-1.6,0.2,-1.1,-1.6,0.3,2.7,0.7,0.3,1.7,1.6,0.7,-1,0.9,1.4,0.9,0.1,1.5,-0.4,-0.1,1.6,1.9,0.9,1.6,-2.3,-1.1,1.6,-1.5,-1.7,1.8,2.3,-0.8,2,3.7,-1,2.1,0.4,-0.4,2.2,-2.7,1.5,2.3,2.6,1,2.4,-0.3,1.6,2.8,-1.7,-0.7,2.9,2,0.8,3.1,-3.6,-2.3,3.1,1.8,-0.1,3.3,3.4,0.3,3.4,0.8,0.1,3.4,-0.6,0.6,3.4,-2.4,-0.9,3.4,-1.7,0.9,3.8,2.5,-1.5,3.8,3.1,1.4,4,-0.1,1.4,4.3,-1.8,-0.5,4.4,2.2,0,4.6,-2.4,-0.6,4.6,0.6,0.4,4.7,-0.9,-0.1,5.9,-1.6}
S.train_lava = {0.2,0,-2.9,1.5,0,-0.1,-0.5,0,1.5,-0.6,0,-0.6,0.5,0,-1.5,2.3,0.1,-2.2,0.6,0.3,3.1,0.9,0.4,1.4,-1.7,0.5,1.3,-1.9,0.9,2.5,-1.1,1,-1.9,-1.5,1.1,0.1,1.8,1.2,-0.7,1.4,1.2,0.5,0.5,1.6,-0.4,2,1.7,-2.1,0.1,1.7,1.5,-0.7,1.8,2.9,0.9,1.8,3.1,-0.8,1.9,-0.9,-1.4,2.1,1.5,-1.4,2.5,4.1,1.6,2.8,-1.1,-0.5,2.8,-2.3,0.6,3.2,1.9,-1.1,3.2,2.7,-1.1,3.3,0.1,1.4,3.3,0.3,0.1,3.5,-0.5,1.4,3.8,-2.1,2.3,4.1,-0.8,-1.1,4.1,-1.6,-0.3,4.3,-2.9,-0.8,4.7,1.5,-1.3,5.7,-2,2.3,5.7,-0.9,-1.2,6.3,1,0.4,6.3,1.5}
S.train_space = {0,0,0,0.3,0.1,-3.1,0.3,0.1,2.9,-1.8,0.1,1.8,2,0.1,-1.1,1.6,0.1,1.2,1.6,0.1,-2.4,-1.4,0.2,-1.7,-1.8,0.2,0.1,1.3,1,0,1.9,1.4,-1.1,0.9,1.5,1.2,-1.1,1.7,-1.5,-1.8,1.7,2.3,-1.4,1.7,0.8,0.1,1.9,-0.4,-0.5,1.9,1.9,0.7,2,2.4,0.9,2.1,-2,-0.6,2.4,-2.9,2.3,2.5,-2,-0.9,2.7,2.7,2.2,2.7,-3.4,1.2,2.7,0.7,-1.5,3,-0.8,1.5,3.4,-0.8,0.1,3.5,-0.3,1,3.5,-2.4,-0.3,3.6,1.4,-0.7,3.7,-2.9,-0.6,4.3,-1.6,-0.4,4.7,-3.6,2.1,4.7,-3,0.9,4.7,-1.2,-1.5,5,1,0.2,5.1,0.7,-0.9,5.8,1.9,0.7,6.1,1.6}
S.lighthouse_grandpa = {0,0,0,-1.2,0,-1.5,1.2,0,-1.5,-1.9,0.2,0.4,0,0.2,1.9,1.9,0.2,0,0,0.5,-1.7,0.9,1.1,1.2,-0.7,1.3,0.9,0.8,1.7,-1.6,-1.1,1.8,-0.8,1.7,2.2,0.4,-0.2,2.5,-1.6,-0.1,2.7,1.8,-1.7,2.7,0.7,1.2,2.8,1.5,1.1,3.1,-0.8,2.2,3.4,0.7,-0.6,3.6,0.8,-3.1,3.7,1.7,3.1,3.7,1.7,0,3.8,-1.4,0.8,3.9,0.3,2.8,4.2,-0.1,-2.8,4.2,-0.1,1.9,4.5,1.5,-1.3,4.5,-0.5,0.9,5.1,-0.9,-1,5.1,1,0.5,5.1,1.3,3,5.4,1,1.5,5.6,0.5,-2.5,5.9,-0.8,0,6.1,-1.1,-1.1,6.4,0,0,6.5,1.1,0.8,6.6,0,-0.1,7.9,0.1}
S.lighthouse_pirate = {1.9,-0.2,0.2,-0.3,-0.2,-1.1,-1.7,0.2,-1.6,-1.1,0.3,0.7,0,0.3,2.6,0,0.3,-2.6,-2.6,0.3,0,1.9,0.3,-1.8,-1.9,0.3,1.8,0.6,0.6,1.1,1.9,1.1,1.9,-0.1,1.2,0,2.6,1.2,0.6,-0.8,1.5,-1.8,1.5,1.5,-0.5,-1.7,1.7,-0.4,0.5,1.7,-1.5,0.2,1.8,2.4,-2.8,2.2,0.5,2.7,2.7,0.1,-0.4,2.7,-1,-0.2,2.7,1.1,-0.8,2.9,2.4,2.3,3,1.7,1.3,3.1,0.6,0.8,3.3,2.6,-1.5,3.7,0.1,-0.6,4.2,1.3,-0.7,4.4,-1.4,0.3,4.5,0,-3.6,4.6,-1,-2.1,5.8,-0.5,1.5,6,0.8,-0.4,6,-1.2,-0.9,6,1.3,-0.8,6.8,0,-2.9,7.6,0,-1.3,8.2,0}
S.lighthouse_castle = {0,0,0,0,0.2,2.5,1.8,0.2,-1.8,2.5,0.2,0,-0.9,0.2,-2.3,-2,0.3,-0.6,1.2,0.3,1.7,0.6,0.6,-1.9,-1.7,0.6,1.2,-1,1.1,-0.1,1,1.1,-0.7,0,1.4,1.2,-0.2,1.5,-1.8,1.6,1.8,0.7,-1.5,2,-0.8,1.9,2.2,-0.4,-2,2.4,0.6,0.1,2.5,-0.9,1,2.7,0.3,-0.9,2.8,-0.1,0,3.2,0.9,-1.9,3.5,-0.2,1.5,3.5,-0.4,-0.8,3.7,-1,0.6,4.2,0.4,-1.1,4.3,0.4,0.4,4.3,-1.1,2.6,4.6,0.9,-2.6,4.6,-0.9,0,5.2,0,1.1,5.4,0.8,0,5.4,-1.3,-0.4,5.4,1.2,1,5.4,-0.7,-0.8,6,-0.6,0.5,6.6,0.3,-1.1,7.8,0,0,8.4,0}
S.lighthouse_pharaoh = {0.7,0,2.3,2.1,0,-1.9,-2.1,0,1.9,-0.7,0.2,2.8,2.1,0.3,1.9,-1.6,0.6,-1.4,0,1.3,1.4,-1.6,1.3,1.7,1.6,1.4,-1.6,-0.7,1.7,-0.6,2.3,1.9,-0.3,0.7,1.9,0,-1.5,1.9,0.6,-1.6,2.1,-1.4,1.6,2.1,1.4,0,2.5,-1.3,-0.3,2.6,1.2,-3,2.6,-0.1,1.1,3,-0.7,2.9,3.2,-0.1,1.3,3.4,0.6,0,3.5,2.1,-1.2,3.6,0,-0.8,3.7,1.1,0,3.9,-1,2.6,4.3,-0.7,-2.6,4.3,-0.4,0.5,5,1.2,1.2,5,0,-1.1,5,-0.5,-0.9,5.4,0.9,0,5.4,-1.3,-2.8,5.7,-0.9,2.3,6.1,0.8,0.6,6.4,0.7,-1.1,6.5,-0.5,0.3,6.8,-0.7,-0.3,8.1,0}
S.lighthouse_ice = {0,0,0,0,0.3,2.3,1.2,0.3,-2,-2.3,0.3,0,-1.2,0.3,-2.1,0.9,0.5,0.9,0,0.5,-1.3,1.8,0.6,-0.8,-0.6,0.8,1.1,-1.1,0.8,-0.6,2.1,1.1,0.6,-2.3,1.8,-0.4,0.8,1.8,1.6,0.9,1.8,-0.3,0.7,1.8,-1.5,-1.3,2,0.4,-0.6,2.1,-1.5,2.2,2.2,-1.1,-2.2,2.9,-0.9,1,3,0.7,0.7,3,-1.3,-0.3,3.3,1.4,-1.4,3.3,0.4,-0.6,4,-0.4,2.3,4.5,0.8,0.7,4.6,0.2,0.5,4.7,-1.2,-0.6,4.7,1,-2.8,5,-0.9,-1,5.7,-1,0,5.7,0,-1.3,5.7,0.5,1.1,5.9,-0.7,0.3,5.9,1.2,-0.9,7,0.7,0.9,7,0.7,0,7,-0.5,0,8.4,0.1}
S.lighthouse_dino = {-2,0.3,0.3,0,0.4,2.8,0,0.4,-2.9,2.8,0.6,0.1,-2,0.6,-1.9,2,0.6,-1.9,1.5,0.6,1.5,-0.8,0.6,-1,0.8,0.8,-1.2,0.2,0.9,0.2,-2.9,1.2,-0.7,-1.2,1.3,1.9,1.4,2,-0.5,-1.1,2,-1.5,1.4,2.4,1.5,-1.4,2.6,0.7,-3.3,2.8,-0.6,0.3,2.9,-0.8,0,3.2,0.6,1.6,3.4,0.4,-0.8,3.6,-1.4,-1.7,4.1,-0.4,1.3,4.3,2.2,2.7,4.5,0.7,0.7,5.1,0.1,-1,5.2,1.2,-0.4,5.2,-1.5,-3,5.4,-1.6,2,5.9,1.5,-1.8,5.9,-0.9,-0.7,6.7,-0.2,1.2,6.9,-0.3,-2.5,6.9,-0.1,0.3,7.1,-1.4,0.4,7.1,0.8,-1.3,7.6,-1.6,-1.1,7.6,1.3,-0.7,8.4,-0.2}
S.lighthouse_lava = {0,0,0,-2,0,-0.7,0,0.3,2.4,1.4,0.3,-1.9,0.8,0.3,1.2,2.2,0.5,0.1,-0.6,0.5,-2.2,-1.2,0.9,1.7,-2.4,1,0.9,1.6,1,2.1,-2,1.3,-1.7,0.7,1.3,-2.5,-1.2,1.5,0.5,1.4,1.6,-1.2,-0.4,1.8,-1.4,-0.3,2.1,1.4,1.8,2.4,0.9,0.5,2.4,-0.4,-1.8,2.5,-0.7,1.9,2.9,-0.6,0.4,2.9,2.4,-1.9,3,0.9,3.1,3,-1.2,-0.6,3.3,0,0.6,3.3,0.6,-3.1,4.2,-1.2,0,4.2,1.4,1.4,4.3,0,0,4.5,0,-1.8,4.5,0.3,0,4.9,-1.3,2.9,5.2,1,2.7,5.2,-1.3,-2.4,5.7,-0.8,1.3,6.1,0.2,-0.7,6.3,0.5,0.1,6.8,-0.9,0.2,8.4,0}
S.lighthouse_space = {-1,-0.1,0,1.4,0,0,0,0.1,-1.6,0,0.2,1.6,1.8,0.6,-1.9,1.8,0.6,1.9,3.2,0.7,-0.1,0.5,0.8,-2.6,-1,1.1,2.4,-1.4,1.2,-2.2,-3,1.5,-0.5,0,1.8,1,-1.5,1.8,1.1,0.1,1.8,-1.8,-0.9,1.8,-0.6,0.9,1.9,0,0.8,2.5,1.8,-2,2.7,0,-0.7,2.8,0.7,-1.1,3,-1.7,1.8,3.1,0.8,0.4,3.4,-1.9,0,3.6,-0.7,-1.3,3.9,-0.5,-0.4,3.9,1.3,1.3,3.9,0,0.8,4.8,1.1,0.5,4.8,-1.2,3,5,1,-0.6,5.4,0.1,-2.5,5.5,-0.8,1.7,5.8,0.5,-0.6,5.9,-1.7,-1.5,5.9,1.1,1.4,6,-1,0,6.3,1.4,-0.5,6.8,-0.3,0,8.1,-0.1}
S.ship_grandpa = {-1.1,0,-2.9,1.1,0,2.9,0,0,0,2.6,0.1,-1.5,-2.6,0.1,1.5,1,0.1,-2.8,-1.1,0.2,2.9,2.3,1,0.9,-2.3,1,-0.9,0,1.3,-1.6,0.7,1.6,-2.9,-1.3,2,0.5,-1.5,2.1,-2.3,-1.5,2.2,2.3,0.8,2.2,2.6,2,2.3,-0.9,1.3,2.4,0.9,-2,2.4,-0.9,0.1,2.4,-0.7,-0.1,3,0.8,3.3,3.2,0.1,-3.2,3.2,0.1,-1.2,4,-0.1,0.8,4.2,0.7,-3,4.9,0.1,3.1,4.9,0.1,-1.9,5.6,1.4,0,5.6,2.4,1.4,5.6,-1.9,0,5.7,-2.5,2.2,5.7,-0.7,-2.3,5.8,-0.7,1.9,5.8,1.4,-1,6.2,0,0,6.7,1.1,1.1,6.7,0,0,7.1,-0.9,-0.2,8.3,0.1}
S.ship_pirate = {-0.5,0,-0.3,0.9,0.1,2.3,-1.2,0.2,-2.3,2.3,0.2,-1.8,1.6,0.4,0.5,2.3,0.5,2,-2.2,0.5,0.8,-0.7,0.7,1.4,-3,0.7,2,-3.3,1,-1.9,3.4,1,1.3,-2.2,1,-0.6,3.4,1.1,-1.8,0.5,1.1,-1.8,-1,1.5,-1.5,1.1,1.6,1.7,-0.5,1.7,0,1.2,2.3,0.3,-2.9,2.4,0.2,2.9,2.5,1.4,2.9,2.5,-1.4,-2.8,2.5,-1.6,-0.6,2.5,1.6,-1.7,2.6,-0.8,-0.3,2.8,-1.1,1.1,2.8,-1.1,-2.8,3,1.9,-0.1,3.3,0.6,-1.6,3.9,-0.1,1.2,3.9,-0.1,2.7,3.9,0.8,2.7,3.9,-0.8,3.9,4.2,0,-3,4.5,-1.5,-2.5,4.6,1.5,-1.5,4.9,-1.3,-0.1,5.1,0,-3,5.2,0}
S.ship_castle = {0,0,2.8,0,0,-2.8,-2.6,0,0.8,-1.6,0,2.2,-3.5,0,-1.2,3.8,0,-0.6,0,0.4,0,-1.7,0.6,-1.7,1.5,0.6,1.6,2,0.6,-1.4,2.5,0.9,0,-0.7,1.3,2.3,-1.6,1.5,-0.2,-3.1,1.5,-0.1,-2.3,2.1,1.1,0.7,2.1,2.5,-0.7,2.1,-2.5,1.4,2.1,-2.2,2.3,2.2,1.1,-0.5,2.2,1,1.6,2.3,-0.9,1,2.3,0.9,-2.9,2.4,-1.2,2.9,2.4,-1.2,0.1,2.5,-0.9,-3.5,3.2,0,3.5,3.2,0,1.7,3.3,0,-2.1,3.3,-0.1,-1.1,3.9,-0.9,-1.1,3.9,0.8,0.7,4.7,-0.1,-2.9,4.8,-0.6,2.9,4.8,-0.6,-1.1,5.5,0,0.4,6.3,-0.7,0,6.6,0.8,0.3,7.9,-0.2}
S.ship_pharaoh = {2.1,0,-2.1,0,0,0,-0.2,0.1,1.5,-1.9,0.3,1.9,0.8,0.4,1.5,-0.8,0.4,-1.5,0.2,0.8,-1.8,1.3,0.8,0.8,-2.1,1,0,1.3,1,-0.2,-0.2,1.1,1.5,-1.7,1.3,-1.4,1.7,1.3,-1.4,-1.2,1.3,1.9,2.2,1.3,0.3,1.7,1.4,1.4,-0.6,1.4,-2.1,-2,1.4,0.9,-0.6,1.4,-0.6,0.4,1.4,-0.8,0.2,1.5,0.4,-1.1,1.5,0.7,1.5,2,0.5,-1.5,2.1,-0.4,-2,2.5,0.5,2,2.5,-0.5,0,2.6,-0.2,1,3.1,0.1,-0.8,3.3,0.1,0,3.8,0,-1.3,4.4,-0.1,1.3,4.4,-0.1,0,4.5,0.8,0,4.8,-0.8,0.5,5.1,-0.1,-2.5,5.6,-0.1,2.5,5.6,-0.1,-0.2,5.6,0.1}
S.ship_ice = {0,0,0,1,0.2,-0.7,2,0.4,0,-0.5,0.4,1.7,-2,0.4,0.7,1.6,0.6,1.5,-2.3,0.7,-0.7,-0.6,0.7,-1.7,-1.7,0.9,-3.2,-1.4,0.9,3.4,1.4,0.9,-1.7,-3,1.3,0.5,0.9,1.5,0,-1.7,1.7,1.4,2.9,1.7,0,1.4,1.9,-1,-2,1.9,0,-0.8,2.3,0,-1.6,2.3,-1.3,-0.8,2.5,2.2,-3.4,2.6,0.3,0.4,2.6,1.5,2,2.6,1,0.2,2.7,-1.6,3.8,2.8,0,-3.5,3,-1.4,2,3.1,-0.8,0.5,3.1,-0.5,-2.3,3.4,-0.8,-2.3,3.4,0.8,-1.3,4,0.1,1.4,4.4,0.2,-0.2,5,-0.1,-0.1,6.2,0.8,-0.1,6.6,-0.8,0.7,7,0.1,-0.8,7.2,0.1,0,8.1,0.1}
S.ship_dino = {-1.4,0,1.2,1.3,0.1,-1.3,-1.1,0.1,-1.3,0.2,0.1,-0.4,0.9,0.2,1.3,1.2,0.3,0.3,-1.3,0.3,-0.2,3,0.6,0.1,-1.5,1,0.6,0,1,-1.3,-0.3,1,1.3,-2.4,1.1,-0.2,1.7,1.2,0.3,-0.8,1.5,-0.5,0.9,1.7,-1,-0.2,1.8,0.4,-1.3,2,0.9,-1.8,2,-0.2,-3.1,2.1,0.7,1.1,2.1,1.1,0,2.2,-0.9,-1.7,2.2,-1.3,1.3,2.4,0,-0.1,2.7,0,2.8,2.8,0.6,2.4,2.8,-0.6,-2.4,2.9,1.8,-4,3.1,1.7,-3.5,3.3,0.5,-1.5,3.3,-0.3,-1.4,3.7,1.2,1,3.7,0,-3.1,3.8,1.5,-0.6,4,-1.1,-2.5,4,0.6,-0.4,4,1,-0.2,4.4,0,-1.6,4.4,0}
S.ship_lava = {0,0,-2.5,2.5,0,0,-2.5,0,0,0,0.2,2.8,-2.4,0.2,1.4,2.4,0.2,1.4,0,0.6,0,-1.5,0.7,-2.6,-2.7,0.8,-1.6,2.7,0.8,-1.6,-0.8,1.1,-1.3,1.4,1.1,-0.6,1.3,1.1,2.3,-1.3,1.1,2.3,1.2,1.1,-2,0,1.3,-2.8,-2.6,1.4,0,2.4,1.4,0.3,0.3,1.5,-1,0.3,1.5,1,-1,1.5,0.8,-1.5,2.1,-0.4,0.7,2.1,-0.1,-3.8,2.6,0.5,3.7,2.6,0.7,-2.6,2.7,0,2.6,2.7,0,0,3.2,-0.2,-1.5,3.3,0,1.1,3.7,0,3.5,4.3,0.4,-3.4,4.3,0.6,0,4.7,-0.8,0,5.1,0.8,1.3,5.6,-0.1,-0.1,5.9,-0.3,-1.3,6.1,0,0.3,7.1,0}
S.ship_space = {-1.9,0,-0.3,1.3,0,-1.5,-0.7,0.3,2.1,2.3,0.3,0,1.4,0.3,1.9,0,0.5,-2.3,-2,0.5,1.1,-1.5,0.5,-1.8,1,0.8,0.6,0,1.3,0,0.8,2,-1.4,-0.8,2,1.4,-3.5,2,-0.4,-2.9,2,1.6,-1.7,2.3,2.9,0,2.6,3.5,-2.6,2.6,-2.3,2.1,2.7,0.6,1.1,2.7,1.9,-2.1,2.7,-0.6,-1.7,3,0.8,1.7,3,-0.8,-0.9,3,-0.8,-1.2,3.1,-3.3,0.5,3.2,0.5,2.6,3.5,2.3,0.2,3.7,-3.3,1.9,3.7,-2.5,2.9,3.8,-1.1,3.3,3.9,0.7,-2.2,4.2,0.1,-0.7,4.5,-0.1,1.2,4.8,-0.1,0.2,5.5,1,-0.6,6.1,0.1,1.5,6.3,-0.8,1.8,6.4,0.8,2.7,7.7,-0.1}
S.lotus_viking = {0,0,0,2.8,0.2,-0.5,-2.8,0.2,0.5,-2.5,0.2,-0.9,0,0.2,1.8,-0.4,0.3,-1.7,1.7,0.4,1.4,1,0.6,-1.5,-1.1,1,1.4,-1.6,1.3,-1.2,2,1.4,-1.1,0.6,1.4,1.4,-1.7,1.4,0.2,-0.4,1.7,0,-2.9,1.7,-0.3,2.8,1.8,0.1,0.6,2.1,-1.7,1.2,2.2,-0.1,-1.2,2.5,1.5,0,2.7,2.2,1.5,2.7,1.5,0.2,2.7,0.6,-1.6,3,0.4,-0.6,3.1,-0.5,-3.8,3.1,-0.2,2.5,3.2,0.4,-0.7,3.3,-1.7,1.7,3.3,-0.7,3.6,3.5,-0.3,-2.6,3.8,0.1,0.2,4,0,2,4.4,0,0.7,4.5,1.3,-1.4,4.6,-0.1,-0.7,4.7,-1.3,0.7,5.6,-1.2,-0.7,5.6,1.2,0,5.6,0}
S.sword_viking = {0,0,0,3,0.3,-0.8,-0.8,0.3,-3,-3,0.3,0.8,0,0.3,3.1,1.6,0.3,-2.7,-2.7,0.3,-1.6,1.1,0.3,-1.3,2,0.4,1.4,0.3,0.7,-2.3,0.6,0.8,1.8,-0.7,0.9,-1.4,-1.6,0.9,2,0.8,1.4,0.3,2,1.4,-1.2,-0.9,1.4,0.9,2.3,1.4,0.3,-1.7,1.6,-0.2,-0.2,2.1,-0.2,-2.1,2.1,1.2,0.2,2.4,-1.5,0.5,2.4,1.5,2.2,2.5,-0.4,0.9,3.2,-0.7,-0.4,3.2,0.4,-1.8,3.7,0.7,0.9,3.9,0.7,-0.6,4.2,-1,1.8,5.1,-0.3,0,5.1,0.5,0.3,6.1,-0.6,-1.1,6.2,0.5,1.6,6.3,0.1,2.4,6.7,-0.8,-2.1,7.1,0.8,-0.8,7.7,0.1,0.6,7.8,-0.4,-2.1,8.4,0.2}
S.carousel_viking = {0,0,0,-1.2,0,2.3,-2,0,-1.7,0.9,0.1,2.8,-2.8,0.1,0.9,2.9,0.4,0.3,0.3,0.4,-2.9,2.3,0.4,-1.9,2,0.8,1.6,-2.5,0.8,-0.4,0.5,1.4,-0.2,-2,1.8,-1.4,-1.5,1.8,2,-0.7,1.9,-2.5,-2.5,1.9,0.7,0.7,1.9,2.1,2.1,1.9,-0.7,2.3,2.4,1.3,1.1,2.6,-2.1,2.9,3.6,-0.9,1.1,3.8,2.8,-0.6,4,-3,0,4.1,0,-2.5,4.1,-1.7,-3,4.2,0.7,-1.4,4.3,2.7,2.7,4.4,1.4,1.4,4.4,-2.7,1.8,4.7,-0.2,0.2,4.7,1.8,-1.4,4.7,1.2,-1.2,4.7,-1.4,0.2,4.7,-1.8,-1.8,4.7,-0.2,0.2,5.8,-0.8,0.3,6,0.9,-1.4,6.7,0.4,1.2,7.1,-0.4}
S.dragon_viking = {0,0,0,1.6,0.1,1.6,2.3,0.1,0,-0.6,0.2,2.3,-2.3,0.2,-0.6,-2.1,0.2,1.2,-0.7,0.5,-2.2,0.1,0.6,-1.2,1.2,0.8,-0.2,-1.2,1,-0.3,1.3,1,-1.7,-0.4,1.2,0.8,0.6,1.8,1.7,2.4,1.9,0.3,2.7,2.1,-1.1,-1.4,2.2,1.2,-0.2,2.2,-0.7,-2.2,2.3,-0.8,1.1,2.5,0.2,-3.6,3.1,-1.4,3.6,3.1,-1.4,-1.3,3.5,-0.8,0,3.5,0.5,2.1,3.7,-0.7,0.7,3.8,2.1,0.1,4.2,-1.3,-1.9,4.3,0.4,-2.6,4.4,-1,-0.7,4.5,1.5,1.6,4.5,0.6,3.7,4.7,-1.5,-1,4.8,-0.7,1.2,4.9,-0.6,-1,5.5,0.6,0.1,5.7,-0.7,0.4,5.7,0.7,2.2,6.2,-0.7,-1.7,6.7,0.2}
S.hourglass_viking = {2.1,0,-1.2,2.2,0.1,1.5,-2.3,0.2,1.2,-0.3,0.3,2.7,-2,0.3,-1.6,-2.7,0.3,-0.3,0,0.4,-2.8,0,0.9,0,-3.3,1.8,-0.4,0.8,1.8,1.4,-1.6,1.8,0.4,1.7,1.8,0,3.3,1.8,-0.1,-1.1,2.1,-1.5,1.1,2.1,-1.5,2.7,3.3,-0.8,-0.9,3.4,1,1.3,3.4,0.2,-2.5,3.6,-0.7,-0.4,4,-1.3,0.2,4.6,0.1,-1.3,4.9,0.2,-3,5,0.6,2.9,5,0.5,-0.3,5.8,1.3,1.2,6.3,-1.2,-1.2,6.3,-1.2,-3.3,6.6,0.4,1.1,6.7,1.5,2.9,6.9,0.6,1.6,7.9,-2,-2,7.9,1.7,-1.7,7.9,-2.1,0,8,-2.8,2.1,8.1,1.7,-2.5,8.2,-0.5,2.6,8.3,-0.5,0,8.4,2.4}
S.musicbox_viking = {-2.4,0.1,-1.7,-2.5,0.1,1.7,2.5,0.1,1.7,3,0.3,-2.3,3,1.4,-0.2,0,1.4,3.1,1.1,1.6,-2.4,-1.1,1.6,-2.4,-1.7,1.6,2.4,1.7,1.6,2.4,-2.9,1.8,0.2,2.9,2.7,2.2,0.5,2.7,2,-3,2.8,2.3,-2.8,2.8,-1.7,-1.1,3,-1.2,1.7,3.1,0,-1.5,3.1,1,2.5,3.1,-1.7,0.1,3.3,0.5,0,3.5,-2.7,-1.8,3.5,-2.9,2,3.9,-3,-1.3,4.4,0,-1.8,5,-2.1,0.3,5,-1,2.1,5.1,-2.1,0,5.1,1.2,1.5,5.8,1.4,0.8,5.8,-3.6,0.2,6,-2.2,-1,6.3,-3.5,-0.1,6.7,0.6,-3,6.7,-3.4,3.2,6.8,-2.7,1.5,7.4,-2.5,-1.5,7.4,-2.5,0.1,8.4,-3.2}
S.crown_viking = {1.7,0.1,-0.9,1.8,0.2,1.8,-2.3,0.2,-1.2,1.1,0.2,-2.3,0,0.2,2,-0.7,0.2,-2,-2.3,0.4,1.1,2.5,0.4,0.3,-1,1.1,2.5,0.6,1.2,2.6,2.2,1.3,-1.3,-2.4,1.5,-0.2,-1.7,1.6,-1.7,-2.2,1.8,1.1,-0.6,1.9,-2.6,1.6,1.9,1.9,2.2,1.9,0.4,-1.5,2.4,2.2,0.2,2.6,2.5,1.4,2.8,-2.2,2.5,2.8,-0.8,-2.2,2.9,-1.5,-3.3,2.9,0.4,3.8,3.1,0,1.2,3.1,0,-0.8,3.3,0.8,-0.8,3.3,-0.8,1.9,3.7,1.3,-1.2,3.7,2,2.1,4,-0.6,-2.2,4.1,0.7,-0.5,4.3,-2.3,0.5,4.3,2.3,0.8,4.6,-0.8,0.8,4.6,0.8,-1.2,4.7,0,-3.1,4.7,0,2.9,5,0}
S.lighthouse_viking = {0,0,0,-2.2,0,1.2,0.6,0,-2.4,1.6,0.2,1.4,2.7,0.2,-0.7,0,0.2,2.8,-0.7,0.2,-2.7,-1.4,0.2,2.4,-2,0.5,-2,-2.2,0.6,-0.3,1.7,0.7,-1.7,-0.4,0.7,-1.3,1.2,1.1,0,0.5,1.1,1.6,0,1.2,0,-1,1.4,1.5,-1.6,1.7,-1.2,1.3,2.1,-1.3,0,2.3,1.2,-2,2.3,0.2,1.8,2.3,0,-0.5,2.3,-0.9,1.3,2.4,1.3,-0.5,3.4,0.8,1,3.5,0,-0.1,4.1,-1.1,-1.4,4.8,-0.4,-0.4,4.8,1.4,1.2,4.8,-0.7,1,4.9,1,-0.2,5,0.1,1,6.1,-1,-1.3,6.1,0.7,-0.7,6.2,-1.3,0.6,6.3,1,1.1,7,-0.1,-0.8,7.3,-0.1,0.6,8.2,0}
S.butterfly_viking = {0,0,0,1.1,0,1.5,1.8,0.3,-1.3,-1.8,0.3,-1.3,0,0.6,2.2,0,0.6,-2.2,2.1,0.6,0.7,-2.1,0.6,0.7,-1.3,0.6,1.8,-0.9,0.9,-1.6,2.2,1,-0.5,-0.5,1.2,-0.3,0.5,1.2,-0.3,-2.3,1.5,0,1.3,2.1,-0.4,-1.6,2.2,0.4,2.8,2.4,-1,-0.2,2.5,0,-3,2.5,0,0.2,3.5,0.6,1.3,3.6,-0.2,-1.3,3.7,0.2,2.3,3.7,-1.3,-2.6,3.8,-0.3,0.9,4.8,-0.9,0.1,4.8,0.2,-1.1,4.8,-0.5,2.1,5.1,-1.5,-2.5,5.2,-0.6,2.1,5.5,-0.4,3.5,5.8,-1.9,-3.8,6,-0.6,1.7,6.2,-1.5,-2.4,6.3,-0.1,1.1,6.3,-0.5,-0.9,6.5,-0.1,3.6,7.4,-2.2,-4,7.6,-0.6}
S.balloon_viking = {0,0,0,0.6,0.6,-1.1,0.7,0.6,1.1,-0.8,0.8,-1,-0.9,1.3,0.9,1.2,1.5,-0.1,-0.7,2.3,-1.2,0.8,2.5,-1.3,0.2,3,1.1,-1.6,3.2,0.1,1.6,3.2,0.1,-1.9,4.1,-1.1,1.7,4.1,-1.4,0,4.1,2.2,1.9,4.1,1.1,0,4.4,-2.6,1.3,4.4,2.2,-1.3,4.4,2.2,3.2,4.6,1,-3.2,4.7,1.2,2.6,5,-0.4,-2.6,5.2,-0.2,-1.4,5.3,-2.4,1.4,5.3,-2.4,0,5.9,2.7,0,5.9,-2.7,-2.2,6.2,-1.3,2.1,6.3,-1.2,3.5,6.4,0.7,-3.6,6.4,1,-1.6,6.5,1,1.6,6.5,1,0,7.2,-1.8,0,7.2,1.8,-1.4,7.2,-1.2,0.7,7.6,0.7,0.7,7.6,-0.7,0,8.4,0}
S.mask_viking = {0,0,0,1.9,0,-0.4,-1.9,0,-0.4,1.2,0,-1.5,1.7,0,0.8,0,0.2,1.9,-1.3,0.8,1.3,1.3,0.8,1.3,-1.3,0.8,-1.3,0,0.8,-1.8,-1.3,1,0,0.9,1.1,-0.8,0,1.1,1.2,1.3,1.1,0.3,0,1.1,0,-1.8,1.9,-0.5,0,2.2,1.1,1.8,2.4,-0.8,-0.1,3.2,-0.1,-0.1,3.3,1,1.2,3.6,-0.2,-1.3,3.7,-0.5,-2.9,4.1,-1.2,2.3,4.2,-0.8,0,4.3,0.4,-1.8,4.6,-0.9,3.7,4.9,-1.2,1.9,5,-0.2,0.8,5.1,-0.4,-1,5.1,0,-1.9,5.7,-0.5,-3.3,5.8,-1.3,0,5.9,0.2,1.2,6.2,-0.6,2.6,6.2,-0.8,-2.9,6.7,-0.9,-2.1,7.6,-0.8,2.2,7.6,-0.6}
S.world_viking = {0,0,0,2.8,0,-0.8,-2.5,0,-1.5,-2.8,0,0.8,-2.2,0.1,2.2,0,0.1,3.2,0,0.1,-3.2,-1.6,0.3,-2.8,2.8,0.6,1.5,1.5,0.9,2.6,-3.2,1,-0.3,1.5,1,-2.7,2.7,1.5,0,-2,1.9,-2,-2.2,2.1,1.5,2.1,2.1,1.5,0.3,2.1,-1.8,0.3,2.2,2.8,-1.5,2.6,-0.5,1.5,2.6,0.2,-0.5,2.6,1.3,3,3,-0.5,-1,3.1,-2.7,-1,3.2,2.7,-2.6,3.2,0.4,1.6,3.4,-2.1,2,3.6,1.7,0.4,4.1,-0.4,-2.6,4.4,1.5,-0.4,4.5,1.8,-0.3,4.8,-2,-1.8,5.4,-0.8,1.8,5.4,-0.8,0.2,5.6,-0.7,1,5.8,2.9,1.1,5.8,-2.9,-3,5.8,0.5,0.9,7,-0.7}
S.train_viking = {3.1,0,-1,1,0,1.5,-1.7,0,-1.6,1.1,0,-1.2,-1.1,0,1.2,2.9,0.2,1.3,-2.8,0.2,1,-2.9,0.4,-1.3,-0.4,1.1,-1.5,3.1,1.5,-0.4,1.9,1.6,-0.9,1,1.6,1.3,-0.6,1.6,1.3,-2.2,1.6,1.1,-0.8,1.9,-0.1,2.5,1.9,0.7,-1.9,2.3,-1.4,0.3,2.3,-0.7,-2.8,2.9,0.5,-1.2,3.1,0.9,0.7,3.1,1.1,1.4,3.3,-0.8,2.8,3.4,0.4,2.8,3.7,-1,-2.6,4,-0.5,-0.9,4,-1.3,-0.5,4,0.2,2.4,4.1,1.8,-2.6,4.3,-1.9,1.1,4.4,-0.1,-0.9,4.5,1.4,-3,4.6,1.1,-0.5,5.6,-0.6,-2.7,5.8,0,1.9,6,0,-0.3,6.9,0.4,1.2,7.2,0.5,0.3,8,-0.4}
S.ship_viking = {2.9,0,1,-2.8,0,-1.1,2.8,0,-1.1,1.2,0.1,1.1,0,0.1,1.1,-1.8,0.2,1.1,-1.8,0.8,0,0.6,0.9,-0.2,2.2,1,0,-3.1,1.1,1.2,1.6,1.1,-1.1,-0.5,1.3,1.1,1.2,1.3,0.8,-2.2,1.5,-1.4,-1.8,1.5,1.4,-0.6,1.6,-0.6,2.2,1.6,1.4,-2.7,1.7,0,4.2,1.9,-0.1,2.9,2,-0.5,-3.1,2.1,1.8,1.2,2.3,0,1.6,2.5,-1.9,-1.4,2.8,0.4,-3,2.9,-1.8,4.2,3,0.4,2.8,3,0.5,3.5,3.1,-0.6,-3.1,3.3,1.7,1.6,3.4,1.7,0.4,3.6,0.3,1.6,3.7,-1.5,-2.2,3.9,0.1,-3.1,4.2,0.8,-3,4.3,-0.8,1.6,4.3,0.8,-0.8,4.4,0,1.6,4.4,-0.4}
S.orrery_viking = {0,0,0,0.7,0.2,1.9,-2,0.3,0.2,1.7,0.3,-1.1,-1.7,0.4,-1.3,2.1,0.4,0.5,0.7,0.5,-2,-1.5,0.5,1.5,0.1,1.5,3.1,-2.4,1.5,1.6,0.1,1.8,0.3,-3.2,2.1,0.2,2.4,2.2,-0.7,1.1,2.3,-2,-0.5,2.4,-0.8,1.5,2.4,3,-0.4,2.8,-2.5,2.4,2.9,0.8,-1,3,1.4,-1.8,3.2,-0.8,-3.3,3.3,-1.6,0.4,3.4,-0.5,3,3.7,2,0.9,3.9,1.5,0.3,4.2,-1.8,0,4.3,0.4,-2.4,4.4,-2.6,-1.1,4.4,-0.4,1.7,4.5,0.5,3.4,4.7,0.7,1.5,4.8,-0.9,-0.4,4.9,2.9,-2.4,5,0.4,-1.4,5.1,1.7,-1.1,5.3,-3.1,0.5,5.9,-2.9,2,6,-2,3.1,6,-1.1}
S.genie_viking = {0,0,0,1.5,0.2,0.2,-0.8,0.2,1,-1.1,0.2,-0.8,-1.4,1,0.2,1.1,1.3,-1.4,1.1,1.3,1.3,-3.2,1.4,0.1,2.9,1.5,0.3,-0.9,1.7,-1.7,-2.1,1.7,-0.7,-0.9,1.7,1.7,2.1,1.8,-0.6,-0.8,2.5,-0.1,0.1,2.6,0.8,-2.3,2.7,0.1,1,2.7,-0.2,0,3.6,0,2,3.7,0.1,-1.2,3.7,-1,3.6,3.7,-0.1,-1.5,4,0.5,0.3,4,-1.5,0.1,4.4,1,1.5,5,0,0,5.2,-0.3,-1.6,5.8,0.4,0.8,6,0.4,0.1,6,1.5,-3.1,6.2,1.3,2,6.2,-0.1,-0.6,6.4,-1,0.8,6.6,-0.9,-1.6,7.1,1.1,-3.4,7.2,0.5,0.2,7.2,0.2,1.7,7.4,-0.3,-1.6,8.4,0.3}
S.lotus_samurai = {-0.6,0,-2.3,-2.1,0,-1.2,-1.2,0,2.1,2.6,0.4,-0.7,1.3,0.4,-2.3,-2.5,0.4,1.4,2.8,0.4,0.7,0,0.5,2.8,-2.8,0.5,0,-0.5,0.7,-0.5,0.7,0.7,0,-0.5,0.9,-3.7,2.2,1.2,2,-1.4,1.2,-2.9,0.9,1.2,-3.3,0.6,1.3,1.1,1.9,1.3,0.2,-2.4,1.4,-1.6,0.2,1.5,-2.1,1.2,1.5,3.1,-1.3,1.6,0.9,-1,1.6,2.4,0.7,1.9,-0.5,2.3,2.3,-1,0,2.4,0.7,-2.8,2.5,0.5,2.8,2.5,0.5,-1,2.5,-2.7,-0.9,2.8,-0.7,-0.9,2.9,2,0.8,2.9,2,0.8,2.9,-2,1.1,3.1,0.7,-0.5,3.6,0.6,0.4,4.5,-0.4,-1.4,4.7,0,-0.7,6.1,0.1,0.7,6.3,0}
S.sword_samurai = {1.5,0,0.7,-2.2,0.4,-0.7,1.3,0.4,-1.8,0,0.4,2.2,-1.3,0.4,-1.8,-2.1,0.4,0.7,1.3,0.5,-0.6,0.5,0.5,1.1,-0.5,0.6,0.4,-0.8,1.1,-0.9,1.6,1.2,1.3,-1.3,1.4,1.4,-1.3,1.6,0.2,0.1,1.9,1.9,1.9,2,-0.6,1,2,-1.3,-1.6,2.1,-0.9,1,2.3,1.4,-0.2,2.4,0.3,1.6,2.5,0.4,-3.1,2.7,-0.3,2.7,2.9,-0.6,0.9,3.1,-1.4,-1,3.2,-0.7,-0.1,3.2,-1.9,0.2,3.4,-0.3,-2.4,3.7,-0.8,-1.6,4.1,0.4,-1.1,4.3,1.6,0.4,4.7,0.8,-0.3,5.3,0,1.6,5.3,0.2,0.5,5.5,-1,2.9,6,0,-1.1,6.3,0,0.6,6.3,0.3,1.9,7.2,0.1,0.7,7.7,-0.4}
S.carousel_samurai = {0,0,0,-1.4,0,2.5,-2.1,0,-2.1,2.1,0,2.1,0.8,0.1,-2.9,2.8,0.4,-1.2,-2.8,0.4,1.2,2.9,0.7,0.8,0,0.7,3,-2.7,0.8,-0.7,1.4,1.8,-2.3,2.2,2.1,1.3,-2.2,2.1,1.2,0.1,2.5,-1.3,2.5,2.6,-1,-2.4,2.7,-0.2,-1.1,3,-2.6,-1.6,3.1,2.3,0.6,3.3,2.2,3.6,4.3,-0.3,2.2,4.3,2.6,-3.6,4.5,-0.3,0,4.8,3.8,0,4.8,0.5,-3.1,5,-2,3,5.1,-2,-2,5.1,3,3.3,5.1,1.3,0,5.1,-3.6,-3.3,5.1,1.4,0,5.2,-1.3,-1.7,5.9,-1.7,0.9,5.9,2.1,-1.5,5.9,1.5,-2.1,6,0,2.1,6,-0.3,0.9,6,-2.3,0,6.6,0}
S.dragon_samurai = {0,0,0,-2.8,0.4,0,2,0.4,-2,-2,0.4,2,0,0.4,-2.8,2.8,0.5,0.7,0,0.6,2.8,1,0.7,1.4,-2.5,1,-1.6,-1.3,1.1,0.5,-1.4,1.5,-2.8,2.1,1.9,-1.1,0,2,0,-1.3,2.3,-1.1,0.2,2.3,3.1,0.8,2.5,-2.2,1.7,2.6,2.2,-1.7,2.9,0.6,-1,3.1,2.3,3.3,3.2,-0.6,-0.3,3.7,-0.8,1.4,3.9,0.4,-0.4,4.4,0.8,3.3,4.4,2,-2,4.6,-0.5,-0.4,4.8,2.7,-3,5,1.8,0,5,-1.9,1.9,5,-1.1,1.1,5.5,1.9,-1.2,6.1,1.7,3,6.1,0,-2.9,6.2,0.1,-1.1,6.7,-1.2,1.5,6.7,-0.5,0,7.4,0.4,-2.4,7.9,-0.5,1.8,8.4,-1}
S.hourglass_samurai = {0,0,0,-2.4,0,1.4,1.4,0,2.4,2.4,0,-1.4,-2.3,0.2,-1.3,-1.4,0.3,2.4,2.8,0.5,0,0,0.8,2.8,0,0.8,-2.8,1.1,1,-1.1,1.1,1,1.1,-1.2,1.1,0.7,-3.2,1.8,0.5,-0.8,2.1,-0.7,0,2.5,1.3,2.4,3.1,-0.3,-2.1,3.1,0,0,4.2,0.1,-2.2,5.4,-0.2,3.7,5.9,-0.1,-3.7,5.9,0.4,0.5,6,1.6,1,6.4,-1.6,-1.4,6.4,1.2,1.9,6.4,0.3,0,6.4,0,-1.4,7.5,-0.4,0.7,7.5,1.2,-1.3,7.5,-2.3,0,7.7,2.8,1.4,7.7,-2.4,2.4,7.9,1.4,-2.8,7.9,0,0,8.2,0,0,8.4,-2.8,2.4,8.4,-1.4,-2.4,8.4,1.4,1.4,8.4,2.4}
S.musicbox_samurai = {-2.5,0,1.7,2.7,0.1,1.5,2.3,0.1,-1.7,-2.6,0.8,-1.9,3.5,0.9,-2.7,0.3,1.4,3.3,-1.7,1.7,2.5,2.1,1.8,2.5,-3.4,2.4,0,3.3,2.5,-0.2,-3.6,2.6,2.7,3.6,2.9,2.7,0,3.1,0,3.3,3.1,-2.8,-1,3.4,-1.8,-0.6,3.4,2.1,1.6,3.4,-1.6,1.6,3.4,1.6,-1.9,3.5,0.5,-3.3,3.7,-2.9,1.7,4.5,-3.2,-0.4,4.6,-3.4,-1.3,5,1,0.3,5.1,1.4,-1.6,5.1,-0.9,1.8,5.3,0.4,-2.6,6,-3.8,0.8,6,-3.8,2.5,6,-2.8,0,6.2,-1,-0.7,6.7,1.3,2.1,7.1,-4.1,-1.6,7.7,-3.2,0.5,7.7,-4,1.2,8,0.2,-1.2,8,0.2,3.5,8.3,-4,-3.5,8.4,-3.6}
S.crown_samurai = {-1.2,0.1,-2.5,-0.4,0.1,2.8,-2.8,0.1,0.2,-2,0.1,-1.2,2.1,0.2,1.9,0.7,0.2,-2.2,2.1,0.2,-1,-1.9,0.2,2.2,2.4,0.8,-2.3,3.1,1.3,-0.1,-2.1,1.4,1,0.6,1.4,2.3,-1.4,1.4,-1.9,2,1.4,1.2,-2.8,1.4,-1.3,-1.2,1.4,2.7,2.4,1.5,3,-0.8,1.8,-3.2,0.8,2.2,-3,-1.4,2.3,3.9,0.7,2.4,3.6,3.4,2.4,2.6,-2.1,2.7,-2.2,2.1,2.8,2,-3,2.8,0.8,2.3,3.1,-2.3,-2.3,3.1,2.3,-2.9,3.5,-0.9,2.4,3.6,-0.6,-0.6,3.6,2.4,3.1,3.6,0.8,-0.9,3.7,-2.9,0.8,3.8,2.9,3.5,4.4,2.6,-1.8,4.4,4,-2.4,4.4,0.6,0.6,4.4,-2.4,1.7,4.4,1.7}
S.lighthouse_samurai = {0.5,-0.1,-1.7,0,0,0,-2.4,0.2,0,2.3,0.4,1,-0.9,0.4,-2.2,0,0.4,2.5,1.8,0.4,-1.8,-1.8,0.4,1.8,2.5,0.5,-0.6,-2.1,0.5,-1.4,1.3,0.6,2,-1,1,0.6,1.2,1.4,-0.2,0.2,1.4,1.2,0.2,1.5,-1.5,-1.4,1.5,-0.6,0,2.5,0,1.5,2.7,-1.5,1.5,2.7,1.5,-1.8,3.3,-1.8,-1.8,3.3,1.8,-0.7,3.4,-0.8,-0.7,3.5,0.8,1,4.3,0,1.5,4.3,1.5,1.5,4.6,-1.6,-0.4,4.8,-0.4,-0.4,5.1,1.4,0.4,5.5,-1.4,2.3,5.6,0,-2.4,5.8,0,0.9,5.8,0,-0.4,6.5,0,1.3,6.7,1.3,1.4,6.9,-1.4,-1.4,6.9,1.4,-1.4,7,-1.4,0,8.1,0}
S.butterfly_samurai = {0,0,0,-1.5,0,-0.4,-0.7,0.2,-1.4,1.6,0.2,0,0,0.2,1.6,-1,0.6,1.1,1.1,0.8,1.1,1.1,0.8,-1.1,-0.9,0.9,-0.7,0,1.2,-0.3,-1.6,1.4,-0.1,1.2,1.6,-0.3,2.4,2.1,-0.3,-2.4,2.1,-0.5,-1,2.2,0,0,2.4,-0.6,1.1,2.8,0.1,-2.9,3,-0.4,-1.3,3.2,0.1,-0.1,3.2,0.3,3,3.5,-0.4,2,3.8,-0.4,-3.7,4.1,-0.6,-2.5,4.2,-0.5,0.3,4.4,0.2,1.4,4.4,0.1,2.4,4.8,-0.5,-1.7,4.8,0,3.7,4.9,-0.5,-3.6,5.4,-0.5,1.7,5.5,-0.1,-0.5,6,0,-1.5,6,-0.3,-2.5,6.1,-0.3,0.7,6.1,0,3,6.3,-0.6,-2,7.2,-0.2,1.6,7.2,-0.2}
S.balloon_samurai = {0.9,0,0,0,0.5,-1.3,-1.3,0.5,0,0,0.9,1.2,1.4,1.6,-0.1,0,2.5,0.4,0.4,2.6,-1.4,-1.2,2.8,-0.8,1.8,3.2,0.8,-1.8,3.2,0.8,-0.9,3.6,2.2,2.3,3.7,-1,1,3.7,2.3,-0.9,3.7,-2.2,0.9,3.8,-2.3,-2.9,4.6,0.4,2.9,4.6,0.4,-2.3,4.6,1.8,0,4.9,-2.9,-2.6,4.9,-1.1,-0.7,5.2,3.2,2.2,5.2,1.7,1.1,5.5,3.2,0.3,5.7,0.7,-1.5,5.7,1,-1.2,6.1,-2.9,1.2,6.1,-2.9,2.7,6.2,0,-1.9,6.7,2.6,1.8,7,1.9,-0.3,7,2.8,0,7.3,-2.3,-1.6,7.3,-1.6,-2.3,7.3,0,1.6,7.4,-1.6,1.5,7.9,0.3,0,8,1.6,0,8.4,-0.8}
S.mask_samurai = {0,0,0,0,0,-2,2,0.3,0,0,0.3,2,-1.8,0.5,0,1.3,0.9,1.4,-1.3,0.9,1.4,-1.3,0.9,-1.4,1.3,0.9,-1.4,0,1.2,1.3,0,1.3,-1.3,1.3,1.3,0,-0.3,2,-0.1,3,2.6,0.6,-2.5,2.6,0.6,-0.9,3,0.6,0.8,3,0,0.3,3.4,1.2,-2.9,3.7,0.3,2.7,3.9,0.5,0.9,4.5,0.8,1.6,4.5,-0.1,-0.9,4.6,-0.1,0.4,4.6,-0.1,-1.8,4.9,0.8,1.9,5,0.8,0,5.2,0.7,-1.9,5.3,-0.1,2.9,5.6,0.8,2.2,5.8,0,1.2,5.9,0.9,-2.4,6,0.7,0,6.5,-0.1,-1,6.7,0.8,2.5,6.8,0,0.7,7.2,0.6,-2.3,8.4,0.6,2.3,8.4,0.1}
S.world_samurai = {0,0,0,-1.3,0,2.8,1.3,0,2.8,2.8,0,1.3,2.4,0.3,-1.9,-2.8,0.3,-1.3,-3,0.3,0.7,-0.2,0.8,-2.7,2.9,0.9,0,0,1.2,2.4,-1.5,1.2,1.5,1.2,1.8,-0.7,-1.4,1.8,-2.2,-1.9,2,-0.4,2,2,1.8,0.7,2.5,-2.4,-2.3,2.6,1.2,-0.2,2.8,1.8,2.4,2.8,-0.1,0.8,3.3,0.6,-1.3,3.4,-2.7,-3.1,3.6,-0.1,-1.6,3.9,-0.1,2,4.3,1.1,3.1,4.4,-1.3,0,4.5,0,0,4.5,3.2,-0.4,4.6,-1.8,-3,5,-1.3,0.8,5.5,0.8,1.3,5.6,-2.7,2,5.8,-0.4,-2.7,6,0.9,-0.2,6.2,-2.7,2.3,6.7,1.2,-1.2,7.1,1.9,1.3,7.1,-1.8,-1.6,7.4,-1.1}
S.train_samurai = {-2.5,0,-1.3,0.3,0,-1,-1.7,0,0.9,0.4,0,1.1,-1.1,0,-1.2,-3.1,0.1,0.5,3,0.1,1,3.1,0.3,-0.4,1.9,0.6,1.5,1.7,0.9,-1,0.3,1.2,-1.3,-1.4,1.5,1.1,0.3,1.6,0,-1.1,1.6,-1,-0.1,1.6,1.3,-2.7,1.7,0.7,2.8,1.9,0.3,0.9,2.2,-0.8,1.2,2.2,1.1,-0.7,2.5,-0.1,-2.6,2.7,-0.9,2.7,3,1.6,2.9,3.2,-1.1,0.2,3.2,0.7,1.7,3.5,0.2,-0.9,3.6,-1.1,-1.8,3.6,0.7,-2.7,3.6,-0.2,-0.3,4.5,1.5,-3,4.5,-1.8,0,4.5,-1.5,-3.3,4.5,1.2,1.3,4.5,0.7,-1.1,4.6,0.5,-2,4.7,-0.6,1.7,5.4,0,0.7,6.1,0.5,-0.3,6.9,0}
S.ship_samurai = {-2.7,0,0.9,2.7,0,-0.9,2.7,0.3,0.9,-1.8,0.4,-1,-1.8,0.6,1.2,1.9,0.8,0.4,-2.9,0.8,-0.4,0.9,1.1,0.8,1.2,1.1,-0.6,-0.2,1.3,-0.8,-2.9,1.5,1.6,1.9,1.5,1.6,-2.8,1.5,-1.6,-1.7,1.6,-1.5,2.1,1.6,-1.6,-1.8,1.6,1.6,-1.8,1.6,0.4,-0.4,1.7,0.5,-1.2,1.8,-0.5,3.8,1.8,-0.1,-2.4,2.2,-0.5,3.2,2.3,0.6,1.9,2.5,-0.5,4.5,2.6,-0.6,4.5,2.6,0.6,-1.5,2.6,0.1,1,2.7,0.1,-2.8,2.9,1.8,3.2,2.9,-0.6,-2.9,2.9,-1.9,1.9,2.9,1.9,1.9,3.3,-1.7,-2.2,3.4,0,-0.8,3.6,0.1,-2.9,4.1,-1,1.8,4.3,0.7,-2.9,4.3,0.7,1.9,4.4,-0.7}
S.orrery_samurai = {0,0,0,0,0,-1.6,1.6,0.2,0,0,0.2,1.6,-1.5,0.4,0,1.1,0.7,1.1,-1.1,0.7,1.1,-1.1,0.7,-1.1,1.1,0.7,-1.1,1.3,1.5,-2.1,2.6,1.6,0.1,0.3,2,-2.8,-0.2,2.1,0.1,-2.1,2.2,0.2,-0.3,2.3,2.2,2.6,2.4,1.7,-0.7,2.7,-3.1,-1.8,2.8,-1.5,0.8,3.4,-0.6,0.3,3.4,0.9,1.8,3.4,2.7,-1.6,3.7,-0.1,-1.8,3.9,-2.7,1.4,4.2,1.7,-0.5,4.3,-0.6,1,4.5,0.1,0.7,4.6,3.1,-0.6,4.7,0.6,2,5,0.7,-2.6,5.2,-1.2,0.4,5.2,-2.2,-0.3,5.3,2.8,1.7,5.4,-0.9,-2.6,5.7,-0.1,0.5,5.7,0.8,-0.4,5.9,0,-1.7,6.1,1.6,0.4,7.1,0.4}
S.genie_samurai = {-1.2,0,-0.7,1.2,0,0.7,0,0.3,1.1,0.8,0.3,-0.8,-2.3,1,-0.1,1.4,1.4,-1.4,-1.6,1.4,0.9,-0.5,1.5,1.8,0,1.7,-2.1,1,1.9,1.7,3,1.9,-0.3,1.4,2,0,-1.5,2.1,-0.9,-3.1,2.2,-0.1,0.2,2.4,-0.9,0,3,0.3,1.4,3.6,-0.1,3,3.9,-0.1,-0.3,4.6,0.6,-1.8,5,0.2,-0.3,5.2,-0.6,1.9,5.4,0.4,-1.8,5.5,1.8,1.3,5.7,1.9,-0.1,5.9,1.1,-2.4,6,-1.2,1.9,6.2,-1.3,-1.1,6.7,-2.3,-1.2,6.8,-0.7,0.2,6.8,-0.9,1.2,6.9,0,-1.4,7,1.1,0.5,7.1,-2.3,-0.3,7.4,1.3,-0.3,7.5,0,-0.3,8,2.4,1.7,8.4,0.2,-2.3,8.4,0.2}
S.lotus_atlantis = {0,0,0,2.2,0,-0.6,-1.1,0.4,-2.7,1.3,0.4,-2.4,-2.8,0.5,0.8,2.3,0.5,1.6,-2.5,0.5,-1.3,0,0.7,2.9,-1,0.8,1.2,-1.1,1.2,-0.4,0.9,1.2,-0.7,2.5,1.7,-0.6,-2.6,1.7,-0.3,-2.2,1.7,1.5,-1.8,1.7,-1.9,0.8,2,1.3,-0.3,2,-1.6,-0.5,2.4,1.8,1.2,2.7,-3.1,0,2.7,3.3,3.2,2.7,0.6,2.1,2.8,2.5,-2.8,2.8,-1.6,-2.1,2.8,2.5,-3.2,2.8,0.6,-0.7,2.8,0.2,2.3,3.2,-1.3,1.1,3.5,0.5,-1,3.8,-2.6,-1.1,3.8,2.6,0.7,4,-1.1,-1,4,-0.9,0,4,1.7,2.5,4.4,0.1,-2.2,4.9,0,-1,5.1,1,1.1,5.2,1,0,5.7,0}
S.sword_atlantis = {0,0,0,1.5,0.1,1.5,-1.5,0.1,1.5,-2.1,0.1,0,2.1,0.1,0,1.3,0.4,-1.8,-1.3,0.4,-1.8,0,0.4,2.3,0,0.4,-2.3,0.2,0.6,1,0.6,0.9,-1.3,-1,0.9,0.7,-1.1,1,-0.4,1.4,1,-0.5,0,1.4,0.3,1.9,1.5,0.5,-1.8,1.5,0.6,2,1.8,-0.7,0.8,1.8,-0.1,-1,2.1,0,-1.8,2.2,-0.8,1.4,2.5,-0.3,0,2.5,-0.6,0.4,2.9,0.7,-1.2,3.2,0.3,-0.1,3.7,-0.7,0.8,3.8,-0.1,2.1,4,0.2,-2.1,4.1,-0.3,-0.2,4.2,0.2,-1.2,4.8,0.1,1.9,5.4,-0.2,-1.4,5.8,0,0,5.9,-0.3,-0.7,6.9,0.2,0.7,6.9,0.1,0,7.5,-0.3,0,8.4,0.1}
S.carousel_atlantis = {0,0,0,-2.7,0,-1.6,-0.9,0.2,3.3,1.3,0.3,-3.1,3.1,0.3,1.3,1.4,0.6,3.3,3.3,0.6,-1.4,-1.4,0.6,-3.3,-3.3,0.6,1.4,-0.5,1.3,-0.9,0,1.7,0.6,-2,2.1,-0.8,1.8,2.2,1,0.8,2.3,-2,-0.9,2.3,2.2,0.1,3.5,2.3,0.1,3.5,-2.6,2.2,3.7,0,-2.2,3.7,0,-1.6,3.9,-1.6,1.6,4,1.7,1.5,4,-2,-1.5,4,2,0,4.6,0.4,3.4,4.7,0.9,-3.4,4.7,-0.9,0.4,5.1,-1,1,5.1,-3.7,-1,5.1,3.7,1.8,5.2,3.1,-1.8,5.2,-3.1,2.7,5.7,-1.6,-2.7,5.7,1.6,-1.5,6.5,-0.9,1.5,6.5,0.9,0.9,6.5,-1.5,-0.9,6.5,1.5,0,8.3,0}
S.dragon_atlantis = {0,0,0,2.1,0.2,0.6,0.6,0.2,-2.1,-1.9,0.3,-0.6,0.3,0.5,2.3,-1,0.5,-2.2,-2,0.5,1.3,2,0.5,-1.3,-0.7,0.8,1.2,0.9,0.9,0,1.4,1,1.5,-0.7,1.4,-0.8,2.5,1.6,-0.2,0.6,1.9,-1.2,-0.6,2,2,-0.9,2.1,0.4,1.2,2.3,0.8,-2.6,2.4,-1,3.1,2.9,-0.9,-1.5,3.1,1.2,-1.2,3.1,-0.6,1.5,3.3,-0.6,1,3.7,1.5,-2.8,3.7,-0.8,0,3.8,-1.5,0.1,3.8,0.4,-0.2,3.8,2.3,-1.8,4.2,0.3,1.6,4.6,0.8,-1.1,4.9,1.7,-3.8,5,-1.1,3.7,5,-1.2,-1,5.2,-0.2,1.2,5.4,-0.2,0,5.5,-1,0,5.8,1.2,-1.4,6.5,-0.5,1.4,6.6,-0.6}
S.hourglass_atlantis = {0,0,2.4,2.6,0.3,0,-2.7,0.4,0.1,-0.1,0.4,-2.8,1.7,1,1.7,1.7,1,-1.7,-1.7,1,1.7,-1.7,1,-1.7,0,1,0,0,1.4,1.8,0,1.8,-1.7,-2.1,2.2,0,2.1,2.2,0,0,2.7,0,-0.6,3.4,-1.3,-3.3,3.9,-0.5,3.3,3.9,-0.3,1.6,3.9,-0.4,0,4.2,1.6,0,4.2,0,-1.4,4.9,-0.3,0.6,5,-1.3,-3.4,5.4,-0.2,3.4,5.4,-0.2,0.8,5.9,1.3,-1.3,6.2,1.1,-0.9,6.2,-1.4,1.5,6.2,-0.7,0,6.2,0,-2.8,6.8,0.2,2.8,6.8,0.2,0.1,7.8,-2.8,-0.1,7.8,2.8,-1.9,8.3,-1.9,1.9,8.3,1.9,-1.9,8.3,1.9,0,8.4,0,2.1,8.4,-1.2}
S.musicbox_atlantis = {0,0,0,-1.9,0.2,-1.9,-1.9,0.2,1.9,2.7,0.2,0,-2.7,0.2,0,1.4,0.3,2.4,0.7,0.3,-2.6,2.3,0.7,-1.7,-0.3,1.3,3.5,2.9,1.6,0.8,-2.6,1.6,1.5,0,1.8,-2.8,-2.8,1.8,0,2,1.8,2,0.5,1.8,1.7,0.9,1.8,-1.5,-1,1.9,-1,-1.9,2,-2.6,-1.1,2,1.1,0.7,2.5,0.1,3.2,3.2,-2.8,0.6,3.4,-1.8,-1,3.4,-2.6,-3.3,3.7,-2.7,-1.9,3.7,-0.5,0,4.8,0.4,1.4,4.9,-2.4,-1.5,5,0.2,0,5.1,-3.3,-1.3,5.2,-2.3,2.9,5.2,-3.1,-2.9,5.2,-3.1,2.6,5.6,-0.3,1.1,5.6,-0.3,-0.8,6.3,-0.3,1.7,6.4,-3.3,-1.7,6.4,-3.3,0,6.8,-3.4}
S.crown_atlantis = {0,0,2.5,2.1,0,1.2,-1.7,0,-1.7,-2.7,0,0,1.9,0,-1.9,2.6,0.2,-0.7,0,0.4,-2.7,1.5,0.5,2.5,-2.1,1.1,2.1,-2.9,1.2,-0.8,1,1.3,-3,3.2,1.3,0,-2.3,1.5,-2.1,-0.6,1.6,2.7,-0.7,1.6,-2.7,-0.1,1.8,4.1,2,2.1,2.7,-2.7,2.1,0.3,2.2,2.2,-2.3,2.8,2.2,1.4,0.5,2.6,3.2,0,2.8,-3.3,-2.9,2.8,-0.9,-1.7,3.3,2.7,3.1,3.3,-1.2,-2.2,3.4,1.1,1.9,3.4,2.5,-3.7,3.7,-0.2,2,3.7,-2.7,3.1,3.9,0.5,-1.7,4,-2.8,0.1,4.1,3.5,0,4.7,-3.1,-2.9,4.8,1,2.9,4.8,-1,1.9,4.9,2.6,1.8,5.2,-2.5,-2.9,5.2,-1}
S.lighthouse_atlantis = {0,0,0,2.6,0.2,-0.7,1.4,0.2,-2.4,-2.4,0.2,-1.4,-0.7,0.3,-2.7,2.3,0.3,1.6,-2.3,0.3,1.6,0,0.3,2.8,-1.7,0.4,0.1,-0.8,0.4,1.5,1.3,0.5,-0.6,1.2,0.6,2.3,-1.1,1,-1.2,0,1.3,0,0.4,1.3,1.3,0.1,1.3,-1.6,1.8,1.8,0.4,-1.3,1.8,1.4,-2,2,-0.6,1.5,2.2,-1.5,-0.4,2.8,-1,0,3.1,1.2,1.1,3.1,-0.2,-1.1,3.1,0.2,-1.1,4.5,-0.5,-0.9,4.5,0.9,0.8,4.6,0.8,1.2,4.6,-0.7,0,4.7,-1.3,-2.6,4.8,0.1,2.6,4.8,0.1,0,6,1.4,1.3,6.1,0.4,-0.7,6.2,-1.2,0.9,6.5,-0.9,-1.2,6.5,0,0.5,7.1,0.4,0,8.4,0}
S.butterfly_atlantis = {0,0,0,1.7,0.3,0.5,-0.5,0.3,1.7,-1.7,0.3,-0.5,0.5,0.3,-1.7,0.9,0.3,1.5,-0.9,0.3,-1.5,1.5,0.3,-0.9,-1.5,0.3,0.9,-0.4,0.7,0.7,-0.2,0.7,-0.8,0.8,1.1,0,-2.1,1.2,0.5,-0.9,1.3,0,2.1,1.5,0.6,-1.5,2.2,0.1,0,2.2,0,-2.6,2.6,0.4,2.6,2.6,0.4,-1.2,3.2,0.5,1.2,3.2,0.5,0,3.3,-0.4,2,3.9,0.5,-2.3,4.1,0.5,-1.3,4.3,0,0,4.4,0.2,1.5,4.7,0,2.4,4.9,0.7,-1.3,5.1,0.6,-2.2,5.2,0,3.4,5.3,0.5,-3.4,5.4,0.8,-0.8,5.9,0.2,0.9,6,0,2.2,6.4,0.5,-2.2,6.5,0.5,-3.8,6.8,0.8,3.8,6.8,0.6}
S.balloon_atlantis = {0,0,0,-0.4,0.7,1.1,1.1,1.1,0.4,0,1.2,-1.1,-1.9,1.7,0.1,-1.2,1.8,-2,1.2,1.8,2,1.1,1.8,-2,2.2,1.9,-0.1,-0.2,2,0.2,-1.3,2,2,-2.6,3.1,0.4,-1.7,3.1,-2.1,1.7,3.1,2.1,0.1,3.7,3.2,-0.5,3.7,-2.9,0,3.8,0,-0.9,4,1.7,2.6,4.2,1.8,-2.6,4.2,-1.8,1.8,4.2,-2.6,2.7,4.2,-0.7,1,4.4,2.1,-2.7,4.4,1.4,-1.8,5.2,2.5,-2.9,5.4,0,2.9,5.4,0.7,0.9,6,2.7,2.5,6.3,-0.6,0,6.3,-2.6,1.6,6.3,-2,-2.3,6.3,1.1,-1.8,6.7,-0.7,-1.2,7,1.5,1.5,7,1.2,1,7.5,-0.5,-0.3,7.5,-1.1,0,8.4,0}
S.mask_atlantis = {0,0,0,0,0,-1.6,1.6,0.2,0,0,0.2,1.6,-1.4,0.4,0,1.1,0.8,1.1,-1.1,0.8,1.1,-1.1,0.8,-1.1,1.1,0.8,-1.1,0,1.1,0,0,1.2,-1,1,1.2,0,-1.5,2.1,-0.2,1.5,2.1,-0.2,0,2.5,-0.3,-2.3,3.2,-0.8,2.3,3.2,-0.8,-1.1,3.3,0.1,1.1,3.3,0.1,0.3,3.7,-0.3,-0.9,4.4,-0.5,1.3,4.4,0,2.7,4.4,-0.3,-2.1,4.4,-0.1,0,4.5,1,-3.4,4.7,-0.6,0.2,5.1,-0.3,-2.5,5.1,-1,2.6,5.2,-1.1,0.9,5.2,0.5,1.8,5.3,-0.2,-1,5.3,0.4,-1.7,5.6,-0.3,0,6.1,0.5,1.3,6.4,-0.4,-1.3,6.5,-0.3,-3.8,6.6,-0.7,3.8,6.6,-0.7}
S.world_atlantis = {0,0,0,2.7,0,1.6,-2.7,0,-1.6,-0.9,0.3,3.3,0.9,0.3,-3.3,2.9,0.7,-1.7,-1.7,0.7,-2.9,1.7,0.7,2.9,-3.3,0.9,0.1,3.3,0.9,0.1,-2.1,1.2,2.1,1.6,1.4,1.4,1.4,2,-1.6,-1.2,2.2,-0.9,-0.7,2.2,1.4,2.2,2.3,0.2,1.3,2.5,2.6,0.2,2.9,-2.9,-1.9,3.2,0.5,-2.3,3.5,2.3,-0.4,3.6,2.8,2.6,3.8,2,0,4.2,0,2.8,4.2,-1.5,-3.3,4.3,0.4,-2.8,4.6,-1.8,-0.8,4.9,1.4,1.2,5,1.2,1.2,5,-1.2,-1.2,5,-1.2,0.8,5.3,3,0.8,5.6,-2.8,-2.2,6.2,1.3,0,6.3,0,2.1,6.6,0.5,-1.5,6.9,-1.3,0.9,7,-1.6,0.1,7.1,1.8}
S.train_atlantis = {2.5,0,-1.7,0.8,0,1.7,-1.9,0,-1.7,-3.8,0.2,-1.1,3.8,0.2,-1.3,-3,0.2,1.7,3.6,0.2,1.7,-0.1,0.5,-1,-1.1,0.9,1,0.4,1.2,1,1.4,1.3,-1.4,3.1,1.3,-1,2.3,1.4,1,-2.5,1.6,1.4,-2.3,1.9,-1.5,-0.8,2,-0.4,2,2,-0.3,0.7,2.1,-0.3,-3.3,2.2,-0.2,0.6,2.7,1.2,-0.9,2.8,1.1,3.4,2.8,-0.4,1.2,3,-1.4,-2.8,3.1,1.2,2.8,3.3,1.2,2.3,3.9,-0.8,-0.8,4,-0.6,0.7,4.1,-0.3,-1.3,4.4,1.2,-2.7,4.4,-1.1,1.8,4.5,0.3,-3.3,4.7,1.3,-1.2,5.8,0.2,-2.7,5.9,0,1.9,5.9,0.1,3.3,6.1,-0.1,0.2,6.2,0,1.7,7.4,-0.1}
S.ship_atlantis = {-3.4,0,1,2.1,0.3,1,-2.3,0.3,-1.2,1.1,0.3,1.1,-2.4,0.4,1.3,1.4,0.6,-1.3,-2.3,0.9,0,1.5,0.9,0,-1.4,1.2,1.2,-3.2,1.2,-1.4,1.5,1.2,1.4,-0.8,1.3,-0.7,0.5,1.3,-0.9,0.5,1.3,0.8,-2.7,1.5,1.3,-1.8,1.7,-0.6,1.3,1.7,-1.8,2.8,1.8,-0.4,3.4,1.9,0.5,0.1,2.1,-0.1,-1.1,2.2,0.1,1.4,2.4,-0.4,-2.3,2.4,-0.1,4.1,2.5,-0.6,1.3,2.5,2,-2.5,2.5,-2,4.1,2.7,0.6,2.8,2.7,0.8,-2.5,2.9,1.9,1.3,2.9,-2,2.9,3,-0.5,-0.5,3.2,0,1.3,3.6,1.7,-1.8,4,-0.1,-2.6,4.1,-1.1,1.2,4.1,-1.1,-2.5,4.3,0.8,1.3,4.4,0.4}
S.orrery_atlantis = {0,0,0,1.9,0.2,0.5,-0.5,0.2,1.9,0.5,0.2,-1.9,1,0.2,1.7,-1,0.2,-1.7,1.7,0.2,-1,-2,0.2,0,-0.9,1,0.3,-2,1.4,-1.6,2.5,1.5,-1.2,1,2,0.4,-0.2,2,-0.5,-0.7,2.2,1.8,-1.9,2.3,0.6,3.3,2.5,-0.4,-3.3,2.7,-0.9,0.8,2.8,2,-2.2,3.3,-0.4,-0.2,3.4,1.5,1.2,3.4,-0.4,1.9,3.6,1.6,-1.8,3.7,-1.6,0.7,3.7,0.7,0.4,3.7,-1.4,3.5,3.8,0.4,-3.5,4,-0.1,-1.4,4,0.7,-0.4,4.4,-0.2,2.2,4.6,0.6,0.1,4.9,-2.1,1.8,5.1,-0.9,-3.1,5.2,0.7,2.4,5.7,1.5,0.7,6,1.6,-2.1,6.1,1.3,-0.8,6.6,1.8,0.6,7.1,2.3}
S.genie_atlantis = {-0.6,0,0,0.8,0.2,0.4,-0.2,0.2,-1.4,-1,0.2,1.4,-2,0.2,-0.4,-2.9,1,-0.1,1.9,1.1,0.1,0.6,1.4,0,-2.2,1.5,1,-0.7,1.6,2.3,-1.8,1.6,-1.4,0.4,1.7,-1.6,0.8,1.9,1.4,-3.8,1.9,0.1,2.7,2.2,-0.3,-0.9,2.3,1.1,-1.7,2.4,0,-0.6,2.4,-1.1,-0.3,3,0,2,3.5,0.1,3.2,3.5,0,-1.9,3.8,0.5,0.9,4.3,0.4,-0.4,4.9,0.4,0,5.1,-1,1.2,5.3,-0.3,-2.3,5.4,0,2.4,6,-0.1,-1,6,-0.4,0.2,6,1.3,0.8,6.5,-0.1,-2.9,7,0.5,0,7.3,0,-1.2,7.5,0,0,7.5,-1.2,0,7.9,1.3,1.1,8.3,0,-0.8,8.3,-0.8}
S.lotus_neon = {-0.6,0,-2.2,2.2,0,-0.6,-1.9,0,-1.1,0,0.3,2.5,0,0.3,0,1.7,0.3,1.7,-2.3,0.5,0.6,-1.6,0.5,1.8,0.9,1,-1.5,-1.1,1.1,-0.5,-1.7,1.5,-1.7,0.1,1.7,-2.5,-1.1,1.8,1.6,0.4,1.8,1.9,1.3,1.8,0.5,1.7,2.3,-2.7,-3.1,2.3,0.8,3,2.4,-0.9,-1.7,2.4,0.2,-0.4,2.5,-0.5,-1.3,2.6,-3.3,1.3,2.6,3.3,-3.3,2.6,-1.4,3.3,2.6,1.4,-1.4,2.6,3.3,2.5,3,0.3,1.7,3,1.7,-2.1,3.2,2,0,3.2,-2.9,0.1,3.3,1.5,-0.9,3.6,-1.7,0.8,3.6,-1.7,0,4.1,0.1,1.6,4.5,0,-1.6,4.7,-0.1,1.6,6.2,0,-1.6,6.4,0.1,0,6.9,0}
S.sword_neon = {0,0,0,0,0.3,2.2,0,0.3,-2.2,-2.2,0.3,0,2.2,0.3,0,-1.6,0.3,1.6,1.6,0.3,1.6,1.6,0.3,-1.6,-1.6,0.3,-1.6,0.4,0.9,1.2,1.1,1,-0.6,-1.8,1,0.7,0.9,1.2,-1.7,1.8,1.2,0.4,-0.2,1.2,-1.3,-0.1,1.3,-0.3,-0.8,1.3,0.5,-1.5,1.6,-1,1.1,1.9,0.8,-0.5,1.9,1.7,0.7,2.2,-1.2,-0.2,2.3,-0.3,-1.3,3,0.3,1.1,3,0.3,-0.1,3.7,-0.4,1.3,4.1,0,-1.5,4.5,0.2,-0.3,4.7,0.6,-0.4,4.9,-0.6,0.9,5.4,0,2,5.5,-0.7,-2.3,5.6,0.7,-0.9,5.8,0.5,-0.1,6,-0.6,2.4,6.6,-0.7,-2.5,6.6,0.4,0.2,7.1,0.3,-0.1,8.4,-0.2}
S.carousel_neon = {1.6,0,-2.7,2.7,0,1.6,3,0,-0.8,0,0.3,3.4,-2.4,0.3,-2.4,-2.4,0.3,2.4,-3.3,0.5,0.2,-0.2,0.5,-3.3,1.5,0.7,2.6,0,0.7,0,0.5,2,1.9,0.4,2.1,-2,-1,2.2,-3.2,-2.7,2.2,2,-2.5,2.2,-2.2,2.2,2.4,2.7,-0.6,2.4,0.4,3.4,2.5,-0.3,2,2.7,-2.5,1.8,2.7,0.7,-2.3,2.8,-0.5,-0.7,3.2,3.1,0,4,0,-3.2,4.7,2,3.4,4.7,-1.8,-1.7,5,3.4,-3.8,5,0.1,-0.9,5,-3.4,1.6,5.1,3.3,-3.3,5.2,-1.9,3.4,5.2,0.9,1.8,5.3,-3.2,-1,5.7,1.7,1.8,5.7,-0.7,1.3,5.7,1.3,-0.7,6.3,-0.7,0.3,6.9,0.6,0,8.4,-0.1}
S.dragon_neon = {-1.9,0.2,1,1.5,0.3,-0.9,-2.3,0.3,-0.5,1.5,0.7,0.8,-0.7,1,0.6,3.1,1.1,1,-3.1,1.1,1,-3.1,1.1,-1,0.6,1.1,0,3.2,1.3,-0.9,-1.7,1.4,-1.9,0,1.8,-1.3,-2.5,2.1,-0.7,-0.5,2.2,1.2,1.1,2.3,-0.4,1,2.3,1.5,-1.5,2.7,0.6,-1.4,3.2,-0.6,-3.3,3.3,0.1,0,3.3,-0.2,-0.6,3.4,1.8,2.6,3.5,-0.1,0.8,3.7,0.9,-2.1,4,0.5,0.3,4.2,2,-0.2,4.3,0.5,-2,4.4,-0.8,1.3,4.6,-0.9,-1.3,5,1,2.2,5,0.3,1.1,5.1,1.5,-0.3,5.1,-1.2,-3.8,5.5,0,3.7,5.5,0.2,-1.2,5.7,-0.3,0.1,6.1,0.4,1.3,6.4,-0.4,-1,7.1,-0.6}
S.hourglass_neon = {0,0.4,2.5,0,0.4,-2.5,-2.5,0.4,0,2.5,0.4,0,0,1,0,1.3,1.5,1.3,-1.3,1.5,1.3,-1.3,1.5,-1.3,1.3,1.5,-1.3,0,2,-1.1,3,2.4,0.5,-3.4,2.6,-0.3,-0.3,2.9,0,-1.6,3.5,0.7,-0.4,3.7,-1.7,1.3,3.9,-1.2,0.1,4.2,1.6,2.9,4.2,-0.5,-1.7,4.2,-0.6,-0.1,4.4,0.1,-2.8,4.5,0.5,1.6,4.6,0.7,0.5,4.9,-1.7,3.4,5.8,0.3,-2.7,6.1,-0.4,0.9,6.2,-1.2,-1.2,6.2,0.9,0.9,6.2,1.2,-1.3,6.9,-1.3,0,7.4,0,2.6,7.5,0.5,1.1,7.6,-1.9,-1.7,7.9,1.7,0,8,2.5,-2.5,8,0,1.7,8,1.7,0,8.4,-2.2,1.9,8.4,-1.1}
S.musicbox_neon = {2,0,1.7,-3.2,0.1,-2,3.6,0.6,2.1,-2.7,0.7,2.4,0.9,0.7,-2,2.7,0.9,-2.1,3.7,1,-0.5,-0.9,1.1,-2.1,0.5,1.4,2.3,2.2,1.5,2.7,-3.8,1.8,0.3,-1.3,1.9,2.2,-2.7,1.9,-2.1,1.8,2.5,-2.5,-3.3,2.7,2.2,1.8,2.7,0,-1.8,2.7,0,3.3,2.8,2.1,-0.5,3,-1.8,3.6,3,-2.3,0.8,3.1,1.5,-3,3.5,-1.5,1.4,4.1,-1.4,-0.3,4.1,0.6,1.3,4.5,0.1,-1.4,4.8,-1.4,2.8,5.1,-2.3,-2.8,5.1,-2.5,2.7,5.2,0.4,0.6,5.4,-2.8,-1,5.5,0,-2.6,5.5,0.3,0.6,5.9,0.2,-1.5,6.4,-2.5,1.6,6.5,-1.3,-0.7,7.3,-0.1,-3.6,7.3,-2.3,3.3,7.7,-1.6}
S.crown_neon = {-1.8,0.1,-1.8,1.4,0.1,2.1,-1.6,0.2,2.2,-2.7,0.2,-0.4,2.3,0.2,-0.4,0.6,0.2,-2.8,3.1,0.8,1,0,1.1,3.5,2.4,1.4,-1.3,-2.3,1.5,0.4,-2.3,1.7,-1.4,-2,1.8,2,1.9,1.8,1.8,0.7,2.1,-2.6,0.3,2.4,2.1,-1,2.5,-2.1,1.9,2.8,-1,-2.1,2.8,-0.3,2.6,2.9,0.4,-0.1,3,3.9,2,3.2,2.7,-2,3.2,2.7,2,3.3,-2.8,-3.3,3.3,1.1,-2,3.3,-2.8,-3.1,3.7,-1,0,3.8,-3.4,3.1,3.9,-1.1,3.1,4.9,1.2,0,5.1,3.5,-2.1,5.1,-2.9,-3.3,5.2,1.1,2,5.2,-2.8,3.1,5.9,-1,0,5.9,-3.3,-1.9,5.9,2.7,-3.1,5.9,-1,1.9,5.9,2.7}
S.lighthouse_neon = {-0.6,0,-2.2,1.9,0,1.1,0,0.2,2.5,-1.7,0.2,1.7,2.4,0.3,-0.6,0,0.3,0,1.2,0.3,-2.1,-2.4,0.4,-0.2,-1.7,0.5,-1.5,0.7,0.6,1.3,-1.7,1.4,0.8,0,1.7,2,1.6,1.9,1.3,-1.1,1.9,-0.7,1.6,2.5,-1,-0.8,2.5,1,-0.4,2.8,-2,-0.3,2.9,-0.7,-1.8,3.4,-0.5,1,3.4,0.6,0.6,3.8,-1.2,-2,4,0.9,-0.9,4.4,2,2,4.5,-0.3,1.3,4.5,1.7,0,4.5,0.1,-1.1,5.1,-1.1,0,5.2,1.4,-2.2,5.5,0.1,1.2,5.7,0.7,0.7,5.7,-1.2,-0.3,6,-0.2,2.2,6.7,0.1,-0.7,6.7,1.2,-1,6.8,-1,0.7,6.9,1.2,0.7,7,-0.6,0,8.4,0}
S.butterfly_neon = {0,0,0,0,0.2,1.8,0,0.2,-1.8,1.8,0.2,0,-1.8,0.2,0,-1.3,0.2,1.3,1.3,0.2,1.3,1.3,0.2,-1.3,-1.3,0.2,-1.3,0,1,-0.7,-0.6,1,0.4,0.7,1,0.2,1.8,1.3,0.6,-1.8,1.3,0.6,0.2,2.1,0.1,1.9,2.2,0.1,-2.2,2.3,0.3,-1.4,3,0.5,3.2,3.1,0.8,-3.2,3.1,0.8,2.2,3.1,0.9,0.1,3.2,-0.4,-0.2,3.5,0.7,1.3,3.7,0.5,-2.4,4.1,0.7,2.4,4.4,0.4,-0.2,4.4,-0.3,1.5,4.8,0,-1.8,4.9,0.1,3.5,5.3,0.7,-0.7,5.3,0.2,-3.4,5.3,0.6,1.9,5.6,0.7,0.4,5.9,0,-1.6,6.4,0.5,1.6,6.6,0.2,-3.8,7.4,0.8,3.8,7.4,0.8}
S.balloon_neon = {0,0.2,0.8,-1,0.8,0.2,1,0.9,-0.4,-0.6,1,-1,0.7,1.8,0.7,-0.9,2.6,0.9,1,2.7,-0.6,-0.8,2.7,-0.8,1,3.2,1.3,0.2,3.2,-1.6,2,3.8,0,-0.2,3.9,1.3,-2.1,3.9,1.5,2.1,3.9,1.4,-2.7,4.1,-0.3,-1.5,4.1,-1.5,1.1,4.1,-1.9,1,4.4,2.4,-0.4,4.5,2.6,0,5,-2.4,3,5,-0.5,1.8,5.2,1.7,-0.6,5.2,0.8,-1.6,5.4,1.9,-2.7,5.4,0.6,2.3,5.9,0.4,-1.9,5.9,-1.1,0.3,5.9,2.2,1.3,5.9,-1.7,-0.4,6.5,-0.4,0,6.6,-1.7,1.6,6.6,-0.7,-1.7,6.6,0.2,1.2,6.6,1.2,-0.3,7,1,0.7,7.2,0.1,2,8.1,0.4,-2,8.1,-0.4}
S.mask_neon = {0,0,0,0,0.3,2.2,0,0.3,-2.2,-2.2,0.3,0,2.2,0.3,0,-1.5,0.3,1.5,1.5,0.3,1.5,1.5,0.3,-1.5,-1.5,0.3,-1.5,0.9,1.2,0.2,-0.9,1.2,-0.2,-0.3,1.3,1,0.3,1.3,-1,-1,2.9,0.2,2.8,3,0.3,0.7,3,0.2,-2.7,3.6,0,0.8,4.2,1.2,2.7,4.2,-0.6,-0.9,4.2,1.2,2.2,4.5,0.7,0.2,4.8,-0.2,-3.3,5,0.5,-2.2,5.2,-0.6,3,5.5,-0.3,1.2,5.5,1.1,-1.2,5.5,1.1,0,6.1,1.8,-2.5,6.2,0.8,2.5,6.2,0.8,-0.9,6.4,0.1,1.1,6.6,0.1,2.7,7,-0.4,-2.6,7,-0.5,-2.1,7.5,0.6,2.1,7.6,0.7,-2.8,8.4,-0.3,3,8.4,0.2}
S.world_neon = {2.8,0,-0.8,0,0,0,0,0.3,3.2,0,0.3,-3.2,-3.2,0.3,0,-2.3,0.3,2.3,-2.3,0.3,-2.3,1.7,1.1,-2.3,2.4,1.4,1.5,-1.2,1.6,2.1,-1.4,2,-2.5,-2.3,2.2,0.8,-0.5,2.3,0.6,0.9,2.4,-0.9,0.6,2.4,2.7,-2.9,2.7,-0.8,1.2,3,0.9,1.5,3,-2.8,-2,3.2,2.6,2.6,3.5,-0.1,2.4,3.7,2.2,-2.1,3.8,-2.8,-1.5,3.9,0,-3.3,4.4,0.8,0.6,4.7,3.4,0,4.8,-3.4,0.1,5,-0.3,3.4,5,-0.3,1.8,5.6,-2.4,1.6,5.6,-0.7,-1.8,5.6,-0.1,-2.9,5.7,-1.4,2.5,5.8,1.7,-1.5,5.9,2.8,-2,7.1,0.8,1.7,7.3,-0.3,0.7,7.4,1.9,-0.3,7.6,-1.5}
S.train_neon = {-1.1,0,-1.1,2.5,0,-0.4,-2.5,0,0.4,1.1,0,1.1,-1.4,0.2,0.6,2.2,0.2,1.3,3.5,0.9,0.1,-3.5,0.9,-0.1,1.4,1,0.6,3.3,1.2,1.2,-0.7,1.5,-0.6,-2.7,1.5,0.3,0.2,1.6,1,-1,1.6,0.6,-1.9,1.6,-1.2,0.6,1.7,-0.9,2.2,1.7,-0.5,-3,2.1,-1.5,-3.7,2.3,-0.7,2.2,2.4,1.4,-3.4,2.4,0.3,3.3,2.5,1,-0.3,2.7,0.9,3.5,2.7,-0.2,-1.8,2.8,0.6,-0.9,2.8,-1.1,1.2,2.9,-0.7,-2.5,3.4,-1.5,0.4,3.5,1.3,-3.3,3.8,0.2,-1.9,3.8,-0.7,0.2,3.9,-0.8,2.1,3.9,-0.4,1.8,3.9,1.2,-0.8,4.7,0.5,-2.1,4.7,0.2,-1.9,4.9,-1,-0.6,4.9,-0.7}
S.ship_neon = {2.8,0,-1.1,-3.2,0.1,-1.2,-3.2,0.1,1.2,1.4,0.4,1.7,-2.1,0.4,-1.7,2.6,0.4,1.2,1.6,0.7,0.4,-2.6,0.9,1.7,-0.5,1.2,0.1,1.2,1.2,-0.9,-1.6,1.2,0.9,-2.8,1.3,-0.1,0.5,1.4,0.9,1.7,1.6,2,-1.4,1.6,-0.7,1.6,1.7,-1.9,-2.5,1.7,-1.8,-2.6,2.1,2.1,0.2,2.1,-0.5,3.5,2.3,-0.6,3.5,2.3,0.6,-0.8,2.5,0,1.8,2.8,-0.1,1.6,2.9,-2.3,1.7,2.9,2.4,-1.9,3,0.2,0.7,3.1,0.2,4.3,3.4,0.2,-2.3,3.4,-2.3,3.5,3.6,-0.6,-0.4,3.7,-0.1,-2.2,3.8,2.1,0.9,4.5,-0.1,-2.5,4.8,-1.2,1.5,4.8,1.3,-1,4.9,0,1.7,4.9,-1.3,-2.3,5.3,0.5}
S.orrery_neon = {0,0,0,0,0.2,1.8,0,0.2,-1.8,1.8,0.2,0,-1.8,0.2,0,-1.3,0.2,1.3,1.3,0.2,1.3,1.3,0.2,-1.3,-1.3,0.2,-1.3,-0.6,1.3,-0.3,0.8,1.7,-0.8,0.5,1.7,0.9,-2.7,2,1.6,-3.3,2,-0.1,-1.3,2.3,3,2.1,2.4,0.5,-2.9,2.5,-1.7,0.3,2.5,-2.1,-1.2,2.5,0,0.5,3,3.4,0.9,3.1,-0.2,-0.3,3.3,-1,1.6,3.3,1.8,-1.3,3.4,-1.9,-0.3,3.5,1,-0.9,3.9,-3.4,1.7,3.9,3.1,0.3,4.3,2.2,1.1,4.4,0.6,3.4,4.5,2.1,-0.2,4.6,-0.3,-2,4.6,-0.8,3.1,4.8,0.8,1.4,4.9,-3,-1.1,5,1.6,-1.8,5,0.5,2.4,5.2,-2,3.1,5.2,-0.7}
S.genie_neon = {-1.2,0,-0.7,1.4,0,-0.4,0,0.2,1.1,0,0.8,-1,2.8,1,0.2,-1.8,1.2,0,-1.2,1.4,-1.6,1.8,1.5,-0.9,0.1,1.5,2,0.6,1.6,-2.1,1.8,1.6,1,-1.5,1.7,1.5,-3.3,1.9,-0.1,3.6,2.1,-0.1,-0.7,2.4,-0.2,-2.1,2.7,0.1,0.7,3.2,0.1,3.8,4,0,2,4,0.2,-1.8,4.2,-0.1,0.1,4.3,-0.7,-0.4,4.4,1,0.9,4.8,0.2,-3.1,5,0.4,2.1,5.6,0.6,-0.7,5.7,0.3,1.4,5.7,-0.7,-0.9,5.8,-1.2,0.9,5.9,1,-2,6,0,3.1,6.3,0,-1,6.4,1.5,0.4,6.5,-1,1.4,6.7,0.3,-1.1,7.3,-0.5,0.4,7.7,0.2,-2.7,7.7,0,2.7,7.7,0}
S.lotus_robot = {2.2,0.3,-1.7,-1.7,0.3,-2.2,1.7,0.3,2.2,-1.7,0.3,2.2,-2.8,0.3,0.6,1.2,0.4,-0.1,-1.2,0.4,-0.1,0,0.4,1.7,2.8,0.5,0.7,0.4,0.5,-2.7,1.9,1.9,-1,0.3,2,-0.6,-1.6,2.2,1,-0.6,2.5,2.5,1.1,2.5,-2.4,-0.9,2.5,-2.5,1.9,2.5,1.8,1.6,3.2,0,-1.3,3.2,-1,-3.3,3.2,0,0.1,3.3,1.2,0,3.4,-3.6,3.6,3.6,0,2.6,3.6,-2.6,-2.6,3.6,2.6,-2.6,3.6,-2.6,0,3.8,3.4,-1.7,4.3,0.7,0.7,4.3,-1.7,0.1,4.7,-0.2,1.3,5.8,1,-1.1,6.5,-0.3,1.1,6.5,-0.5,-0.6,6.7,1.4,0,7,-1.6,0.6,7.8,0.5,-2.3,8,-0.5,2.3,8,-0.3}
S.sword_robot = {0,0,0,-1,0.1,1.7,-1.4,0.2,-1.4,2,0.4,0,0,0.4,-2,-2,0.4,0,1.4,0.4,-1.4,-1.7,0.4,1,0.8,0.4,1.8,1.2,0.6,0.7,0.2,1.1,0.9,-0.8,1.1,0.5,0.5,1.2,-0.9,-0.7,1.5,-0.7,1,1.5,0,-0.6,2.2,1.3,0.1,2.3,0.3,0.6,2.6,-1.1,1.3,3,0.2,-1.3,3.4,0,-0.1,3.6,-0.3,0.6,4.2,1.1,-0.6,4.2,-1.1,1.5,4.7,-0.3,-1.5,4.8,0.3,-0.1,4.8,-0.3,-2.2,5.2,-0.4,-0.6,5.4,0.7,0.7,5.5,0.6,-0.8,5.7,-0.5,2,5.7,0.4,0.4,5.8,-0.7,2.8,6.3,-0.3,-2.8,6.3,0.3,0.1,6.9,0.4,-0.5,7.4,-0.3,0.5,7.7,-0.3,-0.3,8.4,-0.1}
S.carousel_robot = {0,0,0,0,0.3,3.2,3.2,0.3,0,0,0.3,-3.2,2.3,0.6,2.3,2.3,0.6,-2.3,-2.3,0.6,-2.3,-2.3,0.6,2.3,-3.3,0.6,0,2.2,1.5,0.2,-0.2,1.8,0.5,-1.8,2.5,-1,0.3,2.8,2.9,1.6,2.9,-2.1,2.9,3,-0.3,-1.6,3,2.3,-0.3,3,-3,-2.5,3.1,0.7,2,3.1,1.6,0.2,3.2,-0.5,-0.9,3.9,-1.8,1.8,4,-0.9,2.8,4.7,1.6,-2.8,4.7,-1.6,0,4.8,-3.3,-1.6,4.8,-2.8,-1.6,5.1,2.8,1.6,5.1,-2.8,0,5.2,2.1,1.1,5.2,3.2,-3.2,5.2,1.1,3.2,5.2,-1.1,0,5.4,0.5,-0.7,5.7,-1.9,1.8,5.7,1,0,6.7,-0.8,-0.4,7,0.9,0,8.4,0}
S.dragon_robot = {0,0,-2.4,-1.7,0,1.7,2.1,0.2,1.1,2.1,0.3,-1.1,-2.5,0.4,0,0,0.5,2.4,0,0.6,0,0.4,1.2,-1.1,1.2,1.3,1.7,-1.6,1.4,1.3,-0.9,1.5,-0.8,1.7,1.6,0.3,1.3,1.6,-1.7,3.5,1.9,-0.5,-0.2,2.2,1.5,-2.3,2.3,-1.1,-1.4,2.4,0,-3.4,2.7,-1.5,0.5,2.8,-1,1.5,2.9,1.4,-1.6,2.9,1.4,1.8,3.1,-0.7,3,3.2,-1.4,-0.8,3.3,-0.7,0.2,3.7,0.3,0.4,4.1,2.4,-0.9,4.2,1.4,1.9,4.3,-0.3,-1.8,4.3,-0.5,3.7,5,-1.5,-3.8,5,-1.4,0.3,5.2,-1.3,1,5.3,1.3,1.1,5.5,-0.1,-0.8,5.5,1.3,0,6.2,0.1,-1.5,6.5,-0.4,1.4,6.8,-0.5}
S.hourglass_robot = {0,0,0,-2.5,0,0.7,-1.5,0.2,2.6,1.5,0.2,-2.6,2.1,0.2,2.1,-2.1,0.5,-2.1,0.4,0.8,2.9,-0.4,0.8,-2.9,-2.8,0.9,-0.7,3,0.9,-0.5,-2.9,1.9,0.6,0,2,0,-1.5,2.1,1.6,2.8,2.1,0.8,-1.8,2.6,-1.1,1.6,2.6,-0.4,0,2.7,-2,0,2.7,2,0,3.8,0.1,2.9,4,0.6,-2.3,4,0.6,1.9,4.6,-0.7,-2.2,5,-1,-3.5,5.4,0.7,-1.7,5.4,0.7,-0.1,5.4,-0.1,2.2,5.8,0.9,3,6,-0.7,1.2,6.8,-0.4,-0.8,6.8,1,-1,6.8,-0.8,-3.1,7,-0.1,0,7.8,-2,1.8,8.1,1.3,1.8,8.4,-1.3,-0.7,8.4,2.1,-1.8,8.4,-1.3,-2.1,8.4,0.7}
S.musicbox_robot = {2.8,0,-1.8,2.1,0,1.8,-2.9,0,1.5,-2.4,0.5,-1.1,3.3,1,2.1,3.6,1.1,0.3,-0.3,1.2,-3.1,-2.4,1.2,2.4,1.4,1.9,2.4,-0.8,2,2.5,-3.5,2.1,0.1,0.4,2.1,-2.1,-3.3,2.2,-2.1,3.4,2.8,2.2,-3.4,2.8,2.2,3.4,2.8,-2.2,1.7,3.2,0.3,-1,3.3,-1.3,0,3.3,1.9,0.6,3.7,-1.8,-2.9,3.7,-1.7,2.2,3.7,-1.7,-1,3.8,0.3,0.3,4.7,1,-1.3,4.9,-3.3,2.7,5.3,-2.2,-2.9,5.3,-2.2,0.9,5.4,-3.2,-1,5.5,-0.6,1.6,5.7,0.3,-1.2,6.4,1,-3.2,6.4,-3.6,0.3,6.7,0.1,-1.9,6.7,-2.5,-0.2,7.1,-2.8,2.4,7.5,-3.7,-1,8,0.2,0.7,8.3,0.4}
S.crown_robot = {0,0.1,2.3,0.4,0.1,-2.3,-2.6,0.1,1.1,2.3,0.1,1,-2.4,0.2,-1.6,-1.1,0.3,3.2,2.8,0.5,-1.1,-3.4,0.6,0,-1,0.8,-3.1,1.1,1,3.6,-2,1,2.4,3.6,1,0.7,2.2,1.1,2.2,1.7,1.2,-2.5,-2.5,1.5,-0.6,-0.7,1.7,3.7,-2.6,1.7,1.1,0.2,2.2,-3.1,-3.8,2.2,0,3.8,2.2,-0.3,2.5,2.5,0.6,0.6,2.5,2.9,2.1,2.7,2.1,-2.1,2.7,2.1,-2.1,2.8,-1.9,2.1,3,-2.1,-3.1,3.7,0,3,3.8,0,-0.1,4.2,-3,0.8,4.2,-1.5,0,4.3,-0.2,0,4.3,2.8,1.7,4.6,0,-1.7,4.6,0,-0.8,4.6,-1.5,0.8,4.6,1.5,-0.8,4.6,1.5,0,5.7,0.2}
S.lighthouse_robot = {-1.4,0.1,0.8,0.8,0.1,1.4,1.4,0.1,-0.8,-0.8,0.1,-1.4,2.7,0.2,0.7,-2.6,0.3,1.5,1.5,0.3,2.6,-1.5,0.3,-2.6,-0.8,0.3,2.9,-2.9,0.3,-0.8,2.6,0.3,-1.5,1,0.4,-2.4,0,0.6,0,2.1,1.1,-0.2,-2.3,1.5,0.1,-1,1.6,1.4,1,1.6,1.4,-1.5,1.7,-1.3,1.5,1.7,-1.3,3.3,2,-0.3,1.2,2.4,-0.2,0,2.5,-1.3,-3.3,2.9,-0.3,2.4,3,0.3,-1,3.1,0,0.2,3.2,1.2,0.9,4.4,0.2,-0.8,4.4,0.2,0,4.9,-1.5,0.8,5,1.3,-0.8,5.1,1.4,-1.5,5.6,-0.4,1.3,5.6,-0.8,0.7,6.6,1.2,0.4,6.6,-1.3,0,6.6,0,-1.2,6.8,0.7,0,8.4,-0.1}
S.butterfly_robot = {0,0,0,0.8,0.1,-1.5,1.2,0.3,1.2,-1.2,0.3,1.2,-0.8,0.3,-1.5,0,0.3,1.7,0.9,0.6,-0.2,-0.9,0.6,-0.2,0,0.6,-1,2,0.9,-0.3,-2,0.9,-0.3,0,1.5,0.2,1,1.8,-0.1,-1,1.8,-0.1,2.2,2,-0.8,-2.2,2,-0.8,0,2.3,-0.4,-1.6,2.8,-0.1,-3,2.8,-0.9,3.1,2.8,-0.9,1.6,2.8,-0.1,-0.2,3.2,0.6,-2.2,3.7,-0.6,1,4,-0.4,-0.4,4,-0.6,2.9,4.1,-0.8,0.2,4.4,0.8,0.5,4.8,-0.2,2,4.9,-0.7,-3.3,5,-0.7,-1.7,5,-0.7,3.6,5.1,-0.8,-0.6,5.3,0.1,1.1,5.8,0.1,-2.5,6.1,-0.5,2.5,6.1,-0.5,-3.8,6.6,-0.9,3.8,6.6,-0.9}
S.balloon_robot = {0.9,0.1,0.7,-0.8,0.4,-1,-1,0.9,1,1,1,-0.9,0.3,1.2,0.4,0,2.2,-0.9,1.2,2.5,-1,-1.1,2.5,1,0.7,2.5,0.5,-1.2,2.5,-0.9,3.8,3.2,0.2,-3.7,3.3,0.3,1,3.6,1.7,0,3.6,-2,1.8,3.7,-0.3,-1.8,3.7,0.3,2.9,4.1,0.4,-1.2,4.1,2.3,-2.1,4.5,1.2,-2.8,4.5,-0.2,-1.6,4.6,-1.9,1.6,4.6,-1.9,1.6,4.8,0.2,0.2,4.9,2.6,1.5,5.5,1.8,-0.4,5.5,-2.4,-2.3,5.5,-0.8,0.8,5.5,-2.3,2.6,5.7,0,-2.1,5.7,0.4,-1.2,5.9,2.3,-0.7,6.9,-1.1,-0.4,6.9,1.2,0.8,6.9,-1,1,6.9,0.8,-0.1,7.1,0.1,-1,7.9,0.1,0.8,8,-0.1}
S.mask_robot = {0,0,0,1.6,0.4,1.6,1.6,0.4,-1.6,-1.6,0.4,-1.6,-1.6,0.4,1.6,0,0.4,2.2,2.2,0.4,0,0,0.4,-2.2,-2.2,0.4,0,-0.4,1.6,-0.4,1.1,2.3,-0.3,-1.4,2.8,0.4,0,2.9,1.3,2.8,2.9,-0.3,-2.8,2.9,-0.3,-0.6,3.2,-0.8,1,3.6,-0.6,1.8,4,0.6,-3.7,4,0.5,3.2,4.2,-0.7,0.2,4.2,0.8,-2.3,4.2,-0.6,3.8,4.4,0.5,0.1,4.7,-0.4,-1.3,4.9,0.6,1.5,5,-0.6,-2.6,5,0.5,-3.4,5.3,-0.6,2.1,5.5,0.6,2.7,5.5,-0.5,0.2,5.8,0.8,-2.1,6,-0.6,0,6.3,-0.7,1.5,6.7,0.5,-2.6,6.8,0.6,2.6,6.8,-0.6,-3.4,8.2,0.4,3.4,8.2,-0.4}
S.world_robot = {0,0,0,3.3,0.1,0,0.7,0.3,-3.4,-3.5,0.3,0,2.9,0.5,1.7,-1.8,0.6,3.1,0.1,0.7,3.5,3.1,0.9,-1.7,-1.7,0.9,-3.1,-3.1,0.9,1.7,-1.1,1.2,-1.5,1.6,1.4,-2.4,-2.8,1.7,-0.9,1.7,1.7,2.4,1.7,2.1,0.6,0.4,2.2,-1.2,-0.7,2.5,1.3,-2.3,3.2,1.4,-1.6,3.3,-2.4,-0.5,3.4,3.2,2.1,3.5,-1.5,2.1,3.6,2.4,0.8,3.7,-3.1,0.6,4.3,1.5,0.4,4.4,-0.3,-2.3,4.4,-0.3,-1.2,4.5,1.4,3.2,4.6,-0.2,2.1,5.4,-2.4,1.8,5.4,1,0.8,5.7,3,-0.5,5.8,-3.1,-1.6,6,2.5,-0.1,6.5,0.4,-2.6,6.5,0.4,-1.6,7.1,-1.5,0.1,7.2,-2,1.5,7.6,0.3}
S.train_robot = {2.6,0,2.2,2.2,0,-0.9,-1,0,-1.7,0.6,0,-1.3,-3.2,0.1,-1.9,3.8,0.1,-0.2,-3.3,0.2,0.6,-1.7,0.2,1,0.9,0.4,1.2,1.8,1.1,2.2,1.7,1.4,-0.9,-0.8,1.4,1.4,0.4,1.4,-1.3,-1.3,1.5,-1.3,-2.7,1.5,0.8,0.9,1.6,0.2,2.9,1.6,1.1,3.3,1.7,-0.3,-2.6,1.8,-2,1.6,2.3,1.5,-3.1,2.4,-0.6,-0.5,2.7,-0.1,-1.5,3,1,1.6,3,-0.7,-2.9,3.1,0.4,-1.2,3.1,-1.8,-2.9,3.2,-1.6,3.2,3.2,-0.1,2.9,3.3,1.5,0.7,3.5,0.9,0,4.2,-0.1,0,4.5,-1.4,-0.9,4.5,1.3,2.6,4.7,0.4,-2.5,4.9,-1.9,-3.1,4.9,0.3,1.3,5.3,0.5,0.4,6.2,0.4}
S.ship_robot = {2.1,0.1,1.2,2.2,0.1,-1.1,-3.1,0.1,-1.2,0.7,0.2,1.2,0.9,0.2,-1.2,-1.2,0.2,-1.2,-1.7,0.3,1.2,2,0.7,0,0,0.8,0,-3.1,0.9,0.7,-2.4,0.9,-0.3,-0.6,1.4,1.2,0.8,1.4,-0.9,0.8,1.4,0.9,1.9,1.4,1.6,-0.8,1.5,-0.7,-1.8,1.5,0.5,-2.3,1.5,-1.4,1.9,1.8,-1.7,3.1,1.8,-0.5,4,1.9,0.2,-3.1,2.1,1.8,1,2.2,0.1,3.1,2.2,0.7,4,2.5,-0.7,-2.1,2.7,0.1,-0.4,2.7,0.1,4,3.1,0.2,3.1,3.1,-0.5,1.8,3.2,1.7,1.8,3.2,-1.7,-3.1,3.2,-1.7,-3.1,3.4,1.4,0.6,3.6,0,-0.6,4.1,0,2,4.2,-0.7,1.9,4.2,0.7,-3.1,4.3,0.4}
S.orrery_robot = {0,0,0,-0.7,0,1.2,0.8,0.1,-1.3,-1.1,0.1,-1.1,1.5,0.1,0,-1.5,0.1,0,0.8,0.3,1.3,-1.7,0.8,0.8,-0.7,1.1,2.1,-2.2,1.2,-0.6,0.1,1.2,0.2,1.2,1.3,-0.4,-0.3,1.6,-1.6,1.9,2.2,0.8,-2,2.2,-2.1,0,2.5,1.4,1.1,2.8,2.9,-1.6,2.9,0,1.2,2.9,0,-1.5,3,-1.3,0.1,3.1,-0.1,1.8,3.2,1.5,-0.7,3.5,0.9,0.5,3.7,0.9,-1.1,3.7,-2.9,1.8,3.8,0,-2.3,3.9,-1.7,-0.5,3.9,-1.3,0.8,4.1,-1.2,1.4,4.1,2.7,0,4.5,0,2.4,4.6,2,-1.8,4.6,-0.5,0.6,4.8,1.7,0,4.9,-2.7,-0.7,5.3,1,1.1,5.6,-1.8,2,5.7,-0.4}
S.genie_robot = {0,0,0,1.2,0.2,-0.7,-1.3,0.2,0,-0.7,0.3,-1.2,-0.4,0.3,1.3,-2.7,0.9,-0.2,1.1,1,1,-1.8,1.3,0.7,2.5,1.4,0.1,1,1.5,-1.3,-1.1,1.9,-1.1,-3.4,2,-0.1,0,2.1,1.4,-0.9,2.3,0.2,0.4,2.4,-0.1,3.5,2.5,0,-2.3,2.7,0.1,3.2,4,0,0,4.1,-0.2,-1.6,4.4,2.5,1.6,4.7,-2.7,1.5,4.8,0.1,-0.2,4.9,0.9,-1.8,5,-0.1,3.2,5.7,0,1.4,5.8,-0.8,-1.4,5.8,0.8,0.3,5.8,0.1,0.1,6.1,-1.3,-0.2,6.2,1.4,-3.2,6.3,0,2.3,6.6,-0.2,1.2,6.7,1,-1.4,6.9,0,-1.6,7.4,-2.7,1.6,7.4,2.7,0.9,7.4,-0.8,0,8.4,0.1}
S.lotus_mars = {0,0,0,-1.2,0.4,-2,2.2,0.4,0.6,-2.2,0.4,0.6,1.1,0.4,-2,0,0.4,2.2,1.9,0.7,-0.8,0.6,1.4,-0.1,-0.8,1.5,0.6,-2,1.7,-0.6,-1.9,2,1.7,1.9,2,0.5,-0.5,2,-1.9,2.8,2.3,-1.2,0.1,2.3,3,0.9,2.3,-1.3,0.4,2.4,1.2,-3.4,2.7,0.6,2.2,2.7,2.6,1.1,2.7,-3.2,-2.9,2.7,-1.7,3.3,2.7,0.6,-1.2,2.7,-3.2,-0.7,2.9,-0.5,-1,3.5,2.4,-1.6,3.5,-2,2.2,3.5,1.3,0.8,3.5,2.4,1.3,3.8,0,-0.4,3.9,0.5,-2.1,4,0.4,0.7,4.3,-2,-1.4,4.7,1.6,0,4.7,2.1,-1.8,4.8,-1.1,1.4,5.4,1.7,-0.3,5.5,0.2,-0.7,5.6,-2}
S.sword_mars = {-2,0,1.2,2,0,-1.2,1.2,0,2,0,0.4,2.5,0,0.4,-2.5,-2.5,0.4,0,2.5,0.4,0,1.3,0.4,-2.2,-1.3,0.4,2.2,2.2,0.4,1.3,1.2,0.5,0.6,0,0.5,1.3,-1.2,0.5,-1.5,0.6,0.5,-1,0,1,0,-1.4,1.2,1.3,1.5,1.3,1.4,-1.4,1.4,0,1.4,1.5,0,2.2,1.5,-0.7,1.3,1.5,-1.3,0,1.8,0.9,-0.4,1.8,-0.8,-1.8,2.3,-1.1,0,3,0.5,-0.1,4.1,-0.4,1.4,4.9,0.3,0,4.9,0.7,-2.1,5,-0.2,2.4,5,-0.2,0.5,5.3,-0.6,-1,5.8,-0.1,2.9,6,0,1.7,6.1,0.1,0.1,6.2,0.3,-2.9,6.6,0,0.4,7.3,-0.3,0,8.4,0}
S.carousel_mars = {2.9,0,-0.8,-2.9,0,0.8,-2.3,0.3,-2.3,0,0.4,3.3,2.3,0.4,2.3,0,0.6,-3.3,2.1,0.6,-2.5,-2.1,0.6,2.5,0,0.9,0,-2.6,0.9,-0.7,2.6,0.9,0.7,-0.4,2.5,-1,0.2,2.6,-2.6,0.8,2.6,1,-1.6,2.7,-2,1.2,3,2.5,-1.1,3.3,1.3,-1.7,3.3,-0.3,1.1,3.4,-0.4,-3.1,3.4,0.4,1.9,3.4,-1.9,2.6,3.6,0.1,0.2,4.8,-0.8,-3.3,5.2,0.9,0.9,5.2,-3.4,0.5,5.3,1.3,0,5.4,3.6,-1.4,5.4,-3.3,2.5,5.4,2.5,-2.5,5.4,2.5,-3.2,5.6,-1.3,2.4,5.7,-2.4,3.5,5.7,0,-1.6,6.1,0.9,1.7,6.1,-0.7,-0.7,6.1,-1.7,0,6.9,0.7,0.2,8.3,-0.3}
S.dragon_mars = {0,0,0,0,0.3,-2.3,-2.3,0.3,0,-1.6,0.3,1.6,2.2,0.3,0,0,0.3,2.2,-1.6,0.4,-1.6,1.6,0.4,1.6,1.8,0.6,-1.7,-0.8,1.2,0,0.3,1.3,1.1,3,1.4,-0.5,0.7,2,-0.8,-0.2,2,-2.2,1.4,2.1,1.4,-1,2.4,1,-1.7,2.4,-1,3.7,2.7,-0.8,-3.7,2.7,-1,1.4,3.2,0.4,1.8,3.3,-1,-0.9,3.4,-0.3,-2.2,4,-1.1,-0.3,4,-1.3,0.2,4,0.5,-3.8,4.3,-0.9,3.7,4.5,-0.9,-1.8,4.6,0.4,-0.3,4.6,2.1,1.9,4.6,0.2,1.2,5.2,1.6,-1.1,5.6,1.2,1.3,5.7,-0.9,0,6,-1.7,0.2,6.3,0.8,-1.6,6.7,-0.5,0,6.9,-0.5,1.4,7.1,-0.8}
S.hourglass_mars = {0,0,0,1.7,0.3,1.7,0,0.4,2.4,0.6,0.4,-2.4,2.2,0.4,-1.3,-2.4,0.5,-0.3,-1.4,0.7,-1.9,2.5,0.9,0.3,-1.2,1.3,1.2,1.2,1.7,-1.2,1.2,1.7,1.2,3,2.3,-0.7,-2.9,2.3,-0.7,0,2.4,0,1.4,3.9,0,-1.4,4.1,0,0,4.1,-1.5,-3.5,4.1,-0.3,3.5,4.1,-0.3,0,4.2,1.5,-2.6,4.2,0.8,2.6,4.2,0.8,0,4.3,0,2.9,5.6,-0.7,-1,5.9,-1,1.3,5.9,0.7,-1,5.9,1,1,5.9,-1,-2.9,6.1,-0.8,-0.5,7.2,-1.7,2.4,7.3,-0.4,-2.2,7.4,0.4,-1.9,7.9,-1.4,0.6,8,2.4,-1.3,8,2.2,1.7,8.1,-1.7,0,8.4,-2.2,1.9,8.4,1.1}
S.musicbox_mars = {-2.6,0,1.9,2.8,0,1.8,2.3,0.1,-1.7,-2.6,0.8,-1.9,3.4,1,-2.6,2.1,1.3,2.5,-3.4,1.3,0.6,0.6,1.5,2.9,-2.5,1.8,2.7,3.4,1.8,0.5,3.4,2.5,2.7,-3.4,2.8,-2.7,-2.2,2.9,0,1.6,2.9,1.6,-1.1,2.9,-1.9,3,2.9,-2.1,2,3.2,-0.5,1.5,3.3,-3.1,-0.5,3.3,1.8,0.5,3.3,-1.8,-0.1,3.7,-0.2,-0.1,4,-3,2.4,4.7,-2.6,-2.4,4.8,-2.4,1.3,5.4,-3.8,1.1,5.7,0.7,-1,5.7,0.7,0.7,5.9,-0.9,-1,6.2,-4,-1.7,6.2,-2.5,0.2,6.3,-2.5,1.2,7.1,-4,-2.7,7.1,-3.8,2.8,7.2,-3.7,-1,7.5,0,0.9,7.6,-0.1,-1.5,7.9,-3.2,0,8.4,-3.6}
S.crown_mars = {3,0.1,1.2,2,0.2,-2.7,-3.1,0.2,-1.3,0,0.2,-3.3,3.1,0.2,-1.3,1.9,0.5,2.8,-2.9,0.5,1.9,-1.3,0.5,3.2,0.3,0.8,3.6,-1.9,1.1,-3.2,3.6,1.7,0,3,1.8,2,1.2,1.8,-3.4,-2.9,1.8,0.6,-2.1,1.8,2.1,1.5,1.8,3.3,2.5,1.9,-1.7,-0.6,1.9,-3,-3.1,2,-1.3,0,2.5,3.3,0,3.3,-3.6,2.1,3.3,2.9,-2.1,3.3,2.9,-2.1,3.3,-2.9,-3.4,3.7,-1.1,3.4,3.7,-1.1,0.1,4.4,-0.3,0,4.5,3.6,2.1,4.5,-2.9,-1.7,4.9,-0.8,-1,5.2,1.6,-3.2,5.2,1,3.2,5.2,1,-2,5.2,-2.7,0,5.4,-2,1,5.7,1.6,1.8,5.9,-0.8,-0.2,6.5,0.2}
S.lighthouse_mars = {0,0,0,1.3,0,2,-1.8,0,-1.6,-1.3,0,2,0,0.4,2.6,-0.7,0.4,-2.5,2.6,0.4,-0.4,-2.3,0.6,0.3,-1,0.7,0.7,1.2,0.9,-1.8,-0.2,0.9,-1.2,0.2,1.1,1.2,-1.2,1.4,1.8,1.8,1.4,1.2,1.3,1.5,-0.3,-1.8,1.7,-1.2,-1.2,2.4,0.2,0.3,2.4,-1.1,0,2.6,1.3,1.2,2.8,0,0.7,3.5,-0.9,-0.9,4,-0.2,3.1,4,-0.2,-3.1,4.1,0.1,1.1,4.1,0.3,0,5,1.8,0,5,-1.8,-1.2,5,-1.2,1.2,5,1.2,0,5.1,0,-1.5,5.1,0.9,1.5,5.1,-0.9,-1.3,6.5,0,1.3,6.5,0.3,0,6.5,0,0.3,6.7,-1.2,-0.3,6.7,1.2,0.1,8.4,-0.1}
S.butterfly_mars = {-0.5,0,-1.8,1.8,0,-0.5,0,0,0,1.7,0,1,-1.7,0,-1,-1.2,0.3,1.2,0,0.4,1.7,-1.7,0.4,0,0.8,0.9,0.3,0.8,0.9,-1.4,-0.6,0.9,-0.8,-0.4,1.3,0.7,-2.4,1.4,0.2,1.8,1.7,0.1,-1,1.7,-0.1,0,2,-0.3,-1.8,2.3,-0.2,-3.3,2.6,0.1,3.3,2.6,0.1,-0.2,2.9,0.4,1,3.4,0.1,-2.5,3.5,-0.1,2.5,3.5,-0.1,-1.1,3.6,0.2,0.2,3.9,0.4,0,4.5,-0.3,-1.7,4.6,0.3,1.7,4.6,0.3,-2.6,4.8,-0.2,2.6,4.8,-0.2,-0.3,4.8,0.7,0.2,5.3,0,-3,5.7,0.2,3,5.7,0.2,-1.1,5.8,0.1,1.1,5.8,0.1,-3.8,6.7,-0.1,3.8,6.7,-0.1}
S.balloon_mars = {0,0,-0.7,-0.8,0.5,0.7,1.1,0.7,0.1,-0.7,1.2,-0.6,0.1,1.8,0.5,2.3,2.3,0,0.3,2.5,-1.2,-1.2,2.5,0.3,0.4,2.9,1.5,-3,3.2,0,-1.4,3.2,-1.4,1.6,3.5,-1.5,-1.6,3.7,1.5,1.6,3.7,1.5,2.9,3.7,0.5,-2.1,4.1,-0.1,-0.7,4.1,-2.4,0.7,4.1,-2.4,0.6,4.1,2.4,-1.9,5.1,-2,0,5.1,-3.1,0,5.1,3.1,2,5.1,-1.9,2.7,5.1,1.6,-2.7,5.1,1.6,-3.3,5.2,0,3.3,5.2,0,1.1,5.8,2.6,-1.7,5.8,2.2,-1.7,7,-1.6,-1.6,7,1.7,1.7,7,1.7,1.7,7,-1.7,0,7.4,-2,2,7.4,0,0,7.4,2,-2,7.4,0,0,8.4,0}
S.mask_mars = {0,0,0,-2.2,0.4,0,0,0.4,2.2,2.2,0.4,0,1.5,0.4,1.5,0.6,0.4,-2.1,-1.1,0.4,-1.9,-1.5,0.5,1.5,0.9,0.7,-0.9,-1.6,0.8,-1,0.3,1.1,0.6,-0.3,1.1,-0.6,-2.8,3.2,-1.1,3.1,3.2,-1,0.7,3.2,-0.5,-0.9,3.2,0,0,3.7,1.4,2,4.1,-0.2,-2.4,4.3,-0.3,-1,4.4,-0.9,0.5,4.6,0.1,2.9,4.7,-0.4,-3.2,4.9,-1.4,3.3,5.1,-1.4,-1.1,5.3,0.2,-1.5,5.5,-1,1.3,5.6,-0.9,-2.5,5.8,-0.3,2.7,6,-0.2,-3.2,6,-1.4,0,6.1,0.7,1.3,6.3,0.3,-0.9,6.6,-0.6,-2.6,7,-0.2,0,7.2,0.4,2.4,7.5,-1.2,-2.7,8.4,-1.1,2.8,8.4,-0.6}
S.world_mars = {-0.7,0,-2.7,-2.7,0,0.7,2.2,0.4,2.2,0,0.5,0,0,0.5,3.1,1.7,0.7,-2.5,-1.7,0.7,2.5,3,0.9,-0.3,-2.6,1.2,-1.5,-1.4,1.3,-2.4,-2.6,1.7,0.7,2.4,1.7,1.4,0,1.7,-2.7,-1.1,1.9,1.2,-1.7,1.9,-0.4,-0.7,1.9,2.7,1.9,2.5,-0.5,-1.2,2.5,-1.7,0.2,2.6,0.2,1.3,2.9,1.6,0.9,3,-1.8,-2.5,3.2,0.4,-1.1,3.4,2.8,2.8,3.6,0.3,-0.2,3.7,1.4,0.5,4,-2.8,-1.5,4.1,-2.4,1,4.2,0.2,2.3,4.2,-1.8,1.9,4.4,2.1,-0.7,4.4,-0.7,-2.5,4.8,1.3,2.9,5.6,-0.8,-0.5,5.8,-2.8,1,5.9,2.6,-0.2,6,-1,-1.5,6.5,0.4,1,6.9,0.1}
S.train_mars = {-2.3,0,-1.4,-1.1,0,1.4,-0.6,0,-1.4,0.6,0,1.4,2.7,0.2,1.4,3.8,0.4,-0.9,-3.8,0.4,-0.9,2.2,0.4,-0.9,0.7,0.9,-1.6,-3,1,1.6,-1.7,1.1,0.9,-2,1.3,-1.6,-1,1.3,-0.6,0.4,1.5,1.6,2.6,1.7,-1.6,3.4,1.8,1,2.2,1.9,1.4,-0.5,1.9,0.9,0.8,1.9,0,2.6,1.9,0,-2.6,2.3,-1,-1.6,2.5,1,-3.4,3,0.2,3.3,3,0.7,3.3,3,-0.7,1.7,3.3,-1.1,1.4,3.3,1,-0.8,3.6,-1,-2.1,3.9,1.1,0.2,3.9,0.4,2.4,4.1,0,-3.6,4.2,-1.3,-3.6,4.4,1.3,-0.7,4.4,1.3,-2.6,4.4,-0.1,0,5.1,-0.3,1.9,5.9,0,-0.2,6.9,0.1}
S.ship_mars = {-2.7,0,1,2.7,0,-1,1.2,0.2,1,0,0.3,1.1,-1.2,0.3,0.9,2.7,0.3,1,-1.8,0.4,-1,0.9,0.7,-0.3,-0.4,0.7,-0.7,1.5,1.3,1.5,-3.1,1.3,0,2,1.4,0,2.3,1.4,-1.4,-1.2,1.6,0.9,-2.9,1.6,-1.7,-2.9,1.6,1.7,-1.8,1.7,-0.8,0.3,1.9,0.6,1,1.9,-0.7,3.6,1.9,0,-0.3,2,-0.7,1.5,2.7,0.1,-2.3,2.7,0,-0.9,2.7,0.2,1.5,2.7,2.1,3,2.9,0.8,2.9,2.9,-0.8,4.3,2.9,-0.4,-2.9,3.1,2,1.5,3.5,-1.9,-2.8,3.5,-1.9,0.5,3.8,0.2,1.5,3.9,1.8,-2.3,3.9,0,-0.9,4.2,0.2,-2.8,4.5,1.2,-2.9,4.6,-0.8,1.6,4.8,0.4}
S.orrery_mars = {1.2,0,-1.7,1.2,0,1.7,0,0.3,0,-2.2,0.3,-0.7,0,0.3,2.3,-1.3,0.3,-1.8,-1.3,0.3,1.8,2.2,0.3,-0.7,-2,0.9,0.8,0.2,1.3,-1.4,1.9,1.4,1.3,-0.4,1.5,1.3,1.7,1.8,-0.1,2.7,1.9,-1,-1.7,2,-0.9,0,2.4,0,0.7,2.9,1.1,-0.7,2.9,1.1,-2,2.9,1.6,-0.3,3.3,2.8,-2.8,3.5,-0.8,1.9,3.5,0.6,0.7,3.6,-0.5,0.9,3.9,2.9,-0.2,4.1,1.1,1.6,4.2,-1.4,-0.5,4.3,-1,-2.2,4.4,-2.3,-1.5,4.9,1.6,2.1,5,2.2,-1.3,5.2,-2.9,1.1,5.3,0.1,-0.2,5.6,-1.9,-0.7,5.7,0.6,-2,5.7,-0.7,2.7,6.1,0,1,6.3,-2.5,2,6.5,-1.6}
S.genie_mars = {-1.2,0,-0.7,1.4,0,-0.4,0.4,0.3,-1.6,-1.4,0.3,0.8,0,0.3,1.5,0.6,0.9,0.4,-2.7,1,0,-0.8,1.2,-0.9,2.3,1.7,0.5,0.6,2,-1.5,2,2,-0.8,-1.5,2.1,1,-1.6,2.1,-1,0.6,2.3,1,3.4,2.7,-0.2,-3.6,2.9,0,-0.3,3,-0.3,-2.3,3,0.1,1.6,3.9,0.2,3.5,4.1,0.1,0.2,4.1,-0.5,-1.2,4.4,-0.2,-0.2,4.5,0.8,0.9,5.1,0,0,5.3,-1,-2.1,5.5,0.2,1.9,5.9,-0.1,-1.1,6,-0.5,-0.8,6.1,0.9,0.8,6.1,0.9,1,6.6,-2.2,0,6.8,2.3,-1.1,7,-2.2,-1.9,7,1.5,0,7.1,0,1.7,7.5,-0.2,1.8,7.6,1.4,-2.3,7.6,-0.5}
S.lotus_end = {0,0,0,1.1,0.2,1.1,-1.1,0.2,-1.1,-1.6,0.3,0.9,1.6,0.3,-0.9,1,0.5,-2.3,-1,0.5,2.3,2.8,0.8,0,-2.8,0.8,0,1.4,1.2,2.4,-1.4,1.2,-2.4,-0.2,1.7,-1.3,1,1.9,-0.2,-1,1.9,0.2,0.3,2,1.4,1.9,2.3,-2.6,-1.9,2.3,2.6,0,2.3,3.2,-3,2.3,1,0,2.3,-3.2,1.9,2.7,2.6,-1.1,3,-1.2,3.1,3.1,-1.1,-2,3.2,-2.8,-1,3.3,1.8,3.1,3.3,1,-3.1,3.3,-1,1.5,3.4,-1.3,0,3.7,0,0.1,3.8,-2.2,0.7,3.8,2.1,-2,3.9,0.9,1.8,4.3,0.9,0,5,-1,1.5,5.3,-0.4,-1.5,5.5,-0.3,0,5.6,1,0,7,-0.3}
S.sword_end = {0,0,0,0,0.5,1,1.4,0.5,-0.4,-1.4,0.6,-0.4,-0.4,0.9,-1.2,1.6,1.4,0.9,-1.2,1.4,1.4,2.6,1.4,-1,0.1,1.4,0.4,-1.7,1.7,0.3,-2.5,1.8,-0.8,0.1,1.8,-1.7,1.2,1.9,-0.5,0,2.2,1.5,2.2,2.3,0,-1.1,2.4,-1.1,-0.1,2.4,-0.4,1.2,2.6,1.1,0.1,3,0.5,-1.6,3.1,-0.1,1.6,3.2,0,1.3,3.3,-1.1,-1.1,3.5,1.1,-0.1,4.3,-0.5,1.4,4.4,-0.1,-1.4,4.4,0.4,-2.5,4.6,0.7,2.6,4.6,-0.2,-0.4,4.7,0.9,0.7,5.6,0.7,-0.1,5.7,-0.6,-0.5,5.9,0.6,1.9,6,-0.2,-1.7,6.1,0.6,0.3,7,0.1,2.9,7.1,-0.6,-3,7.1,0.4,0,8.4,0}
S.carousel_end = {0,0,0,-0.7,0,-2.7,-1.4,0,2.5,2.3,0.1,-2.3,-3.2,0.1,0,2.1,0.4,2.5,0,0.6,3.4,-3,0.6,-1.7,3.4,0.6,0.6,-3,0.6,1.7,0.8,0.8,-3,0,1.9,0.4,1.7,1.9,-0.7,0.1,2.4,-2.7,-1.8,2.4,0,-0.7,2.7,2,1.6,2.7,2.3,2.8,3.2,0.6,0.5,3.8,0.3,-1.5,4,0.9,-0.9,4.1,-1.7,0,4.4,3.3,2.9,4.4,-1.7,-2.9,4.4,-1.7,3.2,4.9,1.8,-3.2,4.9,1.8,3.7,4.9,0,-3.7,4.9,0,1.8,4.9,3.2,-1.8,4.9,3.2,1.8,4.9,-3.2,-1.8,4.9,-3.2,0,5.3,-3.3,-1.5,5.7,0,1.1,5.7,-0.9,0.5,5.7,1.4,0,6.6,0,0,8.4,0}
S.dragon_end = {-2.1,0,0,-1.6,0.1,1.6,0,0.2,-2.3,2.3,0.2,0,1.6,0.2,-1.6,1.6,0.2,1.6,0,0.4,2.2,-1.6,0.4,-1.6,0.2,0.8,0.1,-0.9,1.3,0.8,1.3,1.3,0,-2.4,1.5,1.3,-2.7,1.6,-0.3,0.2,1.6,-1.2,-1.3,1.8,-0.4,2.3,2,-0.4,1.3,2.1,1.3,-0.3,2.1,1.9,-3.6,2.5,-0.2,0.4,2.6,0,-2.6,3,-0.6,-1.1,3.1,0.8,0.4,3.2,1,3.7,3.4,-0.5,0,3.4,-1.4,-0.4,3.6,2.1,-1.4,3.7,-0.8,1.7,4.1,-0.2,-2.4,4.3,0.1,0.9,4.3,1.8,-3.8,4.4,-0.5,-0.9,4.8,1.4,-0.1,5,-0.3,1.2,5.1,0.2,-1.3,5.3,0.2,1.5,6.2,-0.4,0,6.3,1.1,-1.4,6.3,-0.4}
S.hourglass_end = {1.4,0,-0.8,-1.7,0.1,-1,0,0.4,-2.3,0,0.4,2.3,-2.1,0.4,0.9,1.6,0.4,1.6,0,0.7,0,2.5,1.2,0.1,-0.5,1.6,1.2,-0.9,1.6,-1,-1.3,1.6,0.2,0.5,1.6,-1.2,0.9,1.6,1,-2.8,2,-0.7,0,2.2,0,2.2,2.4,-0.2,0.3,3.1,-1.3,1.6,3.5,0.2,-1.8,3.6,0.3,-3.2,3.6,-0.7,3,3.7,-0.7,0,3.8,1.3,-0.1,3.9,-0.2,1,5,-0.6,-1,5,0.6,-2.8,5.2,-0.7,-0.8,5.3,-1,0.8,5.3,1,2.4,5.4,0.2,-2.3,5.9,0.4,0.3,6.5,-0.7,-1.6,6.7,1.6,2.1,6.7,-0.9,0,6.7,2.3,-1.6,6.7,-1.6,0,7,-2,1.4,7,1.4,-1.5,7.1,-0.4}
S.musicbox_end = {3.3,0.1,-2,2.8,0.1,2.4,-2.9,0.2,2.5,-3.3,0.6,-2,0.5,1,3,-1.2,1.3,-2.3,1.2,1.3,-2.3,-1.7,1.3,2,-3.3,1.8,0.5,3.4,1.9,-0.3,3,2.1,-2.6,3.5,2.3,2.1,-2.9,2.4,2.6,1.7,2.5,-0.7,1,2.5,1.9,0,2.5,-1.8,-3.2,2.6,-1.9,-0.9,2.8,1.9,-1,2.8,-0.5,1.4,3.4,-2.6,-1.2,3.5,-2.8,1,3.7,0.8,-2.2,3.9,-1.4,-0.5,4.4,0.7,0,4.4,-1.5,2.9,4.4,-1.6,1.7,5.1,-3.1,-1.9,5.2,1.6,-2,5.3,-0.5,-2.8,5.4,-2.5,0.5,5.6,0.4,-0.1,5.8,-3.3,2.4,5.8,0.4,2.6,6.5,-2.6,1.1,6.8,-2,1.2,7.1,0.4,-1.8,7.3,-2.7,0,8.5,-2.5}
S.crown_end = {0,0,0,-2.6,0.1,0,-0.4,0.4,-2,-0.4,0.4,2,1.4,0.4,1.4,1.4,0.4,-1.4,-1.7,0.4,-1.1,-1.7,0.4,1.1,3,0.4,0,1.2,0.8,3,1.2,0.8,-3,-1.2,0.8,-3,-2.8,1.3,-0.7,-2.3,1.3,2.3,-2.3,1.3,-2.3,2.4,1.6,1.7,2.1,1.7,-1.3,3,1.8,0.4,2.5,1.8,-2.7,-2.8,1.9,0.6,-0.6,2,-2.5,-0.6,2,2.5,0,2.5,3.7,0,2.5,-3.7,3.3,3.3,0,-2.1,3.3,2.1,-2.2,3.3,-2.2,1.9,3.3,2.2,2,3.5,-2.2,-3.2,3.7,0,-1.2,4.2,-1.1,-1.3,4.4,1.2,0.9,4.4,1.5,0.5,4.4,-1.7,0,4.7,3.2,0,4.7,-3.2,3.2,4.7,0,1.7,4.8,0}
S.lighthouse_end = {0,0,0,-1.8,0.2,-0.7,0.6,0.8,-1.1,-1,0.8,0.5,-0.6,0.8,-0.6,-2.2,0.9,0.2,-1.4,1.3,1.7,1.8,1.4,0.3,-0.6,1.4,-1.8,0.7,1.7,1.7,0,1.7,0,1.5,1.8,-0.9,-2.7,1.8,-0.4,-1.3,1.8,-0.4,-0.6,2.4,1.1,1.1,2.5,0.3,0.3,2.5,-1.2,1.7,2.6,1.5,1.8,3.1,-1,2.2,3.2,0.4,-1.4,3.2,0,0.1,3.5,1.3,-0.5,4,-0.8,0.9,4.1,-0.3,2.7,4.2,-1,0.7,4.2,-2.1,-1.6,4.7,-1.6,-1.4,5,0.4,1.2,5,0.7,0,5,1.5,1.2,5.4,-0.7,0,5.5,-1.4,0.1,5.8,0.1,-0.9,6.7,-0.9,-0.9,6.7,0.9,0.9,6.7,-0.9,0.6,6.8,1.1,0,8.4,0}
S.butterfly_end = {0,0,0,0,0,-1.5,1.4,0,0.7,-1.4,0,0.7,0.7,0,1.4,-1,0.8,-1.1,1,0.8,-1.1,0,0.8,1.4,0,1.1,-1,-1.5,1.2,0.7,1.5,1.2,0.7,0,2.4,0.1,-1.4,2.4,-0.3,1.4,2.4,-0.3,-2.1,2.6,0.5,2.1,2.6,0.5,-3,3.1,0.1,3,3.1,0.1,-1.3,3.5,0.3,1.3,3.5,0.3,-0.1,3.6,-0.4,2.1,4.2,-0.1,-2.1,4.2,-0.1,1.2,4.5,-0.6,-1.2,4.5,-0.5,0,4.7,0.2,-1.3,5.1,0.3,1.3,5.2,0.2,-2.3,5.3,-0.1,2.3,5.3,0,-3.5,5.4,-0.4,3.5,5.4,-0.4,-0.9,5.9,-0.4,0.9,5.9,-0.4,-1.9,6.4,-0.6,1.9,6.4,-0.6,3.8,7.1,-0.7,-3.8,7.1,-0.5}
S.balloon_end = {0.7,0.2,0.2,-0.9,0.6,-0.3,-0.3,1,0.9,0.3,1,-0.9,0,2,0,0.6,2.2,1.1,-0.6,2.2,-1.1,-1.3,2.4,0,0.7,2.4,-1.1,1.4,2.7,0,0.9,3.3,1.5,0,3.3,-1.7,-1.3,3.3,1.1,1.8,3.7,-1,-1.8,3.7,-1,-3,3.7,0.2,2.1,4.1,0.6,-1.1,4.5,1.9,1.2,4.6,-1.9,-1.1,4.6,-1.9,-2.2,4.6,1.3,1.2,4.6,1.9,-2.2,4.9,0,0,4.9,2.6,0,4.9,-2.6,-3.8,5.1,0.1,3.8,5.1,0.1,2.2,5.3,0,-1.8,5.5,-1.1,1.5,5.8,-1.3,1.6,6,0.9,-1.6,6,0.9,0,6.2,-2.3,-0.8,6.3,-1.3,0,6.3,1.5,0.5,6.6,-0.5,-0.8,6.7,0,0,7.8,0}
S.mask_end = {0,0,0,0,0,-1.6,1.6,0.2,0,0,0.2,1.6,-1.5,0.4,0,1,0.7,-1.1,1.1,0.7,1.1,-1.1,0.7,1.1,-1.1,0.7,-1.1,0,1,-1.1,1.9,1.8,-0.3,0,2.1,0.5,-2.1,2.2,-0.4,-0.9,2.3,-0.2,1.4,3,0.2,-1.1,3.2,0.3,-0.2,3.5,-0.5,2.3,3.8,-0.6,-2.4,3.8,-0.3,0.3,3.8,0.6,1.3,4.1,0.1,-1.4,4.4,-0.7,0.7,4.5,-0.7,-0.7,4.6,0.4,-2.7,4.8,-0.2,0.5,4.9,0.4,2.5,4.9,-0.2,1.4,5.2,-0.4,-0.5,5.3,-0.6,3.6,5.3,-0.4,-3.6,5.3,-0.4,-1.9,5.7,-0.4,0,5.9,0.4,2.6,6,-0.7,0.7,6,-0.6,-2.7,6.2,-0.4,-1.3,7,-0.6,1.3,7,-0.4}
S.world_end = {0,0,0,-2.7,0,-0.6,1.2,0,2.5,-1.8,0,-2.2,3.2,0.2,0,0,0.2,-3.2,-0.7,0.2,3.1,2.1,0.9,-2.5,-2.8,1.5,1.6,2.2,1.7,2.2,-2.2,1.7,-2.2,-3.2,1.7,0,0.8,1.7,-1,2.2,1.8,0.4,-1.2,1.9,0.4,-0.1,2.4,1.9,-1.3,3,-3.1,1.6,3,-0.7,-1.3,3.2,2.9,3.4,3.6,-0.7,-1.8,3.8,0.2,0,3.8,-0.3,1.7,3.9,0.9,1.2,4.1,-1.9,0,4.3,3.5,0,4.3,-3.5,-3.4,4.6,-0.7,1.9,4.9,-0.5,1.3,5.5,3.1,1.3,5.5,-3.1,2.6,5.8,1.8,2.6,5.8,-1.9,-0.4,5.9,-0.5,-2,6.4,2,-1.4,6.4,-2.1,-2,7.1,-0.1,0.4,7.2,2.1,0.8,7.6,-0.7}
S.train_end = {3.6,0,-0.3,0.8,0,-1,-0.8,0,1,-2.7,0,-1.9,2.2,0,-0.6,-3.3,0.2,0.4,1,0.2,1.4,-0.5,0.5,-1.4,2.8,0.9,2,-2.1,1.3,0.8,-0.6,1.4,1.2,0.4,1.5,-1.2,-3.4,1.6,0.2,-2.6,1.7,-1.9,-0.5,1.7,-0.1,2.6,1.7,0.3,-1.1,1.9,-1.6,1.9,1.9,1.6,0.5,2.2,1.3,1.4,2.2,-0.8,-1.1,2.8,0.7,-2.9,2.9,0.4,-2.9,3,-1.4,2.7,3.1,1.7,-0.3,3.1,-1.1,0.3,3.2,0.2,3.4,3.2,0,1.5,3.9,0.6,-1.6,4,-1.4,-2,4,0.6,-0.2,4.6,-1.4,-0.8,4.8,1,2.6,4.8,0.1,-2.8,4.9,-1.7,-3.3,4.9,0.1,1.8,6,0.4,0.4,6,0.1,-0.7,7.2,-0.2}
S.ship_end = {-2.8,0,-1,-2.8,0,1,2.8,0.3,-1,-0.5,0.4,1,2,0.4,0.9,0.5,0.4,-1,-1.1,0.4,-0.9,-2.1,0.7,-0.5,0.2,0.8,-0.1,0.7,1,1,-1.9,1,1,-2.8,1.1,-1.9,-3,1.1,0.3,1.4,1.2,-0.3,-0.7,1.4,0.6,-0.5,1.5,-0.7,2.7,1.6,0.6,-1.8,1.9,-0.2,1.6,1.9,0.8,0.4,1.9,0.1,-2.6,2,-1,-2.6,2.3,-2.3,1.6,2.3,-1.6,3.7,2.3,1.1,2.7,2.4,-0.2,-0.7,2.5,0.1,1.1,2.6,1.9,-3.3,2.7,1.3,2.6,2.7,1,-1.8,3.3,-0.3,0.6,3.3,0.1,1.6,3.4,-1.2,-2.8,3.7,-1.6,-3.2,3.7,0.6,-0.6,3.8,-0.1,1.3,3.9,1,1.5,4.1,-0.2,-3,4.1,-0.5}
S.orrery_end = {0,0,0,-1.7,0.2,0.4,-0.8,0.2,-1.6,1.8,0.2,0,-0.4,0.4,1.6,1.2,0.7,1.2,1.2,0.7,-1.2,-1,0.9,-0.5,-1.5,1.5,1.6,1.4,1.7,-0.5,-2.4,1.9,-0.9,-0.1,2.2,-0.1,2.1,2.3,0.7,0,2.5,2.9,1.2,2.5,1.6,2.3,2.7,-0.5,-2,2.8,-2.2,-1.7,3.1,0.7,-2.5,3.2,-0.3,-1.2,3.4,-1.1,1.3,3.4,-2,1.2,3.6,0.1,0.1,3.8,1,-1.2,4.1,-2.9,-1.3,4.3,2,0.3,4.3,-0.8,1.8,4.4,2.5,-2.5,4.5,-0.3,2.4,4.6,-0.5,-0.9,4.7,0.1,-1.9,4.9,1.1,-1.2,5.2,-1.6,0,5.2,-2.9,2.3,5.5,1.3,1.1,6,-2,0.7,6.3,-0.3,2.4,6.5,0.1,-0.9,6.5,-0.4}
S.genie_end = {0,0,0,0.5,0.2,1.4,-0.5,0.2,-1.4,1.4,0.2,-0.5,-1.2,0.3,0.8,-2.2,1,-0.3,2.5,1.1,0.3,1.3,1.2,0.8,1.7,1.6,-1.2,-1.8,1.9,1.3,1.3,1.9,1.8,-1.3,1.9,-1.8,-0.4,2.1,2,0.4,2.1,-2,-1.9,2.2,-0.3,1.9,2.2,0.3,3,2.5,0.8,-0.8,2.5,-0.1,0.3,2.6,0.9,1,2.6,-0.2,-2.9,2.9,-0.5,4.1,3.4,0.7,0.7,4.4,0.1,2.4,4.4,0.9,-0.9,5.3,-0.2,1.6,5.6,0.6,3.2,6.1,0.8,1.4,6.1,-0.9,0,6.1,-0.8,0.7,6.3,1.6,0.6,6.5,0.3,2.3,7,-0.3,2,7,1,-1.5,7,-0.2,-0.2,7.6,0.8,0.1,7.6,-1,1,7.9,1.5,1.4,8.1,0.2}
M.lotus = {
{"Paint:05877B",0,-0.917,0.023,1.315,0.37,1.383},
{"Paint:2CC8BE",0,-0.953,0.023,2.153,0.224,2.153},
{"Paint:F33578",0,-0.478,-0.042,2.76,0.697,2.395},
{"Neon:FFD04A",0,-0.301,-0.042,2.957,0.563,2.542},
{"Paint:FFA2BC",0,-0.259,-0.088,1.748,0.985,1.987},
{"Paint:FFF3DC",0,-0.06,-0.068,0.732,0.445,0.814},
{"Neon:FFD04A",0,0.561,-0.111,0.677,1.044,0.662,{{"bob",0,0.993,-0.12,0,-0.812,0.023,0.097,0.62,0}}},
{"Neon:FFFFFF",0,0.455,-0.059,0.658,0.416,0.588,{{"bob",0,0.993,-0.12,0,-0.812,0.023,0.097,0.62,0}}},
}
M.lotus_grandpa = {
{"Metal:FFB52E",0,3.096,-0.336,6.665,6.192,6.451},
{"Paint:09323E",0,1.923,0,4.55,2.978,4.55},
{"Paint:832139",0,3.203,-0.313,6.232,4.627,6.032},
{"Paint:FFF3DC",0,3.614,0,2.453,5.587,4.26},
{"Paint:09323E",0.323,2.289,2.368,0.715,0.573,0.083,{{"spin",0,0,1,0,2.047,2.368,-0.028,0,0}}},
{"Paint:09323E",-0.204,2.253,2.275,0.488,0.492,0.083,{{"spin",0,0,1,0,2.047,2.275,-0.004,0,0}}},
{"Paint:09323E",-0.323,2.289,-2.368,0.715,0.573,0.083,{{"spin",0,0,-1,0,2.047,-2.368,-0.028,0,0}}},
{"Paint:09323E",0.204,2.253,-2.275,0.488,0.492,0.083,{{"spin",0,0,-1,0,2.047,-2.275,-0.004,0,0}}},
{"Paint:FF824E",0,5.125,-0.165,4.428,2.378,4.293},
{"Neon:FFD04A",0,6.009,-0.253,2.084,0.765,2.092},
{"Neon:FFD04A",0,7.19,-0.342,1.454,2.243,1.421,{{"bob",0,0.993,-0.12,0,6.522,-0.329,0.176,0.63,0}}},
{"Paint:FFF3DC",0,6.617,-0.356,1.634,1.13,1.632,{{"bob",0,0.993,-0.12,0,6.522,-0.329,0.176,0.63,0}}},
{"Neon:FFD04A",0.065,6.708,0,3.306,2.134,3.478,{{"spin",0,1,0,0,6.742,0,0.062,0,0}}},
}
M.lotus_pirate = {
{"Paint:105392",0,2.219,-0.161,5.806,4.439,5.812},
{"Paint:2CC8BE",0,2.758,0,5.369,4.973,5.369},
{"Paint:F03B47",0,1.974,0,7.31,3.497,6.098},
{"Paint:FFA2BC",0,1.649,0,7.6,1.542,5.994},
{"Paint:191735",0.012,2.347,0.233,3.439,1.638,3.881},
{"Paint:FFF3DC",0.045,2.156,1.841,2.004,0.666,0.597},
{"Metal:FFB52E",0,3.273,-0.275,6.197,4.018,5.998},
{"Paint:46FFE5",0,4.41,-0.228,2.534,2.019,2.267},
{"Neon:5FE8FF",0,5.117,-0.227,1.875,0.688,1.882},
{"Paint:FFF3DC",0,5.967,-0.343,1.738,1.726,1.726,{{"bob",0,0.993,-0.12,0,5.579,-0.296,0.16,0.63,0}}},
{"Neon:FFFFFF",-0.227,6.344,0.373,0.499,0.466,0.201,{{"bob",0,0.993,-0.12,0,5.579,-0.296,0.16,0.63,0}}},
{"Neon:5FE8FF",0.091,6.023,0,4.22,1.94,4.408,{{"spin",0,1,0,0,6.054,0,0.062,0,0}}},
}
M.lotus_castle = {
{"Paint:53217D",0,3.187,0,6.657,6.375,4.962},
{"Metal:FFB52E",0,3.803,-0.03,6.382,6.976,5.453},
{"Paint:B6A0DD",0,1.909,0,6.403,3.665,4.523},
{"Neon:FF6AD0",0,1.872,0,6.317,2.693,4.798},
{"Paint:D50F3B",-3.069,6.867,-0.935,1.462,0.833,0.143,{{"swing",0,1,0,-2.367,7.253,-0.935,0.4,0.47,0}}},
{"Metal:FFB52E",-2.806,6.892,-0.868,0.366,0.366,0.366,{{"swing",0,1,0,-2.367,7.253,-0.935,0.4,0.47,0}}},
{"Paint:D50F3B",3.069,6.867,-0.935,1.462,0.833,0.143,{{"swing",0,1,0,2.367,7.253,-0.935,0.4,0.47,0}}},
{"Metal:FFB52E",2.806,6.892,-0.868,0.366,0.366,0.366,{{"swing",0,1,0,2.367,7.253,-0.935,0.4,0.47,0}}},
{"Paint:D50F3B",0,3.573,-0.008,5.257,1.725,5.091},
{"Paint:F33578",0,3.956,0.119,3.587,2.199,3.478},
{"Paint:FFA2BC",0,4.031,0.125,1.953,2.058,1.851},
{"Gem:FF3158",0,5.72,-0.135,1.995,2.299,1.98,{{"spin",0,0.993,-0.12,0,5.934,-0.1,0.12,0,0}}},
{"Metal:FFB52E",0,6.485,-0.16,2.208,1.514,2.254,{{"spin",0,0.993,-0.12,0,5.934,-0.1,0.12,0,0}}},
{"Neon:FF6AD0",0,7.23,-0.25,2.003,1.215,2.296,{{"spin",0,0.993,-0.12,0,5.934,-0.1,0.12,0,0}}},
}
M.lotus_pharaoh = {
{"Metal:FFB52E",0,2.111,-0.129,7.178,4.221,4.461},
{"Paint:172998",0,1.961,-0.127,6.918,3.455,4.177},
{"Paint:2CC8BE",0,2.217,0,6.101,4.035,3.638},
{"Paint:E53736",0,2.737,0,6.518,2.356,2.766},
{"Paint:FFF3DC",0,3.441,-0.221,1.624,1.68,1.644},
{"Neon:FFD04A",0,5.251,-0.346,1.633,1.655,0.477,{{"bob",0,0.993,-0.12,0,5.251,-0.346,0.154,0.48,0}}},
{"Metal:FFB52E",0,5.251,-0.346,1.866,1.852,0.369,{{"bob",0,0.993,-0.12,0,5.251,-0.346,0.154,0.48,0}}},
{"Paint:FFF3DC",0,5.251,-0.346,1.18,1.221,0.635,{{"bob",0,0.993,-0.12,0,5.251,-0.346,0.154,0.48,0}}},
{"Neon:FFD04A",0,5.251,-0.346,2.286,2.62,0.437,{{"bob",0,0.993,-0.12,0,5.251,-0.346,0.154,0.48,0},{"spin",0,0.12,0.993,0,5.251,-0.346,0.036,0,0}}},
{"Metal:FFB52E",0,5.251,-0.346,2.883,2.479,0.401,{{"bob",0,0.993,-0.12,0,5.251,-0.346,0.154,0.48,0},{"spin",0,0.12,0.993,0,5.251,-0.346,0.036,0,0}}},
}
M.lotus_ice = {
{"Gem:86DEFF",0,2.338,0,6.248,4.526,6.248},
{"Paint:F4FAFF",-0.216,3.071,0.364,5.66,5.433,6.395},
{"Paint:4775ED",0,2.256,0,6.581,4.513,6.683},
{"Neon:FFFFFF",0,2.755,0.124,6.694,5.233,6.942},
{"Paint:191735",-2.661,5.244,3.293,0.924,0.39,0.664},
{"Metal:FFB52E",-2.345,5.191,2.93,1.586,1.826,2.214},
{"Paint:ABA1FF",0,3.641,-0.148,3.094,1.929,3},
{"Neon:FFFFFF",0,5.909,-0.285,2.581,2.904,0.717,{{"bob",0,0.993,-0.12,0,5.909,-0.403,0.176,0.5,0},{"spin",0,0.12,0.993,0,5.909,-0.403,0.05,0,0}}},
{"Gem:86DEFF",0,5.909,-0.403,2.935,3.365,0.575,{{"bob",0,0.993,-0.12,0,5.909,-0.403,0.176,0.5,0},{"spin",0,0.12,0.993,0,5.909,-0.403,0.05,0,0}}},
{"Paint:4775ED",0,5.918,-0.501,0.909,1.042,0.847,{{"bob",0,0.993,-0.12,0,5.909,-0.403,0.176,0.5,0},{"spin",0,0.12,0.993,0,5.909,-0.403,0.05,0,0}}},
{"Neon:FFFFFF",0.107,5.344,0,4.809,1.933,5.012,{{"spin",0,1,0,0,5.375,0,0.062,0,0}}},
}
M.lotus_dino = {
{"Paint:148442",0.176,1.259,0.088,5.643,2.519,5.907},
{"Paint:7CCB3F",-0.176,0.81,-0.259,5.643,0.724,5.211},
{"Paint:FFE1A1",0,1.453,0,3.919,2.404,3.919},
{"Paint:FFAD16",0,2.8,0,4.011,4.404,4.011},
{"Paint:832139",0,3.025,-0.109,6.41,1.419,6.364},
{"Neon:FFD04A",0,3.475,-0.107,6.817,1.358,6.768},
{"Paint:FF824E",0,3.653,-0.234,5.274,2.128,5.236},
{"Paint:7CCB3F",0.211,5.403,0.052,3.011,5.021,2.747,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Paint:148442",0.001,6.085,0.011,1.337,2.762,3.789,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Paint:FFE1A1",0.057,6.256,0.427,3.038,4.28,2.988,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Paint:191735",-0.039,6.521,1.252,1.888,1.487,1.382,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Neon:FFFFFF",-0.197,6.932,1.162,1.447,0.358,0.582,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Paint:FF824E",0.014,6.422,0.939,2.321,0.423,0.89,{{"swing",0,0,1,0,3.052,0,0.121,0.39,0}}},
{"Neon:FFD04A",0.037,5.587,0.015,4.444,1.957,4.538,{{"spin",0,1,0,0,5.619,0,0.062,0,0}}},
}
M.lotus_lava = {
{"Neon:FF6A1A",0,2.152,0,6.894,4.305,6.791},
{"Paint:38213D",0,1.708,0,5.934,3.385,5.934},
{"Neon:FFD04A",0,3.102,-0.116,5.531,1.105,5.492},
{"Paint:E62419",0,3.194,-0.213,4.127,1.903,4.098},
{"Paint:E62419",0,5.1,-0.412,1.475,3.277,1.532,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0}}},
{"Neon:FFD04A",0,4.718,-0.187,5.3,4.204,5.522,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0}}},
{"Paint:E62419",-1.697,6.26,-0.736,2.792,3.467,1.293,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,-0.466,5.097,-0.359,-0.182,0.54,0}}},
{"Neon:FFD04A",-2.034,6.289,-0.459,1.764,3.079,1.179,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,-0.466,5.097,-0.359,-0.182,0.54,0}}},
{"Neon:FF6A1A",-1.762,5.91,-0.784,2.618,2.334,0.86,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,-0.466,5.097,-0.359,-0.182,0.54,0}}},
{"Neon:FF6A1A",0.001,6.699,-0.713,1.341,1.049,0.865,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0}}},
{"Paint:E62419",1.697,6.26,-0.736,2.792,3.467,1.293,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,0.466,5.097,-0.359,0.182,0.54,0}}},
{"Neon:FFD04A",2.034,6.289,-0.459,1.764,3.079,1.179,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,0.466,5.097,-0.359,0.182,0.54,0}}},
{"Neon:FF6A1A",1.762,5.91,-0.784,2.618,2.334,0.86,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0},{"flap",0,0.12,0.993,0.466,5.097,-0.359,0.182,0.54,0}}},
{"Paint:38213D",0,6.153,0.111,1.027,0.364,0.191,{{"bob",0,0.993,-0.12,0,4.341,-0.267,0.17,0.45,0}}},
}
M.lotus_space = {
{"Paint:251663",-0.315,3.289,0.215,6.042,6.578,5.238},
{"Neon:5FE8FF",0,0.281,0,4.503,0.145,4.503},
{"Paint:BD69FF",0,1.74,0,4.154,2.958,4.154},
{"Metal:FFB52E",-0.641,3.689,-0.894,6.208,6.827,0.749},
{"Neon:FFFFFF",-2.628,4.402,-0.894,1.157,2.854,0.939},
{"Neon:FFFFFF",1.991,4.866,-0.894,0.877,1.632,0.261,{{"swing",0,0,1,2.283,5.646,-0.894,0.23,0.39,0}}},
{"Neon:FF6AD0",0,2.036,0.195,5.788,1.161,5.602},
{"Paint:7338EC",0,2.104,0.343,3.838,2.075,3.721},
{"Neon:FF6AD0",0,4.227,0.092,2.023,2.029,2.043,{{"bob",0,0.993,-0.12,0,4.227,0.092,0.196,0.44,0}}},
{"Neon:FFFFFF",0,4.227,0.092,3.554,1.553,3.852,{{"bob",0,0.993,-0.12,0,4.227,0.092,0.196,0.44,0}}},
{"Neon:5FE8FF",0,4.227,0.092,3.037,1.405,3.291,{{"bob",0,0.993,-0.12,0,4.227,0.092,0.196,0.44,0}}},
{"Metal:FFB52E",0.714,4.604,-1.225,0.619,0.833,0.787,{{"bob",0,0.993,-0.12,0,4.227,0.092,0.196,0.44,0},{"spin",-0.388,0.92,0.049,0,4.227,0.092,0.102,0,0}}},
{"Neon:FFFFFF",-0.709,3.858,1.414,0.491,0.48,0.492,{{"bob",0,0.993,-0.12,0,4.227,0.092,0.196,0.44,0},{"spin",-0.388,0.92,0.049,0,4.227,0.092,0.102,0,0}}},
{"Neon:5FE8FF",-0.014,4.896,0.028,5.022,2.022,5.05,{{"spin",0,1,0,0,4.958,0,0.062,0,0}}},
}
M.hourglass = {
{"Glass:D8F2FF",0,0,0,1.714,2.49,1.714},
{"Gem:FF9A1E",0,-0.265,0,1.571,1.959,1.571},
{"Neon:FFD04A",0,0.09,0,1.5,1.303,1.5},
{"Metal:FFB52E",0,0,0,2.177,2.894,2.102},
{"Neon:FFD04A",0.021,-0.057,0.042,0.964,1.209,0.921,{{"spin",0,1,0,0,0,0,0.21,0,0}}},
{"Paint:231C52",0,0,0,2.041,3,2.041},
{"Neon:5FE8FF",0,0,0,2.194,2.836,2.152},
}
M.hourglass_grandpa = {
{"Glass:D8F2FF",0,3.927,0,3.279,4.763,3.279},
{"Metal:FFB52E",0,4.13,0,7.3,8.241,3.74},
{"Neon:FFD04A",0,4.1,0,6.402,2.493,2.869},
{"Neon:FFD04A",0.105,3.818,-0.207,2.275,2.312,2.181,{{"spin",0,1,0,0,3.927,0,0.21,0,0}}},
{"Paint:FFF3DC",0,3.927,0,6.969,6.969,3.843},
{"Paint:AD2630",0,4.525,0,6.623,6.934,3.631},
{"Paint:681D37",0,3.927,0.183,7.078,7.078,0.845},
{"Metal:FFB52E",-2.85,3.927,0.39,1.9,1.9,0.293,{{"spin",0,0,1,-2.85,3.927,0.39,-0.1,0,0}}},
{"Metal:FFB52E",2.85,3.927,0.39,1.9,1.9,0.293,{{"spin",0,0,1,2.85,3.927,0.39,0.1,0,0}}},
{"Metal:FFB52E",0,7.714,0,0.137,0.683,0.137,{{"swing",0,0,1,0,7.402,0,0.45,2.4,0}}},
{"Paint:681D37",0,8.105,0,0.644,0.293,0.332,{{"swing",0,0,1,0,7.402,0,0.45,2.4,0}}},
}
M.hourglass_pirate = {
{"Glass:D8F2FF",0,3.671,0,3.445,5.003,3.445},
{"Paint:2CC8BE",0,2.541,0,6.09,5.131,6.09},
{"Neon:63FFCA",0,2.97,0,4.57,4.382,4.57},
{"Metal:FFB52E",0,4.548,0,5.454,7.653,4.478},
{"Neon:63FFCA",0.11,3.556,-0.217,2.39,2.429,2.291,{{"spin",0,1,0,0,3.671,0,0.21,0,0}}},
{"Paint:FFF3DC",0,4.707,0,5.982,6.688,3.876},
{"Paint:681D37",0,3.64,0,4.347,6.049,4.347},
{"Paint:E2355A",0,3.315,-0.603,6.713,6.11,2.165},
{"Paint:E2355A",-2.393,2.632,0.454,2.159,4.899,1.552,{{"swing",0,0,1,-1.743,0.697,0.574,0.055,0.42,-1}}},
{"Paint:FFF3DC",-2.647,3.252,0.733,1.128,3.543,0.506,{{"swing",0,0,1,-1.743,0.697,0.574,0.055,0.42,-1}}},
{"Paint:E2355A",2.393,2.632,0.454,2.159,4.899,1.552,{{"swing",0,0,1,1.743,0.697,0.574,0.055,0.42,1}}},
{"Paint:FFF3DC",2.647,3.252,0.733,1.128,3.543,0.506,{{"swing",0,0,1,1.743,0.697,0.574,0.055,0.42,1}}},
{"Paint:171533",0,7.032,0,5.565,2.631,4.011},
{"Paint:08547C",0,0.369,0,6.089,0.738,6.152},
}
M.hourglass_castle = {
{"Glass:D8F2FF",0,2.616,0,2.799,4.065,2.799},
{"Paint:EE2866",0,3.321,0,5.218,6.26,4.369},
{"Neon:FF6AD0",0,3.693,0,5.292,3.988,2.449},
{"Metal:FFB52E",0,4.092,0,5.537,7.71,4.536},
{"Neon:FF6AD0",0.09,2.523,-0.177,1.942,1.973,1.861,{{"spin",0,1,0,0,2.616,0,0.21,0,0}}},
{"Paint:FFF3DC",0,3.049,0,5.489,6.097,3.765},
{"Paint:231C52",0,3.907,0,5.553,7.813,4.232},
{"Metal:FFB52E",0,7.98,0,0.081,0.766,0.093,{{"swing",0,1,0,0,7.663,0,0.43,0.6,0}}},
{"Paint:EE2866",0.795,8.033,0,1.631,0.733,0.123,{{"swing",0,1,0,0,7.663,0,0.43,0.6,0}}},
{"Paint:008A78",0,0.823,0,1.864,0.687,4.15},
}
M.hourglass_pharaoh = {
{"Glass:D8F2FF",0,3.14,0,2.836,4.119,2.836},
{"Metal:FFB52E",0,3.648,0,7.45,7.296,4.136},
{"Neon:FFD04A",0,4.305,0,2.482,4.187,3.241},
{"Paint:008A78",0,4.31,0,4.428,4.068,2.792},
{"Neon:FFD04A",0.091,3.046,-0.179,1.968,1.999,1.886,{{"spin",0,1,0,0,3.14,0,0.21,0,0}}},
{"Paint:FFF3DC",0,3.14,0,2.597,3.381,1.594},
{"Paint:1F3FB8",0,2.946,0,6.871,5.351,3.697},
{"Neon:63FFCA",0,3.14,0,4.153,4.692,3.695},
{"Paint:2CC8BE",0,3.886,0,6.961,4.297,2.984},
{"Metal:FFB52E",0,6.516,0,2.384,2.384,0.304,{{"spin",0,0,1,0,6.516,0,0.065,0,0}}},
{"Neon:FFD04A",0,6.516,0,1.504,1.519,0.827,{{"spin",0,0,1,0,6.516,0,0.065,0,0}}},
}
M.hourglass_ice = {
{"Glass:D8F2FF",0,3.206,0,3.043,4.419,3.043},
{"Paint:F4FAFF",0.22,3.395,-0.077,4.688,5.665,4.403},
{"Neon:5FE8FF",0,3.011,0,6.02,5.423,3.638},
{"Paint:2356B7",0.288,3.24,-0.161,4.624,5.72,4.307},
{"Neon:5FE8FF",0.097,3.104,-0.192,2.111,2.145,2.023,{{"spin",0,1,0,0,3.206,0,0.21,0,0}}},
{"Paint:FFF3DC",0,3.206,0,2.786,3.627,1.71},
{"Gem:86DEFF",0,2.739,0,6.07,5.478,5.542},
{"Paint:171533",0,6.722,0.121,2.619,2.071,1.829,{{"swing",0,0,1,0,5.813,0,0.13,0.56,0}}},
{"Paint:FFF3DC",0,6.666,0.393,1.434,1.664,1.333,{{"swing",0,0,1,0,5.813,0,0.13,0.56,0}}},
{"Metal:FFB52E",0,6.369,0.627,1.275,1.126,1.254,{{"swing",0,0,1,0,5.813,0,0.13,0.56,0}}},
{"Paint:E2355A",0,7.771,0,1.6,0.786,1.56,{{"swing",0,0,1,0,5.813,0,0.13,0.56,0}}},
{"Paint:F4FAFF",0,8.188,0,0.424,0.424,0.424,{{"swing",0,0,1,0,5.813,0,0.13,0.56,0}}},
{"Neon:5FE8FF",0,3.604,0.025,5.68,4.874,5.638,{{"spin",0,1,0,0,3.206,0,0.065,0,0}}},
}
M.hourglass_dino = {
{"Glass:D8F2FF",0,3.291,0,3.055,4.436,3.055},
{"Gem:FF9A1E",0,2.818,0,2.8,3.491,2.8},
{"Neon:FFD04A",0,2.679,0,4.271,3.867,4.271},
{"Paint:83402C",0,2.991,0,5.539,5.982,5.345},
{"Neon:FFD04A",0.098,3.189,-0.193,2.119,2.153,2.031,{{"spin",0,1,0,0,3.291,0,0.21,0,0}}},
{"Paint:FFF3DC",0,3.449,0,4.233,6.624,4.89},
{"Paint:008A78",0,3.599,0,6.976,5.998,4.073},
{"Paint:96DE30",0,3.606,0,6.552,5.983,3.647},
{"Paint:96DE30",-0.009,6.855,0.206,2.672,2.119,2.644,{{"swing",0,1,0,0,6.091,0,0.39,0.32,0}}},
{"Paint:171533",-0.007,7.158,0.831,1.701,0.678,0.368,{{"swing",0,1,0,0,6.091,0,0.39,0.32,0}}},
{"Paint:FFF3DC",-0.01,6.699,1.115,1.479,1.315,0.412,{{"swing",0,1,0,0,6.091,0,0.39,0.32,0}}},
{"Paint:008A78",0,6.764,1.07,2.265,0.215,0.977,{{"swing",0,1,0,0,6.091,0,0.39,0.32,0}}},
{"Gem:FF9A1E",0,7.136,-0.639,0.491,2.528,1.845,{{"swing",0,1,0,0,6.091,0,0.39,0.32,0}}},
}
M.hourglass_lava = {
{"Glass:D8F2FF",0,3.107,0,2.762,4.011,2.762},
{"Paint:A22823",0,3.684,0,6.387,5.948,3.706},
{"Neon:FFD04A",0,4.485,0,2.868,4.565,4.237},
{"Paint:30223C",0,3.152,-0.02,5.674,6.487,5.463},
{"Neon:FFD04A",0.088,3.015,-0.174,1.916,1.947,1.837,{{"spin",0,1,0,0,3.107,0,0.21,0,0}}},
{"Paint:FFF3DC",0,4.168,-0.017,5.807,7.186,3.976},
{"Neon:FF6A1A",0,2.003,0,6.63,4.006,5.11},
{"Neon:FF6A1A",0.221,7.078,-0.044,2.9,1.858,2.906,{{"spin",0,1,0,0,3.107,0,0.14,0,0}}},
{"Neon:FFD04A",-0.14,7.218,-0.181,2.739,2.136,2.937,{{"spin",0,1,0,0,3.107,0,0.14,0,0}}},
}
M.hourglass_space = {
{"Glass:D8F2FF",0,2.852,0,2.634,3.357,2.158},
{"Paint:512699",0,2.852,0,5.098,5.098,2.21},
{"Neon:FF6AD0",0,2.528,0,5.448,4.761,6},
{"Neon:5FE8FF",0,2.667,0,4.54,4.91,2.919},
{"Neon:FF6AD0",0.181,2.822,-0.136,1.495,1.679,1.435,{{"spin",0.228,0.974,0,0,2.852,0,0.21,0,0}}},
{"Paint:FFF3DC",0,2.852,0,2.427,2.924,1.213},
{"Paint:231C52",0,2.474,0,3.366,4.947,3.366},
{"Metal:FFB52E",0,2.852,0,6.135,4.558,6.757},
{"Neon:FFD04A",0,2.852,0,5.395,5.395,0.209},
{"Metal:FFB52E",2.6,3.727,2.037,0.966,0.968,0.971,{{"spin",-0.471,0.85,0.235,0,2.852,0,0.058,0,0}}},
{"Neon:5FE8FF",1.427,3.727,-0.495,3.471,1.186,6.242,{{"spin",-0.471,0.85,0.235,0,2.852,0,0.058,0,0}}},
{"Neon:FF6AD0",-2.622,1.054,1.253,0.662,0.668,0.667,{{"spin",-0.471,0.85,0.235,0,2.852,0,0.058,0,0}}},
}
M.crown = {
{"Metal:FFB52E",0,-0.012,0,2.982,1.543,2.982},
{"Paint:771734",0,-0.546,0,2.4,0.254,2.4},
{"Gem:FF3158",0,-0.2,0,2.787,0.925,2.787},
{"Neon:5FE8FF",0,-0.309,0,2.695,0.707,2.695},
{"Neon:FFD04A",0,0.268,0.13,2.692,0.754,2.565,{{"spin",0,1,0,0,0.268,0,0.055,1,0}}},
}
M.crown_grandpa = {
{"Paint:612437",0,2.203,0.159,7.027,4.406,7.345},
{"Metal:FFB52E",0,3.019,0.121,7.179,5.421,7.42},
{"Paint:074550",0,2.755,0,6.882,5.35,6.882},
{"Metal:B35A21",0,2.871,0.37,6.029,3.665,6.77},
{"Paint:FFF3DC",0,3.341,0.22,6.583,3.314,7.022},
{"Neon:FFD04A",0,2.346,0.358,6.588,2.017,7.305},
{"Metal:FFB52E",-1.92,2.635,2.705,1.721,1.721,0.24,{{"spin",0,0,1,-1.92,2.635,2.705,-0.12,1,0}}},
{"Metal:B35A21",-1.92,2.635,2.705,0.559,0.559,0.359,{{"spin",0,0,1,-1.92,2.635,2.705,-0.12,1,0}}},
{"Metal:FFB52E",1.92,2.635,2.705,1.721,1.721,0.24,{{"spin",0,0,1,1.92,2.635,2.705,0.12,1,0}}},
{"Metal:B35A21",1.92,2.635,2.705,0.559,0.559,0.359,{{"spin",0,0,1,1.92,2.635,2.705,0.12,1,0}}},
{"Paint:074550",0.329,3.331,3.692,1.179,0.871,0.174,{{"spin",0,0.1,0.995,0,3.107,3.714,-0.075,1,0}}},
{"Paint:074550",-0.198,3.255,3.84,0.817,0.624,0.149,{{"spin",0,0.1,0.995,0,3.12,3.853,-0.006,1,0}}},
{"Metal:B35A21",0,6.089,0,0.479,0.978,0.479,{{"spin",0,1,0,0,5.709,0,0.13,1,0}}},
{"Metal:FFB52E",0,6.628,0,2.152,1.21,0.273,{{"spin",0,1,0,0,5.709,0,0.13,1,0}}},
}
M.crown_pirate = {
{"Paint:086482",0,1.43,0,6.148,2.86,6.148},
{"Paint:2CC8BE",0,0.732,0,6.265,1.269,6.288},
{"Paint:171332",0,2.193,0.569,5.089,2.918,6.228},
{"Paint:F52345",0,2.713,0.563,5.192,3.309,6.317},
{"Metal:FFB52E",0,2.382,0.416,5.592,3.341,6.713},
{"Neon:68FFCF",0,2.141,0.417,5.51,1.994,6.627},
{"Paint:8823B0",-2.341,3.11,0.032,2.585,4.602,1.47,{{"swing",0.286,0,0.958,-1.862,1.793,0,0.085,0.39,-1}}},
{"Paint:FF6A9E",-2.669,3.83,0.607,1.301,2.889,0.601,{{"swing",0.286,0,0.958,-1.862,1.793,0,0.085,0.39,-1}}},
{"Metal:FFB52E",-2.303,2.357,0.132,1.111,1.025,1.413,{{"swing",0.286,0,0.958,-1.862,1.793,0,0.085,0.39,-1}}},
{"Paint:8823B0",2.341,3.11,0.032,2.585,4.602,1.47,{{"swing",-0.286,0,0.958,1.862,1.793,0,0.085,0.39,1}}},
{"Paint:FF6A9E",2.669,3.83,0.607,1.301,2.889,0.601,{{"swing",-0.286,0,0.958,1.862,1.793,0,0.085,0.39,1}}},
{"Metal:FFB52E",2.303,2.357,0.132,1.111,1.025,1.413,{{"swing",-0.286,0,0.958,1.862,1.793,0,0.085,0.39,1}}},
{"Paint:FFF3DC",0.04,2.773,2.383,2.411,2.622,2.304},
{"Neon:68FFCF",0,4.594,0.096,3.954,1.544,3.86,{{"spin",0,1,0,0,4.594,0,0.055,1,0}}},
}
M.crown_castle = {
{"Paint:A20E47",0,3.096,0.296,6.709,6.192,7.3},
{"Metal:FFB52E",0,3.426,0.171,6.732,5.967,7.074},
{"Paint:FFF3DC",0,2.791,0.269,6.371,3.74,6.91},
{"Paint:771734",0,2.668,0,6.378,3.201,6.378},
{"Paint:F52345",0,2.5,0,5.6,3.608,5.515},
{"Paint:FF8DAA",0,2.841,0.381,5.751,2.3,6.512},
{"Neon:FF6AD0",0,3.541,0,6.502,1.477,6.502},
{"Neon:FF6AD0",0,3.275,4.022,1.556,1.484,0.425,{{"bob",0,1,0,0,3.402,4.022,0.094,0.7,0}}},
{"Paint:F52345",0,5.396,0,2.297,1.495,2.193,{{"spin",0,1,0,0,4.661,0,0.085,1,0}}},
{"Paint:FF8DAA",-0.023,5.543,0.038,1.549,1.774,1.53,{{"spin",0,1,0,0,4.661,0,0.085,1,0}}},
{"Neon:FF6AD0",0,6.183,0,0.916,1.203,0.871,{{"spin",0,1,0,0,4.661,0,0.085,1,0}}},
}
M.crown_pharaoh = {
{"Paint:102375",0,2.038,0.335,5.972,4.076,6.642},
{"Metal:FFB52E",0,2.887,0.121,6.585,5.505,7.259},
{"Paint:1F3FB8",0,2.554,0,6.403,3.877,5.9},
{"Paint:2CC8BE",0,2.677,0.471,5.119,2.388,6.578},
{"Paint:FFF3DC",0,2.552,0.277,6.066,3.03,6.62},
{"Paint:F52345",0,4.369,0,5.714,0.949,6.598},
{"Metal:FFB52E",0,5.266,3.511,2.023,2.023,0.3,{{"bob",0,1,0,0,5.266,3.511,0.165,0.53,0}}},
{"Paint:F52345",0,5.266,3.511,1.745,1.763,0.752,{{"bob",0,1,0,0,5.266,3.511,0.165,0.53,0}}},
{"Neon:FFD04A",0,5.266,3.936,1.363,1.363,0.264,{{"bob",0,1,0,0,5.266,3.511,0.165,0.53,0}}},
{"Metal:FFB52E",0,5.266,3.511,2.899,2.899,0.253,{{"bob",0,1,0,0,5.266,3.511,0.165,0.53,0},{"spin",0,0,1,0,5.266,3.511,0.048,1,0}}},
{"Neon:FFD04A",-0.004,3.797,3.623,0.499,0.181,0.116},
}
M.crown_ice = {
{"Gem:86DEFF",0,2.464,-0.186,6.059,4.928,6.352},
{"Paint:2947AB",0,1.372,0,4.91,1.331,4.961},
{"Neon:5FE8FF",0,0.788,0,4.918,0.228,4.918},
{"Metal:DCE4F2",0,1.938,0,5.109,0.266,5.109},
{"Gem:3E8BFF",0,3.125,-0.036,6.114,2.728,5.834},
{"Paint:F4FAFF",0,3.716,0,7.6,4.279,5.802},
{"Neon:68FFCF",0,2.497,0,5.733,0.706,5.881},
{"Paint:086482",0,4.172,2.777,2.485,2.747,1.046,{{"spin",0,0,1,0,4.172,2.867,0.046,1,0}}},
{"Paint:F4FAFF",0,4.172,3.135,2.741,3.165,0.785,{{"spin",0,0,1,0,4.172,2.867,0.046,1,0}}},
{"Neon:68FFCF",0,4.172,2.963,0.923,1.065,0.826,{{"spin",0,0,1,0,4.172,2.867,0.046,1,0}}},
{"Paint:F4FAFF",0,5.24,0.079,5.328,1.37,5.25,{{"spin",0,1,0,0,5.24,0,0.055,1,0}}},
}
M.crown_dino = {
{"Paint:7A3E1C",0,0.581,0,5.769,1.162,5.917},
{"Paint:087649",0,1.475,0.178,7.299,1.769,7.117},
{"Paint:91DD30",0,1.273,-0.178,7.299,1.366,7.117},
{"Metal:FFB52E",0,1.652,0,5.914,1.557,6.218},
{"Paint:FFF3DC",0,3.344,-0.077,6.246,2.716,6.373},
{"Neon:FFD04A",0,1.628,0,6.204,0.824,6.523},
{"Paint:13C587",0,3.22,0.311,4.132,5.01,4.105,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
{"Paint:91DD30",0.121,3.968,0.482,5.742,5.842,4.166,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
{"Paint:087649",0,4.483,0.499,5.048,4.723,4.193,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
{"Paint:FFF3DC",-0.121,4.541,0.62,5.742,5.603,3.644,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
{"Paint:171332",0,3.734,1.712,2.904,2.029,1.321,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
{"Neon:FFD04A",0,5.02,1.614,0.505,0.791,0.28,{{"bob",0,1,0,0,4.084,0.054,0.196,0.43,0}}},
}
M.crown_lava = {
{"Neon:FF6A1A",0,1.912,0.419,7.585,3.824,6.449},
{"Paint:301D3D",0,3.132,0,7.313,6.287,6.559},
{"Paint:BD2031",0,2.753,0,6.255,2.601,6.615},
{"Neon:FFD04A",0,1.96,0.516,5.35,1.766,6.383},
{"Metal:FFB52E",0,2.412,3.282,0.88,2.03,0.419},
{"Neon:FF6A1A",0.094,2.823,0.046,2.881,2.494,3.02,{{"bob",0,1,0,0,1.797,0,0.24,0.63,0}}},
{"Neon:FFD04A",-0.066,3.819,-0.172,2.924,4.625,2.598,{{"bob",0,1,0,0,1.797,0,0.24,0.63,0}}},
{"Neon:FFD04A",0,5.455,0.048,4.827,1.44,4.779,{{"spin",0,1,0,0,5.455,0,0.055,1,0}}},
}
M.crown_space = {
{"Paint:231C52",0,2.972,-0.311,6.692,5.943,6.772},
{"Neon:A66BFF",0,0.239,0,5.682,0.179,5.682},
{"Neon:5FE8FF",0,2.345,0.052,5.905,3.451,5.988},
{"Paint:501D96",0,1.914,0,5.557,1.067,5.557},
{"Metal:FFB52E",0,3.764,-0.167,6.843,4.899,7.12},
{"Neon:FF6AD0",0,2.995,-0.214,6.193,2.938,6.311},
{"Neon:FFD04A",0,3.007,3.377,2.893,2.784,0.406},
{"Neon:5FE8FF",0,3.952,3.651,1.167,1.109,0.303,{{"swing",0,0,1,0,3.894,3.651,0.18,0.45,0}}},
{"Paint:501D96",0,6.035,0.408,3.193,3.203,3.195,{{"bob",0,1,0,0,6.035,0.408,0.212,0.41,0}}},
{"Neon:A66BFF",0,6.011,0.408,5.504,2.824,5.739,{{"bob",0,1,0,0,6.035,0.408,0.212,0.41,0}}},
{"Neon:5FE8FF",0,6.035,0.408,4.794,2.251,4.999,{{"bob",0,1,0,0,6.035,0.408,0.212,0.41,0}}},
{"Neon:FFD04A",-0.162,6.012,0.436,5.482,2.362,0.936,{{"bob",0,1,0,0,6.035,0.408,0.212,0.41,0},{"spin",-0.352,0.913,0.204,0,6.035,0.408,0.114,1,0}}},
{"Neon:5FE8FF",0,6.161,0.104,7.031,1.535,6.927,{{"spin",0,1,0,0,6.161,0,0.055,1,0}}},
}
M.butterfly = {
{"Metal:FFB52E",0,-0.046,0.073,0.952,1.614,0.405},
{"Paint:171431",0.001,-0.129,0.083,0.407,1.152,0.391},
{"Neon:5FE8FF",0,0.287,0.074,1.056,0.948,0.515},
{"Metal:FFB52E",-0.81,-0.002,-0.091,1.381,2.004,0.468,{{"flap",0,0.996,-0.09,-0.127,-0.054,0.074,-0.42,0.69,0}}},
{"Paint:171431",-0.813,0.016,-0.084,1.229,1.845,0.459,{{"flap",0,0.996,-0.09,-0.127,-0.054,0.074,-0.42,0.69,0}}},
{"Neon:5FE8FF",-0.7,-0.048,-0.052,0.842,1.572,0.394,{{"flap",0,0.996,-0.09,-0.127,-0.054,0.074,-0.42,0.69,0}}},
{"Metal:FFB52E",0.81,-0.002,-0.091,1.381,2.004,0.468,{{"flap",0,0.996,-0.09,0.127,-0.054,0.074,0.42,0.69,0}}},
{"Paint:171431",0.813,0.016,-0.084,1.229,1.845,0.459,{{"flap",0,0.996,-0.09,0.127,-0.054,0.074,0.42,0.69,0}}},
{"Neon:5FE8FF",0.7,-0.048,-0.052,0.842,1.572,0.394,{{"flap",0,0.996,-0.09,0.127,-0.054,0.074,0.42,0.69,0}}},
}
M.butterfly_grandpa = {
{"Metal:FFB52E",0,3.426,-0.066,4.887,6.851,3.728},
{"Paint:171431",0,3.732,0.244,4.23,6.728,3.45},
{"Neon:FFD04A",0,3.944,0.146,3.202,5.806,1.238},
{"Metal:FFB52E",-2.029,5.177,-0.282,3.535,4.523,1.358,{{"flap",0,0.982,-0.189,-0.301,4.933,0.146,-0.42,0.48,0}}},
{"Paint:171431",-2.02,5.18,-0.274,3.068,4.106,1.341,{{"flap",0,0.982,-0.189,-0.301,4.933,0.146,-0.42,0.48,0}}},
{"Neon:FFD04A",-1.958,5.278,-0.236,2.537,3.581,1.232,{{"flap",0,0.982,-0.189,-0.301,4.933,0.146,-0.42,0.48,0}}},
{"Metal:FFB52E",2.029,5.177,-0.282,3.535,4.523,1.358,{{"flap",0,0.982,-0.189,0.301,4.933,0.146,0.42,0.48,0}}},
{"Paint:171431",2.02,5.18,-0.274,3.068,4.106,1.341,{{"flap",0,0.982,-0.189,0.301,4.933,0.146,0.42,0.48,0}}},
{"Neon:FFD04A",1.958,5.278,-0.236,2.537,3.581,1.232,{{"flap",0,0.982,-0.189,0.301,4.933,0.146,0.42,0.48,0}}},
{"Paint:682139",0,3.441,0.139,4.96,6.444,3.751},
{"Paint:FFF3DC",0,1.304,1.614,1.572,1.572,0.529},
}
M.butterfly_pirate = {
{"Metal:FFB52E",0,4.091,0,5.094,6.068,3},
{"Paint:171431",0,4.228,0.366,4.468,6.19,3.416},
{"Neon:5FE8FF",0,4.818,0,4.846,4.606,2.944},
{"Paint:FFF3DC",-2.026,5.542,-0.359,3.542,4.28,1.37,{{"flap",0,0.982,-0.189,-0.293,5.259,0.142,-0.42,0.69,0}}},
{"Paint:171431",-2.008,6.471,-0.394,3,2.072,1.209,{{"flap",0,0.982,-0.189,-0.293,5.259,0.142,-0.42,0.69,0}}},
{"Paint:DE1836",-1.615,4.284,-0.081,2.695,2.272,0.852,{{"flap",0,0.982,-0.189,-0.293,5.259,0.142,-0.42,0.69,0}}},
{"Paint:FFF3DC",2.026,5.542,-0.359,3.542,4.28,1.37,{{"flap",0,0.982,-0.189,0.293,5.259,0.142,0.42,0.69,0}}},
{"Paint:171431",2.008,6.471,-0.394,3,2.072,1.209,{{"flap",0,0.982,-0.189,0.293,5.259,0.142,0.42,0.69,0}}},
{"Paint:DE1836",1.615,4.284,-0.081,2.695,2.272,0.852,{{"flap",0,0.982,-0.189,0.293,5.259,0.142,0.42,0.69,0}}},
{"Paint:DE1836",0,4.144,0,4.993,4.988,2.94},
{"Paint:105476",0,0.147,0,5.286,0.294,5.286},
{"Paint:2CC8BE",0,0.954,0,5.89,1.799,5.148},
{"Paint:682139",0,1.24,0,4.602,1.912,2.71},
{"Paint:FFF3DC",0,1.534,0.028,4.356,1.912,3.959},
}
M.butterfly_castle = {
{"Metal:FFB52E",0,3.613,0,3.582,6.651,3.766},
{"Paint:171431",0,3.157,0,3.521,6.314,3.703},
{"Neon:FF6AD0",0,3.71,0,3.795,6.449,3.609},
{"Metal:FFB52E",-1.472,5.617,-0.407,2.509,5.347,1.45,{{"flap",0,0.982,-0.189,-0.263,5.259,0.128,-0.42,0.54,0}}},
{"Paint:171431",-1.466,5.643,-0.4,2.267,4.861,1.409,{{"flap",0,0.982,-0.189,-0.263,5.259,0.128,-0.42,0.54,0}}},
{"Paint:DE1836",-1.68,5.594,-0.391,1.454,3.449,1.143,{{"flap",0,0.982,-0.189,-0.263,5.259,0.128,-0.42,0.54,0}}},
{"Neon:FF6AD0",-1.427,5.638,-0.408,1.688,4.472,1.533,{{"flap",0,0.982,-0.189,-0.263,5.259,0.128,-0.42,0.54,0}}},
{"Metal:FFB52E",1.472,5.617,-0.407,2.509,5.347,1.45,{{"flap",0,0.982,-0.189,0.263,5.259,0.128,0.42,0.54,0}}},
{"Paint:171431",1.466,5.643,-0.4,2.267,4.861,1.409,{{"flap",0,0.982,-0.189,0.263,5.259,0.128,0.42,0.54,0}}},
{"Paint:DE1836",1.68,5.594,-0.391,1.454,3.449,1.143,{{"flap",0,0.982,-0.189,0.263,5.259,0.128,0.42,0.54,0}}},
{"Neon:FF6AD0",1.427,5.638,-0.408,1.688,4.472,1.533,{{"flap",0,0.982,-0.189,0.263,5.259,0.128,0.42,0.54,0}}},
{"Paint:682139",0,1.022,0,3.4,1.217,3.575},
{"Paint:FFF3DC",0,1.469,0.164,3.161,0.761,0.84},
{"Paint:DE1836",0,2.246,0.184,3.309,1.211,1.031},
}
M.butterfly_pharaoh = {
{"Metal:FFB52E",0,3.085,0,4.29,6.17,4.29},
{"Paint:171431",0,3.814,0.093,0.846,2.196,0.809},
{"Neon:5FE8FF",0,3.333,0,3,4.927,3},
{"Metal:FFB52E",-1.999,4.241,-0.257,3.583,3.999,1.057,{{"flap",0,0.995,-0.1,-0.242,3.958,0.118,-0.32,0.69,0}}},
{"Paint:1F3FB8",-2.014,4.152,-0.261,3.356,3.525,1.059,{{"flap",0,0.995,-0.1,-0.242,3.958,0.118,-0.32,0.69,0}}},
{"Paint:2CC8BE",-1.986,3.926,-0.15,2.711,2.712,1.04,{{"flap",0,0.995,-0.1,-0.242,3.958,0.118,-0.32,0.69,0}}},
{"Neon:5FE8FF",-1.863,4.086,-0.215,2.06,3.094,1.083,{{"flap",0,0.995,-0.1,-0.242,3.958,0.118,-0.32,0.69,0}}},
{"Metal:FFB52E",1.999,4.241,-0.257,3.583,3.999,1.057,{{"flap",0,0.995,-0.1,0.242,3.958,0.118,0.32,0.69,0}}},
{"Paint:1F3FB8",2.014,4.152,-0.261,3.356,3.525,1.059,{{"flap",0,0.995,-0.1,0.242,3.958,0.118,0.32,0.69,0}}},
{"Paint:2CC8BE",1.986,3.926,-0.15,2.711,2.712,1.04,{{"flap",0,0.995,-0.1,0.242,3.958,0.118,0.32,0.69,0}}},
{"Neon:5FE8FF",1.863,4.086,-0.215,2.06,3.094,1.083,{{"flap",0,0.995,-0.1,0.242,3.958,0.118,0.32,0.69,0}}},
{"Neon:FFD04A",0,5.613,-0.049,0.923,0.949,0.403},
{"Paint:1F3FB8",0,3.121,0,4.231,5.803,4.231},
{"Paint:2CC8BE",0,2.202,0,1.096,0.685,1.096},
}
M.butterfly_ice = {
{"Metal:DCE4F2",0,5.163,0.093,2.217,3.639,1.189},
{"Paint:171431",0,4.974,0.085,1.011,2.645,1.094},
{"Neon:5FE8FF",0,3.665,-0.067,4.746,7.024,4.679},
{"Paint:1F3FB8",-1.937,5.427,-0.656,3.395,5.615,1.873,{{"flap",0,0.982,-0.189,-0.29,5.136,0.14,-0.42,0.41,0}}},
{"Gem:86DEFF",-1.905,5.45,-0.466,2.975,4.77,1.839,{{"flap",0,0.982,-0.189,-0.29,5.136,0.14,-0.42,0.41,0}}},
{"Neon:5FE8FF",-1.9,5.452,-0.643,3.188,4.887,1.908,{{"flap",0,0.982,-0.189,-0.29,5.136,0.14,-0.42,0.41,0}}},
{"Paint:F4FAFF",-1.83,5.605,-0.526,1.715,3.693,1.608,{{"flap",0,0.982,-0.189,-0.29,5.136,0.14,-0.42,0.41,0}}},
{"Paint:1F3FB8",1.937,5.427,-0.656,3.395,5.615,1.873,{{"flap",0,0.982,-0.189,0.29,5.136,0.14,0.42,0.41,0}}},
{"Gem:86DEFF",1.905,5.45,-0.466,2.975,4.77,1.839,{{"flap",0,0.982,-0.189,0.29,5.136,0.14,0.42,0.41,0}}},
{"Neon:5FE8FF",1.9,5.452,-0.643,3.188,4.887,1.908,{{"flap",0,0.982,-0.189,0.29,5.136,0.14,0.42,0.41,0}}},
{"Paint:F4FAFF",1.83,5.605,-0.526,1.715,3.693,1.608,{{"flap",0,0.982,-0.189,0.29,5.136,0.14,0.42,0.41,0}}},
{"Gem:86DEFF",0,3.573,-0.014,4.876,6.806,4.862},
{"Paint:1F3FB8",0,1.395,0.071,4.622,2.79,4.552},
{"Paint:F4FAFF",0,1.819,0.064,4.207,1.699,4.144},
}
M.butterfly_dino = {
{"Paint:A5ED36",0.055,3.431,-0.014,4.749,6.429,4.792},
{"Paint:171431",0,4.687,0.083,0.986,2.579,1.066},
{"Neon:FFD04A",0,3.973,0.165,2.341,5.338,2.049},
{"Paint:087655",-2.002,4.918,-0.232,3.578,4.418,1.41,{{"flap",0,0.982,-0.189,-0.282,4.845,0.137,-0.42,0.92,0}}},
{"Paint:A5ED36",-2.005,4.998,-0.242,3.172,3.941,1.341,{{"flap",0,0.982,-0.189,-0.282,4.845,0.137,-0.42,0.92,0}}},
{"Paint:171431",-2.202,5.216,-0.286,2.666,3.736,1.594,{{"flap",0,0.982,-0.189,-0.282,4.845,0.137,-0.42,0.92,0}}},
{"Neon:FFD04A",-2.131,5.156,-0.251,2.682,3.203,1.285,{{"flap",0,0.982,-0.189,-0.282,4.845,0.137,-0.42,0.92,0}}},
{"Paint:087655",2.002,4.918,-0.232,3.578,4.418,1.41,{{"flap",0,0.982,-0.189,0.282,4.845,0.137,0.42,0.92,0}}},
{"Paint:A5ED36",2.005,4.998,-0.242,3.172,3.941,1.341,{{"flap",0,0.982,-0.189,0.282,4.845,0.137,0.42,0.92,0}}},
{"Paint:171431",2.202,5.216,-0.286,2.666,3.736,1.594,{{"flap",0,0.982,-0.189,0.282,4.845,0.137,0.42,0.92,0}}},
{"Neon:FFD04A",2.131,5.156,-0.251,2.682,3.203,1.285,{{"flap",0,0.982,-0.189,0.282,4.845,0.137,0.42,0.92,0}}},
{"Paint:FFF3DC",0,3.287,0,2.772,6.047,2.772},
{"Paint:087655",0,3.209,0.044,4.269,6.419,4.225},
{"Gem:FF9A1E",0.153,2.06,-0.126,1.545,1.504,1.953},
}
M.butterfly_lava = {
{"Metal:FFB52E",0,4.91,0.092,2.186,3.589,1.172},
{"Paint:33283A",0,3.014,-0.125,5.437,6.027,5.467},
{"Neon:FFD04A",0,3.774,0,4.596,5.852,4.833},
{"Paint:33283A",-1.954,5.384,-0.377,3.473,5.697,1.574,{{"flap",0,0.982,-0.189,-0.286,4.883,0.138,-0.49,0.69,0}}},
{"Paint:DE1836",-1.904,6.377,-0.406,3.067,2.863,1.438,{{"flap",0,0.982,-0.189,-0.286,4.883,0.138,-0.49,0.69,0}}},
{"Neon:FF6A1A",-2.114,5.603,-0.349,3.32,5.463,1.464,{{"flap",0,0.982,-0.189,-0.286,4.883,0.138,-0.49,0.69,0}}},
{"Neon:FFD04A",-1.614,5.223,-0.296,2.194,3.128,1.306,{{"flap",0,0.982,-0.189,-0.286,4.883,0.138,-0.49,0.69,0}}},
{"Paint:33283A",1.954,5.384,-0.377,3.473,5.697,1.574,{{"flap",0,0.982,-0.189,0.286,4.883,0.138,0.49,0.69,0}}},
{"Paint:DE1836",1.904,6.377,-0.406,3.067,2.863,1.438,{{"flap",0,0.982,-0.189,0.286,4.883,0.138,0.49,0.69,0}}},
{"Neon:FF6A1A",2.114,5.603,-0.349,3.32,5.463,1.464,{{"flap",0,0.982,-0.189,0.286,4.883,0.138,0.49,0.69,0}}},
{"Neon:FFD04A",1.614,5.223,-0.296,2.194,3.128,1.306,{{"flap",0,0.982,-0.189,0.286,4.883,0.138,0.49,0.69,0}}},
{"Paint:DE1836",0,3.5,0,4.993,6.564,5.25},
{"Neon:FF6A1A",0,0.873,0,4.667,1.131,4.821},
{"Neon:FF6A1A",0.019,2.405,0.022,2.154,1.569,1.942,{{"spin",0,1,0,0,1.771,0,0.162,0,0}}},
}
M.butterfly_space = {
{"Metal:DCE4F2",0,4.954,0.115,2.205,3.645,1.143},
{"Paint:171431",0,3.037,0,4.502,6.074,4.502},
{"Neon:5FE8FF",0,3.535,0,4.519,6.47,4.473},
{"Paint:171431",-2.015,5.003,-0.232,3.558,5.712,1.331,{{"flap",0,0.99,-0.14,-0.288,4.93,0.14,-0.42,0.377,0}}},
{"Paint:8138DC",-1.939,5.08,-0.251,3.013,5.012,1.195,{{"flap",0,0.99,-0.14,-0.288,4.93,0.14,-0.42,0.377,0}}},
{"Neon:FF6AD0",-2.057,5.29,-0.314,2.789,3.789,1.266,{{"flap",0,0.99,-0.14,-0.288,4.93,0.14,-0.42,0.377,0}}},
{"Neon:5FE8FF",-2.045,5.253,-0.436,2.719,4.533,2.22,{{"flap",0,0.99,-0.14,-0.288,4.93,0.14,-0.42,0.377,0}}},
{"Paint:171431",2.015,5.003,-0.232,3.558,5.712,1.331,{{"flap",0,0.99,-0.14,0.288,4.93,0.14,0.42,0.377,0}}},
{"Paint:8138DC",1.939,5.08,-0.251,3.013,5.012,1.195,{{"flap",0,0.99,-0.14,0.288,4.93,0.14,0.42,0.377,0}}},
{"Neon:FF6AD0",2.057,5.29,-0.314,2.789,3.789,1.266,{{"flap",0,0.99,-0.14,0.288,4.93,0.14,0.42,0.377,0}}},
{"Neon:5FE8FF",2.029,5.253,-0.436,2.686,4.533,2.182,{{"flap",0,0.99,-0.14,0.288,4.93,0.14,0.42,0.377,0}}},
{"Paint:8138DC",0,1.265,0,4.39,1.786,4.39},
{"Neon:5FE8FF",-0.298,1.655,-0.301,4.935,1.9,4.834,{{"spin",0,1,0,0,0,0,0.109,0,0}}},
{"Neon:FF6AD0",0,0.486,0,4.572,0.926,4.572},
}
M.sword = {
{"Paint:231C52",0,0.887,0,0.185,0.721,0.195},
{"Metal:FFB52E",0,0.812,0,1.541,1.376,0.355},
{"Metal:DCE4F2",0,-0.507,0,0.613,1.987,0.159},
{"Paint:1F3FB8",0,0.056,0,1.347,2.737,0.415},
{"Neon:5FE8FF",0,-0.18,0,1.454,1.891,0.357},
{"Gem:2FB4FF",0,0.461,0,0.352,0.352,0.554},
{"Neon:FFFFFF",0,0.461,0,0.118,0.268,0.699},
{"Neon:FFFFFF",-0.023,-0.364,0.031,0.783,0.532,0.141,{{"bob",0,1,0,0,0.461,0,0.076,0.58,0}}},
}
M.sword_grandpa = {
{"Paint:70342B",0,2.946,0,5.146,5.892,5.146},
{"Metal:FFB52E",0,4.289,0,5.258,8.222,5.258},
{"Paint:791F39",0,4.023,0,4.808,6.977,4.808},
{"Neon:FFD04A",0,4.354,0,4.804,7.661,4.804},
{"Paint:191633",0,3.539,0.61,4.45,5.73,2.497},
{"Metal:FFB52E",-1.484,5.315,0.338,1.339,1.352,0.169,{{"spin",0,0,1,-1.484,5.315,0.338,-0.12,0,0}}},
{"Metal:FFB52E",1.484,5.315,0.338,1.339,1.352,0.169,{{"spin",0,0,1,1.484,5.315,0.338,0.12,0,0}}},
{"Paint:FFF3DC",0,3.665,1.246,2.518,5.36,1.703},
{"Paint:791F39",0,5.71,0.704,0.05,1.023,0.05,{{"spin",0,0,1,0,5.465,0.704,-0.16,0,0}}},
{"Metal:FFB52E",0,3.268,0.413,0.789,2.854,0.188,{{"swing",0,0,1,0,4.676,0.413,0.134,0.64,0}}},
{"Neon:FFD04A",0,2.235,0.483,0.545,0.545,0.422,{{"swing",0,0,1,0,4.676,0.413,0.134,0.64,0}}},
}
M.sword_pirate = {
{"Paint:095678",0,2.91,0,5.832,5.821,5.832},
{"Neon:66FFCB",0,3.212,0,5.641,5.783,5.641},
{"Paint:88382A",0,2.001,-0.365,3.684,3.292,3.013},
{"Metal:FFB52E",-0.037,4.326,0.122,4.256,7.885,4.093},
{"Paint:191633",0,4.317,0.228,3.415,6.924,2.576},
{"Paint:F13460",-1.251,4.116,0.218,3.527,5.2,1.918},
{"Metal:DCE4F2",0.191,3.655,0,3.24,4.636,0.537},
{"Paint:FFF3DC",-0.811,5.781,0.365,1.549,1.739,1.495},
{"Paint:F13460",-2.413,1.621,0.506,1.487,3.203,1.081,{{"swing",0,0,1,-1.957,0.403,0.422,0.065,0.42,-1}}},
{"Paint:FFF3DC",-2.664,1.914,0.742,0.628,2.235,0.809,{{"swing",0,0,1,-1.957,0.403,0.422,0.065,0.42,-1}}},
{"Paint:F13460",2.413,1.621,0.506,1.487,3.203,1.081,{{"swing",0,0,1,1.957,0.403,0.422,0.065,0.42,1}}},
{"Paint:FFF3DC",2.664,1.914,0.742,0.628,2.235,0.809,{{"swing",0,0,1,1.957,0.403,0.422,0.065,0.42,1}}},
}
M.sword_castle = {
{"Paint:533880",0,2.871,0,5.19,5.741,5.457},
{"Metal:FFB52E",0,4.38,0,5.145,8.04,5.381},
{"Paint:FFF3DC",0,3.542,0,5.046,6.438,5.305},
{"Paint:E2355A",0.096,4.384,0.053,4.802,7.871,5.052},
{"Neon:FF6AD0",0,4.727,0,4.425,6.957,4.651},
{"Paint:FF97BE",-0.099,3.28,-0.165,4.813,5.613,4.597},
{"Neon:FF6AD0",0.237,5.57,0.379,5.265,3.464,0.964,{{"bob",0,1,0,0,0,0,0.199,0.58,0}}},
}
M.sword_pharaoh = {
{"Paint:FFCF76",0,0.608,0,3.8,1.216,3.8},
{"Metal:FFB52E",0,3.732,0,4.905,6.98,3.44},
{"Paint:1F3FB8",0,3.705,0,4.558,6.802,3.32},
{"Neon:5FE8FF",0,3.666,0,3.279,6.737,3.279},
{"Paint:2CC8BE",0,3.005,0,4.059,1.197,1.109},
{"Metal:FFB52E",1.216,5.316,0,2.308,2.308,0.341,{{"spin",0,0,1,1.216,5.316,0,0.054,0,0}}},
{"Neon:FFD04A",1.216,5.316,0,1.289,1.289,0.864,{{"spin",0,0,1,1.216,5.316,0,0.054,0,0}}},
{"Neon:5FE8FF",1.216,5.316,0,2.429,2.565,0.107,{{"spin",0,0,1,1.216,5.316,0,0.054,0,0}}},
}
M.sword_ice = {
{"Paint:293D97",0,0.361,0,4.96,0.721,4.96},
{"Neon:5FE8FF",0,1.043,0,5.389,1.583,5.1},
{"Gem:3E8BFF",0,1.527,0.019,5.267,2.439,4.963},
{"Gem:86DEFF",0,1.672,-0.173,5.267,2.149,4.655},
{"Paint:F4FAFF",0,0.8,0,5.224,0.506,5.493},
{"Paint:293D97",0,4.742,0,1.443,6.376,0.742,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0}}},
{"Paint:F4FAFF",0,3.28,0,4.937,3.399,0.716,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0}}},
{"Gem:86DEFF",0,4.635,0,3.437,7.53,0.88,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0}}},
{"Neon:5FE8FF",0.178,5.333,0.315,2.804,4.249,1.213,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0}}},
{"Gem:3E8BFF",0,3.525,0.023,4.285,2.34,1.511,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0}}},
{"Paint:F4FAFF",0,3.458,0.479,1.811,2.012,0.124,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0},{"spin",0,0,1,0,3.458,0.479,0.071,0,0}}},
{"Neon:5FE8FF",0,3.458,0.479,2.135,2.466,0.159,{{"bob",0,1,0,0,3.458,0,0.148,0.51,0},{"spin",0,0,1,0,3.458,0.479,0.071,0,0}}},
}
M.sword_dino = {
{"Paint:713530",0,3.928,0,4.698,7.858,4.698},
{"Paint:008866",0.432,3.086,0,5.614,5.954,4.749},
{"Paint:A4E538",0.549,3.117,-0.019,4.664,5.82,4.18},
{"Paint:12BE65",-0.104,3.097,0.043,5.174,5.781,4.195},
{"Paint:FFF3DC",0.527,4.327,0.397,5.48,7.89,3.061},
{"Paint:12BE65",-0.683,2.404,1.053,2.575,2.077,1.858,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Paint:A4E538",-0.683,2.171,1.807,1.781,0.962,1.225,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Paint:191633",-0.683,2.692,1.812,1.696,0.87,0.348,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Paint:FFF3DC",-0.683,2.364,1.904,2.428,1.213,0.397,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Paint:008866",-0.683,2.362,2.366,0.699,0.175,0.151,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Neon:FFD04A",-0.683,3.478,1.011,0.372,0.492,0.43,{{"swing",0,0,1,-0.683,2.131,0.743,0.085,0.47,0}}},
{"Neon:FFD04A",1.248,3.506,-0.442,1.607,5.96,2.074},
{"Paint:191633",1.067,5.864,-0.657,0.443,1.01,2.104},
}
M.sword_lava = {
{"Neon:FF6A1A",0,4.231,0.035,5.757,8.354,5.143},
{"Paint:382037",0.013,3.619,-0.007,5.211,7.221,5.184},
{"Neon:FFD04A",0,4.614,0.027,2.613,6.688,2.587},
{"Paint:C52331",0.071,3.787,0.036,5.598,6.832,4.963},
{"Paint:191633",0,5.321,0,0.326,0.744,2.186},
{"Neon:FF6A1A",0.011,6.207,0,5.256,1.499,0.19,{{"bob",0,1,0,0,5.321,0,0.184,0.58,0}}},
{"Neon:FFD04A",0.096,3.22,0.248,4.725,1.236,0.687,{{"bob",0,1,0,0,0,0,0.184,0.58,0}}},
}
M.sword_space = {
{"Paint:191633",0,3.955,0,4.285,7.908,4.285},
{"Neon:FF6AD0",0,4.331,0,4.281,8.139,4.281},
{"Paint:5928C8",0,2.413,0,5.888,4.055,4.281},
{"Gem:B05CFF",0,1.223,0,2.945,0.656,2.945},
{"Neon:5FE8FF",0,4.052,0,5.427,7.248,4.103},
{"Neon:5FE8FF",0,1.316,0,5.633,1.451,5.648,{{"spin",0.175,0.972,0.157,0,1.316,0,0.086,0,0}}},
{"Neon:FF6AD0",2.738,0.833,-0.08,0.956,0.953,0.964,{{"spin",0.175,0.972,0.157,0,1.316,0,0.086,0,0}}},
{"Metal:FFB52E",2.748,0.832,-0.081,1.453,0.485,1.45,{{"spin",0.175,0.972,0.157,0,1.316,0,0.086,0,0}}},
{"Gem:B05CFF",-2.747,1.798,0.078,0.588,0.581,0.59,{{"spin",0.175,0.972,0.157,0,1.316,0,0.086,0,0}}},
{"Metal:FFB52E",0,3.377,0,5.566,5.518,1.128},
{"Neon:FFFFFF",0,3.212,0,3.841,2.838,1.958},
{"Neon:FFFFFF",0,5.984,0.279,3.157,2.366,2.755,{{"spin",0,-1,0,0,3.212,0,-0.084,0,0}}},
{"Neon:FF6AD0",0,5.984,-0.148,3.365,2.213,2.914,{{"spin",0,-1,0,0,3.212,0,-0.084,0,0}}},
}
M.world = {
{"Glass:D8F2FF",-0.023,0.323,0,2.693,2.354,2.693},
{"Paint:F4FAFF",0.195,0.114,-0.072,2.339,2.234,2.083},
{"Paint:F4FAFF",-0.055,0.275,0.042,2.437,1.908,2.415,{{"spin",0,1,0,-0.023,0.151,0,0.055,0,0}}},
{"Paint:F53156",-0.023,-0.315,0,2.254,2.371,2.254},
{"Metal:FFB52E",-0.023,-1.145,0,2.263,0.574,2.263},
{"Neon:FFD04A",-0.023,-0.203,0,2.179,2.127,2.179},
{"Paint:151636",-0.023,0.181,0.155,1.591,1.872,1.056},
{"Paint:097268",-0.062,0.031,-0.228,2.083,1.091,0.774},
}
M.world_grandpa = {
{"Glass:D8F2FF",0,4.429,0,6.515,5.718,6.551},
{"Paint:FFF3DC",0.542,4.143,-0.176,5.658,4.986,5.061},
{"Paint:FFF3DC",-0.003,4.381,-0.019,6.119,4.774,6.037,{{"spin",0,1,0,0,4.011,0,0.055,0,0}}},
{"Paint:682133",0,3.846,0,6.497,7.692,5.736},
{"Metal:FFB52E",0,4.319,0,6.889,8.163,5.844},
{"Neon:FFD04A",0,3.782,0,5.32,6.31,5.32},
{"Paint:097268",0.002,4.646,-0.538,4.496,4.335,3.31},
{"Paint:151636",0,4.183,-0.41,2.686,0.428,2.686},
{"Paint:151636",0.287,4.257,0.874,0.096,0.604,0.092,{{"spin",0.218,0,0.976,0.287,4.032,0.874,-0.16,0,0}}},
{"Paint:F53156",0.025,3.395,0.18,4.392,1.521,4.341},
{"Paint:151636",1.284,4.257,-0.697,0.092,0.604,0.096,{{"spin",0.976,0,-0.218,1.284,4.032,-0.697,-0.16,0,0}}},
{"Paint:151636",-0.287,4.257,-1.693,0.096,0.604,0.092,{{"spin",-0.218,0,-0.976,-0.287,4.032,-1.693,-0.16,0,0}}},
{"Paint:151636",-1.284,4.257,-0.123,0.092,0.604,0.096,{{"spin",-0.976,0,0.218,-1.284,4.032,-0.123,-0.16,0,0}}},
}
M.world_pirate = {
{"Glass:D8F2FF",0,3.744,0,5.507,4.833,5.537},
{"Paint:FFF3DC",0.458,3.535,-0.148,4.783,4.148,4.278},
{"Paint:FFF3DC",-0.002,3.702,-0.016,5.172,4.035,5.103,{{"spin",0,1,0,0,3.39,0,0.055,0,0}}},
{"Paint:151636",0,0.702,0,4.848,1.403,4.848},
{"Metal:FFB52E",0,0.806,0,4.939,1.147,4.939},
{"Paint:2CC8BE",0,1.14,0,4.496,1.219,4.496},
{"Paint:6022A4",0,2.398,0,7.6,4.478,3.323},
{"Neon:FF6AD0",-0.007,2.43,0,7.408,3.784,3.14},
{"Paint:682133",0.11,2.218,0,4.044,1.395,1.33,{{"swing",0,0,1,0,1.859,0,0.075,0.34,0}}},
{"Metal:FFB52E",0.114,3.754,0.006,3.92,3.611,1.473,{{"swing",0,0,1,0,1.859,0,0.075,0.34,0}}},
{"Paint:FFF3DC",-0.253,3.825,0.102,2.689,2.494,1.575,{{"swing",0,0,1,0,1.859,0,0.075,0.34,0}}},
{"Paint:F53156",-0.214,3.831,0.128,3.069,2.563,0.383,{{"swing",0,0,1,0,1.859,0,0.075,0.34,0}}},
{"Paint:151636",-0.609,4.255,0.102,2.678,2.847,1.687,{{"swing",0,0,1,0,1.859,0,0.075,0.34,0}}},
}
M.world_castle = {
{"Glass:D8F2FF",0,3.489,0,5.132,4.505,5.16},
{"Paint:F4FAFF",0,2.665,-0.021,7.479,5.124,4.221},
{"Paint:F4FAFF",-0.002,3.451,-0.015,4.82,3.761,4.756,{{"spin",0,1,0,0,3.159,0,0.055,0,0}}},
{"Paint:6022A4",0,0.654,0,4.518,1.308,4.518},
{"Metal:FFB52E",0,3.315,0,7.6,6.195,4.603},
{"Neon:FF6AD0",0,3.515,0,4.191,6.042,4.191},
{"Paint:6022A4",0,2.663,0,3.055,2.489,3.193,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
{"Metal:FFB52E",0,3.036,0,3.166,2.183,3.329,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
{"Paint:FFF3DC",0,3.092,0.053,2.979,2.072,2.269,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
{"Paint:F53156",0,4.459,-0.391,3.248,2.022,1.807,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
{"Neon:FFD04A",-0.006,4.575,0.212,2.326,2.021,1.431,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
{"Neon:FF6AD0",0,3.025,0.12,3.156,1.53,2.534,{{"bob",0,1,0,0,1.784,0,0.11,0.34,0}}},
}
M.world_pharaoh = {
{"Glass:D8F2FF",0,3.551,0,5.223,4.584,5.251},
{"Neon:FFD04A",0.434,3.473,-0.141,4.536,3.691,4.057},
{"Neon:FFD04A",-0.002,3.511,-0.015,4.905,3.827,4.839,{{"spin",0,1,0,0,3.215,0,0.055,0,0}}},
{"Paint:1F3FB8",0,1.762,0,4.983,3.525,4.983},
{"Metal:FFB52E",0,2.573,0,7.6,4.818,5.078},
{"Neon:5FE8FF",0,2.434,0,4.245,3.791,4.245},
{"Paint:2CC8BE",0,1.611,0,6.979,1.944,3.058},
{"Paint:151636",0,3.798,0.386,3.167,2.964,2.898},
{"Paint:F53156",0.095,4.135,0.404,2.313,1.029,0.667},
{"Neon:FFD04A",0,4.719,-0.38,1.049,1.065,0.431,{{"spin",0,0,1,0,4.719,-0.38,0.074,0,0}}},
{"Metal:FFB52E",0,4.719,-0.38,1.708,1.772,0.112,{{"spin",0,0,1,0,4.719,-0.38,0.074,0,0}}},
}
M.world_ice = {
{"Glass:D8F2FF",0,4.076,0,5.995,5.262,6.028},
{"Paint:F4FAFF",0.267,3.648,0,5.67,4.916,5.135},
{"Paint:F4FAFF",-0.036,4.031,0.001,5.554,4.393,5.635,{{"spin",0,1,0,0,3.691,0,0.055,0,0}}},
{"Paint:1F3FB8",0,0.754,0,5.636,1.508,5.636},
{"Neon:5FE8FF",0,1.743,0,6.787,2.923,5.715},
{"Gem:86DEFF",0,1.785,-0.017,6.896,4.026,5.155},
{"Metal:FFB52E",0,2.103,0.714,2.04,0.468,1.178},
{"Paint:151636",0,3.812,0.099,4.359,3.973,2.829,{{"swing",0,0,1,0,2.242,0,0.089,0.38,0}}},
{"Paint:F4FAFF",0,4.276,0.504,2.536,4.622,2.084,{{"swing",0,0,1,0,2.242,0,0.089,0.38,0}}},
{"Metal:FFB52E",0,4.167,1.486,0.679,0.468,0.78,{{"swing",0,0,1,0,2.242,0,0.089,0.38,0}}},
{"Paint:F53156",0,4.454,0,2.905,3.563,2.905,{{"swing",0,0,1,0,2.242,0,0.089,0.38,0}}},
{"Neon:5FE8FF",0.057,5.555,1.29,0.479,0.482,0.132,{{"swing",0,0,1,0,2.242,0,0.089,0.38,0}}},
}
M.world_dino = {
{"Glass:D8F2FF",0,4.192,0,6.166,5.412,6.2},
{"Neon:FFD04A",0.023,3.37,-0.092,7.417,5.82,7.365},
{"Neon:FFD04A",-0.003,4.146,-0.018,5.791,4.518,5.713,{{"spin",0,1,0,0,3.796,0,0.055,0,0}}},
{"Paint:097268",0.003,1.899,-0.176,6.743,3.798,5.781},
{"Paint:74DB38",0,1.764,-0.054,7.375,3.007,7.381},
{"Paint:F53156",-0.062,0.796,-0.023,5.926,0.694,5.958},
{"Paint:FFF0BC",0,2.457,-0.017,3.602,1.968,3.534},
{"Metal:FFB52E",0,2.528,0,3.51,1.729,3.624},
{"Paint:74DB38",-0.023,4.292,0.33,3.129,3.645,3.539,{{"swing",0,1,0,0,2.939,0,0.29,0.27,0}}},
{"Paint:F53156",0,4.919,-0.839,0.756,3.248,2.208,{{"swing",0,1,0,0,2.939,0,0.29,0.27,0}}},
{"Paint:FFF0BC",0,4.392,1.102,2.374,2.069,1.678,{{"swing",0,1,0,0,2.939,0,0.29,0.27,0}}},
{"Paint:151636",0,5.153,0.998,2.289,0.853,0.36,{{"swing",0,1,0,0,2.939,0,0.29,0.27,0}}},
{"Paint:097268",0,4.557,0.823,3.261,0.624,2.522,{{"swing",0,1,0,0,2.939,0,0.29,0.27,0}}},
}
M.world_lava = {
{"Glass:D8F2FF",0,3.861,0,5.679,4.984,5.71},
{"Neon:FFD04A",0.31,3.065,0,5.256,5.437,5.354},
{"Neon:FFD04A",-0.002,3.818,-0.017,5.333,4.161,5.262,{{"spin",0,1,0,0,3.496,0,0.055,0,0}}},
{"Neon:FF6A1A",0.002,1.805,0,6.841,3.61,5.462},
{"Paint:30213D",0,1.825,0,7.6,4.058,5.324},
{"Paint:BC1034",0,3.884,0.351,5.141,2.701,1.421,{{"bob",0,1,0,0,3.834,0,0.199,0.43,0}}},
{"Neon:FF6A1A",0,3.988,0.339,4.592,3.397,1.154,{{"bob",0,1,0,0,3.834,0,0.199,0.43,0}}},
{"Neon:FFD04A",0,3.855,0.627,4.149,1.771,1.77,{{"bob",0,1,0,0,3.834,0,0.199,0.43,0}}},
{"Paint:151636",0,4.443,1.013,0.979,0.485,0.205,{{"bob",0,1,0,0,3.834,0,0.199,0.43,0}}},
}
M.world_space = {
{"Glass:D8F2FF",0,3.441,0,5.062,4.443,5.09},
{"Neon:5FE8FF",0.278,2.643,-0.02,4.681,5.024,4.165},
{"Neon:5FE8FF",-0.002,3.403,-0.015,4.754,3.709,4.69,{{"spin",0,1,0,0,3.116,0,0.055,0,0}}},
{"Paint:231C52",0,0.687,0,5.495,1.374,5.495},
{"Neon:FF6AD0",0,2.855,0,6.332,4.307,6.552},
{"Paint:6022A4",0,2.754,0,6.074,4.461,6.284},
{"Neon:5FE8FF",0,1.097,0,5.005,0.228,5.119,{{"spin",0,1,0,0,0,0,0.096,0,0}}},
{"Neon:5FE8FF",-0.075,3.032,0.033,6.677,3.33,1.646,{{"spin",-0.42,0.84,0.343,0,3.099,0,0.056,0,0}}},
{"Neon:FFD04A",-0.24,3.368,-0.548,3.688,3.709,0.622,{{"bob",0,1,0,0,3.277,0,0.171,0.29,0}}},
{"Neon:FF6AD0",0.153,3.622,0.292,3.372,3.127,2.231,{{"bob",0,1,0,0,3.277,0,0.171,0.29,0}}},
{"Paint:FFF3DC",0.667,3.413,0.446,2.734,2.994,1.762,{{"bob",0,1,0,0,3.277,0,0.171,0.29,0}}},
{"Paint:6022A4",0.357,3.322,0.402,2.151,0.846,1.819,{{"bob",0,1,0,0,3.277,0,0.171,0.29,0}}},
{"Paint:231C52",0.407,3.767,1.181,1.302,0.682,0.233,{{"bob",0,1,0,0,3.277,0,0.171,0.29,0}}},
}
M.carousel = {
{"Paint:231C52",0,-1.342,0,2.463,0.316,2.463},
{"Metal:FFB52E",0,-1.247,0,2.512,0.073,2.512},
{"Neon:FFD04A",0,-1.374,0,2.463,0.19,2.463},
{"Paint:2CC8BE",0,-0.143,0,2.674,2.147,2.674,{{"spin",0,1,0,0,-1.5,0,0.078,0,0}}},
{"Metal:FFB52E",0,0.103,0,2.706,2.655,2.706,{{"spin",0,1,0,0,-1.5,0,0.078,0,0}}},
{"Neon:FFD04A",0,0.207,0,1.131,2.273,2.03,{{"spin",0,1,0,0,-1.5,0,0.078,0,0}}},
{"Paint:FFF3DC",0,0.057,0,2.674,1.747,2.674,{{"spin",0,1,0,0,-1.5,0,0.078,0,0}}},
{"Paint:FF71AE",0,0.266,0,2.751,0.334,2.751,{{"spin",0,1,0,0,-1.5,0,0.078,0,0}}},
}
M.carousel_grandpa = {
{"Paint:621435",0,3.809,0,6.068,7.619,6.068},
{"Metal:FFB52E",0,4.117,0,6.144,7.978,6.144},
{"Neon:FFD04A",0,0.408,0,6.134,0.425,6.134},
{"Paint:CD153E",0,4.546,0,5.688,7.708,5.688},
{"Paint:621435",0,2.731,0,6.768,4.135,6.768,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Metal:FFB52E",0,3.37,0,6.845,5.451,6.845,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,3.747,0,6.846,4.642,6.599,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:CD153E",0,3.929,0,6.599,4.277,6.599,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:201731",0,3.124,0,6.176,0.313,5.027,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FFD04A",0,4.56,0,6.813,0.35,6.813,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,6.902,0,1.735,1.57,1.268},
{"Paint:201731",0,7.083,0,0.976,0.495,1.191},
}
M.carousel_pirate = {
{"Paint:084765",0,0.389,0,6.405,0.778,6.405},
{"Metal:FFB52E",0,4.19,0,6.482,8.122,6.482},
{"Neon:77FFDC",0,0.718,0,6.473,1.045,6.473},
{"Paint:2CC8BE",0,0.876,0,6.326,0.728,6.256},
{"Paint:084765",0,2.736,0,6.062,4.137,6.062,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Metal:FFB52E",0,2.643,0,7.407,3.99,6.158,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:CD153E",0,3.646,0,7.6,4.265,7.6,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:77FFDC",0,1.871,0,6.254,0.36,5.806,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,3.716,0,6.798,2.799,6.798,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:CD153E",0,6.1,0,3.186,2.821,3.079},
{"Paint:201731",0,6.957,0,4.907,2.54,4.273},
{"Paint:FFF3DC",-0.115,6.997,0.087,2.825,2.178,3.351},
}
M.carousel_castle = {
{"Paint:6323AF",0,0.384,0,6.349,0.768,6.349},
{"Metal:FFB52E",0,0.418,0,6.424,0.582,6.424},
{"Paint:FF71AE",0,0.505,0,6.101,0.624,6.415},
{"Paint:FFF3DC",0,0.376,0,6.276,0.451,6.452},
{"Paint:6323AF",0,3.808,0,7.063,6.302,7.063,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Metal:FFB52E",0,4.224,0,7.063,7.17,7.063,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,3.528,0,6.923,4.232,6.837,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FF71AE",0,4.599,0,6.311,5.649,6.311,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:231C52",0,4.193,0,6.826,2.508,6.826,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FF6AD0",0,6.182,0,7.096,3.605,7.096,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FF6AD0",0,7.807,0,1.309,1.187,0.925,{{"bob",0,1,0,0,7.908,0,0.141,0.65,0}}},
}
M.carousel_pharaoh = {
{"Paint:1F3FB8",0,3.493,0,6.966,6.987,6.966},
{"Metal:FFB52E",0,4.201,0,7.108,8.398,7.108},
{"Paint:2CC8BE",0,3.918,0,6.462,7.475,6.462},
{"Neon:FFD04A",0,3.873,0,5.791,7.385,5.791},
{"Paint:1F3FB8",0,3.501,0,6.717,5.758,6.717,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Metal:FFB52E",0,3.482,0,6.777,5.755,6.777,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,1.933,0,5.837,1.747,5.878,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:77FFDC",0,3.165,0,6.308,2.986,6.308,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:201731",0,2.574,0,5.815,0.585,5.824,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:2CC8BE",0,4.821,0,6.389,1.194,6.389,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
}
M.carousel_ice = {
{"Paint:2664C4",0,0.349,0,6.149,0.698,6.149},
{"Gem:86DEFF",0,0.37,0,7.036,0.72,7.036},
{"Neon:5FE8FF",0,0.406,0,6.215,0.423,6.215},
{"Paint:F4FAFF",0,0.736,0,6.526,0.189,6.526},
{"Paint:2664C4",0,3.348,0,6.563,5.375,6.563,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Gem:86DEFF",0,3.989,0,6.467,6.695,6.467,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:231C52",0,2.558,0,6.577,2.363,6.114,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:F4FAFF",0,3.371,0,6.883,3.831,6.883,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Metal:FFB52E",0,2.219,0,6.118,1.859,6.493,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:CD153E",0,2.878,0,6.649,1.694,6.178,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:5FE8FF",0,6.378,0,6.426,4.03,6.426,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:F4FAFF",0,6.842,0,4.719,1.156,5.026,{{"spin",0,1,0,0,6.658,0,-0.065,0,0}}},
}
M.carousel_dino = {
{"Paint:773127",0,3.623,0,6.146,7.246,6.146},
{"Paint:098151",0,0.422,0,6.222,0.588,6.222},
{"Neon:FFD04A",0,4.062,0,6.057,7.734,6.213},
{"Paint:92DA33",0,0.455,0,6.277,0.58,6.326},
{"Paint:773127",0,2.675,0,6.675,4.021,5.231,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF1BC",0,2.675,0,7.252,4.059,6.058,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:2CC8BE",0,2.455,0,4.94,2.153,5.822,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FFD04A",0,3.641,0.15,5.925,2.802,5.776,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FF8143",0,2.579,0,6.97,2.153,3.803,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:098151",0,5.151,0.181,7.151,1.082,6.972,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:92DA33",0,5.41,0.176,6.93,1.175,6.756,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FF8143",0.187,6.667,0.012,2.827,2.265,2.425},
{"Paint:FFF1BC",0,6.313,0,2.714,1.679,2.714},
}
M.carousel_lava = {
{"Neon:FF6A1A",0,0.443,0,6.574,0.886,6.574},
{"Paint:281D35",0,0.394,0,6.75,0.873,6.75},
{"Neon:FFD04A",0,0.382,0,6.574,0.621,6.574},
{"Paint:98233A",0,3.421,0,7.484,5.551,6.511,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FF6A1A",0,3.439,0,6.913,5.624,6.913,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:281D35",0,3.898,0,6.84,5.148,6.84,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FFD04A",0,2.589,0,6.205,2.053,6.225,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FF6A1A",-0.146,7.141,0.073,2.226,2.434,2.373,{{"spin",0,1,0,0,6.214,0,-0.21,0,0}}},
{"Neon:FFD04A",0,7.141,0,2.892,2.434,3.339,{{"spin",0,1,0,0,6.214,0,-0.21,0,0}}},
}
M.carousel_space = {
{"Paint:231C52",0,2.955,0,4.519,5.909,4.519},
{"Neon:5FE8FF",0.049,3.253,-0.022,5.605,6.311,5.759},
{"Neon:FF6AD0",0,2.94,0,4.5,5.585,4.57},
{"Paint:6323AF",0,2.691,0,5.155,4.971,5.155},
{"Paint:6323AF",0,2.288,0,5.083,3.569,5.083,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:5FE8FF",0,1.995,0,4.994,3.012,4.994,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FFF3DC",0,2.445,0,4.817,2.748,5.295,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FF71AE",0,2.746,0,5.236,2.028,5.236,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:231C52",0,2.344,0,5.112,2.718,5.112,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Neon:FFD04A",0,2.342,0,5.28,2.952,4.803,{{"spin",0,1,0,0,0,0,0.078,0,0}}},
{"Paint:FF71AE",0.049,4.722,-0.022,5.219,1.784,5.363},
{"Neon:FFD04A",-0.536,4.691,0.131,4.772,1.903,5.329,{{"spin",0.262,0.958,-0.119,0,4.507,0,-0.12,0,0}}},
{"Neon:FFD04A",0.399,6.158,-0.181,0.798,0.895,0.517},
}
M.orrery = {
{"Metal:FFB52E",0,-0.036,0,2.321,2.927,1.712},
{"Paint:231C52",0,-0.103,0,2.271,2.577,1.255},
{"Neon:5FE8FF",0,-0.112,0,2.271,2.594,1.206},
{"Neon:FFD04A",0,0.05,0,0.721,0.728,0.721},
{"Paint:FFF3DC",0,0.05,0,0.38,0.41,0.776},
{"Paint:2A62E8",0.788,0.31,0.106,0.415,0.409,0.403,{{"spin",-0.33,0.927,0.178,0,0.05,0,0.14,0,0}}},
{"Neon:5FE8FF",0.788,0.31,0.106,0.621,0.189,0.606,{{"spin",-0.33,0.927,0.178,0,0.05,0,0.14,0,0}}},
{"Paint:E2355A",-0.791,-0.21,-0.11,0.322,0.329,0.32,{{"spin",-0.33,0.927,0.178,0,0.05,0,0.14,0,0}}},
}
M.orrery_grandpa = {
{"Metal:FFB52E",0,3.717,0,6.239,7.435,6.303},
{"Paint:772F20",0,1.365,0,4.563,2.371,2.623},
{"Paint:171732",0,1.365,0,3.125,1.73,3.208},
{"Paint:FFF3DC",0,1.365,0,1.73,1.73,2.957},
{"Paint:E2355A",0,1.365,0,0.23,0.23,3.374},
{"Paint:2A62E8",0,5.066,0,3.368,3.368,3.377,{{"spin",0.315,0.949,0,0,5.066,0,-0.036,0,0}}},
{"Paint:50D79B",-0.038,5.117,0.002,3.316,3.216,3.543,{{"spin",0.315,0.949,0,0,5.066,0,-0.036,0,0}}},
{"Paint:E2355A",3.165,5.71,0.03,1.711,0.901,1.539,{{"spin",-0.16,0.985,0.071,0,5.066,0,0.11,0,0}}},
{"Paint:FFF3DC",3.165,5.576,0.253,1.82,1.187,1.423,{{"spin",-0.16,0.985,0.071,0,5.066,0,0.11,0,0}}},
{"Metal:FFB52E",3.162,5.575,0.372,1.34,0.981,1.198,{{"spin",-0.16,0.985,0.071,0,5.066,0,0.11,0,0}}},
{"Paint:171732",3.517,5.648,0.777,0.313,0.996,0.372,{{"spin",-0.16,0.985,0.071,0,5.066,0,0.11,0,0},{"spin",0.555,0.112,0.824,3.517,5.648,0.777,2,0,0}}},
{"Neon:FFD04A",-3.072,4.574,-0.115,0.74,0.742,0.752,{{"spin",-0.16,0.985,0.071,0,5.066,0,0.11,0,0}}},
}
M.orrery_pirate = {
{"Paint:06829E",0,0.553,0,6.066,1.106,6.066},
{"Paint:2CC8BE",-0.009,0.591,0,5.876,1.03,5.857},
{"Paint:8B3821",0,4.294,0.001,7.343,7.721,0.51},
{"Metal:FFB52E",0,4.032,0.353,6.507,7.188,4.973},
{"Neon:74FFDC",0,4.294,0,2.576,2.576,2.576,{{"spin",0,1,0,0,4.294,0,-0.055,0,0}}},
{"Metal:FFB52E",0.009,4.334,0.001,2.41,2.203,2.702,{{"spin",0,1,0,0,4.294,0,-0.055,0,0}}},
{"Paint:EC3150",-0.203,4.711,0.118,4.629,0.94,0.813,{{"spin",0.169,0.94,0.296,0,4.294,0,0.085,0,0}}},
{"Paint:FFF3DC",-0.091,4.506,0.109,5.097,0.987,1.172,{{"spin",0.169,0.94,0.296,0,4.294,0,0.085,0,0}}},
{"Paint:8B3821",2.069,4.332,-0.055,1.273,1.404,0.784,{{"spin",0.169,0.94,0.296,0,4.294,0,0.085,0,0}}},
{"Paint:EC3150",0,2.127,0.512,7.6,4.45,1.569},
{"Paint:FFF3DC",0,2.198,2.16,7.48,3.292,2.792},
{"Paint:171732",0,1.442,3.011,1.869,1.869,1.244},
}
M.orrery_castle = {
{"Paint:554483",0,4.12,0,6.496,8.24,5.889},
{"Metal:FFB52E",0,4.421,0.001,6.817,7.957,5.423},
{"Paint:CEBEFF",0,1.521,0,6.34,3.042,5.07},
{"Paint:CF155E",0,4.153,0.215,6.476,7.062,5.166},
{"Neon:FF6AD0",0,4.408,0,5.384,7.385,4.812},
{"Neon:FFD04A",0,5.325,-0.025,5.024,2.342,2.599},
{"Neon:FF6AD0",0,4.992,0,1.872,1.891,1.872,{{"spin",0,0,1,0,4.992,0,0.044,0,0}}},
{"Metal:FFB52E",0,4.992,0.019,2.544,2.78,0.359,{{"spin",0,0,1,0,4.992,0,0.044,0,0}}},
{"Paint:FFF3DC",0,4.992,0,1.234,1.424,2.061,{{"spin",0,0,1,0,4.992,0,0.044,0,0}}},
{"Paint:CF155E",1.828,5.732,0.221,0.927,0.923,0.923,{{"spin",-0.389,0.883,0.263,0,4.992,0,0.13,0,0}}},
{"Neon:FFD04A",1.828,5.732,0.221,1.387,0.477,1.313,{{"spin",-0.389,0.883,0.263,0,4.992,0,0.13,0,0}}},
{"Paint:FFF3DC",-1.828,4.251,-0.221,0.729,0.725,0.725,{{"spin",-0.389,0.883,0.263,0,4.992,0,0.13,0,0}}},
{"Paint:FFF3DC",0,1.657,2.812,0.872,0.872,0.174},
}
M.orrery_pharaoh = {
{"Metal:FFB52E",0,3.228,0,7.084,6.441,4.31},
{"Paint:171732",0,1.819,0,3.575,2.988,3.575},
{"Paint:1F3FB8",0,1.559,0,6.847,3.001,3.927},
{"Paint:06CEBD",0,2.204,0,6.743,2.979,3.013},
{"Neon:FF7030",0,4.092,0,2.523,4.521,2.308},
{"Neon:FFD04A",0,4.973,0,1.857,1.876,1.857},
{"Paint:1F3FB8",2.11,5.431,0.117,0.819,0.822,0.818,{{"spin",-0.218,0.946,0.241,0,4.973,0,0.097,0,0}}},
{"Paint:06CEBD",1.278,4.973,0,2.889,1.392,4.52,{{"spin",-0.218,0.946,0.241,0,4.973,0,0.097,0,0}}},
{"Neon:FF7030",-2.11,4.516,-0.117,0.674,0.677,0.673,{{"spin",-0.218,0.946,0.241,0,4.973,0,0.097,0,0}}},
}
M.orrery_ice = {
{"Paint:264AAA",0,3.499,0,5.761,6.999,5.221},
{"Paint:F4FAFF",-0.142,3.904,0,5.934,6.446,5.478},
{"Gem:86DEFF",-0.154,3.626,0,6.198,7.289,5.53},
{"Neon:70FFEB",0.27,1.374,-0.256,1.906,1.279,2.359},
{"Neon:70FFEB",0.401,4.515,0.43,2.579,2.978,0.303,{{"spin",0,0,1,0.401,4.515,0.414,0.048,0,0}}},
{"Paint:F4FAFF",0.401,4.515,0.425,2.295,2.176,0.213,{{"spin",0,0,1,0.401,4.515,0.414,0.048,0,0}}},
{"Gem:86DEFF",0.401,4.515,0.414,1.213,1.213,1.213,{{"spin",0,0,1,0.401,4.515,0.414,0.048,0,0}}},
{"Metal:DCE4F2",0.401,4.515,0.414,3.925,1.882,4.089},
{"Paint:264AAA",2.284,3.805,0.24,1.072,1.066,1.043,{{"spin",0.362,0.906,0.222,0.401,4.515,0.414,0.121,0,0}}},
{"Neon:70FFEB",1.58,4.268,0.414,2.62,2.059,4.197,{{"spin",0.362,0.906,0.222,0.401,4.515,0.414,0.121,0,0}}},
{"Paint:F4FAFF",-1.483,5.225,0.587,0.723,0.719,0.704,{{"spin",0.362,0.906,0.222,0.401,4.515,0.414,0.121,0,0}}},
{"Neon:FFD04A",0,1.237,2.135,1.357,0.57,0.852},
}
M.orrery_dino = {
{"Paint:118453",0,3.096,-0.015,6.628,6.191,5.674},
{"Paint:7CCB3F",0,1.319,-0.014,6.038,1.554,5.672},
{"Paint:29CDB2",0.391,2.362,0.229,5.931,3.561,2.336},
{"Paint:FFF3DC",0.993,3.235,-0.146,4.674,5.268,4.078},
{"Paint:FF8521",-0.187,3.353,-0.146,4.012,2.116,1.036},
{"Paint:29CDB2",-1.983,4.399,0.756,2.456,2.158,2.564,{{"swing",0,0,1,-2.061,4.181,0.546,0.097,0.36,0}}},
{"Paint:FFF3DC",-1.687,4.113,1.086,1.71,1.537,1.731,{{"swing",0,0,1,-2.061,4.181,0.546,0.097,0.36,0}}},
{"Paint:171732",-1.766,4.445,1.302,1.692,1.283,1.497,{{"swing",0,0,1,-2.061,4.181,0.546,0.097,0.36,0}}},
{"Paint:FF8521",-2.251,5.367,0.474,1.138,0.775,0.785,{{"swing",0,0,1,-2.061,4.181,0.546,0.097,0.36,0}}},
{"Neon:FFD04A",1.302,5.191,-0.146,2.258,2.258,2.258},
{"Paint:FFF3DC",1.343,5.244,-0.236,4.964,1.822,1.359,{{"spin",0.224,0.955,0.196,1.302,5.191,-0.146,0.116,0,0}}},
{"Paint:FF8521",1.332,5.168,-0.099,4.741,1.736,1.179,{{"spin",0.224,0.955,0.196,1.302,5.191,-0.146,0.116,0,0}}},
{"Neon:FFD04A",1.302,5.191,-0.146,0.254,1.4,4.172,{{"spin",0.224,0.955,0.196,1.302,5.191,-0.146,0.116,0,0}}},
}
M.orrery_lava = {
{"Paint:211932",0,2.179,-0.044,7.6,4.521,6.237},
{"Neon:FF6A1A",0,1.786,-0.055,6.974,2.956,6.032},
{"Paint:B32A22",0,1.393,0,5.422,1.749,5.701},
{"Neon:FFD04A",0,4.063,0.15,5.215,5.393,5.822},
{"Paint:44304B",-0.034,1.156,-0.043,6.831,2.475,7.044},
{"Paint:FFF3DC",0,1.077,3.042,1.218,0.676,0.429},
{"Neon:FF6A1A",0,5.377,0,3.66,3.68,3.623,{{"spin",0,1,0,0,5.377,0,0.071,0,0}}},
{"Paint:44304B",0,5.377,0.171,4.054,4.054,3.711,{{"spin",0,1,0,0,5.377,0,0.071,0,0}}},
{"Paint:211932",0,5.377,0,4.06,4.06,4.06,{{"spin",0,1,0,0,5.377,0,0.071,0,0}}},
{"Paint:B32A22",2.521,6.454,0.283,1.126,1.115,1.117,{{"spin",-0.404,0.885,0.233,0,5.377,0,-0.123,0,0}}},
{"Neon:FF6A1A",1.591,5.612,-0.006,3.545,2.22,5.668,{{"spin",-0.404,0.885,0.233,0,5.377,0,-0.123,0,0}}},
{"Neon:FFD04A",-2.521,4.3,-0.283,0.929,0.92,0.921,{{"spin",-0.404,0.885,0.233,0,5.377,0,-0.123,0,0}}},
{"Paint:44304B",0.014,5.383,0.003,5.005,3.162,5.564,{{"spin",-0.404,0.885,0.233,0,5.377,0,-0.123,0,0}}},
{"Neon:FFD04A",-0.328,5.184,0,6.057,5.203,5.448,{{"bob",0,1,0,0,0,0,0.227,0.53,0}}},
}
M.orrery_space = {
{"Paint:100D29",0,3.106,0,4.953,6.212,4.953},
{"Neon:5FE8FF",0,3.841,0,5.961,7.409,6.011},
{"Paint:552395",-0.015,1.075,-0.094,4.706,2.136,4.8},
{"Paint:803BD6",-0.058,3.054,0.016,4.951,6.389,4.701},
{"Paint:FFF3DC",-0.029,4.006,0,5.511,7.078,5.321},
{"Neon:FF6AD0",0,4.616,0,4.093,3.593,3.988},
{"Paint:F33496",2.924,5.552,0.546,1.312,1.316,1.313,{{"spin",-0.343,0.881,0.325,0,4.616,0,0.074,0,0}}},
{"Paint:FFF3DC",1.603,4.692,0,4.033,3.209,6.593,{{"spin",-0.343,0.881,0.325,0,4.616,0,0.074,0,0}}},
{"Neon:5FE8FF",-2.924,3.68,-0.546,0.997,0.998,0.997,{{"spin",-0.343,0.881,0.325,0,4.616,0,0.074,0,0}}},
{"Paint:803BD6",-2.924,3.68,-0.546,1.491,0.618,1.38,{{"spin",-0.343,0.881,0.325,0,4.616,0,0.074,0,0}}},
{"Neon:FF6AD0",0,4.612,0.015,4.732,3.013,6.099,{{"spin",-0.343,0.881,0.325,0,4.616,0,0.074,0,0}}},
{"Neon:FF6AD0",0.524,1.955,0.682,1.378,2.606,2.419,{{"spin",0,1,0,0,0,0,-0.083,0,0}}},
{"Neon:5FE8FF",-0.05,1.95,-0.243,3.332,2.617,2.436,{{"spin",0,1,0,0,0,0,-0.083,0,0}}},
}
M.musicbox = {
{"Paint:662043",-0.217,-1.2,-0.032,2.206,0.6,2.206},
{"Metal:FFB52E",-0.217,-1.119,-0.031,2.352,0.673,2.354},
{"Paint:FFF3DC",-0.217,-0.754,-0.032,2.255,0.089,2.255},
{"Neon:FF6AD0",-0.217,-1.125,1.127,0.577,0.494,0.162},
{"Metal:FFB52E",1.087,-1.103,-0.032,0.612,0.584,0.122,{{"spin",1,0,0,0.83,-1.103,-0.032,0.14,0,0}}},
{"Paint:FF649D",-0.217,0.272,-0.032,1.541,2.019,1.541,{{"spin",0,1,0,-0.217,-0.697,-0.032,0.16,0,0}}},
{"Paint:FFF3DC",-0.217,-0.039,-0.032,1.301,1.352,1.368,{{"spin",0,1,0,-0.217,-0.697,-0.032,0.16,0,0}}},
{"Paint:FFD3AA",-0.217,0.426,-0.012,1.136,2.149,0.592,{{"spin",0,1,0,-0.217,-0.697,-0.032,0.16,0,0}}},
{"Paint:662043",-0.217,1.044,-0.091,0.675,0.767,0.638,{{"spin",0,1,0,-0.217,-0.697,-0.032,0.16,0,0}}},
{"Paint:17152F",-0.217,0.868,0.27,0.318,0.125,0.053,{{"spin",0,1,0,-0.217,-0.697,-0.032,0.16,0,0}}},
}
M.musicbox_grandpa = {
{"Metal:FFB52E",-0.556,3.574,-0.114,5.992,7.148,4.003},
{"Paint:652F23",0,2.892,0,5.026,5.068,3.92},
{"Paint:17152F",0,1.269,1.856,3.823,0.732,0.427},
{"Paint:FFF3DC",0,1.139,1.985,3.47,0.244,0.651},
{"Metal:FFB52E",2.809,1.253,0,1.226,1.171,0.244,{{"spin",1,0,0,2.294,1.253,0,0.14,0,0}}},
{"Neon:FFD04A",-1.773,5.71,-0.474,3.376,2.764,2.575},
{"Paint:17152F",0,2.131,0.244,3.253,0.171,3.253,{{"spin",0,1,0,0,2.131,0.244,0.32,0,0}}},
{"Metal:FFB52E",0,2.229,0.244,3.035,0.104,3.035,{{"spin",0,1,0,0,2.131,0.244,0.32,0,0}}},
{"Metal:FFB52E",0.251,3.25,0.929,1.284,1.978,1.326,{{"swing",0,0,1,0.26,2.31,0.455,0.13,0.8,0}}},
{"Paint:17152F",0.26,4.053,0.492,3.038,3.486,1.781,{{"swing",0,0,1,0.26,2.31,0.455,0.13,0.8,0}}},
{"Paint:FFF3DC",0.244,3.555,0.794,1.627,2.328,1.214,{{"swing",0,0,1,0.26,2.31,0.455,0.13,0.8,0}}},
{"Paint:E2355A",0.434,4.322,0.621,1.19,1.947,1.503,{{"swing",0,0,1,0.26,2.31,0.455,0.13,0.8,0}}},
{"Neon:FFD04A",0.058,4.156,0.41,4.922,2.395,0.982,{{"bob",0,1,0,0,0,0,0.138,0.62,0}}},
}
M.musicbox_pirate = {
{"Metal:FFB52E",0,3.673,-1.04,6.028,7.347,6.524},
{"Paint:055172",0,2.852,-1.085,5.58,5.052,6.508},
{"Paint:652F23",0,3.787,-1.006,5.723,3.4,6.003},
{"Metal:FFB52E",3.436,1.161,0,1.536,1.466,0.305,{{"spin",1,0,0,2.79,1.161,0,0.14,0,0}}},
{"Paint:FFF3DC",0.142,3.679,0.471,5.205,6.444,4.514},
{"Paint:17152F",-0.125,3.86,0.787,4.715,6.778,4.036},
{"Neon:73FFDA",0,3.279,-4.182,1.409,1.389,0.601},
{"Paint:FF4857",-0.006,4.256,0.669,4.695,3.177,4.035},
{"Paint:FF4857",-1.808,4.106,0.662,1.661,1.518,0.989,{{"swing",0,0,1,-1.079,3.706,0.468,0.133,0.83,-1}}},
{"Metal:FFB52E",-2.761,5.338,0.979,1.271,2.205,0.506,{{"swing",0,0,1,-1.079,3.706,0.468,0.133,0.83,-1}}},
{"Paint:FF4857",1.808,4.106,0.662,1.661,1.518,0.989,{{"swing",0,0,1,1.079,3.706,0.468,0.133,0.83,1}}},
{"Metal:FFB52E",2.761,5.338,0.979,1.271,2.205,0.506,{{"swing",0,0,1,1.079,3.706,0.468,0.133,0.83,1}}},
{"Neon:73FFDA",0.065,3.817,1.466,6.735,0.989,0.403,{{"bob",0,1,0,0,0,0,0.173,0.62,0}}},
}
M.musicbox_castle = {
{"Paint:372078",0,3.493,0,6.608,6.986,6.608},
{"Metal:FFB52E",0,4.075,0,6.799,7.213,6.799},
{"Paint:FFF3DC",0,2.936,0,6.34,4.631,6.34},
{"Paint:B31654",0,4.54,0,6.493,5.853,6.493},
{"Paint:FF649D",0,4.041,0,6.829,6.393,6.272},
{"Neon:5FE8FF",0,3.634,0,6.104,5.579,5.731},
{"Metal:FFB52E",3.53,1.027,0,1.31,1.251,0.261,{{"spin",1,0,0,2.979,1.027,0,0.14,0,0}}},
{"Paint:372078",0,4.241,0.542,3.8,4.872,3.8,{{"spin",0,1,0,0,1.967,0.542,0.128,0,0}}},
{"Metal:FFB52E",0,4.498,0.542,3.625,4.925,3.625,{{"spin",0,1,0,0,1.967,0.542,0.128,0,0}}},
{"Paint:FFBF92",0,4.254,0.59,3.496,4.345,1.393,{{"spin",0,1,0,0,1.967,0.542,0.128,0,0}}},
{"Paint:B31654",0,3.742,0.542,3.017,3.627,3.017,{{"spin",0,1,0,0,1.967,0.542,0.128,0,0}}},
{"Neon:5FE8FF",0,5.071,0.542,2.543,3.944,2.663,{{"spin",0,1,0,0,1.967,0.542,0.128,0,0}}},
{"Neon:5FE8FF",0.077,6.492,1.447,4.559,0.852,0.234,{{"bob",0,1,0,0,0,0,0.162,0.62,0}}},
}
M.musicbox_pharaoh = {
{"Metal:FFB52E",0,2.4,0,4.691,4.8,3.8},
{"Paint:1637A2",0,1.871,-0.022,4.527,3.698,3.89},
{"Neon:73FFDA",0,1.939,-0.221,3.429,3.234,3.87},
{"Metal:FFB52E",2.017,0.463,0,0.929,0.887,0.185,{{"spin",1,0,0,1.626,0.463,0,0.14,0,0}}},
{"Paint:17152F",0,0.998,0,2.915,0.197,2.915},
{"Neon:FFD04A",0,3.261,-1.435,2.198,2.198,0.184},
{"Paint:2CC8BE",0,2.446,-0.711,4.705,2.251,0.362},
{"Paint:17152F",-0.008,3.049,0.376,2.09,3.908,1.819,{{"swing",0,1,0,0,1.153,0.24,0.381,0.283,0}}},
{"Metal:FFB52E",0,2.907,0.334,2.502,3.519,2.001,{{"swing",0,1,0,0,1.153,0.24,0.381,0.283,0}}},
{"Paint:1637A2",0,2.7,0.24,2.593,1.442,1.365,{{"swing",0,1,0,0,1.153,0.24,0.381,0.283,0}}},
{"Neon:73FFDA",-0.057,3.037,1.042,1.092,1.922,0.557,{{"swing",0,1,0,0,1.153,0.24,0.381,0.283,0}}},
{"Neon:73FFDA",-0.025,4.359,0.285,4.151,0.558,0.354,{{"bob",0,1,0,0,0,0,0.105,0.62,0}}},
}
M.musicbox_ice = {
{"Paint:3154C6",0,2.553,-0.441,6.793,5.103,6.237},
{"Metal:DCE4F2",0,0.631,0,5.451,0.195,5.451},
{"Paint:32BCEE",0,2.471,-0.349,5.842,3.532,6.264},
{"Paint:F4FAFF",0,1.194,0,5.884,0.834,5.884},
{"Metal:DCE4F2",3.156,0.988,0,1.337,1.277,0.266,{{"spin",1,0,0,2.594,0.988,0,0.14,0,0}}},
{"Gem:86DEFF",0,0.875,0,5.961,1.193,5.961},
{"Gem:86DEFF",0,3.423,0.562,6.095,3.697,3.777,{{"swing",0,1,0,0,1.662,0.562,0.543,0.217,0}}},
{"Paint:F4FAFF",0,3.815,0.537,5.659,4.304,3.366,{{"swing",0,1,0,0,1.662,0.562,0.543,0.217,0}}},
{"Paint:17152F",-0.641,5.451,1.749,0.594,0.323,0.731,{{"swing",0,1,0,0,1.662,0.562,0.543,0.217,0}}},
{"Metal:FFB52E",-0.126,4.88,1.6,2.208,2.629,1.224,{{"swing",0,1,0,0,1.662,0.562,0.543,0.217,0}}},
{"Neon:5FE8FF",-0.035,4.81,1.554,1.377,2.875,0.958,{{"swing",0,1,0,0,1.662,0.562,0.543,0.217,0}}},
{"Neon:5FE8FF",-0.225,6.239,0,5.218,1.18,0.285,{{"bob",0,1,0,0,0,0,0.151,0.62,0}}},
}
M.musicbox_dino = {
{"Paint:08724A",0,3.469,0,6.773,6.939,5.929},
{"Metal:FFB52E",0,2.018,0.001,5.125,3.113,5.126},
{"Paint:FFF3DC",0,3.851,0,5.576,6.72,5.576},
{"Metal:FFB52E",3.282,1.505,0,1.44,1.375,0.286,{{"spin",1,0,0,2.677,1.505,0,0.14,0,0}}},
{"Paint:FF8222",0,4.415,0,5.732,6.181,5.732},
{"Paint:90D82F",0,3.294,0,6.482,6.262,7.403},
{"Paint:E2355A",0,2.931,1.62,1.638,1.218,1.767},
{"Neon:FFD04A",-0.005,4.896,0.773,4.194,4.756,3.534},
{"Paint:17152F",0.024,5.019,0.936,2.293,1.05,0.474},
{"Paint:90D82F",-1.31,3.334,0.846,0.744,0.863,1.249,{{"swing",1,0,0,-1.022,3.641,0.516,0.314,1.32,-1.571}}},
{"Paint:652F23",-0.842,3.625,1.44,1.331,0.954,1.295,{{"swing",1,0,0,-1.022,3.641,0.516,0.314,1.32,-1.571}}},
{"Paint:90D82F",1.287,3.334,0.846,0.744,0.863,1.249,{{"swing",1,0,0,1.022,3.641,0.516,0.314,1.32,1.571}}},
{"Paint:652F23",0.835,3.625,1.44,1.345,0.954,1.295,{{"swing",1,0,0,1.022,3.641,0.516,0.314,1.32,1.571}}},
{"Neon:FFD04A",-0.026,4.317,1.12,6.163,1.071,0.465,{{"bob",0,1,0,0,0,0,0.162,0.62,0}}},
}
M.musicbox_lava = {
{"Paint:302037",0,3.525,0,6.055,7.05,6.23},
{"Neon:FF6A1A",0,3.389,0,5.796,6.059,6.094},
{"Neon:FFD04A",0,4.197,0,5.907,6.873,5.617},
{"Paint:9B2439",0,1.65,0,5.901,0.275,6.205},
{"Metal:FFB52E",3.281,1.069,0,1.392,1.329,0.277,{{"spin",1,0,0,2.696,1.069,0,0.14,0,0}}},
{"Metal:FFB52E",0,4.657,-1.466,5.998,4.947,1.619},
{"Metal:FFB52E",0,3.822,0.402,3.51,3.786,3.51,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Paint:FF4322",0,4.693,0.426,6.67,5.16,2.778,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Neon:FF6A1A",0,5.635,0.406,6.81,4.467,0.959,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Neon:FFD04A",0,5.076,1.189,5.209,2.943,1.554,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Paint:17152F",0,5.592,1.154,1.182,0.476,0.243,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Paint:FFF3DC",-0.012,5.619,1.243,1.081,0.246,0.11,{{"swing",0,1,0,0,1.94,0.402,0.299,0.34,0}}},
{"Paint:FFF3DC",0,1.949,2.609,3.848,0.216,1.262},
{"Neon:FFD04A",-0.13,2.898,1.421,5.658,0.935,0.437,{{"bob",0,1,0,0,0,0,0.157,0.62,0}}},
}
M.musicbox_space = {
{"Paint:231C52",0,0.818,0,6.162,1.636,6.162},
{"Neon:5FE8FF",0,0.946,-0.029,5.81,1.422,5.867},
{"Paint:662AC0",0,1.071,0,6.121,1.349,6.121},
{"Neon:FF6AD0",0,1.271,0,6.25,0.143,6.25},
{"Metal:DCE4F2",3.316,0.968,0,1.383,1.32,0.275,{{"spin",1,0,0,2.734,0.968,0,0.14,0,0}}},
{"Metal:DCE4F2",0,1.341,0.151,5.934,1.333,5.785},
{"Metal:DCE4F2",0.003,2.016,0.527,4.695,0.622,4.202,{{"spin",0,1,0,0,1.682,0,0.113,0,0}}},
{"Neon:5FE8FF",-0.009,2.124,0.541,4.335,0.601,3.841,{{"spin",0,1,0,0,1.682,0,0.113,0,0}}},
{"Neon:FFD04A",-0.038,4.479,0.613,5.223,5.299,2.321,{{"swing",0,0,1,0,4.482,0,0.126,0.317,0}}},
{"Paint:662AC0",0.278,4.346,0.194,4.549,3.817,1.647,{{"swing",0,0,1,0,4.482,0,0.126,0.317,0}}},
{"Neon:FF6AD0",-0.247,4.528,0.486,3.145,3.819,2.431,{{"swing",0,0,1,0,4.482,0,0.126,0.317,0}}},
{"Paint:CA96FF",0.187,4.118,0.654,3.604,3.38,2.127,{{"swing",0,0,1,0,4.482,0,0.126,0.317,0}}},
{"Paint:231C52",-0.345,3.991,1.43,2.631,0.925,0.757,{{"swing",0,0,1,0,4.482,0,0.126,0.317,0}}},
{"Neon:5FE8FF",-0.046,5.502,0.336,6.092,1.187,0.685,{{"bob",0,1,0,0,0,0,0.156,0.62,0}}},
}
M.genie = {
{"Metal:FFB52E",-0.069,-0.441,0,2.863,1.21,1.73},
{"Paint:5724AC",-0.175,-0.452,0,1.619,1.028,1.619},
{"Neon:5FE8FF",0.181,-0.145,0,2.259,0.769,1.787},
{"Neon:5FE8FF",1.001,0.466,0,0.998,1.161,0.321,{{"swing",0,0,1,1.151,-0.109,0,0.12,0.53,0}}},
}
M.genie_grandpa = {
{"Metal:FFB52E",0.502,1.483,0,7.412,2.965,3.914},
{"Paint:913D28",0,1.236,0,3.735,1.759,3.735},
{"Neon:FFD04A",1.121,1.745,0,5.251,2.726,2.895},
{"Paint:FFF3DC",0,1.405,0,1.554,1.554,3.851},
{"Paint:191735",0,1.405,0,1.402,1.402,3.967},
{"Paint:913D28",-0.142,1.613,-2.016,0.509,0.641,0.193,{{"spin",0,0,-1,0,1.405,-2.016,-0.16,0,0}}},
{"Paint:913D28",0.142,1.613,2.016,0.509,0.641,0.193,{{"spin",0,0,1,0,1.405,2.016,-0.16,0,0}}},
{"Paint:EE8D39",0.554,4.76,0.137,5.941,5.058,2.86,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Neon:FFD04A",0.475,4.994,0.201,7.363,5.465,2.076,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Paint:913D28",0,5.007,-0.154,5.547,2.873,2.423,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Paint:FFF3DC",0,5.256,0.691,3.084,3.14,1.846,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Metal:FFB52E",-0.002,6.774,0.351,2.846,3.235,2.835,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Paint:E2355A",-0.25,6.134,0.233,1.888,3.079,2.35,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
{"Paint:191735",-0.206,6.869,0.087,2.748,2.886,2.95,{{"swing",0,0,1,3.206,2.264,0,0.043,0.39,0}}},
}
M.genie_pirate = {
{"Paint:087987",0,0.398,0.099,4.422,0.796,4.424},
{"Paint:2CC8BE",0,0.849,-0.105,4.422,1.568,4.412},
{"Paint:612B46",0.497,1.41,0,5.577,1.714,3.269},
{"Metal:FFB52E",0.127,2.045,0,7.057,2.252,3.462},
{"Neon:FFD04A",1.599,2.551,0,3.864,1.01,0.78},
{"Paint:8435CF",0.074,4.68,-0.044,6.783,4.974,3.967,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
{"Paint:FF82C0",0.467,4.31,0.117,7.24,4.172,3.709,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
{"Paint:191735",0.089,6.582,0.266,4.546,3.157,3.295,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
{"Paint:FFF3DC",-0.009,6.501,1.435,1.793,2.431,0.784,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
{"Paint:E2355A",0,6.452,0,3.362,0.912,2.99,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
{"Metal:FFB52E",0.076,7.346,-0.088,4.407,1.628,2.829,{{"swing",0,0,1,3.153,2.227,0,0.043,0.39,0}}},
}
M.genie_castle = {
{"Paint:A61D52",-0.698,1.719,0,4.951,3.438,3.555},
{"Metal:FFB52E",0.872,2.006,0,5.621,3.356,3.877},
{"Paint:FFF3DC",0.73,1.531,0,5.16,1.948,3.7},
{"Neon:FF6AD0",0.845,2.006,0,5.423,2.145,3.732},
{"Paint:FD4D88",0.659,4.699,0,5.665,4.978,2.723,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
{"Neon:FF6AD0",0.471,4.958,0.301,7.294,5.435,2.26,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
{"Paint:A61D52",-2.151,5.698,-0.344,2.663,2.792,0.254,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0},{"flap",0,1,0,-0.868,4.584,-0.344,-0.29,0.58,0}}},
{"Paint:FD4D88",-2.124,5.849,-0.334,2.693,2.59,0.42,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0},{"flap",0,1,0,-0.868,4.584,-0.344,-0.29,0.58,0}}},
{"Metal:FFB52E",0,7.1,0,2.962,1.645,1.726,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
{"Paint:A61D52",2.151,5.698,-0.344,2.663,2.792,0.254,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0},{"flap",0,1,0,0.868,4.584,-0.344,0.29,0.58,0}}},
{"Paint:FD4D88",2.124,5.849,-0.334,2.693,2.59,0.42,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0},{"flap",0,1,0,0.868,4.584,-0.344,0.29,0.58,0}}},
{"Paint:FFF3DC",0,4.869,0.884,2.344,2.6,2.128,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
{"Paint:191735",0,5.861,1.189,2.246,0.927,0.474,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
{"Paint:A61D52",0,6.08,1.454,1.215,1.652,1.009,{{"swing",0,0,1,3.176,2.243,0,0.043,0.39,0}}},
}
M.genie_pharaoh = {
{"Metal:FFB52E",0.067,1.425,0,6.371,2.845,4.096},
{"Paint:1845C2",0.9,1.346,0,5.437,2.2,3.636},
{"Neon:FFD04A",1.619,2.412,0,3.753,1.226,4.264},
{"Paint:2CC8BE",0,1.462,0,3.24,0.861,4.347},
{"Paint:2CC8BE",1.35,3.727,0.364,4.162,3.11,2.594,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Neon:FFD04A",0.463,3.522,0,7.168,2.641,1.635,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Paint:191735",0,5.702,0.566,3.747,4.868,2.997,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Paint:1845C2",0,5.409,-0.033,4.221,3.232,3.04,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Metal:FFB52E",0,5.612,0.262,4.064,4.2,3.727,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Paint:FFF3DC",-0.009,5.485,1.536,1.808,0.426,0.183,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0}}},
{"Neon:FFD04A",0,6.811,1.361,0.821,0.821,0.154,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0},{"spin",0,0,1,0,6.811,1.361,0.075,0,0}}},
{"Metal:FFB52E",0,6.811,1.361,1.5,1.5,0.144,{{"swing",0,0,1,3.121,2.204,0,0.043,0.39,0},{"spin",0,0,1,0,6.811,1.361,0.075,0,0}}},
}
M.genie_ice = {
{"Paint:2644AD",0,0.967,0,3.31,1.935,3.766},
{"Paint:51CFFF",0.677,1.054,-0.079,4.786,2.128,3.59},
{"Paint:F4FAFF",0.236,1.34,0,6.358,2.696,3.596},
{"Neon:5FE8FF",1.141,1.433,0,4.316,2.844,3.982},
{"Paint:51CFFF",0.057,4.591,-0.284,6.362,5.083,3.132,{{"swing",0,0,1,2.946,2.08,0,0.043,0.39,0}}},
{"Neon:69FFCF",0.437,4.559,-0.441,6.765,4.962,3.424,{{"swing",0,0,1,2.946,2.08,0,0.043,0.39,0}}},
{"Paint:2644AD",0,4.96,-0.118,7.073,2.762,2.578,{{"swing",0,0,1,2.946,2.08,0,0.043,0.39,0}}},
{"Paint:F4FAFF",0,5.672,-0.247,6.839,5.3,3.613,{{"swing",0,0,1,2.946,2.08,0,0.043,0.39,0}}},
{"Paint:191735",0,5.207,1.256,1.828,0.85,0.749,{{"swing",0,0,1,2.946,2.08,0,0.043,0.39,0}}},
}
M.genie_dino = {
{"Paint:612B46",0,0.421,0.036,3.549,0.843,3.512},
{"Paint:097953",-0.445,1.443,0.06,5.048,2.537,4.095},
{"Paint:FF9726",0.679,1.414,0,4.836,1.835,3.478},
{"Paint:FFF3DC",0.807,1.584,0,5.277,1.679,3.852},
{"Neon:FFD04A",1.543,2.311,0,3.57,0.765,0.735},
{"Paint:7CCB3F",-2.22,2.611,0,1.334,0.96,0.389},
{"Paint:7CCB3F",0.618,4.803,0.506,5.299,5.47,3.335,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
{"Neon:FFD04A",0.44,3.354,0,6.825,2.515,1.552,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
{"Paint:FFF3DC",0,5.615,0.597,5.244,4.759,3.152,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
{"Paint:097953",0,5.742,0.539,4.538,3.816,3.261,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
{"Paint:FF9726",0,5.823,0.561,4.143,2.97,2.003,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
{"Paint:191735",0,5.439,1.334,2.24,0.871,0.446,{{"swing",0,0,1,2.972,2.099,0,0.043,0.39,0}}},
}
M.genie_lava = {
{"Neon:FF6A1A",0,1.052,0,3.628,2.105,3.815},
{"Paint:382244",0.069,1.395,0.016,6.511,3.029,4.308},
{"Neon:FFD04A",0.852,2.175,0,5.441,1.832,3.93},
{"Metal:FFB52E",3.194,2.055,0,1.007,0.889,1.085},
{"Paint:FC3825",0,1.501,0,3.669,0.855,3.857},
{"Paint:FC3825",0.144,4.894,-0.111,6.723,5.349,2.617,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Neon:FFD04A",0.366,5.117,-0.051,7.539,5.735,2.703,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Neon:FF6A1A",0,6.078,0.003,6.505,2.829,2.727,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Metal:FFB52E",0,5.136,0.497,6.137,3.33,2.726,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Paint:191735",0,5.661,1.139,2.014,0.869,0.444,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Paint:FFF3DC",-0.009,5.727,1.311,1.849,0.445,0.191,{{"swing",0,0,1,3.19,2.253,0,0.043,0.39,0}}},
{"Neon:FFD04A",0,2.085,0.067,4.552,1.407,4.486,{{"spin",0,1,0,0,1.151,0,0.091,0,0}}},
}
M.genie_space = {
{"Paint:4324AB",0.685,1.244,0,5.192,2.488,3.763},
{"Neon:5FE8FF",0.773,1.33,0,5.507,2.381,3.962},
{"Neon:FF6AD0",-0.86,1.898,0,4.573,2.168,2.854},
{"Metal:DCE4F2",3.153,2.029,0,0.995,0.877,1.071},
{"Neon:5FE8FF",0.056,0.665,0,5.183,0.825,5.031,{{"spin",0,0.992,0.126,0,0.636,0,0.089,0,0}}},
{"Neon:FF6AD0",0,0.533,0.043,5.678,1.089,5.72,{{"spin",0,0.992,0.126,0,0.636,0,0.089,0,0}}},
{"Paint:4324AB",0.805,5.135,-0.268,5.315,5.889,2.771,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Neon:5FE8FF",0.467,4.041,0.602,7.231,3.64,2.847,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Neon:FF6AD0",-0.593,5.866,0.433,5.471,3.807,3.261,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Neon:FFD04A",-1.244,6.267,0.004,3.513,1.751,3.591,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Metal:DCE4F2",0,5.534,0.242,3.831,4.065,3.646,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Paint:191735",0,5.86,0.659,3.467,2.873,2.725,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0}}},
{"Neon:FF6AD0",2.725,7.22,0,1.058,1.058,1.058,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0},{"bob",0,1,0,0,6.136,0,0.198,0.472,0}}},
{"Neon:FFD04A",2.725,7.22,0,1.577,1.004,1.598,{{"swing",0,0,1,3.149,2.224,0,0.043,0.39,0},{"bob",0,1,0,0,6.136,0,0.198,0.472,0}}},
}
M.dragon = {
{"Paint:2CC8BE",0.163,-0.174,-0.07,2.026,2.03,1.84},
{"Paint:FFF3DC",0.02,-0.487,0.368,0.757,1.147,0.9},
{"Metal:FFB52E",0.002,0.063,0.069,1.141,2.238,0.994},
{"Paint:19142F",0.103,0.313,0.573,0.984,0.634,0.557},
{"Paint:FF476A",0.414,0.215,0.029,1.675,1.596,1.294},
{"Neon:FFFFFF",0.089,0.506,0.539,0.89,0.176,0.201},
{"Paint:FF476A",-0.863,0.092,-0.511,1.179,0.94,0.275,{{"flap",0,1,0,-0.278,-0.283,-0.395,0.18,0.68,3.142}}},
{"Metal:FFB52E",-0.852,0.138,-0.507,1.208,0.922,0.303,{{"flap",0,1,0,-0.278,-0.283,-0.395,0.18,0.68,3.142}}},
{"Paint:FF476A",0.863,0.092,-0.511,1.179,0.94,0.275,{{"flap",0,1,0,0.278,-0.283,-0.395,0.18,0.68,0}}},
{"Metal:FFB52E",0.852,0.138,-0.507,1.208,0.922,0.303,{{"flap",0,1,0,0.278,-0.283,-0.395,0.18,0.68,0}}},
}
M.dragon_grandpa = {
{"Metal:D8963A",0,2.507,0,7.584,5.014,4.898},
{"Paint:552337",0,3.227,0,4.408,5.468,4.408},
{"Neon:72FFDD",0,3.204,0,6.867,5.35,4.504},
{"Paint:DA6932",0.345,3.383,0.17,4.987,4.89,4.502},
{"Paint:19142F",0.221,3.876,1.767,2.375,2.888,1.313},
{"Neon:FFFFFF",0.24,5.177,1.633,2.347,1.248,0.914},
{"Paint:FFF3DC",-0.003,3.95,0.88,3.232,5.404,2.911},
{"Metal:FFB52E",0,3.746,0.046,7.093,4.447,3.914},
{"Paint:19142F",0,2.693,1.884,0.076,0.662,0.144,{{"spin",0,0.12,0.993,0,2.485,1.909,-0.22,0,0}}},
{"Paint:552337",-1.665,3.392,-0.557,1.33,1.327,0.469,{{"spin",-0.179,0,0.984,-1.665,3.392,-0.594,-0.11,0,0}}},
{"Metal:FFB52E",-1.684,3.392,-0.488,0.554,0.533,0.203,{{"spin",-0.179,0,0.984,-1.665,3.392,-0.594,-0.11,0,0}}},
{"Paint:552337",1.665,3.392,-0.557,1.332,1.297,0.47,{{"spin",0.179,0,0.984,1.665,3.392,-0.594,0.11,0,0}}},
{"Metal:FFB52E",1.684,3.392,-0.488,0.554,0.533,0.203,{{"spin",0.179,0,0.984,1.665,3.392,-0.594,0.11,0,0}}},
}
M.dragon_pirate = {
{"Paint:07658A",0,1.868,0,7.385,3.737,4.328},
{"Paint:843334",0,0.876,0,3.901,1.305,3.692},
{"Metal:FFB52E",0,3.297,0.107,7.401,5.931,4.112},
{"Paint:19142F",0.301,3.413,0.348,4.319,5.724,4.02},
{"Neon:5FE8FF",0.201,2.684,1.532,2.361,3.884,1.206},
{"Paint:EE3248",0.036,2.754,0.336,4.084,4.684,4.015},
{"Neon:FFFFFF",0.276,4.17,1.685,2.199,0.744,0.644},
{"Paint:FFF3DC",0.783,3.508,1.186,4.08,5.667,2.168},
{"Paint:07658A",0,1.078,1.168,6.025,1.908,1.393,{{"bob",0,1,0,0,0,0,0.102,0.59,0}}},
{"Neon:5FE8FF",0,1.222,1.305,6.129,1.803,1.337,{{"bob",0,1,0,0,0,0,0.102,0.59,0}}},
{"Paint:FFF3DC",0,2.095,0.734,6.6,0.895,0.197,{{"bob",0,1,0,0,0,0,0.102,0.59,0}}},
}
M.dragon_castle = {
{"Paint:FFDFCC",0,1.269,0,3.657,2.538,3.657},
{"Paint:58213A",0,2.315,0,3.234,2.86,3.234},
{"Metal:FFB52E",0,3.266,0,7.328,6.256,3.771},
{"Neon:FFD04A",0,3.522,0,6.35,4.76,3.403},
{"Paint:AD61F6",-0.139,3.083,-0.052,3.73,5.145,4.007},
{"Paint:19142F",0.186,4.559,1.385,2.064,1.368,1.135},
{"Neon:FFFFFF",0.201,4.857,1.376,2.045,0.667,0.582},
{"Paint:FFF3DC",-0.019,4.471,0.619,2.862,3.874,2.514},
{"Paint:E2355A",0,4.819,-0.15,7.321,3.256,2.319},
{"Paint:E2355A",0,1.24,1.993,1.312,1.381,0.368,{{"spin",0,0,1,0,1.24,1.993,0.053,0,0}}},
{"Paint:FF476A",0,1.24,2.163,0.995,0.977,0.368,{{"spin",0,0,1,0,1.24,1.993,0.053,0,0}}},
{"Neon:FFD04A",0,1.24,2.314,0.478,0.478,0.371,{{"spin",0,0,1,0,1.24,1.993,0.053,0,0}}},
}
M.dragon_pharaoh = {
{"Metal:FFB52E",0.348,3.525,-0.008,5.32,7.049,4.676},
{"Paint:1F3FB8",0,3.306,0,4.238,6.003,4.308},
{"Neon:72FFDD",0,3.107,0,4.448,5.595,4.518},
{"Paint:263362",0.593,3.659,0.19,4.478,5.707,4.534},
{"Paint:19142F",0.124,4.385,1.846,2.392,1.45,1.24},
{"Neon:FFFFFF",0.137,4.755,1.788,2.347,0.586,0.472},
{"Paint:FFF3DC",0.192,3.684,2.161,1.29,0.274,0.311},
{"Neon:FFD04A",0.005,6.332,0.464,1.193,1.164,0.451},
{"Paint:1F3FB8",-2.156,4.336,-0.964,2.952,4.381,1.104,{{"flap",0,1,0,-0.791,2.659,-0.522,0.134,0.42,3.142}}},
{"Neon:72FFDD",-2.218,4.243,-0.833,2.078,3.749,0.86,{{"flap",0,1,0,-0.791,2.659,-0.522,0.134,0.42,3.142}}},
{"Metal:FFB52E",-2.172,4.258,-0.738,2.966,3.607,1.382,{{"flap",0,1,0,-0.791,2.659,-0.522,0.134,0.42,3.142}}},
{"Paint:1F3FB8",2.156,4.336,-0.964,2.952,4.381,1.104,{{"flap",0,1,0,0.791,2.659,-0.522,0.134,0.42,0}}},
{"Neon:72FFDD",2.218,4.243,-0.833,2.078,3.749,0.86,{{"flap",0,1,0,0.791,2.659,-0.522,0.134,0.42,0}}},
{"Metal:FFB52E",2.172,4.258,-0.738,2.966,3.607,1.382,{{"flap",0,1,0,0.791,2.659,-0.522,0.134,0.42,0}}},
}
M.dragon_ice = {
{"Paint:4775D9",0,0.903,0.019,4.113,1.806,4.138},
{"Gem:86DEFF",-0.061,1.145,0.029,4.069,1.879,3.945},
{"Neon:55FFE3",0,0.845,0.031,4.183,1.316,4.153},
{"Paint:F4FAFF",0.021,0.642,0,4.39,0.519,4.437},
{"Paint:F4FAFF",0.354,4.813,0.167,4.618,4.586,4.24,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Paint:4775D9",0,5.582,0.075,6.877,5.542,3.635,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Paint:19142F",0.232,5.919,1.667,2.215,1.462,1.269,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Neon:FFFFFF",0.273,6.22,1.643,2.138,0.751,0.628,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Paint:FFF3DC",0.287,5.232,2.018,1.193,0.378,0.396,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Gem:86DEFF",0,5.745,-0.262,6.963,5.102,3.887,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Neon:55FFE3",0,5.694,-0.884,6.279,3.368,1.078,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0}}},
{"Neon:FFFFFF",0,3.996,1.467,1.418,1.582,0.131,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0},{"spin",0,0,1,0,3.996,1.467,0.113,0,0}}},
{"Neon:55FFE3",0,3.996,1.495,1.675,1.934,0.428,{{"bob",0,1,0,0,2.583,0,0.175,0.507,0},{"spin",0,0,1,0,3.996,1.467,0.113,0,0}}},
}
M.dragon_dino = {
{"Paint:58213A",0,0.383,0.043,4.184,0.766,4.142},
{"Paint:A9DF40",0.073,3.498,0.041,4.864,6.159,5.558},
{"Paint:138F66",0.081,3.422,0.037,5.436,6.579,4.973},
{"Paint:FF9725",0.02,3.21,0.619,2.858,4.533,3.281},
{"Paint:19142F",0.199,4.3,1.651,2.217,1.475,1.219},
{"Neon:FFFFFF",0.215,4.619,1.642,2.198,0.724,0.625},
{"Paint:FFF3DC",-0.127,3.779,0.244,5.354,6.503,3.869},
{"Paint:FF476A",-2.159,3.09,-0.83,3.085,1.567,0.702,{{"flap",0,1,0,-0.626,2.949,-0.527,0.18,0.68,3.142}}},
{"Paint:58213A",-2.146,3.119,-0.822,3.13,1.667,0.765,{{"flap",0,1,0,-0.626,2.949,-0.527,0.18,0.68,3.142}}},
{"Paint:FF476A",2.159,3.09,-0.83,3.085,1.567,0.702,{{"flap",0,1,0,0.626,2.949,-0.527,0.18,0.68,0}}},
{"Paint:58213A",2.146,3.119,-0.822,3.13,1.667,0.765,{{"flap",0,1,0,0.626,2.949,-0.527,0.18,0.68,0}}},
{"Neon:FFD04A",0,0.287,0.042,4.324,0.303,4.282},
{"Neon:FFD04A",-2.41,2.587,1.203,0.794,0.833,0.185,{{"bob",0,1,0,-2.323,2.481,1.203,0.163,0.7,-1}}},
{"Neon:FFD04A",2.41,2.587,1.203,0.794,0.833,0.185,{{"bob",0,1,0,2.323,2.481,1.203,0.163,0.7,1}}},
}
M.dragon_lava = {
{"Neon:FF6A1A",0.136,2.951,0,4.991,5.901,4.718},
{"Paint:382944",0.091,2.55,0,4.819,5.095,4.585},
{"Paint:D6273B",0,3.17,0,4.139,5.418,3.87},
{"Paint:19142F",0.195,3.992,1.521,2.041,1.291,1.134},
{"Neon:FFFFFF",0.213,4.303,1.509,2.013,0.563,0.577},
{"Paint:FFF3DC",-0.137,3.692,0.75,3.908,5.055,2.524},
{"Neon:FF6A1A",-2.074,4.338,-0.781,3.021,3.265,0.715,{{"flap",0,1,0,-0.576,2.766,-0.485,0.18,0.68,3.142}}},
{"Paint:382944",-2.034,4.402,-0.757,3.107,3.329,0.767,{{"flap",0,1,0,-0.576,2.766,-0.485,0.18,0.68,3.142}}},
{"Neon:FFD04A",-2.233,4.311,-0.826,1.722,2.453,0.367,{{"flap",0,1,0,-0.576,2.766,-0.485,0.18,0.68,3.142}}},
{"Neon:FF6A1A",2.074,4.338,-0.781,3.021,3.265,0.715,{{"flap",0,1,0,0.576,2.766,-0.485,0.18,0.68,0}}},
{"Paint:382944",2.034,4.402,-0.757,3.107,3.329,0.767,{{"flap",0,1,0,0.576,2.766,-0.485,0.18,0.68,0}}},
{"Neon:FFD04A",2.233,4.311,-0.826,1.722,2.453,0.367,{{"flap",0,1,0,0.576,2.766,-0.485,0.18,0.68,0}}},
{"Neon:FF6A1A",0,2.202,1.466,1.477,1.409,0.536,{{"bob",0,1,0,0,2.322,1.466,0.089,0.85,0}}},
{"Neon:FFD04A",0.025,2.3,1.623,2.138,1.734,0.469,{{"bob",0,1,0,0,2.322,1.466,0.089,0.85,0}}},
}
M.dragon_space = {
{"Neon:FF6AD0",0,1.859,0,5.728,2.461,5.813,{{"spin",-0.29,0.93,0.228,0,1.859,0,0.047,0,0}}},
{"Neon:5FE8FF",0.032,1.814,0.057,6.555,2.67,6.702,{{"spin",-0.29,0.93,0.228,0,1.859,0,0.047,0,0}}},
{"Neon:FFD04A",-0.179,1.879,-0.154,6.247,2.722,6.243,{{"spin",-0.29,0.93,0.228,0,1.859,0,0.047,0,0}}},
{"Paint:37238D",0.514,4.2,-0.131,5.551,8.4,4.561},
{"Neon:FFD04A",0,3.678,0.149,4.677,3.715,4.36},
{"Neon:5FE8FF",0.195,4.972,-0.164,4.994,5.978,4.269},
{"Paint:FFF3DC",-0.212,4.664,0.032,4.953,3.711,4.396},
{"Paint:BA89FF",-0.365,4.022,0.053,6.116,3.382,4.439},
{"Paint:19142F",-1.434,4.365,1.687,2.255,1.074,1.199},
{"Paint:FF476A",-1.535,4.194,1.231,2.585,0.57,0.738},
{"Neon:FF6AD0",-1.485,5.397,-0.053,0.664,1.333,1.856},
{"Neon:FFFFFF",1.624,6.69,-0.58,2.465,2.872,0.508},
{"Neon:FFD04A",-1.894,6.244,-1.323,1.995,2.028,0.379,{{"bob",0,1,0,0,0,-1.323,0.125,0.384,0}}},
{"Neon:FFFFFF",-1.388,6.337,-1.271,4.115,1.982,0.159,{{"bob",0,1,0,0,0,-1.323,0.125,0.384,0}}},
}
M.mask = {
{"Paint:7921CA",0,-0.443,0.324,2.945,1.339,0.899},
{"Metal:FFB52E",0,-0.451,0.007,3,1.418,1.915},
{"Paint:7921CA",0,0.479,0.19,1.827,1.41,0.233,{{"swing",0,0,1,0,-0.21,0.249,0.1,0.66,0}}},
{"Metal:FFB52E",0,0.378,0.264,1.581,1.237,0.534,{{"swing",0,0,1,0,-0.21,0.249,0.1,0.66,0}}},
{"Neon:FF6AD0",0,0.43,0.409,1.382,0.829,0.411,{{"swing",0,0,1,0,-0.21,0.249,0.1,0.66,0}}},
{"Paint:E2355A",0.011,0.316,0.183,1.365,1.077,0.1,{{"swing",0,0,1,0,-0.21,0.249,0.1,0.66,0}}},
{"Neon:FF6AD0",0,-0.227,0.672,2.333,0.509,0.677},
{"Paint:E2355A",0,-0.681,-0.371,2.386,1.004,1.259},
}
M.mask_grandpa = {
{"Metal:FFB52E",0,4.094,-0.158,5.565,8.189,4.888},
{"Paint:79371F",0,2.878,0,4.116,4.602,4.116},
{"Neon:FFD04A",0,2.634,0,4.664,4.032,4.251},
{"Metal:FFB52E",0,2.492,0.309,0.989,2.183,0.206,{{"swing",0,0,1,0,3.564,0.309,0.43,0.75,0}}},
{"Neon:FFD04A",0,1.895,0.439,0.676,0.676,0.206,{{"swing",0,0,1,0,3.564,0.309,0.43,0.75,0}}},
{"Paint:FFF3DC",0,5.171,0.783,5.438,4.698,2.349},
{"Paint:191432",0.032,5.64,-0.206,5.834,5.232,5.891},
{"Paint:721534",0,4.919,-0.532,5.173,3.72,4.359},
{"Paint:721534",0.331,7,2.061,0.421,0.592,0.101,{{"spin",0,0,1,0.175,6.806,2.052,-0.13,0,0}}},
{"Metal:FFB52E",0.175,6.806,2.134,0.191,0.207,0.193,{{"spin",0,0,1,0.175,6.806,2.052,-0.13,0,0}}},
}
M.mask_pirate = {
{"Paint:075873",0,0.203,0,5.063,0.406,5.063},
{"Paint:79371F",0,1.454,0.071,3.711,2.232,2.479},
{"Metal:FFB52E",0.034,4.025,-0.107,5.949,7.432,4.551},
{"Paint:FF8060",0,2.37,0.094,6.685,4.301,2.662},
{"Neon:69FFCA",0.139,3.869,0.357,5.393,7.238,2.491},
{"Paint:E2355A",0,5.004,-0.502,6.906,6.097,3.576},
{"Paint:191432",-0.121,5.351,0.06,5.764,3.514,4.552},
{"Paint:FFF3DC",0,4.317,0.9,2.532,0.149,0.131},
{"Paint:E2355A",-0.732,2.664,1.21,1.564,2.368,1.586,{{"swing",0,0,1,-0.348,3.575,0.85,0.15,0.52,0}}},
{"Paint:FF8060",-0.966,2.175,1.783,0.81,1.293,0.69,{{"swing",0,0,1,-0.348,3.575,0.85,0.15,0.52,0}}},
{"Paint:E2355A",0.732,2.664,1.21,1.564,2.368,1.586,{{"swing",0,0,1,0.348,3.575,0.85,0.15,0.52,0}}},
{"Paint:FF8060",0.966,2.175,1.783,0.81,1.293,0.69,{{"swing",0,0,1,0.348,3.575,0.85,0.15,0.52,0}}},
{"Paint:F3E6CB",-0.114,6.089,1.548,1.482,1.604,1.414},
}
M.mask_castle = {
{"Metal:FFB52E",0,1.671,0,3.872,3.279,3.248},
{"Paint:4224B2",0,0.833,0,3.622,1.249,3.04},
{"Paint:FFF3DC",0,0.854,0,3.591,0.999,3.672},
{"Paint:E2355A",0,1.406,0,2.175,2.104,3.672},
{"Neon:FFD04A",0,0.854,0,4.392,0.958,2.275},
{"Paint:4224B2",-0.339,5.014,0,6.298,5.437,5.485,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
{"Metal:FFB52E",0,5.233,0,7.416,5.898,5.634,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
{"Paint:E2355A",0.373,5.014,-0.182,6.23,5.437,5.115,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
{"Paint:FFF3DC",-0.852,5.494,-0.004,3.918,5.874,2.918,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
{"Paint:191432",0,5.211,0.584,6.887,4.958,1.643,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
{"Neon:FFD04A",0,4.963,1.116,3.955,1.52,1.182,{{"swing",0,1,0,0,4.455,0,0.22,0.29,0}}},
}
M.mask_pharaoh = {
{"Metal:FFC344",0,4.114,0.002,6.662,8.228,4.887},
{"Paint:1F3FB8",0,3.266,-0.39,6.446,5.787,3.742},
{"Paint:2CC8BE",0,3.826,-0.452,5.361,6.871,4.099},
{"Paint:191432",0,4.849,0.92,5.178,5.847,2.585},
{"Neon:5FE8FF",0,5.108,-0.614,3.621,3.127,4.415},
{"Metal:FFC344",0,6.414,0.039,2.727,2.727,0.306,{{"spin",0,0,1,0,6.414,0.039,0.055,0,0}}},
{"Neon:FFD04A",0,6.414,0.157,1.726,1.726,0.196},
}
M.mask_ice = {
{"Paint:2356C7",0,1.495,0.073,4.768,2.99,4.696},
{"Paint:F4FAFF",0,1.556,0.071,4.628,1.919,4.558},
{"Gem:86DEFF",0,1.231,0,4.197,1.263,4.795},
{"Neon:5FE8FF",0,1.349,0,4.666,2.431,4.666},
{"Paint:F4FAFF",0,3.934,0.148,5.482,3.062,1.667,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0}}},
{"Paint:2356C7",0,4.239,-0.644,6.92,4.293,3.397,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0}}},
{"Paint:191432",0,3.791,0.506,3.848,1.236,0.733,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0}}},
{"Neon:5FE8FF",0,4.866,0.024,6.029,2.615,1.797,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0}}},
{"Gem:86DEFF",0,4.708,-0.944,7.409,5.109,2.608,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0}}},
{"Paint:2356C7",0,5.411,0.919,1.783,1.994,0.227,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0},{"spin",0,0,1,0,5.411,0.872,0.068,0,0}}},
{"Neon:5FE8FF",0,5.411,1.093,1.683,1.685,0.434,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0},{"spin",0,0,1,0,5.411,0.872,0.068,0,0}}},
{"Paint:F4FAFF",0,5.411,0.872,2.152,2.485,0.211,{{"bob",0,1,0,0,3.791,0,0.174,0.47,0},{"spin",0,0,1,0,5.411,0.872,0.068,0,0}}},
}
M.mask_dino = {
{"Paint:79371F",0,0.464,0,5.058,0.927,5.058},
{"Paint:08734D",-0.085,0.924,0.042,5.84,0.733,5.966},
{"Paint:7CCB3F",0.085,0.924,-0.127,5.84,0.733,5.628},
{"Paint:F3E6CB",-0.014,1.142,1.383,4.098,1.491,1.445},
{"Paint:FF7718",0,1.375,1.885,3.686,0.395,0.519},
{"Paint:08734D",0,4.109,0.352,6.198,6.198,3.194,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Paint:F3E6CB",0,4.109,0.946,7.6,7.6,3.975,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Paint:FF7718",0,4.109,-0.392,5.855,5.855,2.263,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Neon:FFD04A",0,4.109,-0.259,5.309,5.309,2.813,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Paint:7CCB3F",0,3.678,0.479,4.8,3.372,3.38,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Paint:191432",0,3.434,1.165,3.93,1.74,2.045,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
{"Paint:FFF3DC",0,3.73,0.848,2.374,0.142,0.125,{{"swing",0,1,0,0,3.673,0,0.21,0.3,0}}},
}
M.mask_lava = {
{"Paint:352339",0,0.831,0,5.525,1.663,5.809},
{"Neon:FF6A1A",0.002,0.932,-0.002,5.598,1.283,5.875},
{"Neon:FF4111",0,0.981,0,3.906,0.581,4.006},
{"Paint:F12934",0,4.919,-0.202,7.6,6.659,3.21,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Neon:FF6A1A",0,6.107,-0.399,6.722,3.365,2.151,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Neon:FFD04A",0,4.799,0.279,5.068,4.225,2.844,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Paint:352339",0,4.804,0.371,7.285,6.184,2.522,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Paint:191432",0,4.226,0.575,4.239,1.497,0.813,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Metal:FFB52E",0,4.206,0.255,6.478,3.209,2.346,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Paint:FFF3DC",0,2.832,1.409,3.649,1.55,0.656,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Neon:FF4111",0,3.693,0.549,4.297,0.583,0.293,{{"bob",0,1,0,0,4.226,0,0.168,0.57,0}}},
{"Neon:FF4111",-0.127,1.903,0.064,6.389,1.779,6.347,{{"spin",0,1,0,0,0,0,0.105,0,0}}},
{"Neon:FFD04A",0.127,2.515,-0.203,6.212,1.721,5.94,{{"spin",0,1,0,0,0,0,0.105,0,0}}},
}
M.mask_space = {
{"Paint:6434DA",0,0.846,0,3.2,1.691,3.233},
{"Paint:21216D",0,0.494,0,3.415,0.27,3.415},
{"Neon:FF6AD0",0,0.885,0,3.31,0.24,3.31},
{"Neon:5FE8FF",0,0.853,0,4.391,0.999,4.461},
{"Neon:FFD04A",0,0.701,2.165,0.485,0.475,0.458,{{"spin",-0.189,0.98,0.069,0,0.853,0,0.092,0,0}}},
{"Neon:FFD04A",0,1.115,0.341,2.739,0.318,2.451},
{"Paint:21216D",0,3.72,-0.02,6.145,2.975,1.69,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Neon:FF6AD0",0,3.405,0.112,5.529,3.351,1.94,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Paint:191432",0,3.397,0.425,3.241,1.032,0.617,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Neon:5FE8FF",0,4.025,0.042,6.598,2.729,1.516,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Paint:6434DA",0,3.721,-0.796,7.178,3.883,2.347,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Neon:FFD04A",0,3.516,-0.552,5.639,3.47,2.677,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0}}},
{"Neon:5FE8FF",0,5.25,0.808,0.77,0.732,0.251,{{"bob",0,1,0,0,3.397,0,0.165,0.33,0},{"spin",0,0,1,0,5.211,0.808,0.105,0,0}}},
}
M.balloon = {
{"Paint:E2355A",0,0.411,-0.007,1.854,1.983,1.803,{{"bob",0,1,0,0,-1.529,-0.066,0.067,0.32,0}}},
{"Paint:FFF3DC",0,0.411,-0.125,1.854,1.983,1.803,{{"bob",0,1,0,0,-1.529,-0.066,0.067,0.32,0}}},
{"Metal:FFB52E",0,0,-0.066,1.951,3,1.951,{{"bob",0,1,0,0,-1.529,-0.066,0.067,0.32,0}}},
{"Neon:FFD04A",0,-0.051,-0.022,2.097,1.607,1.994,{{"bob",0,1,0,0,-1.529,-0.066,0.067,0.32,0}}},
{"Paint:086779",0,-0.432,0.04,2.106,2.115,2.003,{{"bob",0,1,0,0,-1.529,-0.066,0.067,0.32,0}}},
}
M.balloon_grandpa = {
{"Paint:086779",0,5.118,0,4.999,4.41,4.999,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Paint:12968F",0,5.118,0,4.536,4.41,4.536,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Metal:FFB52E",0,4.4,0,6.499,8.396,5.962,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Neon:FFD04A",0,3.077,0,5.124,4.899,5.124,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Paint:FFF3DC",0,5.321,0,2.387,2.387,5.179,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Paint:181631",0.003,4.579,0,3.08,7.904,5.482,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Paint:931537",0,5.717,-2.751,0.087,0.91,0.081,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0},{"spin",0,0,-1,0,5.321,-2.751,-0.09,0,0}}},
{"Paint:B0713A",-2.933,5.569,0,0.243,2.214,2.488,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0},{"spin",1,0,0,-2.933,5.24,0,-0.55,0,0}}},
{"Paint:931537",0,5.717,2.751,0.087,0.91,0.081,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0},{"spin",0,0,1,0,5.321,2.751,-0.09,0,0}}},
{"Paint:B0713A",2.933,5.569,0,0.243,2.214,2.488,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0},{"spin",1,0,0,2.933,5.24,0,0.55,0,0}}},
{"Paint:931537",0,4.023,0,2.812,7.551,2.225,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
{"Paint:B0713A",0,0.91,0,2.65,1.234,1.679,{{"bob",0,1,0,0,0.182,0,0.172,0.32,0}}},
}
M.balloon_pirate = {
{"Paint:E52F49",0,5.276,0,4.539,4.38,4.141,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Paint:FFF3DC",0,6.943,0,4.639,2.061,4.922,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Paint:E52F49",0,3.936,0,5.75,1.309,5.75,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0},{"swing",0,1,0,0,4.121,0,0.148,0.43,0}}},
{"Paint:FFF3DC",0,3.293,0,5.445,0.348,5.445,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0},{"swing",0,1,0,0,4.121,0,0.148,0.43,0}}},
{"Paint:181631",-0.118,6.376,0,5.825,3.86,5.069,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Paint:F4FAFF",-0.979,5.402,2.109,0.252,0.298,0.145,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Paint:931537",0.872,3.239,0.718,2.417,3.631,2.79,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Metal:FFB52E",-0.103,4.442,0.009,5.883,7.757,3.351,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Paint:7A3E1C",0.014,1.025,0,5.044,1.692,1.672,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
{"Neon:5FE8FF",0.246,1.893,0,3.441,2.504,1.955,{{"bob",0,1,0,0,0.179,0,0.169,0.32,0}}},
}
M.balloon_castle = {
{"Paint:FF76AA",0,3.902,0,3.92,5.19,4.349,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Paint:E2355A",0,4.732,0,4.349,4.087,3.92,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Metal:FFB52E",0,3.775,0,4.512,7.192,4.822,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Paint:FFF3DC",0,2.801,0,4.669,5.21,5.444,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Paint:931537",0,4.623,0,2.093,1.996,5.198,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Neon:5FE8FF",0,5.921,0,2.185,3.253,5.904,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Paint:FFF3DC",-2.609,4.687,-0.093,2.015,2.049,0.547,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0},{"flap",0,1,0,-1.874,4.271,0,0.23,0.51,0}}},
{"Metal:FFB52E",-1.874,4.271,0,0.659,0.676,0.627,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0},{"flap",0,1,0,-1.874,4.271,0,0.23,0.51,0}}},
{"Paint:6134BC",0,1.466,0,3.018,2.263,1.196,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Neon:FFD04A",0,1.66,0,2.214,2.314,1.36,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0}}},
{"Paint:FFF3DC",2.609,4.687,-0.093,2.015,2.049,0.547,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0},{"flap",0,1,0,1.874,4.271,0,0.23,0.51,0}}},
{"Metal:FFB52E",1.874,4.271,0,0.659,0.676,0.627,{{"bob",0,1,0,0,0.16,0,0.151,0.32,0},{"flap",0,1,0,1.874,4.271,0,0.23,0.51,0}}},
}
M.balloon_pharaoh = {
{"Paint:1F3FB8",0,3.531,0,3.676,6.25,3.676,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Metal:FFB52E",0,3.986,0,4.538,7.629,5.451,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Neon:5FE8FF",0,4.426,0,7.427,3.517,0.218,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0},{"swing",0,0,1,0,4.223,0,0.076,0.43,0}}},
{"Metal:FFB52E",0,4.202,0.174,5.877,2.57,0.671,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0},{"swing",0,0,1,0,4.223,0,0.076,0.43,0}}},
{"Paint:1F3FB8",0,4.255,0,7.35,2.516,0.218,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0},{"swing",0,0,1,0,4.223,0,0.076,0.43,0}}},
{"Paint:2CC8BE",0,3.954,0,3.995,1.474,0.491,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0},{"swing",0,0,1,0,4.223,0,0.076,0.43,0}}},
{"Paint:2CC8BE",0,3.051,0,2.284,5.184,4.128,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Paint:181631",0,4.758,0,2.163,1.111,4.548,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Paint:FFF3DC",0,4.831,0,1.542,0.287,4.368,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Neon:5FE8FF",0,3.731,0,4.738,4.53,4.276,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
{"Neon:FFD04A",0,4.059,0,1.231,7.201,1.714,{{"bob",0,1,0,0,0.161,0,0.152,0.32,0}}},
}
M.balloon_ice = {
{"Paint:233C82",0,4.088,0,4.257,6.47,3.937,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:F4FAFF",0,3.56,0.929,5.127,5.735,3.325,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:181631",0,5.325,2.117,2.105,0.651,0.338,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:FF76AA",0,4.914,2.011,2.839,0.224,0.155,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:233C82",-2.536,4.009,0,1.968,1.371,0.853,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0},{"flap",0,0,1,-1.81,4.417,0,0.206,0.52,0}}},
{"Metal:FFB52E",0,3.958,1.496,2.543,2.37,2.103,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:FF385D",0,4.16,0,4.915,7.004,4.626,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Gem:86DEFF",0,3.174,0,5.804,6.032,1.661,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Paint:233C82",2.536,4.009,0,1.968,1.371,0.853,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0},{"flap",0,0,1,1.81,4.417,0,0.206,0.52,0}}},
{"Paint:FF385D",-2.543,4.396,1.498,2.667,0.998,0.273,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0},{"swing",0,1,0,-1.238,4.242,1.498,0.21,0.48,0}}},
{"Paint:F4FAFF",-2.99,4.242,1.498,0.417,0.633,0.3,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0},{"swing",0,1,0,-1.238,4.242,1.498,0.21,0.48,0}}},
{"Neon:5FE8FF",0,3.334,1.082,0.83,2.876,2.62,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
{"Metal:DCE4F2",0,2.133,0.006,2.999,3.758,1.74,{{"bob",0,1,0,0,0.171,0,0.161,0.32,0}}},
}
M.balloon_dino = {
{"Paint:098B60",0,4.355,0.209,5.744,7.509,3.279,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:79CE32",0,5.237,0.468,5.377,5.379,4.464,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:FFF3DC",0,5.238,0.915,6.816,6.816,3.444,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Neon:FFD04A",0,4.919,-0.542,5.252,5.89,1.523,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:181631",0,4.754,2.085,2.875,1.88,1.23,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:F4FAFF",-0.123,5.38,1.947,2.319,0.298,0.145,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:B0713A",0,2.046,0,2.74,3.601,2.679,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:7A3E1C",0,0.678,0.024,2.376,0.808,2.352,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0}}},
{"Paint:FFF3DC",0,1.246,-0.134,2.098,1.012,0.69,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0},{"swing",0,0,1,0,1.054,0,0.108,0.619,0}}},
{"Paint:FF922B",0,1.246,0.376,1.781,1.059,0.69,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0},{"swing",0,0,1,0,1.054,0,0.108,0.619,0}}},
{"Neon:FFD04A",0,1.29,0.687,0.502,0.458,0.143,{{"bob",0,1,0,0,0.165,0,0.156,0.32,0},{"swing",0,0,1,0,1.054,0,0.108,0.619,0}}},
}
M.balloon_lava = {
{"Neon:FF3622",0,4.505,0,4.338,4.173,4.338,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0}}},
{"Paint:634052",0.003,3.418,0.018,4.502,6.331,4.406,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0}}},
{"Paint:352134",0,3.634,0,6.603,6.704,5.263,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0}}},
{"Neon:FFD04A",0,3.616,0,6.322,6.138,5.32,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0}}},
{"Neon:FF6A1A",-0.094,6.867,0.089,4.768,2.41,3.353,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0},{"bob",0,1,0,0,6.386,0,0.122,0.86,0}}},
{"Neon:FFD04A",0.018,7.113,-0.321,3.233,3.08,4.172,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0},{"bob",0,1,0,0,6.386,0,0.122,0.86,0}}},
{"Neon:FF6A1A",0,3.603,0,6.628,4.735,5.229,{{"bob",0,1,0,0,0.164,0,0.155,0.32,0}}},
}
M.balloon_space = {
{"Paint:181631",-0.021,4.524,-0.001,4.579,6.107,4.623,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Paint:6134BC",0.006,4.459,-0.026,4.633,7.426,4.573,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Paint:A86AFF",0.079,5.475,-0.07,4.486,4.128,4.355,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Neon:FF6AD0",0,5.285,0,6.329,2.55,6.655,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0},{"spin",-0.322,0.942,0.09,0,5.335,0,0.072,0,0}}},
{"Neon:5FE8FF",0,5.335,0,7.002,2.536,7.363,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0},{"spin",-0.322,0.942,0.09,0,5.335,0,0.072,0,0}}},
{"Paint:A86AFF",0.007,5.314,-0.002,5.941,2.135,6.236,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0},{"spin",-0.322,0.942,0.09,0,5.335,0,0.072,0,0}}},
{"Neon:FFD04A",2.881,6.184,1.423,0.781,0.78,0.768,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0},{"spin",-0.322,0.942,0.09,0,5.335,0,0.072,0,0}}},
{"Neon:FFD04A",-0.073,6.479,-0.004,4.854,4.307,4.891,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Neon:5FE8FF",-0.191,3.923,0.053,4.334,5.672,4.582,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Paint:F4FAFF",0.013,3.989,0.02,4.115,4.7,4.39,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Metal:DCE4F2",0,1.593,0,3.493,2.722,3.493,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Neon:FF6AD0",-0.006,0.972,0,3.455,0.222,3.46,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Neon:76FFCB",0,1.656,0,1.214,1.27,0.908,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
{"Glass:D8F2FF",0,1.813,0,1.86,1.311,1.889,{{"bob",0,1,0,0,0.176,0,0.166,0.32,0}}},
}
M.train = {
{"Paint:19203E",0.027,-0.014,-0.124,1.664,2.015,2.476},
{"Metal:FFB52E",0.013,0.052,-0.025,1.846,1.888,2.928},
{"Paint:CA1836",-0.003,-0.038,0.004,1.906,1.883,2.993},
{"Paint:E2355A",-0.083,-0.048,0.181,1.129,0.812,1.603},
{"Paint:1F3FB8",0.185,0.119,-0.794,1.155,1.023,1.047},
{"Neon:FFD04A",-0.067,0.251,0.004,1.645,1.542,2.643},
{"Paint:CA1836",-0.345,-0.036,1.137,0.25,0.239,0.096,{{"spin",-0.265,0,0.964,-0.345,-0.048,1.137,0.24,0,0}}},
}
M.train_grandpa = {
{"Paint:773032",0,2.498,0.134,5.281,4.996,7.581},
{"Metal:FFB52E",0.005,2.767,0.05,4.506,5.18,7.452},
{"Paint:19203E",0.065,2.847,-0.066,4.04,5.004,6.114},
{"Neon:FFD04A",-0.014,3.142,0.134,4.276,4.562,6.738},
{"Paint:007161",0.13,3.052,-0.109,3.485,2.674,5.592},
{"Paint:FFF3DC",-0.315,6.112,0.893,0.942,1.288,1.913,{{"bob",0,1,0,-0.444,5.707,1.618,0.157,0.58,0}}},
{"Paint:FFF3DC",-0.788,2.696,2.87,1.831,1.858,0.636},
{"Paint:19203E",-0.644,2.832,3.11,0.684,0.516,0.252,{{"spin",-0.265,0,0.964,-0.839,2.696,3.057,-0.1,0,0}}},
{"Paint:19203E",-1,2.779,3.112,0.567,0.399,0.22,{{"spin",-0.265,0,0.964,-0.865,2.696,3.149,-0.014,0,0}}},
{"Metal:FFB52E",0.444,5.522,-1.618,1.687,1.471,0.621,{{"spin",0,1,0,0.444,4.839,-1.618,0.16,0,0}}},
}
M.train_pirate = {
{"Paint:087A98",0.029,0.94,0,4.166,1.88,6.623},
{"Paint:19203E",0.156,3.578,0.203,3.913,6.493,6.499},
{"Metal:FFB52E",-0.016,3.652,0.161,4.192,6.329,6.398},
{"Neon:80FFE4",0.321,2.461,0.231,4.916,4.317,6.518},
{"Paint:802D29",-0.165,2.77,0.208,3.78,2.573,5.768},
{"Paint:FFF3DC",-0.03,3.909,0.917,2.768,4.296,4.791},
{"Paint:FF5353",-2.266,1.717,1.146,1.198,3.227,0.982,{{"swing",-0.265,0,0.964,-1.862,0.331,1.277,0.084,0.46,0}}},
{"Paint:FFF3DC",-2.404,1.625,1.352,0.774,2.536,0.731,{{"swing",-0.265,0,0.964,-1.862,0.331,1.277,0.084,0.46,0}}},
{"Paint:FF5353",1.32,1.717,2.198,1.257,3.227,1.039,{{"swing",-0.265,0,0.964,0.948,0.331,2.049,0.084,0.46,0}}},
{"Paint:FFF3DC",1.266,1.625,2.395,0.778,2.536,0.804,{{"swing",-0.265,0,0.964,0.948,0.331,2.049,0.084,0.46,0}}},
{"Paint:FF5353",0.281,5.34,-1.025,2.964,1.435,1.134},
}
M.train_castle = {
{"Paint:6326AD",0,3.79,0,5.255,7.581,7.48},
{"Metal:FFB52E",0,3.91,0,5.386,7.566,7.6},
{"Paint:F52A76",-0.004,3.247,0.342,4.828,5.494,6.53},
{"Neon:FF6AD0",0.075,3.325,0.052,4.317,4.777,6.906},
{"Paint:FFF3DC",-0.106,3.223,0.223,4.403,4.778,6.554},
{"Metal:FFB52E",0.473,7.889,-1.716,0.106,0.882,0.107,{{"swing",0,1,0,0.471,7.542,-1.716,0.4,0.63,0}}},
{"Paint:F52A76",-0.246,8.016,-1.912,1.502,0.613,0.526,{{"swing",0,1,0,0.471,7.542,-1.716,0.4,0.63,0}}},
{"Neon:FF6AD0",-0.471,5.974,1.716,0.479,0.482,0.395,{{"bob",0,1,0,-0.471,6.015,1.716,0.132,0.68,0}}},
{"Neon:FF6AD0",-0.388,6.374,1.363,0.406,0.414,0.341,{{"bob",0,1,0,-0.377,6.391,1.371,0.132,0.68,1}}},
{"Neon:FF6AD0",-0.295,6.772,1.017,0.326,0.324,0.284,{{"bob",0,1,0,-0.282,6.768,1.026,0.132,0.68,2}}},
}
M.train_pharaoh = {
{"Metal:FFB52E",-0.026,2.728,0.041,5.962,5.456,6.462},
{"Paint:1F3FB8",-0.074,2.395,0.147,5.06,4.495,6.407},
{"Paint:2CC8BE",-0.054,2.809,0.524,5.689,4.606,5.765},
{"Neon:FFD04A",0.061,3.425,-0.036,3.26,5.096,3.599},
{"Paint:19203E",0.097,2.732,0.376,2.542,2.246,6.195},
{"Neon:5FE8FF",-0.011,3.373,0.271,2.878,2.64,6.225},
{"Paint:FFF3DC",-0.371,2.279,3.268,0.68,0.3,0.257},
{"Neon:FFD04A",-0.157,5.52,1.381,1.018,1.003,0.3,{{"bob",0,1,0,-0.157,5.52,1.381,0.154,0.48,0}}},
{"Paint:2CC8BE",-0.17,5.52,1.501,0.474,0.636,0.259,{{"bob",0,1,0,-0.157,5.52,1.381,0.154,0.48,0}}},
{"Metal:FFB52E",-0.157,5.52,1.381,1.904,1.822,0.336,{{"bob",0,1,0,-0.157,5.52,1.381,0.154,0.48,0}}},
}
M.train_ice = {
{"Paint:3166BC",-0.21,2.548,0.267,4.24,4.622,6.014},
{"Paint:F4FAFF",0.149,2.432,0.126,4.076,4.078,6.605},
{"Gem:86DEFF",0.025,2.234,0.248,4.27,4.529,6.706},
{"Neon:5FE8FF",0.065,2.614,-0.045,3.762,3.808,4.037},
{"Paint:19203E",0.077,2.608,0.266,3.245,2.299,6.254},
{"Neon:80FFE4",0.286,3.973,-0.907,2.91,4.119,4.114},
{"Paint:9B62BC",-0.688,2.455,2.626,3.12,1.298,1.31},
{"Paint:FFF3DC",-0.901,1.758,3.176,3.311,1.054,1.358},
{"Paint:3166BC",-0.942,1.758,3.542,0.821,1.454,1.546,{{"swing",-0.265,0,0.964,-0.837,2.337,3.048,0.174,0.62,0}}},
{"Gem:86DEFF",-1.13,1.528,4.108,0.409,0.256,0.405,{{"swing",-0.265,0,0.964,-0.837,2.337,3.048,0.174,0.62,0}}},
{"Neon:5FE8FF",-0.409,5.368,1.497,1.451,1.737,0.514,{{"spin",-0.265,0,0.964,-0.409,5.368,1.49,0.088,0,0}}},
}
M.train_dino = {
{"Paint:269649",-0.024,2.263,0.325,4.191,4.523,6.878},
{"Paint:74362B",0,2.396,0.281,3.75,4.49,6.912},
{"Paint:A5E336",-0.023,2.322,0.064,4.344,4.58,7.312},
{"Paint:FFF3DC",-0.257,2.7,0.371,4.305,4.47,6.363},
{"Paint:FF812A",-0.017,2.525,-0.24,4.032,4.245,6.052},
{"Neon:FFD04A",0.063,2.739,-0.506,3.559,3.925,4.784},
{"Paint:FF812A",0.322,5.155,-1.474,1.362,1.261,1.214,{{"bob",0,1,0,0.322,5.066,-1.474,0.1,0.63,0}}},
{"Paint:A5E336",0.231,4.986,-1.058,1.024,0.598,0.695,{{"bob",0,1,0,0.322,5.066,-1.474,0.1,0.63,0}}},
{"Paint:19203E",0.209,5.273,-0.957,0.894,0.329,0.302,{{"bob",0,1,0,0.322,5.066,-1.474,0.1,0.63,0}}},
{"Paint:FFF3DC",0.297,5.593,-1.219,0.885,0.625,0.887,{{"bob",0,1,0,0.322,5.066,-1.474,0.1,0.63,0}}},
{"Paint:74362B",0.162,5.055,-0.743,0.44,0.105,0.176,{{"bob",0,1,0,0.322,5.066,-1.474,0.1,0.63,0}}},
{"Paint:19203E",-0.7,2.625,3.204,1.395,0.566,0.447},
}
M.train_lava = {
{"Neon:FF6A1A",0.048,2.435,0.017,4.749,4.681,6.266},
{"Paint:352843",0.031,2.327,0.105,4.727,4.659,6.167},
{"Metal:706584",0.207,2.676,0,4.319,4.247,5.678},
{"Paint:F63B21",-0.206,2.251,0.248,4.616,3.521,5.718},
{"Neon:FFD04A",0.064,2.788,-0.461,3.785,3.852,4.858},
{"Neon:FFD04A",-1.18,5.172,-2.016,0.533,1.052,0.534,{{"bob",-0.16,0.986,-0.053,-1.127,4.646,-1.992,0.114,0.86,-1}}},
{"Neon:FFD04A",2.144,5.172,-0.914,0.533,1.052,0.534,{{"bob",0.16,0.986,0.053,2.094,4.646,-0.925,0.114,0.86,1}}},
{"Neon:FF6A1A",-0.213,5.315,0.863,1.184,1.668,1.043,{{"bob",0,1,0,-0.364,4.574,1.099,0.12,0.668,0}}},
{"Neon:FFD04A",-0.314,5.445,1.033,1.943,1.866,1.206,{{"bob",0,1,0,-0.364,4.574,1.099,0.12,0.668,0}}},
{"Metal:706584",-0.843,2.501,3.216,1.537,1.661,1.855,{{"spin",-0.315,0,0.949,-0.844,2.501,2.546,-0.36,0,0}}},
{"Neon:FFD04A",-0.846,2.501,3.149,1.744,1.592,1.897,{{"spin",-0.315,0,0.949,-0.844,2.501,2.546,-0.36,0,0}}},
{"Paint:352843",-0.863,2.497,2.605,1.843,1.821,0.689,{{"spin",-0.315,0,0.949,-0.844,2.501,2.546,-0.36,0,0}}},
}
M.train_space = {
{"Paint:231C52",0,0.143,0,3.953,0.286,6.149},
{"Neon:5FE8FF",0,0.29,-0.001,3.473,0.308,5.541},
{"Neon:FF6AD0",0,0.181,0,4.087,0.173,3.344},
{"Paint:4920AC",0.235,2.7,-0.021,4.253,3.888,5.892,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Neon:5FE8FF",0.287,2.88,-0.027,4.232,3.537,6.035,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Paint:F72A93",0.134,2.785,-0.395,3.924,3.886,6.488,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Paint:F4FAFF",0.169,3.407,-0.497,3.832,2.969,5.551,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Neon:FF6AD0",0.636,3.566,-1.148,3.292,2.37,5.714,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Glass:76DAFF",0.336,3.424,-1.36,2.278,2.768,2.278,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Paint:2CC8BE",0.331,4.018,-1.343,1.504,1.306,1.413,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Neon:FFD04A",-0.653,2.82,2.647,1.259,1.187,0.567,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0}}},
{"Paint:F72A93",-0.319,5.425,1.292,1.155,1.198,1.18,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0},{"spin",0,1,0,-0.319,5.425,1.292,0.127,0,0}}},
{"Neon:5FE8FF",-0.319,5.425,1.292,1.846,0.748,1.751,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0},{"spin",0,1,0,-0.319,5.425,1.292,0.127,0,0}}},
{"Neon:FFD04A",-0.319,5.425,1.292,2.36,1.333,0.685,{{"bob",0,1,0,0,0.756,0,0.116,0.48,0},{"spin",0,1,0,-0.319,5.425,1.292,0.127,0,0}}},
}
M.lighthouse = {
{"Paint:087EA2",0,-1.409,0,1.418,0.182,1.418},
{"Paint:17203D",0,0.043,0.019,1.215,2.915,1.197},
{"Paint:FFF3DC",0,-0.686,-0.034,1.322,1.521,1.292},
{"Paint:E82342",0,-0.053,0,0.998,2.317,0.998},
{"Neon:FFD04A",0.06,-0.699,0.074,0.783,0.81,0.895},
{"Metal:FFB52E",0,-0.231,0,1.054,2.004,1.054},
{"Neon:FFD04A",0,0.443,0,2.205,0.538,0.731,{{"spin",0,1,0,0,0.443,0,0.145,0,0}}},
{"Metal:FFB52E",0,0.443,0,0.63,0.335,0.478,{{"spin",0,1,0,0,0.443,0,0.145,0,0}}},
{"Neon:FFFFFF",0,0.443,0,0.659,0.257,0.425,{{"spin",0,1,0,0,0.443,0,0.145,0,0}}},
{"Paint:E82342",-0.235,1.359,0,0.471,0.215,0.05,{{"swing",0,1,0,0,1.385,0,0.24,0.63,0}}},
}
M.lighthouse_grandpa = {
{"Metal:FFB52E",0,3.958,0,7.001,7.917,3.867},
{"Paint:763024",0,2.525,0.012,6.723,4.156,3.505},
{"Paint:086060",0,4.014,0,3.323,6.303,3.323},
{"Neon:FFD04A",0,0.735,0,3.531,0.272,3.358},
{"Paint:FFF3DC",0,2.492,0,2.269,2.269,2.964},
{"Paint:086060",0.329,2.704,1.646,0.716,0.512,0.064,{{"spin",0,0,1,0,2.492,1.646,-0.065,0,0}}},
{"Paint:086060",-0.229,2.639,1.566,0.514,0.382,0.064,{{"spin",0,0,1,0,2.492,1.566,-0.006,0,0}}},
{"Paint:086060",-0.329,2.704,-1.646,0.716,0.512,0.064,{{"spin",0,0,-1,0,2.492,-1.646,-0.065,0,0}}},
{"Paint:086060",0.229,2.639,-1.566,0.514,0.382,0.064,{{"spin",0,0,-1,0,2.492,-1.566,-0.006,0,0}}},
{"Neon:FFD04A",0,5.359,0,6.013,1.467,1.993,{{"spin",0,1,0,0,5.359,0,0.145,0,0}}},
{"Metal:FFB52E",0,5.359,0,1.717,0.913,1.302,{{"spin",0,1,0,0,5.359,0,0.145,0,0}}},
{"Neon:FFFFFF",0,5.359,0,1.798,0.701,1.16,{{"spin",0,1,0,0,5.359,0,0.145,0,0}}},
}
M.lighthouse_pirate = {
{"Paint:087EA2",0,0.214,0,5.144,0.429,5.144},
{"Paint:FFF3DC",0,1.768,0.068,5.074,3.535,5.239},
{"Paint:17203D",0.026,2.925,0.275,4.596,6.217,4.962},
{"Metal:FFB52E",0.12,4.553,0.564,4.321,7.276,3.883},
{"Neon:FFD04A",-0.548,3.733,0,1.852,0.609,1.826},
{"Neon:FFD04A",-0.776,5.105,0,5.683,1.71,1.909,{{"spin",-0.164,0.986,0,-0.776,5.105,0,0.145,0,0}}},
{"Metal:FFB52E",-0.776,5.105,0,1.667,1.09,1.248,{{"spin",-0.164,0.986,0,-0.776,5.105,0,0.145,0,0}}},
{"Neon:FFFFFF",-0.776,5.105,0,1.734,0.913,1.111,{{"spin",-0.164,0.986,0,-0.776,5.105,0,0.145,0,0}}},
{"Paint:F83364",0,3.57,0.438,5.87,6.486,4.113},
{"Paint:17203D",-2.007,7.523,0,1.694,0.862,0.098,{{"swing",-0.164,0.986,0,-1.224,7.796,0,0.24,0.63,0}}},
{"Paint:FFAC7B",0,1.954,0.318,5.661,1.986,4.076},
}
M.lighthouse_castle = {
{"Paint:5125A2",0,3.622,0,4.961,7.245,4.961},
{"Paint:2CC8BE",0,0.233,0,4.961,0.089,4.961},
{"Paint:FFB9C3",0,1.976,0,4.554,3.409,4.152},
{"Metal:FFB52E",0,4.488,0,4.868,7.823,3.936},
{"Paint:FFF3DC",0,2.039,0,4.586,3.094,3.904},
{"Paint:FF548D",0,1.532,0,4.204,1.776,3.998},
{"Neon:FF4989",0,4.451,0.031,3.547,6.509,2.287},
{"Neon:FFFFFF",0,1.357,0,0.433,0.413,3.621},
{"Neon:FF4989",0,4.559,0,5.255,1.282,1.741,{{"spin",0,1,0,0,4.559,0,0.145,0,0}}},
{"Metal:FFB52E",0,4.559,0,1.5,0.798,1.138,{{"spin",0,1,0,0,4.559,0,0.145,0,0}}},
{"Neon:FFFFFF",0,4.559,0,1.571,0.613,1.013,{{"spin",0,1,0,0,4.559,0,0.145,0,0}}},
{"Paint:FF548D",-0.604,8.039,0,1.209,0.552,0.072,{{"swing",0,1,0,0,8.104,0,0.24,0.63,0}}},
}
M.lighthouse_pharaoh = {
{"Paint:F5BC61",0,0.486,0,4.233,0.973,3.738},
{"Paint:1F3FB8",0,3.365,0,5.672,6.081,3.294},
{"Metal:FFB52E",0,4.2,0.591,6.074,8.4,4.364},
{"Paint:2CC8BE",0,2.903,0,5.813,3.416,3.383},
{"Paint:17203D",0.018,3.948,0.633,3.143,3.236,2.983},
{"Neon:FFD04A",0,5.685,0.4,1.803,4.535,2.079},
{"Neon:FFD04A",0,5.661,0,5.563,1.358,1.844,{{"spin",0,1,0,0,5.661,0,0.145,0,0}}},
{"Metal:FFB52E",0,5.661,0,1.588,0.844,1.205,{{"spin",0,1,0,0,5.661,0,0.145,0,0}}},
{"Neon:FFFFFF",0,5.661,0,1.664,0.649,1.073,{{"spin",0,1,0,0,5.661,0,0.145,0,0}}},
{"Neon:FFFFFF",0,7.313,0,0.866,0.866,1.397},
}
M.lighthouse_ice = {
{"Paint:3051AE",0,3.777,0,4.712,7.554,4.685},
{"Gem:86DEFF",0,3.645,0,4.744,6.663,4.744},
{"Paint:F4FAFF",0,3.301,0,4.326,5.356,4.326},
{"Metal:FFB52E",-0.056,2.465,0.199,2.636,2.501,3.106},
{"Paint:17203D",-0.182,2.673,0.067,2.764,2.848,3.115},
{"Paint:E82342",-0.16,2.539,0.093,2.657,2.039,3.063},
{"Neon:5FE8FF",0,1.484,-0.564,4.633,1.818,0.644},
{"Neon:5FE8FF",0,4.951,0,5.665,1.382,1.877,{{"spin",0,1,0,0,4.951,0,0.145,0,0}}},
{"Paint:F4FAFF",0,4.951,0,1.617,0.86,1.227,{{"spin",0,1,0,0,4.951,0,0.145,0,0}}},
{"Neon:FFFFFF",0,4.951,0,1.694,0.661,1.092,{{"spin",0,1,0,0,4.951,0,0.145,0,0}}},
{"Paint:F4FAFF",0,7.608,0,1.42,1.585,0.13,{{"spin",0,1,0,0,7.608,0,0.113,0,0}}},
{"Neon:5FE8FF",0,7.608,0,0.499,0.499,0.499,{{"spin",0,1,0,0,7.608,0,0.113,0,0}}},
}
M.lighthouse_dino = {
{"Paint:904024",0,3.37,0,5.549,6.741,5.691},
{"Paint:00AE88",-0.376,4.128,0,6.402,7.595,5.759},
{"Paint:F2CB82",0,0.664,0,5.309,0.08,5.446},
{"Paint:FFF3DC",-0.067,2.644,-0.091,5.516,4.412,5.344},
{"Paint:88D929",-0.4,4.114,-0.04,5.838,7.748,4.696},
{"Paint:17203D",1.71,4.447,1.917,1.401,0.984,0.923},
{"Paint:E82342",0.196,5.083,0.171,4.632,4.1,3.575},
{"Metal:FFB52E",-0.696,5.198,-0.193,2.894,4.939,2.894},
{"Neon:FFD04A",-0.696,6.027,-0.193,2.124,4.746,2.124},
{"Neon:FFD04A",-0.696,5.92,-0.193,5.468,1.495,3.428,{{"spin",0,1,0,-0.696,5.92,-0.193,0.145,0,0}}},
{"Metal:FFB52E",-0.696,5.92,-0.193,1.783,0.93,1.572,{{"spin",0,1,0,-0.696,5.92,-0.193,0.145,0,0}}},
{"Neon:FFFFFF",-0.696,5.92,-0.193,1.805,0.715,1.481,{{"spin",0,1,0,-0.696,5.92,-0.193,0.145,0,0}}},
}
M.lighthouse_lava = {
{"Paint:36263F",0.001,2.988,0.048,6.991,5.976,4.847},
{"Neon:FF5316",0,3.175,-0.092,6.073,5.776,4.998},
{"Paint:632136",0,3.704,-0.84,6.866,3.139,0.895},
{"Neon:FFD04A",0,4.019,0.25,6.008,2.894,3.025},
{"Paint:F43832",0,4.221,0.639,3.792,4.189,3.681},
{"Paint:F3E6CB",0,2.262,2.018,1.367,0.517,0.276},
{"Neon:FFD04A",0,5.186,0,5.893,1.438,1.953,{{"spin",0,1,0,0,5.186,0,0.145,0,0}}},
{"Neon:FF5316",0,5.186,0,1.683,0.894,1.276,{{"spin",0,1,0,0,5.186,0,0.145,0,0}}},
{"Neon:FFFFFF",0,5.186,0,1.762,0.687,1.136,{{"spin",0,1,0,0,5.186,0,0.145,0,0}}},
{"Neon:FF5316",0.02,7.198,0.023,1.479,2.404,1.449,{{"swing",0,0,1,0,6.151,0,0.111,0.77,0}}},
{"Neon:FFD04A",0,6.785,0,1.7,1.455,1.862,{{"swing",0,0,1,0,6.151,0,0.111,0.77,0}}},
}
M.lighthouse_space = {
{"Paint:17203D",0,0.106,0,3.294,0.213,3.294},
{"Neon:5FE8FF",0,3.295,0,5.276,6.297,5.344},
{"Paint:332288",-0.015,3.382,0,3.519,7.351,3.534},
{"Paint:9551F4",0,3.253,0,4.7,5.462,4.739},
{"Paint:FF548D",0,4.108,0,4.846,7.184,4.909},
{"Paint:FF548D",0,0.967,0,6.015,1.692,0.809,{{"spin",0.159,0.987,0,0,0.967,0,0.074,0,0}}},
{"Neon:FFFFFF",0,0.967,0,6.393,1.477,1.139,{{"spin",0.159,0.987,0,0,0.967,0,0.074,0,0}}},
{"Neon:FFFFFF",0,4.508,0.079,3.318,7.197,3.33},
{"Paint:F4FAFF",0,4.121,0,3.503,4.501,3.503},
{"Neon:5FE8FF",-0.024,2.86,0,4.485,1.528,3.918,{{"spin",0,1,0,0,2.851,0,-0.093,0,0}}},
{"Neon:FF6AD0",0,5.004,0,5.999,1.464,1.988,{{"spin",0,1,0,0,5.004,0,0.145,0,0}}},
{"Neon:5FE8FF",0,5.004,0,1.713,0.911,1.299,{{"spin",0,1,0,0,5.004,0,0.145,0,0}}},
{"Neon:FFFFFF",0,5.004,0,1.794,0.7,1.157,{{"spin",0,1,0,0,5.004,0,0.145,0,0}}},
}
M.ship = {
{"Glass:D8F2FF",-0.131,0.003,0,2.738,1.809,1.855},
{"Metal:FFB52E",-0.098,0,0,2.688,1.864,1.812},
{"Paint:B0713A",1.35,0.003,0,0.237,0.646,0.646},
{"Paint:FFF3DC",-0.766,0.135,0,1.047,1.156,1.546},
{"Paint:087CA8",-0.398,-0.658,0,2.197,0.475,1.56},
{"Paint:162041",-0.378,-0.254,0,1.857,0.504,0.472,{{"swing",0,0,1,-0.409,-0.42,0,0.053,0.36,0}}},
{"Metal:FFB52E",-0.388,0.274,0,1.884,1.036,0.525,{{"swing",0,0,1,-0.409,-0.42,0,0.053,0.36,0}}},
{"Neon:FFD04A",-0.409,-0.293,0,1.047,0.133,0.519,{{"swing",0,0,1,-0.409,-0.42,0,0.053,0.36,0}}},
{"Paint:EE2442",-0.265,0.377,0,1.276,0.914,0.146,{{"swing",0,0,1,-0.409,-0.42,0,0.053,0.36,0}}},
{"Paint:FFF3DC",-0.713,0.259,0,0.858,0.729,0.079,{{"swing",0,0,1,-0.409,-0.42,0,0.053,0.36,0}}},
{"Paint:EE2442",1.476,0.003,0,0.05,0.508,0.534},
}
M.ship_grandpa = {
{"Glass:D8F2FF",0,3.802,0,5.557,5.448,5.557},
{"Metal:FFB52E",0,4.218,0,6.459,8.4,6.252},
{"Paint:713127",0,3.578,0,6.639,7.029,6.033},
{"Paint:087CA8",0,1.691,0,5.32,1.115,5.375},
{"Paint:FFF3DC",0.125,2.375,0,4.253,4.036,5.868},
{"Paint:EE2442",0.078,2.961,0,4.75,4.005,6.285},
{"Neon:FFD04A",0,1.774,0,5.594,1.94,5.513},
{"Paint:162041",0,2.844,0,5.401,4.336,6.106},
{"Paint:EE2442",-0.652,2.762,0,1.414,1.414,2.172,{{"spin",0,0,1,-0.652,2.762,0,-0.23,0,0}}},
{"Metal:FFB52E",-0.652,2.762,0,1.52,1.52,1.925,{{"spin",0,0,1,-0.652,2.762,0,-0.23,0,0}}},
{"Paint:FFF3DC",-1.239,5.32,0,1.126,0.643,0.402,{{"bob",0,1,0,0,2.249,0,0.057,0.68,0}}},
{"Paint:162041",0,1.298,-3.024,0.088,0.585,0.073,{{"spin",0,0,-1,0,1.079,-3.024,-0.085,0,0}}},
{"Paint:162041",0,1.298,3.024,0.088,0.585,0.073,{{"spin",0,0,1,0,1.079,3.024,-0.085,0,0}}},
}
M.ship_pirate = {
{"Glass:D8F2FF",-0.232,3.511,0,5.93,4.211,3.87},
{"Metal:FFB52E",-0.176,3.344,0,5.885,4.012,3.837},
{"Paint:681E36",2.893,3.98,0,0.643,1.337,1.347},
{"Paint:FFF3DC",0.521,2.797,0,6.46,4.387,3.429},
{"Paint:2CC8BE",-0.62,2.279,0,4.514,1.261,3.253},
{"Paint:162041",0.537,3.065,0,6.653,4.644,3.63},
{"Neon:FFD04A",-0.614,2.15,0,2.464,2.118,3.743},
{"Paint:EE2442",-1.421,4.159,0,3.363,1.825,0.18},
{"Paint:822AC0",0,1.266,0,7.125,2.486,3.936,{{"swing",0,1,0,0,0,0,0.079,0.36,0}}},
{"Paint:FF5992",0,0.961,0,6.855,1.248,4.231,{{"swing",0,1,0,0,0,0,0.079,0.36,0}}},
{"Paint:822AC0",0,1.207,0,4.658,2.508,4.678},
}
M.ship_castle = {
{"Glass:D8F2FF",0,3.84,0,5.569,5.189,5.569},
{"Metal:FFB52E",0,3.809,0,7.6,6.822,5.154},
{"Paint:50216E",0,3.498,0,7.576,6.944,5.5},
{"Paint:FA4288",0,5.448,-0.55,7.285,4.843,1.584},
{"Neon:FF98D8",0,4.126,0,7.341,7.035,4.85},
{"Paint:FFF3DC",0.11,3.304,0,4.532,2.668,1.142,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0}}},
{"Metal:FFB52E",0.204,4.034,0,4.843,2.978,2.197,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0}}},
{"Paint:FA4288",-0.114,3.976,0,2.761,3.299,1.255,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0}}},
{"Paint:50216E",2.089,4.402,0,0.128,0.161,0.603,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0}}},
{"Paint:FFF3DC",-1.087,3.217,-0.722,1.966,1.409,0.365,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0},{"flap",1,0,0,-0.131,2.553,-0.616,0.13,0.42,-1.57}}},
{"Neon:FF98D8",-0.131,4.047,0,0.924,0.882,0.462,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0}}},
{"Paint:FFF3DC",-1.087,3.217,0.722,1.966,1.409,0.365,{{"swing",0,0,1,0,2.179,0,0.053,0.36,0},{"flap",1,0,0,-0.131,2.553,0.616,0.13,0.42,1.57}}},
{"Neon:FF98D8",-0.179,4.663,0.063,3.391,0.886,0.312,{{"bob",0,1,0,0,2.179,0,0.13,0.57,0}}},
{"Paint:FFF3DC",0,1.712,0,7.23,2.681,4.947},
}
M.ship_pharaoh = {
{"Glass:D8F2FF",0,2.668,0,4.846,3.429,4.846},
{"Metal:FFB52E",0,2.834,0,5.042,5.648,4.29},
{"Paint:1F3FB8",0,2.41,0,4.105,4.767,4.105},
{"Paint:00AC9D",0,2.639,0,4.591,4.98,4.422},
{"Neon:FFD04A",0,5.111,0,0.898,0.898,0.357},
{"Paint:FFF3DC",-0.016,1.436,0,2.868,0.217,1.966},
{"Metal:FFB52E",0,2.524,-0.001,4.352,2.549,2.216,{{"swing",0,0,1,0,1.404,0,0.053,0.36,0}}},
{"Paint:FFF3DC",-0.077,2.818,0,2.364,1.59,0.161,{{"swing",0,0,1,0,1.404,0,0.053,0.36,0}}},
{"Paint:1F3FB8",0,2.352,0,2.139,1.843,0.958,{{"swing",0,0,1,0,1.404,0,0.053,0.36,0}}},
{"Neon:FFD04A",0.096,2.855,0,0.584,0.599,0.388,{{"swing",0,0,1,0,1.404,0,0.053,0.36,0}}},
{"Neon:FFD04A",-0.088,3.068,0,3.345,0.65,0.184,{{"bob",0,1,0,0,1.404,0,0.099,0.57,0}}},
}
M.ship_ice = {
{"Glass:D8F2FF",-0.112,3.994,0,5.006,4.161,5.006},
{"Paint:74DFFF",0.771,3.531,0,6.06,5.318,3.823},
{"Paint:3454C1",-0.479,3.279,0,6.261,6.58,4.608},
{"Paint:F4FAFF",0.43,3.306,0,5.853,6.58,3.82},
{"Paint:F4FAFF",-0.112,7.222,0,1.648,1.827,0.151,{{"spin",0,0,1,-0.112,7.222,0,0.052,0,0}}},
{"Neon:5FE8FF",-0.112,7.222,0,0.721,0.721,0.721,{{"spin",0,0,1,-0.112,7.222,0,0.052,0,0}}},
{"Neon:5FE8FF",-0.1,3.859,0,3.516,2.64,2.367},
{"Paint:EE2442",-0.044,3.964,0,4.085,3.046,1.038},
{"Neon:5FE8FF",-0.113,4.632,0.253,3.1,0.647,0.227,{{"bob",0,1,0,-0.112,2.631,0,0.12,0.57,0}}},
{"Paint:3454C1",-0.973,0.909,0,1.626,0.462,6.719,{{"swing",1,0,0,0,0,0,0.113,0.39,0}}},
{"Paint:162041",1.339,1.196,0,0.591,0.689,3.611},
}
M.ship_dino = {
{"Glass:D8F2FF",0.517,2.835,0,4.598,3.083,3.115},
{"Paint:FF9823",0.572,2.835,0,4.514,3.12,3.088},
{"Paint:B0713A",0.934,3.181,0,4.537,2.277,1.576},
{"Paint:FFF3DC",0.035,2.03,0,3.033,3.994,2.711},
{"Paint:08785D",0.069,1.429,0,3.651,1.391,2.67},
{"Neon:66FFCB",0.222,2.156,0,2.699,0.205,1.85},
{"Paint:62C638",0.035,2.084,0.053,6.616,4.176,2.767},
{"Neon:66FFCB",0.139,3.265,0.108,3.117,0.68,0.379,{{"bob",0,1,0,0.237,2.125,0,0.093,0.57,0}}},
{"Paint:62C638",-3.046,3.135,1.302,1.85,1.516,1.889,{{"swing",0,0,1,-2.841,2.947,1.054,0.071,0.4,0}}},
{"Paint:FFF3DC",-3.132,2.919,1.419,1.602,1.039,1.569,{{"swing",0,0,1,-2.841,2.947,1.054,0.071,0.4,0}}},
{"Paint:162041",-3.007,3.237,1.24,1.517,0.57,1.412,{{"swing",0,0,1,-2.841,2.947,1.054,0.071,0.4,0}}},
{"Paint:FF9823",-2.896,3.556,1.116,1.39,1.418,1.288,{{"swing",0,0,1,-2.841,2.947,1.054,0.071,0.4,0}}},
{"Paint:08785D",-3.618,3.138,1.918,0.71,0.18,0.656,{{"swing",0,0,1,-2.841,2.947,1.054,0.071,0.4,0}}},
}
M.ship_lava = {
{"Glass:D8F2FF",0,2.999,0,5.317,4.021,5.317},
{"Paint:292139",0,3.192,0,7.568,6.384,6.191},
{"Paint:D81529",0,3.344,0,7.026,4.232,1.449},
{"Neon:FF6A1A",0,2.773,0,6.461,5.079,6.239},
{"Neon:FF6A1A",-0.087,6.178,0,1.13,1.795,1.234,{{"bob",0,1,0,0,5.009,0,0.099,0.71,0}}},
{"Neon:FFD04A",0.018,5.977,0,0.498,0.994,1.492,{{"bob",0,1,0,0,5.009,0,0.099,0.71,0}}},
{"Neon:FFD04A",0.095,2.506,0,3.37,2.391,2.156},
{"Metal:FFB52E",0.052,2.156,0,4.181,0.741,1.167},
{"Neon:FFD04A",0.094,3.013,0.137,3.89,1.41,0.431,{{"bob",0,1,0,0,1.394,0,0.109,0.57,0}}},
{"Paint:543146",0,0.857,0,5.422,0.54,5.422},
}
M.ship_space = {
{"Glass:D8F2FF",0.018,3.963,0,5.172,5.46,5.203},
{"Neon:5FE8FF",0.076,3.56,0,4.78,6.622,4.628},
{"Paint:231C52",0.158,3.566,0,4.842,7.083,4.596},
{"Paint:773AE1",0,3.774,0,6.408,6.687,6.608},
{"Neon:FFD04A",0.533,4.051,0,4.985,7.38,4.018},
{"Neon:FF67CF",-0.008,3.251,0.003,6.682,5.041,6.899},
{"Neon:FF67CF",0,3.052,0,7.07,2.648,1.118,{{"spin",-0.274,0.955,0.115,0,3.052,0,0.065,0,0}}},
{"Paint:231C52",0,3.052,0,7.078,2.52,7.061,{{"spin",-0.274,0.955,0.115,0,3.052,0,0.065,0,0}}},
{"Neon:5FE8FF",0,3.052,0,0.554,1.317,6.915,{{"spin",-0.274,0.955,0.115,0,3.052,0,0.065,0,0}}},
{"Metal:FFB52E",-0.001,4.713,0.004,4.131,2.62,0.149},
{"Paint:FFF3DC",0.598,4.611,0,0.776,0.776,0.426},
{"Paint:FFF3DC",0.097,5.278,0.467,3.865,1.178,1.15,{{"bob",0,1,0,0,3.809,0,0.117,0.57,0}}},
}
M.lotus_viking = {
{"Paint:09607A",0,0.752,0,5.847,1.504,3.629},
{"Paint:582733",0,1.04,0,6.149,1.51,2.794},
{"Paint:7A3E1C",0,2.683,0,7.6,2.527,0.61},
{"Metal:FFB52E",0,2.521,0,7.166,3.858,3.209},
{"Neon:5FE8FF",0,1.887,0,6.073,3.19,3.307},
{"Paint:D6243E",0,1.203,0,4.445,1.097,2.914},
{"Paint:FFF3DC",0,1.203,0,4.466,1.042,2.941},
{"Paint:09607A",0,1.999,0,4.334,1.367,4.334,{{"spin",0,1,0,0,1.351,0,0.043,0,0}}},
{"Paint:2CC8BE",0,2.359,0,3.462,1.907,3.462,{{"spin",0,1,0,0,1.351,0,0.043,0,0}}},
{"Neon:80FFDC",-0.015,2.596,-0.015,1.99,2.137,1.99,{{"spin",0,1,0,0,1.351,0,0.043,0,0}}},
{"Paint:09607A",0,4.925,0,1.003,1.417,1.054,{{"bob",0,1,0,0,4.876,0,0.181,0.41,0}}},
{"Metal:FFB52E",0,4.876,0,1.829,2.076,0.395,{{"bob",0,1,0,0,4.876,0,0.181,0.41,0}}},
{"Neon:5FE8FF",0,4.937,0,3.013,1.332,2.634,{{"bob",0,1,0,0,4.876,0,0.181,0.41,0}}},
}
M.sword_viking = {
{"Paint:09607A",0,0.236,0,6.247,0.472,6.247},
{"Paint:51506B",0,1.289,-0.037,5.437,2.106,4.683},
{"Paint:208477",0,2.244,-0.046,5.005,2.945,4.396},
{"Paint:2CC8BE",0,1.393,0,1.777,2.398,5.695},
{"Neon:5FE8FF",0.067,4.129,0,3.33,7.829,5.209},
{"Paint:FFF3DC",0,3.321,0,2.212,5.982,5.404},
{"Paint:582733",0,1.814,0,4.365,0.941,1.546},
{"Metal:DCE4F2",-0.09,3.74,0.021,1.553,4.409,0.695},
{"Paint:192039",0.033,4.499,-0.008,4.199,4.777,1.646},
{"Metal:FFB52E",0.106,6.642,-0.022,4.82,3.037,1.603},
{"Paint:D6243E",0,6.455,0,1.313,2.48,1.251},
{"Metal:FFB52E",-0.83,7.701,-0.038,0.517,0.413,0.248,{{"swing",0.218,0,0.976,0.119,7.564,-0.25,0.12,0.48,0}}},
{"Paint:D6243E",-1.062,7.796,0.013,2.44,1.181,0.677,{{"swing",0.218,0,0.976,0.119,7.564,-0.25,0.12,0.48,0}}},
{"Neon:5FE8FF",0.014,3.538,0.01,2.361,1.553,2.415,{{"spin",0,1,0,0,3.559,0,0.13,0,0}}},
}
M.carousel_viking = {
{"Paint:582733",0,2.035,0,5.888,4.069,5.888,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Metal:FFB52E",0,3.372,0,6.052,6.465,6.052,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Paint:09607A",0,3.602,0,5.654,5.862,5.654,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Neon:5FE8FF",0,3.236,0,6.226,5.863,6.226,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Paint:FFF3DC",0,5.385,0,6.004,3.38,6.004,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Paint:D6243E",0,4.792,0,5.981,2.242,5.981,{{"spin",0,1,0,0,0,0,0.084,0,0}}},
{"Paint:62FFDA",-1.418,2.004,-1.773,1.705,1.47,1.354,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,0}}},
{"Paint:FFF3DC",0,2.197,0,3.916,1.469,4.624,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,0}}},
{"Paint:D6243E",0,2.359,0,4.168,0.894,4.439,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,0}}},
{"Paint:FFD456",1.418,2.004,1.773,1.705,1.47,1.354,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,0}}},
{"Paint:BCA0FF",-1.773,2.004,1.418,1.354,1.47,1.705,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,3.142}}},
{"Paint:FFF3DC",0,2.197,0,4.624,1.469,3.916,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,3.142}}},
{"Paint:D6243E",0,2.359,0,4.439,0.894,4.168,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,3.142}}},
{"Paint:FF91B5",1.773,2.004,-1.418,1.354,1.47,1.705,{{"spin",0,1,0,0,0,0,0.084,0,0},{"bob",0,1,0,0,1.726,0,0.207,0.44,3.142}}},
}
M.dragon_viking = {
{"Paint:582733",0,0.293,0,4.654,0.586,4.654},
{"Metal:FFB52E",0,3.029,0,4.784,5.759,4.784},
{"Paint:2CC8BE",0.339,2.818,0.148,4.43,4.671,3.964},
{"Paint:FFF3DC",0.147,3.824,0.71,4.647,5.823,2.932},
{"Paint:D6243E",0.428,1.851,-0.016,2.754,1.997,3.248},
{"Neon:5FE8FF",0.836,3.299,1.121,3.644,3.998,1.992},
{"Paint:192039",0.198,4.029,1.446,2.401,1.428,1.523},
{"Metal:59606F",0.049,4.973,0.117,2.921,1.638,2.9},
{"Paint:D6243E",2.164,3.252,-0.995,3.044,2.888,1.001,{{"flap",0,1,0,0.57,2.327,-0.521,-0.17,0.54,0}}},
{"Paint:192039",2.074,3.405,-0.944,3.238,2.618,1.129,{{"flap",0,1,0,0.57,2.327,-0.521,-0.17,0.54,0}}},
{"Paint:D6243E",-2.164,3.252,-0.995,3.044,2.888,1.001,{{"flap",0,1,0,-0.57,2.327,-0.521,0.17,0.54,0}}},
{"Paint:192039",-2.074,3.405,-0.944,3.238,2.618,1.129,{{"flap",0,1,0,-0.57,2.327,-0.521,0.17,0.54,0}}},
}
M.hourglass_viking = {
{"Paint:582733",0,4.2,0,5.292,8.4,5.292},
{"Metal:D8963A",0,4.2,0,5.295,8.117,5.295},
{"Metal:FFB52E",0,4.2,0,6.262,8.117,5.571},
{"Glass:D8F2FF",0,4.2,0,3.864,6.846,3.864},
{"Paint:F3E6CB",0,4.2,0,6.726,7.923,1.661},
{"Neon:5FE8FF",0,2.637,0,4.834,3.761,3.57},
{"Neon:55FFAD",0,4.541,0,3.276,3.518,3.276},
{"Paint:FFF3DC",0,1.974,0,2.373,0.651,2.373},
{"Paint:FFF3DC",0.019,4.2,-0.003,2.691,1.626,2.689,{{"spin",0,1,0,0,4.2,0,0.087,0,0}}},
}
M.musicbox_viking = {
{"Paint:582733",0,4.298,-0.832,5.916,7.921,6.103},
{"Metal:FFB52E",0,4.369,-0.827,6.307,8.062,6.397},
{"Metal:D8963A",0,1.543,0,5.801,3.087,4.567},
{"Neon:5FE8FF",0,4.239,-0.593,5.997,6.774,5.929},
{"Paint:502663",0,5.24,-2.747,5.013,4.897,2.177},
{"Paint:09607A",0,4.375,0,2.843,2.624,3.159,{{"spin",0,1,0,0,3.063,0,0.167,0,0}}},
{"Paint:192039",-0.172,5,0.019,2.425,3.52,2.319,{{"spin",0,1,0,0,3.063,0,0.167,0,0}}},
{"Metal:FFB52E",0.283,5.312,0.242,2.414,4.076,2.316,{{"spin",0,1,0,0,3.063,0,0.167,0,0}}},
{"Neon:5FE8FF",0.718,5.626,0.719,0.932,1.235,1.201,{{"spin",0,1,0,0,3.063,0,0.167,0,0}}},
{"Metal:FFB52E",0,1.568,2.624,1.583,1.044,1.023,{{"spin",0,0,1,0,1.568,2.582,0.14,0,0}}},
}
M.crown_viking = {
{"Paint:11544D",0,1.102,0,4.902,1.875,4.902},
{"Paint:FFF3DC",0,2.483,0.005,7.6,4.959,5.3},
{"Paint:F3E6CB",0,0.428,-0.002,5.143,0.849,5.125},
{"Metal:FFB52E",0,2.467,0,5.758,3.439,5.44},
{"Metal:D8963A",0,1.382,0,5.393,0.832,5.199},
{"Paint:15958E",0,2.433,0,5.25,2.496,5.25},
{"Neon:5FE8FF",0,2.635,0,5.537,3.341,5.537},
{"Neon:5FE8FF",0,3.915,0,2.506,1.583,2.506,{{"spin",0,1,0,0,3.915,0,0.095,0,0}}},
}
M.lighthouse_viking = {
{"Paint:2683BE",0,0.248,0,5.589,0.496,5.589},
{"Metal:59606F",0.01,0.744,0.004,4.864,1.419,4.886},
{"Paint:FFF3DC",0.088,1.921,-0.073,5.448,3.07,5.391},
{"Paint:582733",0,4.289,0,3.869,6.329,2.706},
{"Paint:11544D",0,4.33,0,4.736,5.858,3.298},
{"Paint:D6243E",0,2.902,0,2.315,3.324,2.315},
{"Neon:FFD04A",0,2.783,0,0.307,2.665,2.561},
{"Metal:FFB52E",0,6.415,0,2.963,3.969,2.963},
{"Neon:FFD04A",0,5.49,0,1.107,1.124,1.08,{{"spin",0,1,0,0,5.49,0,0.22,0,0}}},
{"Metal:FFB52E",0,5.49,-0.529,1.554,1.554,0.628,{{"spin",0,1,0,0,5.49,0,0.22,0,0}}},
{"Paint:FFF3DC",0,5.49,0.58,0.793,0.793,0.169,{{"spin",0,1,0,0,5.49,0,0.22,0,0}}},
{"Neon:5FE8FF",0,7.219,0,1.777,0.087,0.322},
{"Paint:D6243E",0.708,7.853,0,1.465,0.715,0.106,{{"swing",0,1,0,0,7.838,0,0.28,0.55,0}}},
{"Metal:FFB52E",0.48,7.881,0,0.407,0.407,0.407,{{"swing",0,1,0,0,7.838,0,0.28,0.55,0}}},
}
M.butterfly_viking = {
{"Paint:11544D",0,0.466,0,4.339,0.933,4.339},
{"Metal:FFB52E",0,3.313,0,4.446,6.296,4.446},
{"Neon:5FE8FF",0,3.357,0,4.12,5.872,4.332},
{"Paint:192039",0,3.931,-0.065,0.783,3.373,0.965},
{"Metal:FFB52E",0.091,4.097,0.443,1.197,1.22,0.402,{{"spin",0.199,0.137,0.97,0,4.035,0,0.18,0,0}}},
{"Metal:FFB52E",-2.04,4.303,-0.181,3.845,6.525,1.364,{{"flap",0,0.99,-0.14,-0.205,4.135,0.028,-0.35,0.63,0}}},
{"Paint:09607A",-2.05,5.795,-0.337,3.347,2.895,1.022,{{"flap",0,0.99,-0.14,-0.205,4.135,0.028,-0.35,0.63,0}}},
{"Paint:15958E",-1.822,2.845,0.05,2.778,2.865,0.803,{{"flap",0,0.99,-0.14,-0.205,4.135,0.028,-0.35,0.63,0}}},
{"Neon:5FE8FF",-2.239,4.891,-0.288,2.677,4.312,1.391,{{"flap",0,0.99,-0.14,-0.205,4.135,0.028,-0.35,0.63,0}}},
{"Metal:FFB52E",1.845,4.132,-1.12,3.504,6.439,2.417,{{"flap",0,0.99,-0.14,0.205,4.123,-0.054,0.35,0.63,0}}},
{"Paint:09607A",1.854,5.685,-1.122,3.118,2.712,2.211,{{"flap",0,0.99,-0.14,0.205,4.123,-0.054,0.35,0.63,0}}},
{"Paint:15958E",1.651,2.713,-0.726,2.609,2.847,1.501,{{"flap",0,0.99,-0.14,0.205,4.123,-0.054,0.35,0.63,0}}},
{"Neon:5FE8FF",2.023,4.73,-1.217,2.556,4.244,1.885,{{"flap",0,0.99,-0.14,0.205,4.123,-0.054,0.35,0.63,0}}},
}
M.balloon_viking = {
{"Paint:7A3E1C",0,0.585,0,2.379,1.17,2.379},
{"Paint:B0713A",0,0.615,0.004,2.598,0.687,2.348},
{"Metal:FFB52E",0,4.01,0,5.554,7.92,5.315},
{"Paint:582733",0,2.855,0,4.83,3.782,4.203},
{"Paint:11544D",0,5.135,0,5.234,5.392,5.612},
{"Paint:FFF3DC",0,5.313,0,4.954,1.76,5.459},
{"Paint:15958E",0,5.135,0,5.234,5.392,5.234},
{"Neon:5FE8FF",0,6.682,0,0.662,3.436,5.715},
{"Paint:F3E6CB",0,5.751,0.771,7.493,2.431,1.442},
{"Neon:5FE8FF",0,2.041,0,1.202,0.625,1.388,{{"bob",0,1,0,0,2.022,0,0.139,0.85,0}}},
{"Neon:FFD04A",0,1.856,0.015,0.956,1.887,0.941,{{"swing",0,0,1,0,0.912,0,0.11,1.3,0}}},
{"Neon:5FE8FF",0,1.524,0.009,0.593,1.17,0.584,{{"swing",0,0,1,0,0.912,0,0.11,1.3,0}}},
}
M.mask_viking = {
{"Metal:FFB52E",0,0.572,0,3.824,1.144,3.824},
{"Paint:192039",0,0.772,0,3.442,0.561,3.442},
{"Neon:5FE8FF",0,0.702,0,3.716,0.351,3.558},
{"Metal:D8963A",0,2.323,0,0.467,3.123,0.491},
{"Paint:192039",0,4.095,-0.341,4.806,2.732,1.106,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0}}},
{"Metal:FFB52E",0,4.502,-0.117,6.864,4.514,2.572,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0}}},
{"Neon:5FE8FF",0,4.616,-0.28,7.389,3.239,1.813,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0}}},
{"Paint:15958E",0,5.892,-0.76,6.763,3.352,1.075,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0}}},
{"Paint:09607A",0,5.301,-0.893,7.286,2.766,1.063,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0}}},
{"Metal:FFB52E",-1.822,2.951,-0.544,0.072,0.796,0.071,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0},{"swing",-0.286,0,0.958,-1.822,3.326,-0.544,-0.17,0.5,0}}},
{"Neon:5FE8FF",-1.822,2.367,-0.544,0.415,0.892,0.415,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0},{"swing",-0.286,0,0.958,-1.822,3.326,-0.544,-0.17,0.5,0}}},
{"Metal:FFB52E",1.822,2.951,-0.544,0.072,0.796,0.071,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0},{"swing",0.286,0,0.958,1.822,3.326,-0.544,0.17,0.5,0}}},
{"Neon:5FE8FF",1.822,2.367,-0.544,0.415,0.892,0.415,{{"swing",0,1,0,0,3.947,0,0.26,0.28,0},{"swing",0.286,0,0.958,1.822,3.326,-0.544,0.17,0.5,0}}},
}
M.world_viking = {
{"Paint:11544D",0,2.699,0,6.324,5.398,6.324},
{"Metal:FFB52E",0,2.586,0,6.496,4.912,6.497},
{"Glass:D8F2FF",-0.015,4.272,0,7.585,7.648,7.6},
{"Paint:2F9A57",0,1.784,0,5.738,0.683,5.738},
{"Paint:7A3E1C",0,3.649,-0.147,4.891,3.152,3.095},
{"Paint:B0713A",0,4.054,-0.147,3.989,2.079,4.004},
{"Paint:582733",0,3.865,-0.147,3.829,3.542,4.29},
{"Neon:FFD04A",0,3.377,-0.126,2.971,1.543,3.603},
{"Paint:F3E6CB",0,2.595,0.258,4.788,1.129,5.036},
{"Paint:D6243E",0,2.785,-0.025,4.857,0.857,4.473},
{"Neon:55FFAD",-0.018,4.415,0.058,6.061,3.162,5.932,{{"spin",0,1,0,0,4.398,0,0.073,0,0}}},
{"Neon:FFD04A",0.018,4.38,-0.058,6.061,3.162,5.932,{{"spin",0,1,0,0,4.398,0,0.073,0,0}}},
{"Paint:F3E6CB",0.741,6.1,-0.733,1.248,1.705,0.863,{{"bob",0,1,0,0.377,5.507,-0.733,0.22,0.43,0}}},
}
M.train_viking = {
{"Paint:582733",0,2.724,0,6.271,5.447,3.586},
{"Paint:192039",0,2.907,-0.218,6.403,5.443,3.457},
{"Paint:09607A",0.902,2.959,0.129,3.593,2.182,2.33},
{"Metal:FFB52E",-0.001,3.351,-0.14,6.125,4.886,3.66},
{"Paint:D6243E",0.198,2.602,-0.004,5.873,4.112,3.09},
{"Paint:FFF3DC",0.258,3.086,0.18,5.347,2.042,3.18},
{"Neon:5FE8FF",1.8,2.92,0.128,2.861,0.661,2.064},
{"Paint:FFF3DC",0.792,6.798,0.041,2.685,2.487,1.242,{{"bob",0,1,0,1.9,5.779,0.272,0.17,0.54,0}}},
{"Neon:FFD04A",-1.868,3.52,-0.239,1.943,0.895,2.489},
{"Metal:FFB52E",-1.945,1.361,-0.278,1.432,1.486,2.662,{{"spin",-0.142,0,0.99,-1.945,1.361,-0.278,-0.35,0,0}}},
{"Metal:FFB52E",-0.502,1.361,-0.072,1.432,1.486,2.662,{{"spin",-0.142,0,0.99,-0.502,1.361,-0.072,-0.35,0,0}}},
{"Metal:FFB52E",0.908,1.123,0.13,1.161,1.112,2.623,{{"spin",-0.142,0,0.99,0.908,1.123,0.13,-0.47,0,0}}},
{"Metal:FFB52E",2.028,1.123,0.29,1.161,1.112,2.623,{{"spin",-0.142,0,0.99,2.028,1.123,0.29,-0.47,0,0}}},
}
M.ship_viking = {
{"Paint:582733",0,0.223,0,5.792,0.444,2.171},
{"Paint:7A3E1C",0.997,1.74,0,6.472,2.806,2.79},
{"Metal:FFB52E",0.288,2.421,0,6.786,4.053,3.843},
{"Glass:D8F2FF",0.185,2.525,0,7.104,3.756,3.784},
{"Neon:5FE8FF",0.778,1.412,0.862,5.288,2.652,0.49},
{"Paint:2683BE",-0.727,1.044,0,4.698,0.552,2.444},
{"Paint:FFF3DC",-0.715,1.342,0,4.778,0.245,2.371},
{"Paint:7A3E1C",-0.878,1.865,0,4.262,1.339,1.265,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Paint:582733",-0.385,3.028,0,3.965,2.648,0.288,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Metal:FFB52E",-0.585,2.465,0,4.16,1.867,1.531,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Neon:5FE8FF",1.145,2.892,0,0.184,0.1,0.369,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Paint:D6243E",-0.734,2.976,0,2.847,2.814,1.351,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Paint:FFF3DC",-0.731,2.729,0,2.849,2.286,1.368,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
{"Paint:09607A",-0.731,1.836,0,1.651,0.467,1.304,{{"swing",0,0,1,-0.731,1.622,0,0.066,0.413,0}}},
}
M.orrery_viking = {
{"Paint:502663",0,1.128,0,4.111,2.255,4.111},
{"Metal:FFB52E",0,3.093,0,6.866,5.895,6.247},
{"Paint:7A3E1C",0,2.035,0.162,3.25,3.121,3.092},
{"Neon:55FFAD",-0.049,3.007,0,2.015,0.799,2.063},
{"Paint:15958E",0.049,3.007,-0.12,2.015,0.799,1.824},
{"Neon:5FE8FF",0,2.986,0,3.37,3.295,3.687},
{"Neon:FFD04A",0,3.705,0,1.51,1.525,1.51},
{"Paint:15958E",-0.129,3.792,-0.952,3.402,1.997,0.735,{{"spin",-0.444,0.876,0.187,0,3.705,0,0.139,0,0}}},
{"Neon:5FE8FF",-0.729,3.198,0.299,2.179,0.876,3.517,{{"spin",-0.444,0.876,0.187,0,3.705,0,0.139,0,0}}},
{"Paint:502663",-1.036,4.444,0.382,2.281,1.565,4.741,{{"spin",0.4,0.841,-0.365,0,3.705,0,-0.084,0,0}}},
{"Metal:FFB52E",0.874,3.594,1.019,3.24,2.954,3.762,{{"spin",0.4,0.841,-0.365,0,3.705,0,-0.084,0,0}}},
{"Paint:2683BE",1.564,3.768,0.962,3.365,4.533,4.548,{{"spin",-0.356,0.775,0.522,0,3.705,0,0.056,0,0}}},
{"Metal:FFB52E",0.082,4.682,-1.403,6.644,2.422,1.857,{{"spin",-0.356,0.775,0.522,0,3.705,0,0.056,0,0}}},
{"Neon:5FE8FF",0,3.705,0,2.66,2.021,2.797,{{"spin",0,1,0,0,3.705,0,0.107,0,0}}},
}
M.genie_viking = {
{"Metal:FFB52E",0.144,1.8,0,7.042,3.601,3.753},
{"Paint:502663",0.777,1.86,0,5.498,2.11,3.267},
{"Neon:5FE8FF",0,1.705,0,4.834,0.571,3.964},
{"Paint:FFF3DC",0,3.051,0,2.72,1.298,0.416},
{"Neon:5FE8FF",1.42,4.764,0.236,4.562,4.423,2.467,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Paint:2CC8BE",-0.069,6.021,0.185,4.492,2.588,2.553,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Paint:FFF3DC",-0.136,6.066,0,3.791,4.669,3.277,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Paint:192039",0.081,6.282,1.009,1.157,0.287,0.469,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Metal:59606F",-0.136,7.136,0,2.382,1.159,2.382,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Metal:FFB52E",-0.136,6.847,0,2.91,0.824,2.609,{{"bob",0,1,0,0,0,0,0.121,0.44,0}}},
{"Metal:FFB52E",-2.498,6.492,0.84,2.069,2.667,1.295,{{"bob",0,1,0,0,0,0,0.121,0.44,0},{"swing",0.21,0,0.978,-1.929,5.844,0.699,0.105,0.593,0}}},
{"Metal:59606F",-2.581,7.036,0.84,2.24,1.77,1.271,{{"bob",0,1,0,0,0,0,0.121,0.44,0},{"swing",0.21,0,0.978,-1.929,5.844,0.699,0.105,0.593,0}}},
{"Neon:5FE8FF",-2.553,6.989,1.328,0.381,0.573,0.123,{{"bob",0,1,0,0,0,0,0.121,0.44,0},{"swing",0.21,0,0.978,-1.929,5.844,0.699,0.105,0.593,0}}},
}
M.lotus_samurai = {
{"Paint:08786D",0,0.829,0,5.545,1.657,5.545},
{"Metal:FFB52E",0,1.958,0,5.712,3.24,5.712},
{"Paint:42E5BA",0,0.489,0,5.364,0.118,5.364},
{"Paint:DA326B",0,1.624,0.079,5.666,1.726,5.58},
{"Paint:FF91BC",0,1.9,0,4.077,2.048,4.077},
{"Paint:FFF3DC",0,2.029,0,2.494,2.077,2.615},
{"Neon:FFD04A",0,3.624,0.032,2.106,0.464,2.074},
{"Neon:FFD04A",0,4.929,0,1.399,1.413,1.399,{{"bob",0,1,0,0,4.929,0,0.217,0.43,0}}},
{"Metal:FFB52E",0,4.929,0,2.233,2.233,0.144,{{"bob",0,1,0,0,4.929,0,0.217,0.43,0}}},
{"Paint:FFF3DC",0,4.929,0,2.914,2.789,0.196,{{"bob",0,1,0,0,4.929,0,0.217,0.43,0}}},
{"Paint:FFF3DC",0,1.065,0,5.114,1.043,6.956,{{"spin",0,1,0,0,0,0,0.07,0,0}}},
{"Paint:E6243C",0,0.924,0,2.647,1.39,6.951,{{"spin",0,1,0,0,0,0,0.07,0,0}}},
{"Paint:1C1936",0,1.253,0,2.507,0.205,6.726,{{"spin",0,1,0,0,0,0,0.07,0,0}}},
{"Metal:FFB52E",0,1.158,0,1.608,0.865,7.371,{{"spin",0,1,0,0,0,0,0.07,0,0}}},
}
M.sword_samurai = {
{"Paint:1C1936",0,3.73,0,4.202,7.461,4.418},
{"Metal:FFB52E",-0.09,4.062,0,4.76,7.398,4.524},
{"Paint:565576",-0.092,0.972,0.257,4.28,2.375,3.338},
{"Paint:08786D",-0.09,2.086,-0.857,4.579,3.45,0.954},
{"Paint:42E5BA",-0.065,2.774,-0.751,6.071,1.966,0.898},
{"Paint:FF91BC",0,3.242,0.336,3.313,5.389,2.384},
{"Paint:FFF3DC",-0.512,1.101,1.414,0.595,0.566,0.057},
{"Metal:DCE4F2",0.02,3.114,0,1.932,4.788,0.406},
{"Neon:FF739B",0.193,3.941,0,0.816,3.083,1.955},
{"Paint:E6243C",0.59,6.471,0,0.834,2.209,0.601},
{"Paint:E6243C",1.799,6.844,0.007,2.193,1.736,0.48,{{"swing",0,0,1,0.712,7.578,0,0.13,0.54,0}}},
{"Metal:FFB52E",2.746,6.837,0,0.407,0.408,0.38,{{"swing",0,0,1,0.712,7.578,0,0.13,0.54,0}}},
{"Paint:FF91BC",0,3.18,0,3.738,2.583,3.894,{{"spin",0,1,0,0,0,0,0.065,0,0}}},
}
M.carousel_samurai = {
{"Paint:1C1936",0,0.423,0,5.969,0.846,5.969},
{"Metal:FFB52E",0,2.569,0,6.079,5.054,6.079},
{"Paint:42E5BA",0,0.4,0,6.108,0.375,6.108},
{"Paint:E6243C",0,3.603,0,0.692,5.678,0.692},
{"Paint:FFF3DC",0,2.475,0,5.303,1.689,5.303,{{"spin",0,1,0,0,0,0,0.08,0,0},{"bob",0,1,0,0,0,0,0.291,0.49,0}}},
{"Paint:08786D",0,2.609,0,3.222,1.656,5.295,{{"spin",0,1,0,0,0,0,0.08,0,0},{"bob",0,1,0,0,0,0,0.291,0.49,0}}},
{"Paint:1C1936",0,2.706,0,5.143,0.732,5.143,{{"spin",0,1,0,0,0,0,0.08,0,0},{"bob",0,1,0,0,0,0,0.291,0.49,0}}},
{"Metal:FFB52E",0,2.682,0,5.888,1.605,5.888,{{"spin",0,1,0,0,0,0,0.08,0,0},{"bob",0,1,0,0,0,0,0.291,0.49,0}}},
{"Paint:E6243C",0,2.149,0,5.295,1.656,3.222,{{"spin",0,1,0,0,0,0,0.08,0,0},{"bob",0,1,0,0,0,0,0.291,0.49,0}}},
{"Metal:FFB52E",0,3.703,0,7.233,5.807,7.233,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
{"Paint:FFF3DC",0,5.705,0,7.134,1.547,7.134,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
{"Neon:FFD04A",0,5.812,0,7.6,3.263,7.6,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
{"Paint:1C1936",0,4.6,0,7.349,0.975,7.349,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
{"Paint:E6243C",0,5.392,0,7.566,2.173,7.566,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
}
M.dragon_samurai = {
{"Paint:1C1936",0,0.285,0,5.57,0.569,5.57},
{"Metal:FFB52E",0,0.529,0,5.774,0.232,5.774},
{"Paint:E6243C",0,0.651,0,5.286,0.203,5.286},
{"Paint:42E5BA",0.28,2.582,-0.078,6.271,4.391,5.734},
{"Paint:08786D",0.868,2.501,-1.222,5.42,2.179,2.159},
{"Paint:FFF3DC",-0.009,2.419,0.999,3.707,3.497,2.56},
{"Metal:FFB52E",0,6.146,0.73,6.52,4.508,3.467,{{"swing",0,1,0,0,5.428,0,0.24,0.27,0}}},
{"Paint:08786D",0,6.116,-0.385,6.436,3.664,4.244,{{"swing",0,1,0,0,5.428,0,0.24,0.27,0}}},
{"Paint:42E5BA",0,5.428,0.415,4.757,3.944,4.652,{{"swing",0,1,0,0,5.428,0,0.24,0.27,0}}},
{"Paint:1C1936",0,5.467,2.024,3.232,1.35,1.478,{{"swing",0,1,0,0,5.428,0,0.24,0.27,0}}},
{"Paint:FFF3DC",-0.039,4.873,1.586,2.72,2.102,2.03,{{"swing",0,1,0,0,5.428,0,0.24,0.27,0}}},
{"Neon:FFD04A",0,2.663,2.419,1.542,1.565,1.503,{{"bob",0,1,0,0,2.663,2.419,0.106,0.58,0}}},
{"Metal:FFB52E",0,2.663,2.419,1.829,1.142,1.606,{{"bob",0,1,0,0,2.663,2.419,0.106,0.58,0}}},
}
M.hourglass_samurai = {
{"Paint:08786D",0,4.211,0,5.558,8.021,5.558},
{"Metal:FFB52E",0,4.211,0,6.051,8.4,5.6},
{"Paint:1C1936",0,4.211,0,5.6,6.926,5.6},
{"Paint:42E5BA",0,4.211,0,7.339,7.844,5.541},
{"Glass:D8F2FF",0,4.211,0,4.126,6.653,4.126},
{"Paint:FF91BC",0,4.217,0.368,6.893,8.087,4.567},
{"Paint:DA326B",0,4.239,0.366,5.908,6.101,0.076},
{"Neon:FF739B",0,4.442,0,3.709,3.832,3.747},
{"Paint:FFF3DC",0,3.924,0.04,1.587,3.336,2.507,{{"spin",0,1,0,0,0,0,0.12,0,0}}},
{"Paint:FFF3DC",0,4.217,2.383,2.857,8.087,0.064},
}
M.musicbox_samurai = {
{"Metal:FFB52E",0,4.2,-0.409,6.984,8.4,7.346},
{"Paint:E6243C",0,4.398,-0.719,6.672,7.106,6.554},
{"Paint:1C1936",0,5.432,-0.634,7.139,5.637,6.74},
{"Paint:FF91BC",0,4.384,-0.726,6.852,6.525,6.787},
{"Paint:FFF3DC",0,7.271,-3.164,5.419,1.661,0.459},
{"Paint:FFF3DC",-0.068,5.593,0.056,3.219,4.736,2.713,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Paint:FF91BC",0,6.854,0.617,2.419,1.787,1.163,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Paint:1C1936",0,6.378,1.306,1.481,0.7,0.248,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Paint:E6243C",0,5.153,0.379,2.398,2.486,2.8,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Metal:FFB52E",-0.334,4.509,1.245,1.344,2.035,0.454,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Neon:FFD04A",0,5.204,1.446,0.4,0.4,0.178,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0}}},
{"Paint:FFF3DC",1.446,5.227,0.6,1.039,1.79,0.742,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0},{"swing",1,0,0,1.134,4.626,0.6,0.42,0.86,0}}},
{"Paint:FF91BC",1.601,5.716,0.912,0.429,0.44,0.408,{{"spin",0,1,0,0,3.425,0.178,0.09,0,0},{"swing",1,0,0,1.134,4.626,0.6,0.42,0.86,0}}},
}
M.crown_samurai = {
{"Paint:E6243C",0.239,1.692,0.595,6.181,3.118,6.893},
{"Metal:FFB52E",0.156,2.215,0.4,6.76,4.393,7.249},
{"Paint:1C1936",0,1.765,0.269,6.314,2.822,6.866},
{"Paint:42E5BA",0,1.84,0,6.353,0.778,6.353},
{"Paint:E6243C",0.96,1.783,3.638,1.127,1.14,0.448,{{"spin",0.255,0,0.967,0.96,1.783,3.638,0.055,0,0}}},
{"Neon:FFD04A",0.987,1.783,3.739,0.569,0.558,0.256,{{"spin",0.255,0,0.967,0.96,1.783,3.638,0.055,0,0}}},
{"Neon:FFD04A",0,3.786,0,4.93,1.298,4.93,{{"spin",0,1,0,0,0,0,0.06,0,0}}},
}
M.lighthouse_samurai = {
{"Paint:1854A0",0,0.221,0,5,0.442,5},
{"Neon:5FE8FF",0,0.374,0,5.068,0.291,5.068},
{"Paint:4B486A",0.018,0.731,0.055,4.864,1.63,4.857},
{"Paint:FFF3DC",0,2.321,0,4.922,3.997,5.123},
{"Paint:E6243C",0,3.884,0,3.232,5.42,3.232},
{"Neon:FFD04A",0,4.762,0,2.992,6.667,2.992},
{"Metal:FFB52E",0,5.13,0,3.635,4.705,3.635},
{"Paint:1C1936",0,5.001,0,3.417,4.356,3.417},
{"Neon:FFD04A",0,5.816,0,4.854,0.729,0.456,{{"spin",0,1,0,0,5.816,0,0.16,0,0}}},
}
M.butterfly_samurai = {
{"Metal:FFB52E",0,3.121,0,3.146,6.242,3.146},
{"Paint:1C1936",0,3.047,0,2.831,5.125,2.831},
{"Neon:FF739B",0,3.424,0,3.114,5.81,2.959},
{"Paint:E6243C",-1.96,4.329,-0.298,3.493,5.809,0.724,{{"flap",0,1,0,-0.225,3.959,0,-0.39,0.54,0}}},
{"Paint:FFF3DC",-2.128,4.303,-0.252,2.557,5.166,0.769,{{"flap",0,1,0,-0.225,3.959,0,-0.39,0.54,0}}},
{"Paint:1C1936",-2.517,4.329,-0.393,2.566,5.809,0.652,{{"flap",0,1,0,-0.225,3.959,0,-0.39,0.54,0}}},
{"Metal:FFB52E",-1.908,4.326,-0.274,3.507,5.831,0.768,{{"flap",0,1,0,-0.225,3.959,0,-0.39,0.54,0}}},
{"Paint:DA326B",-2.003,4.333,-0.305,3.578,5.285,0.738,{{"flap",0,1,0,-0.225,3.959,0,-0.39,0.54,0}}},
{"Paint:E6243C",1.96,4.329,-0.298,3.493,5.809,0.724,{{"flap",0,1,0,0.225,3.959,0,0.39,0.54,0}}},
{"Paint:FFF3DC",2.128,4.303,-0.252,2.557,5.166,0.769,{{"flap",0,1,0,0.225,3.959,0,0.39,0.54,0}}},
{"Paint:1C1936",2.517,4.329,-0.393,2.566,5.809,0.652,{{"flap",0,1,0,0.225,3.959,0,0.39,0.54,0}}},
{"Metal:FFB52E",1.908,4.326,-0.274,3.507,5.831,0.768,{{"flap",0,1,0,0.225,3.959,0,0.39,0.54,0}}},
{"Paint:DA326B",2.003,4.333,-0.305,3.578,5.285,0.738,{{"flap",0,1,0,0.225,3.959,0,0.39,0.54,0}}},
}
M.balloon_samurai = {
{"Paint:1C1936",0,1.655,0,3.956,3.21,3.45},
{"Metal:FFB52E",0,0.942,0,3.039,1.821,2.682},
{"Paint:E6243C",0,1.268,0,2.512,2.054,2.512},
{"Paint:E6243C",0,5.507,0.23,5.708,5.588,6.168,{{"bob",0,1,0,0,5.367,0,0.064,0.34,0}}},
{"Metal:FFB52E",0,5.387,-0.027,5.874,5.364,6.224,{{"bob",0,1,0,0,5.367,0,0.064,0.34,0}}},
{"Paint:1C1936",0,5.497,0.245,3.789,5.869,6.278,{{"bob",0,1,0,0,5.367,0,0.064,0.34,0}}},
{"Paint:FFF3DC",0,5.909,0.169,4.717,3.296,6.468,{{"bob",0,1,0,0,5.367,0,0.064,0.34,0}}},
{"Neon:FFD04A",0,1.849,0,1.285,1.384,1.351},
}
M.mask_samurai = {
{"Metal:FFB52E",0,0.998,0,4.011,1.996,4.011},
{"Paint:E6243C",0,0.857,0,3.61,0.623,3.61},
{"Paint:1C1936",0,2.784,0,0.362,3.407,0.362},
{"Paint:1C1936",0,4.578,0.638,4.261,1.793,1.517,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0}}},
{"Paint:FFF3DC",0,5.519,0.634,5.312,5.762,1.256,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0}}},
{"Paint:E6243C",0,5.653,0.621,4.663,4.518,1.412,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0}}},
{"Metal:FFB52E",0,5.99,0.361,5.039,1.171,0.982,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0}}},
{"Paint:FF91BC",0,5.578,0.759,5.791,1.027,0.104,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0}}},
{"Metal:FFB52E",-2.633,4.392,0.428,0.618,2.169,0.393,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,-2.375,5.451,0.428,0.14,0.53,-1}}},
{"Neon:FFD04A",-2.745,3.68,0.428,0.494,0.506,0.469,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,-2.375,5.451,0.428,0.14,0.53,-1}}},
{"Paint:E6243C",-2.745,3.037,0.428,0.623,0.915,0.623,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,-2.375,5.451,0.428,0.14,0.53,-1}}},
{"Metal:FFB52E",2.633,4.392,0.428,0.618,2.169,0.393,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,2.375,5.451,0.428,0.14,0.53,1}}},
{"Neon:FFD04A",2.745,3.68,0.428,0.494,0.506,0.469,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,2.375,5.451,0.428,0.14,0.53,1}}},
{"Paint:E6243C",2.745,3.037,0.428,0.623,0.915,0.623,{{"swing",0,1,0,0,4.965,0.35,0.24,0.23,0},{"swing",0,0,1,2.375,5.451,0.428,0.14,0.53,1}}},
}
M.world_samurai = {
{"Metal:FFB52E",0,2.899,0,6.144,5.798,6.144},
{"Paint:1854A0",0,2.991,0,5.53,4.761,5.53},
{"Neon:FF739B",0,0.872,0,5.843,0.436,5.647},
{"Paint:FFF3DC",0.014,3.56,0,5.066,4.818,5.038},
{"Glass:D8F2FF",0,4.445,0,7.6,7.626,7.6},
{"Paint:42E5BA",0,1.645,0,5.229,0.545,5.229},
{"Paint:E6243C",0,2.586,1.248,4.35,1.942,1.431},
{"Paint:1C1936",0.449,3.53,0.888,4.911,3.578,1.984},
{"Paint:FF91BC",1.457,5.05,0.113,3.429,2.134,1.948},
{"Neon:FFD04A",0,3.399,1.737,3.766,0.49,0.478},
{"Paint:FF91BC",0.07,4.508,0.253,6.253,5.215,6.16,{{"spin",0,1,0,0,0,0,0.042,0,0}}},
{"Paint:FFF3DC",-0.07,4.673,0.111,6.253,5.504,5.876,{{"spin",0,1,0,0,0,0,0.042,0,0}}},
}
M.train_samurai = {
{"Paint:1C1936",-0.041,2.445,-0.177,6.342,4.65,3.123},
{"Paint:08786D",0,1.727,0,6.077,3.454,2.729},
{"Metal:FFB52E",-0.145,3.158,-0.053,6.333,3.234,3.57},
{"Paint:E6243C",-1.691,1.036,-0.182,1.548,1.302,2.501,{{"spin",-0.107,0,0.994,-1.691,1.036,-0.182,-0.28,0,0}}},
{"Metal:FFB52E",-1.691,1.036,-0.182,1.443,1.182,2.721,{{"spin",-0.107,0,0.994,-1.691,1.036,-0.182,-0.28,0,0}}},
{"Paint:E6243C",0,1.036,0,1.548,1.302,2.501,{{"spin",-0.107,0,0.994,0,1.036,0,-0.28,0,0}}},
{"Metal:FFB52E",0,1.036,0,1.443,1.182,2.721,{{"spin",-0.107,0,0.994,0,1.036,0,-0.28,0,0}}},
{"Paint:E6243C",1.691,1.036,0.182,1.548,1.302,2.501,{{"spin",-0.107,0,0.994,1.691,1.036,0.182,-0.28,0,0}}},
{"Metal:FFB52E",1.691,1.036,0.182,1.443,1.182,2.721,{{"spin",-0.107,0,0.994,1.691,1.036,0.182,-0.28,0,0}}},
{"Paint:E6243C",-0.058,2.555,-0.177,6.139,3.763,2.954},
{"Neon:FFD04A",0.127,2.879,-0.177,5.725,1.508,2.169},
{"Paint:FFF3DC",-0.107,2.416,-0.041,3.53,1.213,2.358},
{"Paint:FFF3DC",0.719,5.854,0.019,2.207,2.37,0.943,{{"bob",0,1,0,1.559,3.294,0.167,0.097,0.7,0}}},
}
M.ship_samurai = {
{"Paint:1C1936",0.872,1.577,0,7.21,3.153,1.864},
{"Metal:FFB52E",0.479,2.4,0,6.831,4.204,3.891},
{"Paint:E6243C",1.08,1.766,0,6.404,2.815,3.111},
{"Glass:D8F2FF",0.371,2.556,0,6.989,3.753,3.753},
{"Paint:08786D",-0.416,1.12,0,4.773,0.277,1.536},
{"Paint:1C1936",-0.248,2.393,0,4.472,2.566,0.992,{{"swing",0,0,1,-0.365,1.297,0,0.041,0.35,0}}},
{"Metal:FFB52E",-0.257,2.899,0.007,4.421,2.841,1.087,{{"swing",0,0,1,-0.365,1.297,0,0.041,0.35,0}}},
{"Paint:E6243C",-0.417,3.012,0,3.511,1.995,0.113,{{"swing",0,0,1,-0.365,1.297,0,0.041,0.35,0}}},
{"Neon:FFD04A",-0.391,2.88,0,2.98,0.944,0.229,{{"swing",0,0,1,-0.365,1.297,0,0.041,0.35,0}}},
{"Paint:FFF3DC",-0.437,1.195,0,4.768,0.29,1.799},
{"Paint:42E5BA",-0.437,1.195,0,3.836,0.29,1.799},
}
M.orrery_samurai = {
{"Metal:FFB52E",0,3.117,0,3.282,6.235,3.282},
{"Paint:08786D",0,0.663,0,2.954,0.482,2.954},
{"Paint:FF91BC",0,3.714,0,3.19,6.524,3.054},
{"Paint:1C1936",0,3.414,0.003,1.897,5.036,1.904},
{"Neon:FFD04A",0,3.048,0,2.048,3.239,2.048},
{"Metal:FFB52E",0,3.902,0,5.283,5.041,6.101,{{"spin",0.589,0.724,-0.359,0,3.644,0,-0.084,0,0}}},
{"Paint:E6243C",-2.023,5.866,1.162,0.768,0.783,0.777,{{"spin",0.589,0.724,-0.359,0,3.644,0,-0.084,0,0}}},
{"Paint:08786D",1.012,2.533,-0.581,3.326,0.568,5.298,{{"spin",0.589,0.724,-0.359,0,3.644,0,-0.084,0,0}}},
{"Paint:42E5BA",0,3.644,0,4.164,3.57,4.808,{{"spin",-0.589,0.724,0.359,0,3.644,0,0.084,0,0}}},
{"Paint:E6243C",1.588,3.975,1.941,0.768,0.776,0.78,{{"spin",-0.589,0.724,0.359,0,3.644,0,0.084,0,0}}},
{"Paint:FF91BC",-0.794,3.478,-0.97,2.716,3.46,2.825,{{"spin",-0.589,0.724,0.359,0,3.644,0,0.084,0,0}}},
{"Paint:FFF3DC",0,5.809,0.424,1.329,2.613,1.076},
{"Paint:E6243C",0.497,6.163,0.723,0.504,0.479,0.05},
}
M.genie_samurai = {
{"Metal:FFB52E",0.224,1.572,0,6.92,3.144,4.069},
{"Paint:792786",0.746,1.644,0,5.285,2.708,3.793},
{"Paint:42E5BA",0,1.707,0,4.255,0.428,4.255},
{"Paint:E6243C",0,2.983,0,0.586,0.872,0.586},
{"Paint:42E5BA",0.367,5.161,0,5.78,4.64,2.212,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Paint:1C1936",-0.293,6.884,0,3.276,2.163,3.276,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Paint:FFF3DC",-0.293,6.154,0.941,2.101,0.612,0.438,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Metal:FFB52E",-0.293,7.434,1.077,4.046,1.933,1.684,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Paint:E6243C",-0.293,6.828,0,3.428,0.275,3.428,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Neon:FFD04A",-0.293,7.052,1.805,0.359,0.607,0.359,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0}}},
{"Neon:FFD04A",-0.293,6.757,0.076,4.938,2.569,4.863,{{"swing",0.267,0.964,0,3.121,2.845,0,0.094,0.31,0},{"spin",0,1,0,-0.293,6.259,0,0.13,0,0}}},
}
M.lotus_atlantis = {
{"Paint:073661",0,0.527,0,5.601,1.055,5.601},
{"Metal:FFCA54",0,0.575,0,5.524,0.873,5.524},
{"Gem:20E6CC",0,2.737,0,5.773,4.799,5.773},
{"Paint:08799C",0,1.753,0.091,6.442,2.036,6.344},
{"Paint:2CC8BE",0,2.383,0,5.284,2.893,5.284,{{"spin",0,1,0,0,1.036,0,0.048,0,0}}},
{"Gem:20E6CC",0,2.606,0,3.526,2.787,3.526,{{"spin",0,1,0,0,1.036,0,0.048,0,0}}},
{"Paint:FFF3DC",0.005,2.56,0.006,2.603,2.295,2.592,{{"spin",0,1,0,0,1.036,0,0.048,0,0}}},
{"Metal:FFCA54",-0.045,3.817,-0.023,2.607,0.69,2.629,{{"spin",0,1,0,0,1.036,0,0.048,0,0}}},
{"Neon:86FFF4",0,4.737,0,1.964,1.995,1.915,{{"bob",0,1,0,0,4.737,0,0.307,0.51,0}}},
{"Metal:FFCA54",0,4.737,0,3.157,1.572,2.71,{{"bob",0,1,0,0,4.737,0,0.307,0.51,0}}},
{"Paint:FFF3DC",0.079,4.52,0.139,4.641,1.163,0.157},
}
M.sword_atlantis = {
{"Paint:08799C",0,0.425,0,4.324,0.85,4.324},
{"Metal:FFCA54",0,0.185,0,4.287,0.176,4.287},
{"Neon:86FFF4",0,0.44,0,4.302,0.318,4.524},
{"Paint:FF5164",0.01,1.59,-0.373,3.916,1.903,0.883},
{"Gem:20E6CC",0,3.168,0.532,3.776,5.597,1.398},
{"Paint:073661",0,2.481,0,1.294,2.855,1.109,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Metal:FFCA54",0,2.984,0,4.294,4.747,1.154,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Neon:86FFF4",0,4.152,0.093,0.429,6.664,0.833,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Paint:FFF3DC",0,5.726,0,1.628,5.347,0.307,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Paint:08799C",0,5.827,0,1.004,4.587,0.484,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Gem:20E6CC",0,3.319,0,3.119,0.291,0.792,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Paint:FF5164",-0.035,3.208,0,1.062,1.076,1.412,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Neon:FFEC87",0,3.188,0,0.303,0.303,1.781,{{"bob",0,1,0,0,3.086,0,0.185,0.45,0}}},
{"Paint:FFF3DC",-1.191,5.456,0.115,0.413,0.964,0.13},
}
M.carousel_atlantis = {
{"Paint:08799C",0,0.514,0,6.811,1.028,6.811},
{"Metal:FFCA54",0,0.584,0,6.852,0.877,6.852},
{"Paint:FFF3DC",0,0.564,0,7.174,0.476,7.174},
{"Paint:FFF3DC",0,4.242,0,7.301,6.469,7.301,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Metal:FFCA54",0,4.448,0,7.351,6.921,7.351,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Gem:20E6CC",0,2.769,0,3.139,2.54,5.305,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Paint:073661",0,3.642,0,4.851,0.487,4.851,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Paint:FF5164",0,4.608,0,7.301,5.737,7.301,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Paint:08799C",0,5.072,0,7.44,0.435,7.44,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Neon:FFEC87",0,5.072,0,7.44,0.435,7.44,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
{"Neon:86FFF4",0,7.718,0,1.129,1.129,1.129,{{"spin",0,1,0,0,0,0,0.095,0,0}}},
}
M.dragon_atlantis = {
{"Paint:08799C",0,0.388,0,4.318,0.776,4.318},
{"Metal:FFCA54",0,2.558,0.138,7.541,4.837,4.595},
{"Gem:20E6CC",0,0.489,0.004,4.738,0.53,4.69},
{"Paint:2CC8BE",0.48,2.227,0.009,4.324,3.374,3.064},
{"Paint:FF5164",0,3.508,-0.846,7.542,2.949,0.818},
{"Paint:FFF3DC",0,2.058,0.875,2.935,2.598,1.648},
{"Paint:2CC8BE",0,4.369,0.514,3.506,3.07,3.596,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Paint:073661",0,4.24,1.529,2.684,1.919,1.564,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Paint:FFF3DC",0.018,4.324,1.417,2.608,2.313,1.383,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Metal:FFCA54",0,5.03,0.006,3.401,3.206,3.249,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Paint:FF5164",0,4.403,0.118,4.883,1.556,0.439,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Gem:20E6CC",0,4.517,1.46,2.659,1.132,0.595,{{"swing",0,0,1,0,4.369,0.202,0.092,0.42,0}}},
{"Neon:86FFF4",0,2.142,1.678,1.362,1.383,1.328},
}
M.hourglass_atlantis = {
{"Paint:08799C",0,4.2,0,5.376,8.4,5.376},
{"Metal:FFCA54",0,4.2,0,6.585,8.104,5.418},
{"Paint:FFF3DC",0,4.2,0,5.637,7.766,5.637},
{"Glass:D8F2FF",0,4.2,0,3.935,6.426,3.935},
{"Paint:FF5164",0,4.2,0,7.166,6.902,0.88},
{"Gem:20E6CC",0,1.859,0,3.658,1.617,3.696},
{"Neon:FFEC87",0,4.326,0,3.326,3.696,3.36},
{"Neon:86FFF4",0,4.198,0.079,3.116,1.513,3.038,{{"spin",0,1,0,0,4.2,0,0.146,0,0}}},
{"Neon:86FFF4",0,4.2,0,5.914,0.286,1.31},
}
M.musicbox_atlantis = {
{"Paint:08799C",0,0.844,0,5.8,1.689,5.8},
{"Metal:FFCA54",0,3.195,0.258,5.907,5.976,6.423},
{"Gem:20E6CC",0,1.012,0,5.744,0.561,5.745},
{"Paint:FFF3DC",0,3.542,-0.202,6.028,5.781,6.255},
{"Paint:FFA698",0,4.055,-2.722,6.616,5.562,1.774},
{"Paint:073661",0,1.762,0,4.919,0.202,4.919},
{"Metal:FFCA54",0,3.676,0,3.524,3.767,3.524,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Gem:20E6CC",0,2.014,0,3.047,0.175,3.047,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Paint:2CC8BE",0.292,4.416,0,2.421,3.811,0.745,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Paint:FF5164",-0.708,4.826,0,1.511,2.118,1.172,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Paint:073661",0.164,5.545,0,0.371,0.371,1.134,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Paint:FFF3DC",0.218,5.618,0,0.12,0.12,1.192,{{"spin",0,1,0,0,1.902,0,0.143,0,0}}},
{"Paint:073661",0.187,4.512,-0.422,4.89,2.409,0.367,{{"bob",0,1,0,0,0,0,0.231,0.52,0}}},
{"Neon:86FFF4",0,4.148,-0.285,4.255,1.575,0.327,{{"bob",0,1,0,0,0,0,0.231,0.52,0}}},
}
M.crown_atlantis = {
{"Paint:073661",0,0.801,0,6.04,1.603,6.04},
{"Metal:FFCA54",0,1.994,0.054,6.498,3.924,6.725},
{"Gem:20E6CC",0,1.885,0.041,6.439,2.965,6.688},
{"Paint:FFF3DC",0,1.394,0.594,5.858,1.981,7.047},
{"Neon:86FFF4",0,3.652,0.055,6.707,1.099,6.942},
{"Paint:FF5164",0.009,2.62,1.57,7.441,2.992,3.819},
{"Paint:FFA698",0,2.198,3.291,2.441,2.08,0.502},
{"Neon:86FFF4",0,4.627,0,6.146,1.163,6.462,{{"spin",0,1,0,0,3.813,0,0.093,0,0}}},
}
M.lighthouse_atlantis = {
{"Paint:08799C",0,3.649,0,5.453,7.298,5.453},
{"Gem:20E6CC",0,0.299,0,5.453,0.158,5.453},
{"Paint:FFF3DC",0,2.358,0.041,5.585,4.327,5.544},
{"Paint:2CC8BE",0,2.519,0,2.683,2.527,2.683},
{"Metal:FFCA54",0,4.405,0,5.036,7.99,4.625},
{"Paint:073661",0,2.557,0.061,2.726,4.149,2.848},
{"Neon:FFEC87",0,2.876,0,2.57,0.369,2.57},
{"Neon:FFEC87",0,5.353,0,5.167,1.577,1.177,{{"spin",0,1,0,0,5.353,0,0.24,0,0}}},
{"Paint:FF5164",-0.047,1.425,0.074,4.073,1.967,4.014},
{"Paint:FFA698",0,0.539,0,4.738,0.642,4.257},
}
M.butterfly_atlantis = {
{"Paint:073661",0,2.643,0,3.484,5.286,3.484},
{"Metal:FFCA54",0,3.027,0,3.517,5.708,3.517},
{"Neon:86FFF4",0,3.201,0,3.101,5.591,3.26},
{"Paint:FF5164",0.005,1.061,0,2.509,0.893,0.307},
{"Paint:073661",-1.902,4.011,0.286,3.785,5.565,1.074,{{"flap",0,1,0,0,3.873,0,-0.31,0.64,0}}},
{"Gem:20E6CC",-1.913,5.231,0.349,3.255,2.655,0.971,{{"flap",0,1,0,0,3.873,0,-0.31,0.64,0}}},
{"Paint:FF5164",-1.462,3.558,0.298,2.47,4.132,0.891,{{"flap",0,1,0,0,3.873,0,-0.31,0.64,0}}},
{"Neon:86FFF4",-2.209,4.46,0.39,2.01,3.597,1.016,{{"flap",0,1,0,0,3.873,0,-0.31,0.64,0}}},
{"Paint:073661",1.902,4.011,0.286,3.785,5.565,1.074,{{"flap",0,1,0,0,3.873,0,0.31,0.64,0}}},
{"Gem:20E6CC",1.913,5.231,0.349,3.255,2.655,0.971,{{"flap",0,1,0,0,3.873,0,0.31,0.64,0}}},
{"Paint:FF5164",1.462,3.558,0.298,2.47,4.132,0.891,{{"flap",0,1,0,0,3.873,0,0.31,0.64,0}}},
{"Neon:86FFF4",2.209,4.46,0.39,2.01,3.597,1.016,{{"flap",0,1,0,0,3.873,0,0.31,0.64,0}}},
}
M.balloon_atlantis = {
{"Paint:08799C",0,0.547,0,2.275,1.093,2.275},
{"Metal:FFCA54",0,2.048,0,4.071,4.022,3.545},
{"Paint:FFF3DC",0,0.581,0,2.121,0.491,2.126},
{"Paint:FF5164",0,0.615,1.076,0.785,0.773,0.432},
{"Neon:FFEC87",0,1.714,0,0.639,1.141,0.639},
{"Paint:FF5164",0,5.699,0,6.013,3.822,6.013,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Paint:FFA698",0,4.372,0,6.275,5.618,6.275,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Neon:86FFF4",0,6.029,0,6.672,4.743,6.672,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Gem:20E6CC",-0.555,2.735,-0.035,4.514,2.343,4.922,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Metal:FFCA54",0,6.078,0,6.169,3.421,6.169,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Paint:073661",0,5.597,2.696,2.846,1.029,0.644,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
{"Paint:FFF3DC",0.095,5.79,2.723,2.482,0.261,0.3,{{"bob",0,1,0,0,4.106,0,0.171,0.44,0}}},
}
M.mask_atlantis = {
{"Metal:FFCA54",0,2.162,0,3.151,4.325,3.151},
{"Paint:08799C",0,0.776,0,2.836,0.565,2.836},
{"Neon:86FFF4",0,0.706,0,3.126,0.353,2.967},
{"Paint:073661",0,4.608,-0.455,7.571,3.939,1.413,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Paint:2CC8BE",0,5.164,-0.492,7.036,1.841,1.363,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Gem:20E6CC",0,3.661,-0.456,5.474,1.507,1.047,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Paint:FFF3DC",0,5.24,-0.644,6.11,0.716,1.022,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Metal:FFCA54",0,3.998,-0.054,4.332,3.521,0.719,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Paint:FF5164",0,5.518,0.048,3.739,1.965,0.951,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Neon:86FFF4",0,3.366,0.231,3.348,3.385,1.599,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
{"Paint:FFA698",0,5.374,0.408,1.887,1.615,0.342,{{"swing",0,1,0,0,3.913,0,0.29,0.29,0}}},
}
M.world_atlantis = {
{"Paint:2CC8BE",0,0.74,0,6.601,1.48,6.601},
{"Metal:FFCA54",0,2.591,0,6.854,4.932,6.854},
{"Paint:073661",0,0.787,0,6.467,0.738,6.467},
{"Paint:FFF3DC",0,2.692,0,6.785,4.102,6.785},
{"Glass:D8F2FF",0,4.201,0,7.6,7.6,7.6},
{"Paint:08799C",0,3.908,0,5.281,4.867,5.335},
{"Neon:86FFF4",0,6.406,0,0.426,0.426,0.426},
{"Neon:FFEC87",0,3.453,0,1.493,1.493,1.493},
{"Paint:FF5164",0.009,2.4,-0.622,4.856,1.647,2.718},
{"Gem:20E6CC",0,1.692,1.184,5.005,0.772,1.248},
{"Paint:FF5164",0,4.267,0.567,5.46,2.458,4.841,{{"spin",0,1,0,0,4.267,0,0.087,0,0}}},
{"Metal:FFCA54",0.107,4.28,0.461,5.542,2.735,5.325,{{"spin",0,1,0,0,4.267,0,0.087,0,0}}},
{"Paint:073661",-0.132,4.396,0.627,5.318,1.876,4.864,{{"spin",0,1,0,0,4.267,0,0.087,0,0}}},
{"Paint:FFF3DC",-0.024,4.287,0.028,6.754,5.619,6.197,{{"spin",0,1,0,0,4.267,0,0.087,0,0}}},
}
M.train_atlantis = {
{"Paint:08799C",0,3.013,0,7.154,6.027,3.354},
{"Metal:FFCA54",0,3.016,0,7.6,5.68,2.617},
{"Paint:FF5164",-0.072,1.466,0,6.495,1.174,3.407},
{"Paint:2CC8BE",0.057,2.721,0,6.265,4.377,2.729},
{"Neon:86FFF4",-1.951,6.073,0,0.5,0.5,0.5},
{"Paint:073661",0.04,2.857,0,6.554,4.906,2.693},
{"Paint:FFF3DC",0.112,2.727,0,6.798,1.437,2.595},
{"Gem:20E6CC",1.31,2.895,0,1.344,0.906,2.953},
{"Metal:FFCA54",-2.264,1.378,0,1.281,1.218,3.036,{{"spin",0,0,1,-2.264,1.314,0,-0.347,0,0}}},
{"Metal:FFCA54",-0.357,1.211,0,1.061,1.009,3.016,{{"spin",0,0,1,-0.357,1.157,0,-0.419,0,0}}},
{"Metal:FFCA54",1.266,1.154,0,0.987,0.938,3.009,{{"spin",0,0,1,1.266,1.105,0,-0.451,0,0}}},
{"Metal:FFCA54",2.714,1.05,0,0.85,0.809,2.996,{{"spin",0,0,1,2.714,1.008,0,-0.523,0,0}}},
{"Gem:20E6CC",1.644,6.275,0.022,2.807,2.256,0.567,{{"bob",0,1,0,1.644,5.155,0,0.173,0.57,0}}},
{"Neon:86FFF4",1.644,5.874,0,3.419,0.496,0.335,{{"bob",0,1,0,1.644,5.155,0,0.173,0.57,0}}},
}
M.ship_atlantis = {
{"Paint:073661",-0.624,0.144,0,5.457,0.262,1.996},
{"Metal:FFCA54",0.442,2.376,0,7.352,4.248,4.025},
{"Paint:08799C",0.704,1.726,0,6.892,2.888,2.643},
{"Paint:FF5164",-0.624,0.65,0,4.277,0.444,2.594},
{"Glass:D8F2FF",0.001,2.487,0,6.901,3.807,3.807},
{"Paint:2CC8BE",-0.808,0.917,0,4.733,0.641,2.848},
{"Paint:FFF3DC",-0.826,1.204,0,4.391,0.198,2.401},
{"Paint:08799C",-0.729,1.796,0,4.332,1.169,1.002,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
{"Metal:FFCA54",-0.728,2.91,0.007,4.26,2.326,1.133,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
{"Neon:86FFF4",-0.749,1.598,0,2.428,0.257,1.312,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
{"Paint:FFF3DC",-0.882,2.847,0,3.341,1.949,0.137,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
{"Gem:20E6CC",-0.76,2.773,0,2.807,1.589,0.244,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
{"Paint:FF5164",-1.181,3.215,0,2.861,1.878,0.37,{{"swing",0,0,1,-0.749,1.317,0,0.063,0.39,0}}},
}
M.orrery_atlantis = {
{"Paint:073661",0,0.388,0,3.928,0.775,3.928},
{"Metal:FFCA54",0,3.39,0,7.01,6.513,3.983},
{"Gem:20E6CC",0,1.389,0,3.107,1.699,3.107},
{"Neon:86FFF4",0,2.729,0,4.541,4.947,4.307},
{"Paint:FF5164",0,1.503,0,2.064,1.71,1.256},
{"Neon:FFEC87",0,3.659,0,1.761,1.761,1.734},
{"Gem:20E6CC",1.429,3.236,-0.334,0.574,0.575,0.567,{{"spin",0.315,0.936,0.161,0,3.659,0,0.135,0,0}}},
{"Metal:FFCA54",0.126,3.555,-0.051,3.424,1.369,1.085,{{"spin",0.315,0.936,0.161,0,3.659,0,0.135,0,0}}},
{"Paint:FF5164",-2.224,2.947,-0.621,0.778,0.785,0.791,{{"spin",-0.387,0.784,0.486,0,3.659,0,0.101,0,0}}},
{"Metal:FFCA54",-0.176,3.611,-0.144,5.202,1.92,1.928,{{"spin",-0.387,0.784,0.486,0,3.659,0,0.101,0,0}}},
{"Paint:08799C",0.378,6.575,1.845,1.013,1.005,1.001,{{"spin",0.068,0.527,-0.847,0,3.659,0,0.067,0,0}}},
{"Metal:FFCA54",0.219,3.819,0.096,1.681,6.64,4.37,{{"spin",0.068,0.527,-0.847,0,3.659,0,0.067,0,0}}},
}
M.genie_atlantis = {
{"Paint:08799C",0.425,1.494,0,5.847,2.989,3.819},
{"Metal:FFCA54",-0.127,1.528,0,7.345,2.853,3.988},
{"Gem:20E6CC",-0.589,1.582,0,3.811,0.462,3.812},
{"Neon:86FFF4",-0.589,2.252,1.057,0.487,2.011,2.6},
{"Paint:FF5164",-0.589,1.654,1.971,1.263,1.093,0.205},
{"Paint:FFF3DC",-0.589,1.619,2.006,1.151,0.985,0.205},
{"Gem:20E6CC",1.224,3.9,0,4.32,2.877,2.01,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Paint:2CC8BE",0,6.195,0.132,4.986,3.08,2.336,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Metal:FFCA54",-0.285,6.071,0,5.178,4.53,2.447,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Paint:073661",0,6.588,0.925,1.361,0.532,0.204,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Paint:FFF3DC",0,5.798,0.552,2.031,1.915,1.545,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Paint:FF5164",0,7.132,0.496,3.57,1.991,1.506,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
{"Neon:86FFF4",0,7.745,1.271,0.245,0.245,0.245,{{"bob",0,1,0,0,5.989,0,0.159,0.468,0}}},
}
M.lotus_neon = {
{"Paint:141338",0,0.366,0,4.915,0.732,4.915},
{"Neon:21FAFF",0,0.427,0,4.817,0.328,4.817},
{"Paint:4931BB",0,0.95,0,4.929,1.13,4.929},
{"Paint:FA258A",0,0.957,0,3.752,0.45,3.752},
{"Neon:FF39AA",0,1.107,0,3.321,0.161,3.321},
{"Neon:FFF169",0,1.163,0,4.36,0.435,4.36},
{"Paint:4931BB",0,1.827,0,6.676,1.508,6.676,{{"swing",0,1,0,0,1.126,0,0.32,0.19,0}}},
{"Neon:21FAFF",0,2.316,0,6.622,2.386,6.622,{{"swing",0,1,0,0,1.126,0,0.32,0.19,0}}},
{"Paint:FA258A",0,2.174,0,5.741,2.128,5.741,{{"swing",0,1,0,0,1.126,0,0.32,0.19,0}}},
{"Neon:FF39AA",0,2.341,0,5.717,2.445,5.717,{{"swing",0,1,0,0,1.126,0,0.32,0.19,0}}},
{"Neon:FFF169",0,2.635,0.093,3.668,1.868,3.576,{{"swing",0,1,0,0,1.126,0,0.32,0.19,0}}},
{"Neon:FFF169",0,5.46,0,3.375,2.878,0.563,{{"bob",0,1,0,0,5.46,0,0.206,0.54,0}}},
{"Neon:FF39AA",0,5.46,0,1.957,1.677,0.447,{{"bob",0,1,0,0,5.46,0,0.206,0.54,0}}},
{"Neon:21FAFF",0,5.362,0,4.081,1.649,0.366,{{"bob",0,1,0,0,5.46,0,0.206,0.54,0}}},
}
M.sword_neon = {
{"Paint:141338",0,3.697,0,5.032,7.395,4.472},
{"Neon:FF39AA",0,3.789,0,4.383,7.052,4.383},
{"Paint:2A62E8",0,2.953,0,4.472,5.135,4.472},
{"Paint:4931BB",0,0.977,0,2.631,0.545,2.631},
{"Neon:21FAFF",0,3.179,0,3.741,4.749,3.741},
{"Neon:FFF169",0.009,5.293,-0.002,0.894,5.967,1.601},
{"Paint:FFAC16",0,6.065,0,4.553,3.035,1.629},
{"Paint:FA258A",0,7.911,0,0.939,0.977,0.962},
{"Neon:FFF169",0,2.969,0.188,2.092,1.356,0.305,{{"bob",0,1,0,0,0,0,0.395,0.68,0}}},
{"Neon:21FAFF",0,3.514,0.188,2.731,1.356,0.305,{{"bob",0,1,0,0,0,0,0.395,0.68,0}}},
}
M.carousel_neon = {
{"Paint:141338",0,3.315,0,7.283,6.63,7.283},
{"Neon:FFF169",0,4.336,0,7.565,8.127,7.565},
{"Paint:FA258A",0,3.5,0,7.244,6.202,7.244},
{"Neon:21FAFF",0,3.98,0,7.38,6.527,7.38},
{"Paint:4931BB",0,3.671,0,7.244,5.861,7.244},
{"Neon:FF39AA",0,4.047,0,2.064,5.255,2.064},
{"Paint:FFAC16",0.024,2.648,-0.086,6.807,1.246,6.52,{{"spin",0,1,0,0,0,0,0.092,0,0},{"bob",0,1,0,0,0,0,0.428,0.45,0}}},
{"Paint:141338",-0.003,2.544,-0.008,6.808,1.322,6.48,{{"spin",0,1,0,0,0,0,0.092,0,0},{"bob",0,1,0,0,0,0,0.428,0.45,0}}},
{"Neon:FFF169",0.063,2.535,-0.017,6.487,0.266,6.429,{{"spin",0,1,0,0,0,0,0.092,0,0},{"bob",0,1,0,0,0,0,0.428,0.45,0}}},
{"Neon:21FAFF",-0.003,2.248,0.033,6.844,0.489,6.515,{{"spin",0,1,0,0,0,0,0.092,0,0},{"bob",0,1,0,0,0,0,0.428,0.45,0}}},
{"Neon:FF39AA",-0.066,2.395,-0.176,6.574,0.317,6.56,{{"spin",0,1,0,0,0,0,0.092,0,0},{"bob",0,1,0,0,0,0,0.428,0.45,0}}},
{"Neon:FFF169",0,2.785,0.246,5.034,4.031,4.801,{{"spin",0,1,0,0,0,0,0.092,0,0}}},
}
M.dragon_neon = {
{"Paint:FA258A",0,2.925,-0.397,7.025,4.695,2.753,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Paint:141338",0,0.455,0,4.582,0.402,2.099,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Neon:21FAFF",0,0.28,0,4.624,0.173,2.14,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Paint:4931BB",0,4.114,-0.292,7.571,2.872,1.016,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Neon:FFF169",-0.044,2.777,0.146,6.349,4.105,2.342,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Neon:FF39AA",0,4.134,-0.121,7.168,2.646,0.806,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Paint:13CFBF",-0.668,2.474,-0.259,4.414,3.06,3.597,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0}}},
{"Paint:13CFBF",0,4.582,0.309,3.498,3.113,3.372,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Neon:FF39AA",0,5.316,0.06,3.896,2.428,3.061,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Paint:141338",0,5.063,0.621,4.477,2.898,2.756,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Neon:21FAFF",0.027,4.764,1.566,2.254,0.649,0.281,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Neon:FFF169",0,4.218,0.848,4.611,1.549,2.099,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Paint:FFAC16",0,6.241,-0.21,2.758,1.723,0.745,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
{"Paint:FA258A",0,4.547,0.07,4.281,1.434,1.412,{{"bob",0,1,0,0,0.822,0,0.14,0.48,0},{"swing",0,0,1,0,4.582,0.07,0.113,0.68,0}}},
}
M.hourglass_neon = {
{"Paint:141338",0,4.2,0,6.741,8.4,4.914},
{"Paint:13CFBF",0,4.2,0,4.998,7.602,4.998},
{"Neon:21FAFF",0,4.2,0,6.288,7.682,4.96},
{"Neon:FF39AA",0,4.373,0,6.288,7.002,3.515},
{"Glass:D8F2FF",0,4.2,0,3.575,6.573,3.612},
{"Neon:FFF169",0.007,4.185,0,4.914,0.779,1.381},
{"Paint:FFAC16",0,4.2,0,5.813,1.34,0.924},
{"Neon:FF39AA",0.051,3.785,-0.085,3.425,2.191,3.289,{{"spin",0,1,0,0,4.2,0,0.32,0,0}}},
{"Neon:FFF169",-0.051,3.748,0.015,3.425,2.356,3.491,{{"spin",0,1,0,0,4.2,0,0.32,0,0}}},
}
M.musicbox_neon = {
{"Paint:FA258A",0,3.89,-0.171,7.282,7.676,4.388},
{"Paint:141338",0,3.827,0.021,7.406,7.261,5.102},
{"Paint:4931BB",0,1.488,-0.031,6.053,2.977,4.958},
{"Neon:FF39AA",0,3.192,-0.257,6.36,5.524,5.128},
{"Neon:21FAFF",0,2.538,0.477,7.448,3.685,4.452},
{"Neon:FFF169",0,3.987,-0.623,7.6,6.433,1.85},
{"Paint:141338",0,4.382,0,2.83,2.869,2.83,{{"spin",0,1,0,0,3.05,0,0.2,0,0}}},
{"Neon:FF39AA",0,5.14,0,2.477,4.034,2.477,{{"spin",0,1,0,0,3.05,0,0.2,0,0}}},
{"Paint:F4FAFF",-0.01,5.197,0,2.449,4.336,1.952,{{"spin",0,1,0,0,3.05,0,0.2,0,0}}},
{"Neon:21FAFF",0,5.041,1.089,0.992,0.544,0.154,{{"spin",0,1,0,0,3.05,0,0.2,0,0}}},
{"Paint:4931BB",0,5,0,2.886,1.037,0.962,{{"spin",0,1,0,0,3.05,0,0.2,0,0}}},
{"Neon:FFF169",0.082,5.694,0.353,5.951,1.432,0.441,{{"bob",0,1,0,0,0,0,0.27,0.54,0}}},
}
M.crown_neon = {
{"Paint:141338",0,1.754,0.434,5.653,3.152,6.521},
{"Metal:FFB52E",0,2.542,0.121,6.972,5.035,7.089},
{"Neon:21FAFF",0,1.867,0.324,6.599,2.948,6.292},
{"Paint:4931BB",0,2.808,0.095,6.811,2.659,6.972},
{"Neon:FFF169",0,4.41,0.122,6.816,1.493,6.922},
{"Paint:FA258A",0,0.814,0,5.931,0.651,6.025},
{"Neon:FF39AA",0,1.738,0.272,6.446,2.428,7.322},
{"Neon:FFF169",0,4.885,0.323,6.428,0.461,6.113,{{"spin",0,1,0,0,0,0,0.088,0,0}}},
{"Neon:FF39AA",0,5.505,-0.33,6.569,0.793,6.248,{{"spin",0,1,0,0,0,0,0.088,0,0}}},
}
M.lighthouse_neon = {
{"Paint:141338",0,4.042,0,4.917,8.084,4.917},
{"Neon:21FAFF",0,3.579,0,4.819,6.68,4.819},
{"Paint:2A62E8",0,0.478,0,4.917,0.256,4.917},
{"Paint:F4FAFF",0,2.851,0,2.902,4.422,2.902},
{"Paint:FA258A",0,4.419,0,2.834,6.318,2.834},
{"Neon:FFF169",0,3.654,0,3.001,3.141,2.678},
{"Paint:FFAC16",-0.199,4.244,1.339,3.653,1.263,1.676},
{"Neon:FF39AA",0,6.774,0,3.302,3.251,3.302},
{"Neon:FFF169",0,6.151,0,4.439,1.375,0.44,{{"spin",0,1,0,0,6.078,0,0.245,0,0}}},
}
M.butterfly_neon = {
{"Paint:141338",0,3.078,0,3.631,6.156,3.631},
{"Neon:FF39AA",0,2.278,0,3.566,4.058,3.566},
{"Paint:4931BB",0,2.858,0,3.631,4.986,3.631},
{"Neon:21FAFF",0,3.524,0.071,0.762,2.92,0.904},
{"Neon:FFF169",0,4.868,0.283,2.179,2.766,0.857},
{"Paint:141338",-1.99,4.133,0.422,3.605,6.434,1.128,{{"swing",0,1,0,-0.249,3.809,0,0.343,0.64,0}}},
{"Neon:21FAFF",-1.986,4.773,0.394,3.336,4.853,1.187,{{"swing",0,1,0,-0.249,3.809,0,0.343,0.64,0}}},
{"Neon:FF39AA",-1.751,3.892,0.436,2.888,5.629,1.147,{{"swing",0,1,0,-0.249,3.809,0,0.343,0.64,0}}},
{"Neon:FFF169",-2.301,4.281,0.451,1.451,4.097,0.992,{{"swing",0,1,0,-0.249,3.809,0,0.343,0.64,0}}},
{"Paint:141338",1.99,4.133,0.422,3.605,6.434,1.128,{{"swing",0,1,0,0.249,3.809,0,0.343,0.64,0}}},
{"Neon:21FAFF",1.986,4.773,0.394,3.336,4.853,1.187,{{"swing",0,1,0,0.249,3.809,0,0.343,0.64,0}}},
{"Neon:FF39AA",1.751,3.892,0.436,2.888,5.629,1.147,{{"swing",0,1,0,0.249,3.809,0,0.343,0.64,0}}},
{"Neon:FFF169",2.301,4.281,0.451,1.451,4.097,0.992,{{"swing",0,1,0,0.249,3.809,0,0.343,0.64,0}}},
}
M.balloon_neon = {
{"Paint:141338",0,0.513,0.037,2.096,1.027,2.17},
{"Paint:FFAC16",0,0.653,0,2.146,0.855,2.146},
{"Neon:FF39AA",0,1.02,0,2.299,0.182,2.299},
{"Neon:21FAFF",0,0.621,1.165,0.633,0.543,0.145},
{"Paint:141338",0,4.158,0.715,5.711,6.348,3.781,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Neon:FFF169",0,3.445,0.904,6.161,3.842,3.457,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Neon:21FAFF",0,4.331,0.772,4.845,6.028,3.703,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Paint:F4FAFF",0,4.806,0,4.718,4.611,4.718,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Paint:FFAC16",-0.002,5.276,0,4.721,5.55,4.718,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Paint:FA258A",0,5.787,0,5.473,3.571,1.681,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
{"Neon:FF39AA",0,4.663,2.48,2.639,0.362,0.433,{{"swing",0,0,1,0,0.993,0,0.069,0.264,0}}},
}
M.mask_neon = {
{"Paint:F4FAFF",0,0.743,0,4.305,1.485,4.305},
{"Neon:FF39AA",0,0.786,0,4.228,0.98,4.228},
{"Paint:141338",0,2.63,0,4.305,4.394,4.305},
{"Paint:F4FAFF",0,5.644,0.455,6.304,5.513,1.793,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Paint:141338",0,4.943,0.418,6.6,4.019,2.544,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Paint:FA258A",0,5.617,0.549,5.629,4.559,1.887,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Neon:FF39AA",0,5.75,0.14,6.482,3.245,1.733,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Neon:21FAFF",0,5.503,0.701,6.625,2.223,2.19,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Paint:FFAC16",0,6.121,0.069,6.691,4.236,1.833,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0}}},
{"Paint:FFAC16",-2.675,3.642,0.017,0.133,1.016,0.127,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0},{"swing",-0.333,0,0.943,-2.675,4.123,0.017,0.156,0.464,-0.6}}},
{"Neon:21FAFF",-2.675,3.044,0.017,0.533,1.138,0.533,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0},{"swing",-0.333,0,0.943,-2.675,4.123,0.017,0.156,0.464,-0.6}}},
{"Paint:FFAC16",2.675,3.642,0.017,0.133,1.016,0.127,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0},{"swing",0.333,0,0.943,2.675,4.123,0.017,0.156,0.464,0.6}}},
{"Neon:21FAFF",2.675,3.044,0.017,0.533,1.138,0.533,{{"swing",0,1,0,0,4.542,0.431,0.235,0.273,0},{"swing",0.333,0,0.943,2.675,4.123,0.017,0.156,0.464,0.6}}},
}
M.world_neon = {
{"Paint:141338",0,3.182,0,6.46,6.363,6.46},
{"Neon:21FAFF",0,3.187,0,6.331,5.76,6.331},
{"Neon:FF39AA",0,2.608,0,6.46,4.316,6.46},
{"Neon:FFF169",0,3.995,0,5.038,6.041,5.64},
{"Glass:D8F2FF",0,4.421,0,7.6,7.6,7.6},
{"Paint:F4FAFF",0,1.824,0,5.688,0.434,5.688},
{"Paint:FFAC16",0,5.352,-1.756,4.026,1.077,1.37},
{"Paint:FFAC16",0.112,3.222,1.588,3.732,1.633,2.263,{{"bob",0,1,0,0,2.89,1.566,0.215,0.52,0}}},
{"Paint:141338",-0.012,3.085,1.563,3.111,1.733,2.309,{{"bob",0,1,0,0,2.89,1.566,0.215,0.52,0}}},
{"Neon:FFF169",0.517,3.073,1.597,2.548,0.348,1.927,{{"bob",0,1,0,0,2.89,1.566,0.215,0.52,0}}},
{"Neon:21FAFF",-0.012,2.697,1.563,2.836,0.641,2.389,{{"bob",0,1,0,0,2.89,1.566,0.215,0.52,0}}},
{"Neon:FF39AA",-1.841,2.89,1.259,1.276,0.416,1.364,{{"bob",0,1,0,0,2.89,1.566,0.215,0.52,0}}},
{"Paint:F4FAFF",0.034,4.954,-0.024,6.886,5.657,6.925,{{"spin",0,1,0,0,4.421,0,0.062,0,0}}},
}
M.train_neon = {
{"Paint:141338",0,0.649,0,7.006,1.296,2.574},
{"Paint:4931BB",0,0.579,0,4.465,0.753,1.483},
{"Neon:FF39AA",0,0.579,0,4.562,0.463,1.563},
{"Neon:21FAFF",0,1.133,0,7.121,0.106,2.435},
{"Paint:141338",-0.013,3.127,-0.003,6.66,3.443,3.048,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Neon:21FAFF",-0.393,2.647,-0.012,7.058,2.255,3.031,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Paint:4931BB",-0.4,2.641,-0.035,5.859,2.421,2.806,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Neon:FFF169",0.23,2.178,-0.022,6.528,0.89,3.004,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Paint:F4FAFF",0.041,2.744,-0.025,6.902,2.013,3.076,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Paint:FA258A",0.042,2.369,0.008,6.819,0.601,3.088,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Paint:FFAC16",-0.369,3.971,0.16,3.434,1.867,2.41,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
{"Neon:FF39AA",-1.352,3.067,0.167,5.318,1.17,2.533,{{"bob",0,1,0,0,1.658,0,0.064,0.562,0}}},
}
M.ship_neon = {
{"Paint:141338",0.447,1.85,0,7.453,3.646,2.333},
{"Neon:FF39AA",0.451,2.019,0,7.035,3.459,2.48},
{"Paint:FFAC16",0.922,2.94,0,6.797,4.749,4.749},
{"Neon:21FAFF",-0.396,2.94,0,5.046,4.601,4.601},
{"Paint:4931BB",-0.328,0.634,0,4.524,0.525,3.344},
{"Glass:D8F2FF",0.234,2.94,0,6.873,4.438,4.438},
{"Paint:F4FAFF",-0.36,1.297,0.026,4.953,0.47,1.834},
{"Paint:4931BB",-0.242,2.784,0,4.678,3.086,1.213,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Paint:FFAC16",-0.258,3.266,0.007,4.438,2.551,1.33,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Neon:FF39AA",-0.424,2.749,0,3.281,2.288,1.36,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Neon:21FAFF",0.182,2.546,0,3.256,1.881,1.36,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Paint:141338",-0.199,3.017,0,2.886,3.415,0.467,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Paint:F4FAFF",0.091,3.386,0,2.138,2.153,0.192,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
{"Paint:FA258A",-0.494,4.688,0,1.012,0.413,0.119,{{"swing",0,0,1,-0.353,1.31,0,0.059,0.381,0}}},
}
M.orrery_neon = {
{"Paint:141338",0,0.644,0,3.694,1.287,3.694},
{"Neon:FFF169",0,2.717,0,6.452,5.031,6.962},
{"Paint:4931BB",0,1.006,0,3.694,1.422,3.694},
{"Neon:FF39AA",0,3.125,0,4.152,3.868,4.566},
{"Neon:21FAFF",0,2.631,0,2.38,4.01,2.962},
{"Glass:D8F2FF",0,2.412,0,1.498,1.387,1.498},
{"Paint:FFAC16",0,3.567,0,2.126,0.524,2.126},
{"Neon:FF39AA",-1.082,2.552,0.175,0.398,0.396,0.387,{{"spin",-0.637,0.724,0.265,0,3.567,0,0.186,0,0}}},
{"Neon:21FAFF",-0.118,3.527,0.021,2.629,2.341,3.008,{{"spin",-0.637,0.724,0.265,0,3.567,0,0.186,0,0}}},
{"Neon:21FAFF",-1.488,3.772,-1.843,0.562,0.57,0.566,{{"spin",0.515,0.792,-0.327,0,3.567,0,-0.104,0,0}}},
{"Neon:FF39AA",0.025,3.605,-0.02,4.091,3.138,4.622,{{"spin",0.515,0.792,-0.327,0,3.567,0,-0.104,0,0}}},
{"Paint:4931BB",2.913,4.576,1.677,0.8,0.798,0.787,{{"spin",-0.42,0.886,0.195,0,3.567,0,0.059,0,0}}},
{"Neon:FFF169",0.152,3.524,0.019,6.836,3.25,6.175,{{"spin",-0.42,0.886,0.195,0,3.567,0,0.059,0,0}}},
}
M.genie_neon = {
{"Paint:141338",0,1.282,0,2.854,2.561,2.854},
{"Neon:FF39AA",0.547,1.615,0,7.219,2.917,3.829},
{"Paint:FFAC16",0.328,1.622,0,7.501,2.764,3.53},
{"Paint:4931BB",0.881,1.686,0,5.853,2.188,4.091},
{"Neon:21FAFF",0.872,3.135,0,6.014,3.321,4.27},
{"Neon:FFF169",0,1.33,0,3.649,0.548,4.075},
{"Neon:21FAFF",-0.447,5.636,0,5.462,3.819,2.598,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Paint:141338",-0.447,5.767,0.554,4.348,2.759,2.063,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Neon:FF39AA",-0.447,6.773,0.168,4.697,2.299,2.945,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Paint:4931BB",-0.447,6.573,-0.302,3.778,2.693,2.138,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Paint:FFAC16",-0.447,5.453,0.117,4.998,2.333,1.486,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Neon:FFF169",-0.447,5.431,1.333,1.743,2.007,0.692,{{"bob",0,1,0,-0.447,4.728,0,0.157,0.52,0}}},
{"Neon:FFF169",0,6.997,0,6.626,1.464,0.439,{{"swing",0,0,1,0,3.916,0,0.129,0.384,0}}},
}
M.lotus_robot = {
{"Paint:192541",0,1.687,0,5.207,3.373,5.207},
{"Paint:12D4C0",0,1.954,0,6.699,3.243,6.699},
{"Neon:74FF99",0,2.272,0,5.546,3.854,5.546},
{"Paint:059DFA",0,2.349,0,5.552,4.33,5.552},
{"Paint:F4FAFF",0,2.4,0,7.213,2.784,7.213},
{"Paint:FF6021",0,2.75,0,2.947,2.392,2.947},
{"Neon:FFD04A",0,3.977,0,1.178,1.536,1.178},
{"Paint:192541",0,6.39,-0.204,2.315,2.104,3.101,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0}}},
{"Paint:FFB315",0,6.39,-0.151,2.546,2.02,3.107,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0}}},
{"Neon:74FF99",-0.004,7.069,0.881,2.034,1.841,1.119,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0}}},
{"Paint:F4FAFF",0,7.537,0.508,1.751,0.529,0.125,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0}}},
{"Paint:F4FAFF",-1.536,7.253,-0.379,2.258,1.622,0.505,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0},{"flap",0,0,1,-0.652,6.769,-0.379,0.32,2.8,0}}},
{"Paint:F4FAFF",1.536,7.253,-0.379,2.258,1.622,0.505,{{"bob",0,1,0,0,6.39,0,0.274,0.63,0},{"flap",0,0,1,0.652,6.769,-0.379,0.32,2.8,0}}},
}
M.sword_robot = {
{"Paint:192541",0,3.796,0,3.935,7.592,3.935},
{"Paint:FF6021",0,3.916,0,5.603,7.538,4.014},
{"Paint:F4FAFF",0,4.221,0,5.019,7.281,3.385},
{"Neon:5FE8FF",0,4.396,0,4.128,8.007,3.951},
{"Paint:059DFA",0,3.955,0,3.156,6.723,3.156},
{"Neon:74FF99",0,5.283,0,0.827,0.338,1.653},
{"Neon:5FE8FF",0,2.97,0,2.929,2.449,2.591,{{"spin",0,1,0,0,2.97,0,0.18,0,0}}},
}
M.carousel_robot = {
{"Paint:192541",0,3.896,0,6.411,7.793,6.411},
{"Paint:059DFA",0,2.496,0,6.54,4.511,6.54},
{"Paint:F4FAFF",0,4.574,0,5.514,7.256,5.514},
{"Neon:FFD04A",0,4.52,0,6.437,7.76,6.437},
{"Paint:FF6021",0,1.126,0,5.877,0.218,5.877},
{"Neon:5FE8FF",0,2.805,0,1.107,2.71,1.107},
{"Paint:FFB315",0,3.26,0,6.717,4.154,6.717,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Paint:F4FAFF",0,4.482,0,6.564,4.966,6.564,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Paint:FF6021",0,4.154,0,6.564,5.622,6.564,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Paint:192541",0,2.755,0,5.805,1.747,5.805,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Neon:FFD04A",0,3.46,0,5.989,3.377,5.989,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Paint:059DFA",0,3.352,0,6.45,3.714,6.45,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Neon:5FE8FF",0,4.98,0,6.557,0.336,6.557,{{"spin",0,1,0,0,0,0,0.103,0,0}}},
{"Neon:74FF99",0,7.053,0.84,0.867,0.355,0.114},
}
M.dragon_robot = {
{"Paint:192541",0,1.455,0,4.829,2.911,4.829},
{"Paint:FF6021",0.508,1.808,0,5.99,3.321,4.974},
{"Paint:F4FAFF",0,1.846,0,4.62,2.871,4.62},
{"Neon:74FF99",0,1.42,0,4.545,2.495,4.545},
{"Paint:12D4C0",0.73,2.188,-0.238,5.096,3.185,3.501},
{"Paint:FF6021",-2.287,3.604,-1.028,3.008,2.695,1.081,{{"flap",0,1,0,-0.836,3.072,-0.595,0.31,0.78,3.142}}},
{"Paint:F4FAFF",-2.153,3.637,-0.988,2.413,1.891,1,{{"flap",0,1,0,-0.836,3.072,-0.595,0.31,0.78,3.142}}},
{"Paint:FF6021",2.287,3.604,-1.028,3.008,2.695,1.081,{{"flap",0,1,0,0.836,3.072,-0.595,0.31,0.78,0}}},
{"Paint:F4FAFF",2.153,3.637,-0.988,2.413,1.891,1,{{"flap",0,1,0,0.836,3.072,-0.595,0.31,0.78,0}}},
{"Paint:12D4C0",0,4.601,0.546,3.635,3.217,3.813,{{"swing",0,0,1,0,3.491,0.097,0.105,0.41,0}}},
{"Paint:192541",0,4.478,0.915,3.909,2.091,2.829,{{"swing",0,0,1,0,3.491,0.097,0.105,0.41,0}}},
{"Neon:74FF99",0,4.834,1.437,2.418,0.995,0.404,{{"swing",0,0,1,0,3.491,0.097,0.105,0.41,0}}},
{"Paint:F4FAFF",0.082,4.273,1.836,2.046,1.784,0.605,{{"swing",0,0,1,0,3.491,0.097,0.105,0.41,0}}},
{"Paint:FF6021",0,5.376,-0.684,3.828,2.862,2.342,{{"swing",0,0,1,0,3.491,0.097,0.105,0.41,0}}},
}
M.hourglass_robot = {
{"Paint:192541",0,3.18,0,7.002,6.36,5.851},
{"Paint:12D4C0",0,0.38,0,5.968,0.322,5.968},
{"Paint:F4FAFF",0,3.85,0,6.037,5.975,5.032},
{"Neon:74FF99",-0.006,3.831,0,6.35,6.493,5.875},
{"Paint:FF6021",0,3.236,0,6.028,5.009,4.3},
{"Paint:192541",0,5.208,0,4.122,6.051,4.122,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Paint:F4FAFF",0,5.208,0,4.344,6.383,4.344,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Neon:74FF99",0,5.208,0,4.242,5.508,4.242,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Paint:FF6021",0,5.208,0,4.345,6.259,4.411,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Glass:D8F2FF",0,5.208,0,3.369,5.275,3.369,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Paint:12D4C0",0,5.208,0,3.28,5.353,3.28,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Neon:FFD04A",0,5.208,0,1.986,1.454,1.986,{{"spin",1,0,0,0,5.208,0,0.066,0,0}}},
{"Paint:059DFA",0,5.208,0.016,6.643,1.485,1.689},
}
M.musicbox_robot = {
{"Paint:192541",0,3.705,-0.309,7.121,7.411,5.844},
{"Paint:059DFA",0,4.114,-0.769,6.763,7.006,6.13},
{"Paint:F4FAFF",0,4.261,-0.654,6.868,3.422,5.964},
{"Neon:FF6AD0",0,4.141,-0.171,5.078,5.965,5.419},
{"Neon:74FF99",0,4.067,-0.159,5.598,5.817,5.396},
{"Paint:FF6021",0,1.622,-0.31,5.797,1.15,5.613},
{"Paint:192541",0,3.097,0.316,3.835,0.316,3.835,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0}}},
{"Neon:FF6AD0",0,3.255,0.316,3.624,0.2,3.624,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0}}},
{"Paint:059DFA",0,3.287,0.316,1.896,0.105,1.896,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0}}},
{"Paint:F4FAFF",0,5.961,0.316,2.641,4.715,1.77,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0},{"swing",0,0,1,0,3.771,0.316,0.16,1,0}}},
{"Neon:FF6AD0",0,6.186,0.555,3.219,3.814,1.781,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0},{"swing",0,0,1,0,3.771,0.316,0.16,1,0}}},
{"Paint:192541",0,5.878,1.157,1.993,1.268,0.497,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0},{"swing",0,0,1,0,3.771,0.316,0.16,1,0}}},
{"Neon:74FF99",0,5.927,1.393,1.363,0.557,0.179,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0},{"swing",0,0,1,0,3.771,0.316,0.16,1,0}}},
{"Paint:F4FAFF",0,3.472,0.449,1.761,0.535,1.003,{{"spin",0,1,0,0,2.95,0.316,0.18,0,0}}},
}
M.crown_robot = {
{"Paint:059DFA",0,1.635,0,7.6,3.153,6.259},
{"Paint:FFB315",0,2.078,0.157,6.195,4.155,6.508},
{"Paint:F4FAFF",0,2.386,0,7.391,2.729,6.346},
{"Neon:74FF99",0,2.485,0.345,6.119,3.663,6.808},
{"Paint:192541",0,1.711,0.247,6.772,2.305,6.786},
{"Paint:FF6021",0,1.74,0.542,7.178,2.009,6.322},
{"Neon:FFD04A",0,4.851,0,1.823,1.734,0.536,{{"bob",0,1,0,0,4.759,0,0.232,0.58,0}}},
{"Neon:74FF99",0,4.431,0,3.78,0.414,3.329,{{"bob",0,1,0,0,4.759,0,0.232,0.58,0}}},
}
M.lighthouse_robot = {
{"Paint:059DFA",0,0.319,0,5.958,0.637,5.958},
{"Neon:5FE8FF",0.208,4.368,0,5.028,8.065,5.195},
{"Paint:F4FAFF",-0.246,4.236,0,5.028,7.8,5.195},
{"Paint:FF6021",0,3.94,0,3.522,6.932,3.091},
{"Paint:192541",0,4.132,0.07,5.618,6.916,3.197},
{"Paint:FF6021",-2.613,2.392,0,1.471,1.397,0.66,{{"swing",0,0,1,-2.642,1.761,0,0.21,0.71,-1}}},
{"Paint:F4FAFF",-2.642,2.046,0.337,0.435,0.457,0.15,{{"swing",0,0,1,-2.642,1.761,0,0.21,0.71,-1}}},
{"Paint:FF6021",2.67,2.392,0,1.471,1.397,0.66,{{"swing",0,0,1,2.642,1.761,0,0.21,0.71,1}}},
{"Paint:F4FAFF",2.642,2.046,0.337,0.435,0.457,0.15,{{"swing",0,0,1,2.642,1.761,0,0.21,0.71,1}}},
{"Neon:FFD04A",0,5.846,0,1.398,1.428,1.398},
{"Paint:192541",0,5.958,0,2.211,1.203,1.203,{{"spin",0,1,0,0,5.958,0,0.23,0,0}}},
{"Neon:FFD04A",0,5.958,0,2.409,0.956,0.909,{{"spin",0,1,0,0,5.958,0,0.23,0,0}}},
}
M.butterfly_robot = {
{"Paint:192541",0,2.861,0,3.289,5.721,3.289},
{"Paint:12D4C0",0,1.476,0,3.355,2.706,3.355},
{"Paint:F4FAFF",0,2.767,0,2.829,4.564,2.829},
{"Neon:FF6AD0",0,3.095,0,3.303,5.533,3.303},
{"Paint:FF6021",0,3.063,0,1.096,1.485,1.096},
{"Neon:74FF99",0,3.855,0.607,0.915,1.445,0.426},
{"Paint:192541",-1.959,3.718,-0.487,3.647,5.791,1.266,{{"flap",0,1,0,-0.204,3.588,0,0.38,0.7,3.142}}},
{"Paint:12D4C0",-1.934,3.71,-0.48,3.097,5.07,1.187,{{"flap",0,1,0,-0.204,3.588,0,0.38,0.7,3.142}}},
{"Paint:F4FAFF",-1.737,4.733,-0.422,2.443,1.761,1.14,{{"flap",0,1,0,-0.204,3.588,0,0.38,0.7,3.142}}},
{"Neon:74FF99",-2.071,4.112,-0.493,2.446,3.911,1.19,{{"flap",0,1,0,-0.204,3.588,0,0.38,0.7,3.142}}},
{"Paint:192541",1.959,3.718,-0.487,3.647,5.791,1.266,{{"flap",0,1,0,0.204,3.588,0,0.38,0.7,0}}},
{"Paint:12D4C0",1.934,3.71,-0.48,3.097,5.07,1.187,{{"flap",0,1,0,0.204,3.588,0,0.38,0.7,0}}},
{"Paint:F4FAFF",1.737,4.733,-0.422,2.443,1.761,1.14,{{"flap",0,1,0,0.204,3.588,0,0.38,0.7,0}}},
{"Neon:74FF99",2.071,4.112,-0.493,2.446,3.911,1.19,{{"flap",0,1,0,0.204,3.588,0,0.38,0.7,0}}},
}
M.balloon_robot = {
{"Paint:192541",0,3.012,0.745,5.314,5.711,3.707},
{"Paint:FF6021",0,3.176,0.335,5.23,4.974,4.696},
{"Paint:F4FAFF",0,3.689,0.185,4.053,7.379,4.31},
{"Neon:74FF99",0,2.885,0.907,2.215,5.356,3.671},
{"Paint:F4FAFF",0,1.658,0,1.226,1.346,1.163,{{"bob",0,1,0,0,1.49,0,0.132,0.57,0}}},
{"Paint:192541",0,1.625,0.297,1.034,0.938,0.765,{{"bob",0,1,0,0,1.49,0,0.132,0.57,0}}},
{"Neon:74FF99",0,1.91,0.324,0.694,1.072,0.838,{{"bob",0,1,0,0,1.49,0,0.132,0.57,0}}},
{"Paint:059DFA",0,4.744,0,4.812,4.901,4.812},
{"Paint:12D4C0",0,4.744,-0.161,4.812,4.901,4.49},
{"Paint:F4FAFF",-2.711,4.012,0,2.177,1.631,0.647,{{"flap",0,0,1,-2.045,4.35,0,0.24,0.47,3.142}}},
{"Paint:FF6021",-2.904,3.83,0,0.915,0.807,0.771,{{"flap",0,0,1,-2.045,4.35,0,0.24,0.47,3.142}}},
{"Neon:5FE8FF",0,7.551,0,2.664,0.929,0.384},
{"Paint:F4FAFF",2.711,4.012,0,2.177,1.631,0.647,{{"flap",0,0,1,2.045,4.35,0,0.24,0.47,0}}},
{"Paint:FF6021",2.904,3.83,0,0.915,0.807,0.771,{{"flap",0,0,1,2.045,4.35,0,0.24,0.47,0}}},
}
M.mask_robot = {
{"Paint:192541",0,0.349,0,4.367,0.699,4.367},
{"Paint:FF6021",0,0.284,0,4.454,0.24,4.454},
{"Paint:F4FAFF",0,2.251,0,3.755,3.215,3.755},
{"Neon:5FE8FF",0,1,0,4.384,1.129,4.384},
{"Paint:059DFA",0,1.076,0,1.101,0.782,1.101},
{"Paint:FF6021",0,5.112,0,6.852,6.18,1.529,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
{"Paint:192541",0,4.916,0.296,7.6,4.892,2.057,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
{"Neon:5FE8FF",0,6.219,0,5.268,1.147,1.271,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
{"Paint:F4FAFF",0,3.933,0,6.82,3.434,1.365,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
{"Neon:74FF99",0,4.706,0.105,4.923,2.175,1.474,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
{"Paint:059DFA",0,4.354,0,7.257,1.125,1.078,{{"swing",0,1,0,0,4.326,0,0.239,0.28,0}}},
}
M.world_robot = {
{"Paint:059DFA",0,2.934,0,6.948,5.867,6.948},
{"Paint:F4FAFF",0,3.653,0,6.939,7.089,6.939},
{"Paint:12D4C0",0,3.259,0,6.45,4.367,6.45},
{"Paint:192541",0,3.636,0,6.794,6.232,6.794},
{"Neon:74FF99",0,4.02,0,7.049,6.785,7.049},
{"Paint:FF6021",0.001,4.694,0.508,5.154,3.808,3.08},
{"Neon:74FF99",0.394,4.383,0.013,6.172,5.774,6.223,{{"spin",0,1,0,0,4.573,0,0.097,0,0}}},
{"Paint:F4FAFF",0.181,4.496,0.044,5.748,6.201,6.335,{{"spin",0,1,0,0,4.573,0,0.097,0,0}}},
{"Glass:D8F2FF",0,4.48,0,7.6,7.626,7.6},
}
M.train_robot = {
{"Paint:059DFA",0,1.844,0,7.556,3.689,4.587},
{"Paint:F4FAFF",0,2.509,0,7.6,4.721,4.163},
{"Paint:192541",-0.073,2.528,-0.097,6.713,4.423,4.239},
{"Paint:FF6021",0.002,2.558,-0.025,6.631,4.26,4.219},
{"Neon:5FE8FF",-0.238,3.164,-0.205,5.137,1.726,3.59},
{"Neon:74FF99",0.234,2.789,-0.008,6.111,3.913,4.378},
{"Neon:5FE8FF",1.546,5.312,0.399,1.28,1.191,0.722,{{"bob",0,1,0,1.989,4.909,0.542,0.131,0.58,0}}},
{"Paint:F4FAFF",0.998,5.637,0.259,2.148,1.295,0.993,{{"bob",0,1,0,1.989,4.909,0.542,0.131,0.58,0}}},
{"Paint:F4FAFF",-2.266,1.154,-0.617,1.857,1.236,3.086,{{"spin",-0.263,0,0.965,-2.266,1.154,-0.617,-0.36,0,0}}},
{"Paint:F4FAFF",-0.601,1.154,-0.164,1.857,1.236,3.086,{{"spin",-0.263,0,0.965,-0.601,1.154,-0.164,-0.36,0,0}}},
{"Paint:F4FAFF",0.938,0.956,0.256,1.613,0.944,3.02,{{"spin",-0.263,0,0.965,0.938,0.956,0.256,-0.36,0,0}}},
{"Paint:F4FAFF",2.239,0.956,0.61,1.613,0.944,3.02,{{"spin",-0.263,0,0.965,2.239,0.956,0.61,-0.36,0,0}}},
}
M.ship_robot = {
{"Paint:192541",0.413,1.543,0,7.243,3.087,2.385},
{"Paint:12D4C0",-0.499,0.476,0,5.282,0.147,2.228},
{"Paint:FF6021",0.59,1.842,0,6.743,2.777,2.821},
{"Paint:F4FAFF",-0.594,2.266,0,5.109,4.19,3.76},
{"Neon:74FF99",0.868,1.747,0,6.434,3.152,2.435},
{"Glass:D8F2FF",0.04,2.481,0,7.112,3.606,3.606},
{"Paint:059DFA",0.22,2.006,0,6.603,2.52,2.583},
{"Paint:FF6021",-0.595,2.794,0,4.532,2.815,1.088,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Paint:192541",-0.567,2.854,0,2.926,2.565,1.211,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Neon:74FF99",-0.567,2.268,0,2.773,1.233,1.362,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Paint:F4FAFF",-0.592,2.77,0,3.295,1.339,0.154,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Paint:059DFA",-0.595,2.556,0,3.107,0.464,0.208,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Paint:12D4C0",-0.6,3.047,0,1.311,1.771,0.203,{{"swing",0,0,1,-0.567,1.63,0,0.068,0.53,0}}},
{"Neon:5FE8FF",-0.576,1.413,0,4.298,0.276,1.803},
}
M.orrery_robot = {
{"Paint:192541",0,1.862,0,3.05,3.725,3.05},
{"Paint:059DFA",0,2.918,0,4.535,5.608,5.789},
{"Paint:F4FAFF",0,2.895,0,3.911,4.891,3.567},
{"Neon:74FF99",0,2.221,0,3.189,3.833,3.062},
{"Paint:FF6021",0,2.619,0.104,2.422,3.856,1.822},
{"Paint:FFB315",0,3.274,0,1.872,1.872,1.872},
{"Paint:FF6021",1.548,3.601,0.058,0.571,0.562,0.572,{{"spin",-0.199,0.855,0.478,0,3.274,0,0.095,0,0}}},
{"Paint:F4FAFF",0.096,3.3,0.006,3.547,0.976,0.39,{{"spin",-0.199,0.855,0.478,0,3.274,0,0.095,0,0}}},
{"Paint:059DFA",-1.834,3.474,-1.423,0.83,0.847,0.852,{{"spin",0.567,0.49,-0.662,0,3.274,0,-0.069,0,0}}},
{"Paint:FFB315",-0.195,3.474,-0.152,4.327,1.312,3.417,{{"spin",0.567,0.49,-0.662,0,3.274,0,-0.069,0,0}}},
{"Paint:F4FAFF",0.131,3.458,0.228,4.563,2.599,4.924,{{"spin",-0.69,0.621,0.372,0,3.274,0,0.053,0,0}}},
{"Paint:FF6021",1.915,4.125,2.172,1.015,1.375,1.153,{{"spin",-0.69,0.621,0.372,0,3.274,0,0.053,0,0}}},
{"Paint:192541",2.019,4.128,2.39,0.803,0.907,0.531,{{"spin",-0.69,0.621,0.372,0,3.274,0,0.053,0,0}}},
}
M.genie_robot = {
{"Paint:FF6021",0.185,1.599,0,7.262,3.198,2.762},
{"Neon:74FF99",0,1.026,0,2.74,1.646,3.084},
{"Paint:059DFA",0.778,1.772,0,5.804,2.609,2.624},
{"Paint:F4FAFF",0,2.004,0,4.414,1.418,2.807},
{"Paint:192541",0,1.71,0,4.563,1.35,2.989},
{"Neon:5FE8FF",1.589,3.901,0.014,3.731,1.86,0.91},
{"Paint:192541",0,6.672,0.047,4.331,2.2,2.626,{{"bob",0,1,0,0,4.482,0,0.142,0.57,0}}},
{"Neon:74FF99",0,7.23,0.069,1.675,2.34,2.807,{{"bob",0,1,0,0,4.482,0,0.142,0.57,0}}},
{"Paint:12D4C0",0,4.931,0,4.456,1.967,1.434,{{"bob",0,1,0,0,4.482,0,0.142,0.57,0}}},
{"Paint:F4FAFF",0,6.363,0,4.459,3.663,2.305,{{"bob",0,1,0,0,4.482,0,0.142,0.57,0}}},
{"Paint:FF6021",0.005,6.574,0.325,5.283,2.171,2.205,{{"bob",0,1,0,0,4.482,0,0.142,0.57,0}}},
{"Neon:74FF99",0,6.031,0,6.686,3.281,5.381,{{"spin",0,1,0,0,6.031,0,0.119,0,0}}},
}
M.lotus_mars = {
{"Paint:282149",0,0.214,0,4.452,0.427,4.452},
{"Paint:FFF6E5",0,1.963,0,4.523,3.124,4.523},
{"Neon:71FFBD",0,1.904,0,4.609,3.173,4.609},
{"Paint:139978",0,1.607,0.096,6.711,2.177,6.609},
{"Paint:87E74A",0.008,2.225,-0.063,5.041,2.588,4.981},
{"Paint:87E74A",0,4.799,0,1.995,2.189,1.567,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Paint:282149",0,4.546,0.681,1.168,0.596,0.24,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Paint:FFF6E5",0,4.13,0,2.443,1.259,2.443,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Neon:71FFBD",0,4.354,0.534,1.663,0.153,0.142,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Glass:D8F2FF",0,4.541,0,3.032,3.063,3.032,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Paint:139978",0,3.686,0,2.796,0.22,2.796,{{"bob",0,1,0,0,4.541,0,0.232,0.53,0}}},
{"Neon:71FFBD",0.013,4.587,0.041,4.376,2.078,4.282,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
}
M.sword_mars = {
{"Paint:D74A30",0,1.065,0,5.036,2.13,5.036},
{"Paint:F2CB82",0,1.331,0,5.075,1.913,5.075},
{"Paint:FF833D",0,1.123,-0.16,4.639,0.562,2.308},
{"Neon:5FE8FF",0.126,0.769,0.877,2.911,0.563,0.7},
{"Paint:FFF6E5",0.011,0.869,1.308,3.251,0.776,0.472},
{"Paint:FFF6E5",0,4.484,0,5.709,6.372,1.24,{{"swing",0,1,0,0,0,0,0.29,0.28,0}}},
{"Paint:282149",0,4.582,0,4.977,5.945,1.096,{{"swing",0,1,0,0,0,0,0.29,0.28,0}}},
{"Neon:5FE8FF",0,5.016,0,4.551,5.73,1.411,{{"swing",0,1,0,0,0,0,0.29,0.28,0}}},
{"Paint:425DCF",0,5.534,0,5.213,1.553,0.231,{{"swing",0,1,0,0,0,0,0.29,0.28,0}}},
{"Paint:D74A30",0,6.513,0,5.877,3.773,0.961,{{"swing",0,1,0,0,0,0,0.29,0.28,0}}},
}
M.carousel_mars = {
{"Paint:282149",0,0.224,0,6.565,0.449,6.565},
{"Paint:D74A30",0,0.591,0,6.565,0.347,6.565},
{"Paint:8143C8",0,3.094,0,5.913,4.72,5.913},
{"Neon:FFD04A",0,0.398,0,6.655,0.163,6.655},
{"Paint:FFF6E5",0,0.601,0,6.518,0.298,6.618},
{"Metal:FFB52E",0,3.039,0,5.309,4.34,5.309},
{"Paint:FFF6E5",0,6.483,0,6.891,1.794,6.891,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Paint:D74A30",0,5.265,0,6.891,6.269,6.891,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Paint:282149",0,4.057,0,6.85,3.079,6.85,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Metal:FFB52E",0,4.129,0,7.087,6.545,7.087,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Neon:FFD04A",0,5.373,0,7.205,5.703,7.205,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Glass:D8F2FF",0,3.293,0,5.677,2.353,5.677,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
{"Paint:87E74A",0,3.476,0,6.272,1.651,5.282,{{"spin",0,1,0,0,0,0,0.082,0,0}}},
}
M.dragon_mars = {
{"Paint:282149",0,1.787,0,4.492,3.573,4.492},
{"Paint:FF833D",0,2.422,0,7.583,4.231,4.529},
{"Neon:5FE8FF",0,2.129,0,7.386,3.743,4.614},
{"Paint:D74A30",0.643,1.683,-0.282,4.933,2.446,3.961},
{"Paint:FFF6E5",0,2.172,-0.193,3.758,3.564,4.098},
{"Paint:D74A30",0,4.826,0,3.861,3.341,3.108,{{"swing",0,1,0,0,4.826,0,0.24,0.26,0}}},
{"Paint:FF833D",0,5.348,0.042,2.23,3.356,4.189,{{"swing",0,1,0,0,4.826,0,0.24,0.26,0}}},
{"Paint:282149",0,5.006,0.691,3.861,2.071,2.942,{{"swing",0,1,0,0,4.826,0,0.24,0.26,0}}},
{"Paint:FFF6E5",0,5.482,0.593,3.129,3.337,2.868,{{"swing",0,1,0,0,4.826,0,0.24,0.26,0}}},
{"Neon:5FE8FF",0,5.347,0.531,4.041,1.904,2.277,{{"swing",0,1,0,0,4.826,0,0.24,0.26,0}}},
{"Paint:425DCF",0,3.074,-0.928,7.6,2.742,0.226},
}
M.hourglass_mars = {
{"Paint:282149",0,4.2,0,6.426,8.4,4.872},
{"Paint:D74A30",0,4.2,0,5.77,7.644,4.901},
{"Neon:FFD04A",0,4.2,0,5.985,7.766,5.002},
{"Paint:F2CB82",0,4.2,0,4.158,7.037,4.158},
{"Paint:FFF6E5",0,4.2,0,7.193,7.418,4.851},
{"Glass:D8F2FF",0,4.2,0,3.583,6.762,3.583},
{"Metal:FFB52E",0,4.204,0,6.019,6.909,3.503},
{"Paint:FF833D",0,1.764,0,3.368,1.806,3.368},
{"Neon:FFD04A",0,3.326,0,0.741,1.451,0.76,{{"spin",0,1,0,0,3.297,0,0.24,0,0}}},
{"Paint:425DCF",0,4.2,-0.46,7.095,1.912,0.252},
{"Neon:FFD04A",0.032,4.232,-0.016,2.999,1.827,2.967,{{"spin",0,1,0,0,0,0,-0.1,0,0}}},
}
M.musicbox_mars = {
{"Metal:FFB52E",0,4.187,-0.703,6.841,8.374,6.722},
{"Paint:8143C8",0,4.542,-0.794,6.441,7.122,6.506},
{"Paint:282149",0,2.114,0,6.745,1.554,4.719},
{"Paint:FFF6E5",0,3.747,-0.673,6.52,5.561,6.664},
{"Neon:71FFBD",0,4.752,-0.753,5.295,6.945,6.825},
{"Metal:FFB52E",0,1.698,2.703,1.751,0.97,1.244,{{"spin",0,0,1,0,1.698,2.966,0.134,0,0}}},
{"Paint:D74A30",0,5.473,-3.095,2.963,3.086,1.51},
{"Paint:87E74A",0,5.474,0,2.904,4.495,2.296,{{"spin",0,1,0,0,3.322,0,0.126,0,0}}},
{"Paint:282149",0,5.336,0.764,1.569,1.952,0.624,{{"spin",0,1,0,0,3.322,0,0.126,0,0}}},
{"Paint:FFF6E5",0,4.889,0.268,1.329,2.622,1.653,{{"spin",0,1,0,0,3.322,0,0.126,0,0}}},
{"Neon:71FFBD",0,5.096,0.71,2.234,1.323,0.205,{{"spin",0,1,0,0,3.322,0,0.126,0,0}}},
}
M.crown_mars = {
{"Paint:D74A30",0,1.12,0,6.954,1.332,6.954},
{"Metal:FFB52E",0,2.593,0,7.225,5.187,7.183},
{"Paint:8143C8",0,2.668,-0.118,7.237,3.778,7.364},
{"Neon:71FFBD",0,3.046,0.212,7.228,4.533,7.176},
{"Paint:FFF6E5",0,2.295,-0.015,7.237,2.871,7.098},
{"Paint:D74A30",0,5.468,0,2.142,2.164,2.142,{{"spin",0,1,0,0,5.468,0,0.102,0,0}}},
{"Paint:FFF6E5",0.07,5.538,0,4.446,1.693,0.819,{{"spin",0,1,0,0,5.468,0,0.102,0,0}}},
{"Paint:FF833D",0,5.937,0.724,1.552,0.384,0.384,{{"spin",0,1,0,0,5.468,0,0.102,0,0}}},
{"Neon:71FFBD",0,5.468,0,3.893,1.136,4.032,{{"spin",0,1,0,0,5.468,0,0.102,0,0}}},
}
M.lighthouse_mars = {
{"Paint:D74A30",0,3.617,0.053,5.164,7.233,5.112},
{"Paint:F2CB82",0,1.097,0.053,5.164,1.439,5.112},
{"Paint:FF833D",0,0.991,0,4.384,0.395,4.384},
{"Neon:5FE8FF",0,4.878,0,3.646,7.043,3.646},
{"Paint:FFF6E5",0,4.086,0,6.677,7.056,4.254},
{"Paint:282149",0,5.039,0,4.138,6.21,3.425},
{"Glass:D8F2FF",0,5.782,0,1.957,1.472,1.957},
{"Neon:5FE8FF",0,5.8,0,1.069,1.443,1.794,{{"spin",0,1,0,0,5.8,0,0.285,0,0}}},
{"Paint:425DCF",0,3.909,0,6.531,1.452,0.806},
}
M.butterfly_mars = {
{"Paint:139978",0,0.719,0,3.829,1.438,3.829},
{"Paint:87E74A",0,2.962,0,3.363,5.188,3.363},
{"Neon:71FFBD",0,3.059,0,3.583,5.597,3.583},
{"Paint:FFF6E5",0,2.621,0.096,0.578,4.373,1.152},
{"Paint:282149",0,3.906,0.1,2.018,3.686,1.125},
{"Paint:FFF6E5",-1.978,3.836,0,3.643,5.676,0.665,{{"flap",0,1,0,-0.229,3.612,0,-0.339,0.54,0}}},
{"Paint:425DCF",-1.989,5.006,0,3.2,2.79,0.381,{{"flap",0,1,0,-0.229,3.612,0,-0.339,0.54,0}}},
{"Paint:139978",-1.793,2.295,0,2.719,2.124,0.381,{{"flap",0,1,0,-0.229,3.612,0,-0.339,0.54,0}}},
{"Neon:71FFBD",-1.591,3.323,0,1.86,3.826,0.683,{{"flap",0,1,0,-0.229,3.612,0,-0.339,0.54,0}}},
{"Paint:FFF6E5",1.978,3.836,0,3.643,5.676,0.665,{{"flap",0,1,0,0.229,3.612,0,0.339,0.54,0}}},
{"Paint:425DCF",1.989,5.006,0,3.2,2.79,0.381,{{"flap",0,1,0,0.229,3.612,0,0.339,0.54,0}}},
{"Paint:139978",1.793,2.295,0,2.719,2.124,0.381,{{"flap",0,1,0,0.229,3.612,0,0.339,0.54,0}}},
{"Neon:71FFBD",1.591,3.323,0,1.86,3.826,0.683,{{"flap",0,1,0,0.229,3.612,0,0.339,0.54,0}}},
}
M.balloon_mars = {
{"Paint:FFF6E5",0,4.161,0,6.86,7.609,5.36,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Metal:FFB52E",0,4.333,0,5.469,7.105,5.469,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Paint:D74A30",0,4.225,0,6.209,7.482,5.36,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Paint:FF833D",0,4.86,0,5.549,6.212,5.549,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Paint:282149",0,3.999,0,6.894,7.997,6.107,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Neon:FFD04A",0,4.465,0,6.035,7.87,6.285,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Paint:87E74A",0,1.408,0.288,1.211,1.33,0.952,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
{"Neon:71FFBD",0,1.138,0.612,1.01,0.093,0.086,{{"swing",0,1,0,0,0,0,0.37,0.17,0}}},
}
M.mask_mars = {
{"Paint:282149",0,0.546,0,4.323,1.093,4.323},
{"Paint:D74A30",0,0.571,0,4.372,0.369,4.372},
{"Neon:5FE8FF",0,0.438,0,4.404,0.144,4.404},
{"Paint:FFF6E5",0,0.648,0,4.147,0.338,4.147},
{"Metal:FFB52E",0,2.004,0,0.604,2.842,0.604},
{"Paint:D74A30",0,5.793,-0.29,5.632,5.213,1.737,{{"swing",0,1,0,0,4.861,0,0.36,0.21,0}}},
{"Neon:5FE8FF",0,4.854,-0.201,6.858,4.365,1.852,{{"swing",0,1,0,0,4.861,0,0.36,0.21,0}}},
{"Paint:282149",0,5.488,-0.029,7.124,4.2,2.798,{{"swing",0,1,0,0,4.861,0,0.36,0.21,0}}},
{"Paint:FFF6E5",0,4.921,-0.524,7.016,3.387,1.74,{{"swing",0,1,0,0,4.861,0,0.36,0.21,0}}},
{"Metal:FFB52E",0,4.517,-0.865,7.111,2.302,1.254,{{"swing",0,1,0,0,4.861,0,0.36,0.21,0}}},
}
M.world_mars = {
{"Paint:139978",0,2.171,0,6.217,4.342,6.217},
{"Paint:FFF6E5",0,3.344,0,6.221,5.618,6.221},
{"Metal:FFB52E",0,0.524,0,6.411,0.212,6.411},
{"Neon:71FFBD",0,1.657,0,6.225,1.853,6.225},
{"Glass:D8F2FF",0,4.015,0,7.6,7.6,7.6},
{"Paint:D74A30",0,3.743,0,5.453,4.821,5.453},
{"Paint:FF833D",0,2.458,0,5.573,1.525,5.573},
{"Paint:F2CB82",-0.815,3.902,-0.833,3.41,1.397,2.874},
{"Paint:87E74A",0.149,2.784,0.781,1.981,0.546,1.458},
{"Paint:425DCF",-1.399,2.632,1.127,1.349,0.887,0.686},
{"Neon:71FFBD",0,4,-0.006,5.878,3.842,5.853,{{"spin",0,1,0,0,0,0,0.061,0,0}}},
{"Paint:F2CB82",-0.054,6.494,0,3.34,1.139,0.871,{{"spin",0,1,0,0,0,0,0.061,0,0}}},
}
M.train_mars = {
{"Paint:282149",0,2.573,0,7.6,4.722,3.274},
{"Paint:D74A30",0,2.568,0,7.156,5.136,2.862},
{"Paint:FF833D",0,2.532,0,6.918,3.666,3.138},
{"Paint:FFF6E5",-0.26,2.87,0,6.687,4.688,3.02},
{"Neon:5FE8FF",-0.057,3.184,0,6.851,1.353,2.27},
{"Paint:425DCF",-2.144,4.302,0,2.69,0.204,2.355},
{"Paint:FFF6E5",1.015,6.087,0,2.59,2.063,0.93,{{"bob",0,1,0,2.117,5.249,0,0.168,0.626,0}}},
{"Paint:87E74A",-0.204,4.905,0,1.303,1.431,1.024},
{"Neon:71FFBD",-0.204,4.614,0.349,1.087,0.1,0.093},
{"Glass:D8F2FF",-0.204,4.67,0,1.886,1.886,1.886},
}
M.ship_mars = {
{"Paint:282149",0.741,1.7,0,6.882,3.399,1.917},
{"Metal:FFB52E",0.408,2.461,0,6.58,4.755,4.22},
{"Paint:D74A30",0.889,1.839,0,6.442,3.05,2.827},
{"Neon:5FE8FF",1.165,1.664,0.338,6.216,2.977,1.526},
{"Glass:D8F2FF",0.177,2.728,0,7.01,4.104,4.104},
{"Paint:FF833D",-0.435,1.201,0,5.329,1.105,2.519},
{"Paint:D74A30",-0.317,3.098,0,4.793,3.274,1.223,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
{"Metal:FFB52E",-0.403,3.346,0,4.561,1.985,1.319,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
{"Paint:282149",-0.403,3.218,0,3.249,2.839,1.341,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
{"Neon:5FE8FF",-0.403,1.997,0,3.137,0.282,1.443,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
{"Paint:FFF6E5",-0.403,2.673,0,3.817,2.267,1.923,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
{"Paint:425DCF",-0.403,3.449,0.178,3.272,1.582,0.222,{{"swing",0,0,1,-0.403,1.622,0,0.049,0.27,0}}},
}
M.orrery_mars = {
{"Paint:D74A30",0,1.308,0,4.304,2.617,4.526},
{"Paint:FF833D",0,0.36,0,4.304,0.15,4.526},
{"Paint:FFF6E5",0,1.744,0,5.401,2.252,2.709},
{"Paint:282149",0,1.621,0,3.923,2.433,2.521},
{"Paint:425DCF",0,1.876,0,5.286,0.203,1.825},
{"Metal:FFB52E",0,4.48,0,5.6,4.071,5.929},
{"Neon:5FE8FF",0,4.143,0,3.922,3.651,4.152},
{"Paint:D74A30",0,4.664,0,2.672,2.672,2.672,{{"spin",0,1,0,0,4.664,0,0.069,0,0}}},
{"Paint:FFF6E5",0,5.888,0,1.854,0.383,1.902,{{"spin",0,1,0,0,4.664,0,0.069,0,0}}},
{"Paint:FF833D",-0.053,4.677,0.004,2.594,1.83,2.587,{{"spin",0,1,0,0,4.664,0,0.069,0,0}}},
{"Paint:F2CB82",-0.106,4.758,-0.093,3.974,2.994,1.691,{{"spin",0.462,0.816,0.347,0,4.664,0,-0.122,0,0}}},
{"Paint:FFF6E5",0.106,4.758,-0.093,5.47,4.05,2.18,{{"spin",-0.462,0.816,0.347,0,4.664,0,0.122,0,0}}},
}
M.genie_mars = {
{"Paint:282149",0,0.166,0,3.075,0.332,3.075},
{"Metal:FFB52E",0.006,1.773,0,7.6,3.106,3.224},
{"Paint:8143C8",0.652,1.751,0,5.779,2.869,2.896},
{"Neon:71FFBD",0.691,3.328,0,5.864,3.712,3.029},
{"Paint:FFF6E5",0,5.174,0.189,4.189,2.302,1.739,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Paint:87E74A",0,6.375,0,4.421,2.845,2.037,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Paint:282149",0,6.046,0.885,1.518,0.775,0.312,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Neon:71FFBD",0,6.088,0.299,3.816,3.018,1.129,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Paint:8143C8",0,5.889,0,3.816,2.798,2.314,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Glass:D8F2FF",0,6.256,0,3.65,3.65,3.594,{{"bob",0,1,0,0,5.857,0,0.19,0.471,0}}},
{"Neon:71FFBD",0,7.04,0.107,4.786,1.172,4.591,{{"spin",0,1,0,0,0,0,0.087,0,0}}},
}
M.lotus_end = {
{"Paint:191439",0,0.607,0,5.416,1.214,5.416},
{"Metal:FFB52E",0,1.639,0,6.349,3.004,6.666},
{"Neon:FFFFFF",0,2.819,0,6.472,4.503,6.805},
{"Neon:5FE8FF",0,0.766,0,5.132,0.397,5.132},
{"Gem:4786FA",0,2.092,0,5.999,2.368,6.278},
{"Gem:55E6DB",0.01,2.507,-0.048,4.399,2.697,4.359},
{"Paint:F4FAFF",0,2.563,0,2.992,2.538,2.992},
{"Neon:FF6AD0",0,2.595,0,2.185,2.217,2.223},
{"Metal:FFB52E",0,5.28,-0.336,3.289,3.473,0.471,{{"bob",0,1,0,0,5.117,0,0.261,0.38,0}}},
{"Neon:FFFFFF",0,5.006,0.279,3.321,3.098,1.435,{{"bob",0,1,0,0,5.117,0,0.261,0.38,0}}},
{"Metal:FFB52E",0,5.117,0,2.133,3.325,2.133,{{"bob",0,1,0,0,5.117,0,0.261,0.38,0},{"spin",0,1,0,0,5.117,0,0.13,0,0}}},
{"Neon:5FE8FF",0,5.155,0,2.002,2.843,2.002,{{"bob",0,1,0,0,5.117,0,0.261,0.38,0},{"spin",0,1,0,0,5.117,0,0.13,0,0}}},
}
M.sword_end = {
{"Gem:4786FA",0.027,2.686,0.056,5.709,5.444,3.617},
{"Metal:FFB52E",0.041,4.257,0,5.172,8.213,3.777},
{"Neon:5FE8FF",-0.193,4.212,0,4.967,7.95,3.271},
{"Paint:F4FAFF",0.014,3.737,0,6.019,6.627,2.772},
{"Paint:191439",0.088,4.411,0.135,1.621,6.021,1.531},
{"Neon:FFFFFF",0.075,5.243,0.137,1.351,1.226,1.565},
{"Neon:FFFFFF",0.376,5.431,0.799,0.475,0.399,0.14,{{"spin",0.179,0,0.984,0.112,5.243,0.618,-0.14,0,0}}},
{"Metal:FFB52E",0.012,5.394,0.865,0.289,0.309,0.14,{{"spin",0.179,0,0.984,0.112,5.243,0.618,-0.14,0,0}}},
{"Neon:FFFFFF",0,2.76,0,3.492,1.528,2.998,{{"spin",0,1,0,0,0,0,0.08,0,0}}},
}
M.carousel_end = {
{"Paint:8144CF",0,2.507,0,6.712,5.015,6.712},
{"Metal:FFB52E",0,3.771,0,7.172,7.243,7.172},
{"Neon:FFFFFF",0,0.608,0.103,6.751,0.408,6.648},
{"Neon:FF6AD0",0,2.764,0,7.349,4.72,7.349},
{"Paint:8144CF",0,2.972,0,5.93,3.95,6.022,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Metal:FFB52E",0,3.051,0,6.098,3.717,6.098,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Paint:F4FAFF",0,3.011,0,5.587,2.211,5.587,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Paint:191439",0,3.835,0,4.775,0.192,4.775,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Neon:FF6AD0",0,2.595,0,5.675,1.271,5.675,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Gem:FC599B",0,2.272,0,5.486,0.376,5.486,{{"spin",0,1,0,0,0,0,0.075,0,0}}},
{"Paint:F4FAFF",0,5.974,0,6.75,1.937,6.75},
{"Gem:FC599B",0,5.974,0,6.75,1.937,6.75},
{"Neon:FFFFFF",0,7.517,0,1.177,1.765,0.215,{{"swing",0,1,0,0,7.517,0,0.6,0.42,0}}},
}
M.dragon_end = {
{"Paint:191439",0,2.43,0,4.335,4.844,4.335},
{"Metal:FFB52E",-0.068,3.165,0,4.658,6.351,4.522},
{"Neon:FFFFFF",0,3.18,0,4.583,6.25,4.583},
{"Neon:5FE8FF",0,2.228,0,4.798,4.345,4.234},
{"Gem:55E6DB",-0.035,2.99,0.159,4.943,5.311,3.164},
{"Paint:F4FAFF",0,3.197,0.226,3.048,5.3,3.667},
{"Paint:F4FAFF",-2.395,2.965,-0.349,2.811,2.825,0.485,{{"flap",0,1,0,-1.051,2.397,-0.443,0.26,0.56,0}}},
{"Metal:FFB52E",-2.452,2.848,-0.372,1.719,2.188,0.719,{{"flap",0,1,0,-1.051,2.397,-0.443,0.26,0.56,0}}},
{"Paint:F4FAFF",2.395,2.965,-0.349,2.811,2.825,0.485,{{"flap",0,1,0,1.051,2.397,-0.443,0.26,0.56,0}}},
{"Metal:FFB52E",2.452,2.848,-0.372,1.719,2.188,0.719,{{"flap",0,1,0,1.051,2.397,-0.443,0.26,0.56,0}}},
{"Neon:FFFFFF",0.228,1.978,1.868,0.484,0.4,0.143,{{"spin",0,0,1,0,1.79,1.642,-0.14,0,0}}},
{"Metal:FFB52E",-0.144,1.941,1.868,0.295,0.31,0.143,{{"spin",0,0,1,0,1.79,1.642,-0.14,0,0}}},
}
M.hourglass_end = {
{"Paint:191439",0,3.543,0,5.453,7.086,4.074},
{"Metal:FFB52E",0.157,3.543,0,6.582,6.991,4.491},
{"Neon:FFFFFF",-0.205,3.543,0,6.034,6.683,4.596},
{"Neon:5FE8FF",0,1.226,0,4.246,2.048,4.246},
{"Glass:D8F2FF",0,3.543,0,3.054,5.633,3.054},
{"Paint:F4FAFF",0,3.543,0,5.234,6.344,0.482},
{"Gem:FC599B",0,3.543,0,5.005,5.309,0.702},
{"Neon:FF6AD0",0,5.24,0,4.246,3.288,4.246},
{"Neon:FFFFFF",0.037,3.543,0.019,2.821,1.829,2.633,{{"spin",0,1,0,0,3.543,0,0.09,0,0}}},
}
M.musicbox_end = {
{"Metal:FFB52E",0,4.336,-0.298,7.274,8.39,6.636},
{"Gem:FC599B",0,1.331,0,6.467,1.827,4.779},
{"Paint:F4FAFF",0,4.92,-0.34,6.593,5.405,5.586},
{"Paint:191439",0,4.177,-0.556,6.789,6.964,5.517},
{"Neon:FFFFFF",0,4.087,-0.371,7.042,6.934,6.049},
{"Neon:FF6AD0",0,4.944,-1.673,5.394,4.099,0.897},
{"Paint:F4FAFF",0.11,4.621,0.443,3.362,3.666,1.765,{{"spin",0,1,0,0,2.864,0.443,0.092,0,0}}},
{"Metal:FFB52E",0.386,4.811,0.395,3.971,3.706,2.302,{{"spin",0,1,0,0,2.864,0.443,0.092,0,0}}},
{"Paint:191439",1.501,6.126,0.443,0.216,0.216,0.93,{{"spin",0,1,0,0,2.864,0.443,0.092,0,0}}},
{"Neon:FF6AD0",-0.337,4.921,0.443,3.36,4.283,2.628,{{"spin",0,1,0,0,2.864,0.443,0.092,0,0}}},
{"Gem:FC599B",-0.694,3.397,0.305,2.383,0.741,2.207,{{"spin",0,1,0,0,2.864,0.443,0.092,0,0}}},
}
M.crown_end = {
{"Paint:8144CF",0,0.675,0,5.6,1.35,5.6},
{"Metal:FFB52E",0,2.404,0,6.396,4.576,6.396},
{"Gem:FC599B",0,1.691,0,7.376,2.594,7.376},
{"Paint:F4FAFF",0,2.21,0,6.461,3.15,6.461},
{"Gem:55E6DB",0,0.767,0,5.971,0.745,5.971},
{"Paint:191439",0,2.234,0,7.259,2.062,7.259},
{"Neon:FFFFFF",0,3.222,0,7.505,3.091,7.505},
{"Neon:5FE8FF",0,1.854,0,5.144,1.015,5.144},
{"Metal:FFB52E",0,4.4,0,3.51,0.117,3.51,{{"bob",0,1,0,0,4.4,0,0.207,0.38,0}}},
{"Neon:FFFFFF",0,4.4,0,3.848,0.772,3.465,{{"bob",0,1,0,0,4.4,0,0.207,0.38,0}}},
{"Neon:5FE8FF",0,4.4,0,2.604,0.37,2.459,{{"bob",0,1,0,0,4.4,0,0.207,0.38,0}}},
}
M.lighthouse_end = {
{"Paint:F4FAFF",0,2.547,0.057,5.571,5.136,3.637},
{"Metal:FFB52E",0,4.06,0,5.556,7.786,4.501},
{"Neon:5FE8FF",-0.117,2.305,0.044,5.287,4.605,3.57},
{"Gem:4786FA",0.249,4.173,-0.001,4.949,7.385,4.452},
{"Paint:191439",0,3.987,0,2.926,2.386,2.926},
{"Neon:FFFFFF",0,5.66,-0.07,2.835,5.437,2.694},
{"Neon:FFFFFF",0.164,3.644,1.299,0.348,0.288,0.103,{{"spin",0,0,1,0,3.508,1.136,-0.14,0,0}}},
{"Metal:FFB52E",-0.104,3.617,1.299,0.212,0.223,0.103,{{"spin",0,0,1,0,3.508,1.136,-0.14,0,0}}},
{"Neon:FFFFFF",0,5.973,0,1.261,1.892,0.216,{{"spin",0,1,0,0,5.973,0,0.18,0,0}}},
{"Neon:5FE8FF",0,5.973,0,0.201,1.682,1.121,{{"spin",0,1,0,0,5.973,0,0.18,0,0}}},
{"Gem:55E6DB",0.183,3.142,-0.423,4.47,2.682,0.716},
}
M.butterfly_end = {
{"Metal:FFB52E",0,2.889,0,3.077,5.779,3.077},
{"Paint:191439",0,2.868,0,2.769,4.794,2.769},
{"Neon:5FE8FF",0,1.608,0,3.044,2.206,2.893},
{"Neon:FFFFFF",0,4.693,0.031,1.959,2.479,1.012},
{"Metal:FFB52E",-1.953,4.08,-0.101,3.694,6.039,1.507,{{"flap",0,0.982,-0.189,-0.162,3.903,0,0.37,0.46,0}}},
{"Neon:FF6AD0",-1.943,4.2,0.028,3.276,5.45,1.574,{{"flap",0,0.982,-0.189,-0.162,3.903,0,0.37,0.46,0}}},
{"Neon:5FE8FF",-1.724,3.79,-0.082,2.893,5.049,1.53,{{"flap",0,0.982,-0.189,-0.162,3.903,0,0.37,0.46,0}}},
{"Paint:191439",-1.875,5.455,-0.258,2.89,2.659,1.143,{{"flap",0,0.982,-0.189,-0.162,3.903,0,0.37,0.46,0}}},
{"Neon:FFFFFF",-1.894,4.049,-0.105,2.524,3.115,1.333,{{"flap",0,0.982,-0.189,-0.162,3.903,0,0.37,0.46,0}}},
{"Metal:FFB52E",1.953,4.08,-0.101,3.694,6.039,1.507,{{"flap",0,0.982,-0.189,0.162,3.903,0,0.37,0.46,0}}},
{"Neon:FF6AD0",1.943,4.2,0.028,3.276,5.45,1.574,{{"flap",0,0.982,-0.189,0.162,3.903,0,0.37,0.46,0}}},
{"Neon:5FE8FF",1.724,3.79,-0.082,2.893,5.049,1.53,{{"flap",0,0.982,-0.189,0.162,3.903,0,0.37,0.46,0}}},
{"Paint:191439",1.875,5.455,-0.258,2.89,2.659,1.143,{{"flap",0,0.982,-0.189,0.162,3.903,0,0.37,0.46,0}}},
{"Neon:FFFFFF",1.894,4.049,-0.105,2.524,3.115,1.333,{{"flap",0,0.982,-0.189,0.162,3.903,0,0.37,0.46,0}}},
}
M.balloon_end = {
{"Gem:4786FA",0,4.366,0,4.493,4.802,4.493,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Metal:FFB52E",0,3.767,0,6.898,7.071,5.196,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Gem:55E6DB",0,3.09,0,7.367,5.014,5.528,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Neon:5FE8FF",0,5.596,0,3.599,4.356,4.156,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Paint:F4FAFF",0,4.186,0,7.6,5.162,4.493,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Neon:FFFFFF",0,3.235,0,3.931,5.303,5.3,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Paint:191439",0,3.229,0,1.873,5.981,5.321,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0}}},
{"Neon:FFFFFF",0,1.523,0,0.576,0.863,0.131,{{"bob",0,1,0,0,4.517,0,0.181,0.28,0},{"spin",0,1,0,0,1.523,0,0.176,0,0}}},
}
M.mask_end = {
{"Metal:FFB52E",0,1.726,0,3.198,3.451,3.198},
{"Paint:8144CF",0,0.666,0,2.878,0.484,2.878},
{"Gem:FC599B",0,0.605,0,3.116,0.303,2.98},
{"Metal:FFB52E",0,4.382,0.154,7.28,5.148,1.535,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Paint:191439",-1.053,3.763,-0.061,3.315,2.96,1.357,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Gem:FC599B",0.317,4.208,0.161,3.593,4.977,1.754,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Neon:5FE8FF",0,4.028,-0.043,6.449,4.616,0.73,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Paint:8144CF",0,5.214,-0.495,5.153,1.617,0.387,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Neon:FF6AD0",0,5.236,-0.242,4.761,1.058,0.301,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Gem:4786FA",0,4.791,-0.495,6.933,0.844,0.331,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Paint:F4FAFF",1.305,3.763,-0.131,2.812,2.96,1.217,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Neon:FFFFFF",0,4.934,0.445,0.96,2.011,0.42,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0}}},
{"Neon:FFFFFF",0.178,4.555,0.679,0.378,0.312,0.111,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0},{"spin",0,0,1,0,4.408,0.502,-0.14,0,0}}},
{"Metal:FFB52E",-0.112,4.526,0.679,0.23,0.242,0.111,{{"swing",0,1,0,0,3.429,-0.38,0.247,0.219,0},{"spin",0,0,1,0,4.408,0.502,-0.14,0,0}}},
}
M.world_end = {
{"Gem:4786FA",0,2.35,0,6.368,4.699,6.368},
{"Metal:FFB52E",0,3.871,0,6.591,7.43,6.591},
{"Neon:FFFFFF",0,0.934,0.099,6.446,0.613,6.348},
{"Gem:55E6DB",0,2.541,-0.099,6.446,4.951,6.348},
{"Glass:D8F2FF",0,4.264,0,7.6,7.6,7.6},
{"Neon:5FE8FF",0.083,2.298,-0.405,5.47,3.795,2.103},
{"Paint:F4FAFF",0,4.71,0.317,6.193,4.973,4.604},
{"Paint:191439",0.689,3.099,1.441,1.731,1.376,1.123},
{"Neon:FFFFFF",0.774,5.847,-0.707,1.329,1.993,0.237,{{"spin",0,1,0,0.774,5.847,-0.707,0.144,0,0}}},
{"Neon:FF6AD0",-0.363,3.913,-0.159,5.414,1.86,0.766},
{"Neon:FF6AD0",0.368,4.475,0.186,6.164,5.579,6.695,{{"spin",0,1,0,0,4.264,0,0.065,0,0}}},
{"Neon:FFFFFF",0,4.221,-0.186,7.005,5.915,6.695,{{"spin",0,1,0,0,4.264,0,0.065,0,0}}},
}
M.train_end = {
{"Paint:F4FAFF",-0.013,2.163,-0.003,7.312,4.271,3.913},
{"Metal:FFB52E",0,2.546,0.006,7.6,4.743,4.219},
{"Paint:191439",0.024,3.063,0,6.82,3.709,3.521},
{"Gem:4786FA",0.015,2.993,0.016,6.213,2.614,3.359},
{"Neon:FFFFFF",0.095,2.885,-0.164,6.696,1.64,3.263},
{"Gem:55E6DB",1.565,2.173,0.49,2.067,0.505,2.479},
{"Metal:FFB52E",0.243,1.128,0.061,5.457,0.289,4.133,{{"bob",0,1,0,0,0,0,0.172,0.86,0}}},
{"Paint:8144CF",0.005,2.72,-0.052,6.75,4.775,4},
{"Neon:FFFFFF",3.373,2.937,0.588,0.15,0.434,0.51,{{"spin",0.97,0,0.243,3.075,2.733,0.769,-0.14,0,0}}},
{"Metal:FFB52E",3.275,2.897,0.98,0.15,0.337,0.311,{{"spin",0.97,0,0.243,3.075,2.733,0.769,-0.14,0,0}}},
{"Neon:5FE8FF",0.103,1.26,0.038,6.39,1.666,3.941},
{"Neon:FFFFFF",0.512,6.06,0.119,3.269,2.185,0.931,{{"bob",0,1,0,1.926,5.296,0.481,0.112,0.53,0}}},
{"Neon:FF6AD0",1.056,5.973,0.26,1.967,1.594,0.606,{{"bob",0,1,0,1.926,5.296,0.481,0.112,0.53,0}}},
}
M.ship_end = {
{"Glass:D8F2FF",-0.154,2.255,-0.136,6.792,3.59,4.292},
{"Metal:FFB52E",0.306,2.069,-0.118,7.34,4.113,4.397},
{"Paint:8144CF",3.359,2.255,0.6,0.878,1.094,1.129},
{"Paint:191439",0.624,1.485,0.109,6.509,2.521,2.03},
{"Neon:FFFFFF",3.824,2.255,0.643,0.179,0.778,0.772},
{"Gem:4786FA",-0.498,1.851,-0.084,4.622,2.053,1.888,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Metal:FFB52E",-0.483,2.427,-0.076,4.48,2.692,1.953,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Neon:FFFFFF",-0.576,2.203,-0.097,2.686,2.103,1.913,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Paint:F4FAFF",-0.599,2.246,-0.089,3.502,1.32,1.045,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Neon:FF6AD0",-0.861,3.421,-0.145,3.058,0.871,0.572,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Gem:FC599B",-0.605,2.445,-0.086,1.344,1.693,0.809,{{"swing",-0.166,0,0.986,-0.576,1.383,-0.097,0.058,0.274,0}}},
{"Neon:5FE8FF",-0.754,0.7,-0.131,4.822,0.912,2.409},
{"Paint:F4FAFF",-0.845,0.912,-0.13,4.324,0.459,0.977},
}
M.orrery_end = {
{"Metal:FFB52E",0.102,3.269,0,5.417,6.537,3.508},
{"Paint:191439",0,2.6,0,3.157,4.379,3.157},
{"Neon:FF6AD0",0,2.757,0,3.38,4.635,3.248},
{"Neon:FFFFFF",-0.047,3.826,-0.133,5.16,5.253,0.699},
{"Neon:FFFFFF",0,3.826,0,1.386,1.386,2.147,{{"spin",0,0,1,0,3.826,0,0.047,0,0}}},
{"Neon:FF6AD0",0,3.826,0,1.762,1.762,2.161,{{"spin",0,0,1,0,3.826,0,0.047,0,0}}},
{"Metal:FFB52E",-0.106,3.748,0,3.438,1.634,3.414,{{"spin",-0.361,0.933,0,0,3.826,0,0.19,0,0}}},
{"Gem:55E6DB",-1.433,3.272,0.645,0.624,0.638,0.628,{{"spin",-0.361,0.933,0,0,3.826,0,0.19,0,0}}},
{"Neon:5FE8FF",0,3.826,0,3.984,2.994,4.803,{{"spin",0.579,0.795,0.181,0,3.826,0,-0.109,0,0}}},
{"Gem:FC599B",1.663,2.391,0.976,0.735,0.74,0.741,{{"spin",0.579,0.795,0.181,0,3.826,0,-0.109,0,0}}},
{"Metal:FFB52E",0.127,3.709,0,3.946,3.472,4.13,{{"spin",0.579,0.795,0.181,0,3.826,0,-0.109,0,0}}},
{"Metal:FFB52E",0.18,3.975,0,5.182,5.088,6.018,{{"spin",-0.668,0.671,0.322,0,3.826,0,0.061,0,0}}},
{"Gem:4786FA",2.229,6.039,0.01,0.834,0.834,0.834,{{"spin",-0.668,0.671,0.322,0,3.826,0,0.061,0,0}}},
}
M.genie_end = {
{"Paint:8144CF",0,1.297,0,4.015,2.595,4.015},
{"Metal:FFB52E",0.386,1.619,0,7.362,3.099,4.267},
{"Neon:FFFFFF",0,1.884,0,4.361,0.343,4.361},
{"Neon:5FE8FF",0,1.884,0,4.331,0.343,4.331},
{"Gem:FC599B",0,3.156,0,0.455,0.763,0.455},
{"Gem:55E6DB",1.317,5.237,0.309,5.624,5.013,2.738,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Neon:FFFFFF",1.219,5.417,0.644,5.465,4.765,1.976,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Metal:FFB52E",0.914,6.624,0.182,4.383,2.681,3.065,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Paint:191439",0.725,7.039,1.314,1.463,1.728,0.614,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Paint:F4FAFF",0.935,6.474,0.2,2.955,3.295,2.975,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Neon:FF6AD0",1.347,6.498,0.2,3.901,1.812,0.921,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0}}},
{"Neon:FFFFFF",0.809,7.523,1.607,0.308,0.259,0.091,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0},{"spin",-0.178,0,0.984,0.69,7.402,1.437,-0.14,0,0}}},
{"Metal:FFB52E",0.572,7.499,1.565,0.188,0.201,0.091,{{"swing",-0.178,0,0.984,3.639,2.775,0.658,0.064,0.324,0},{"spin",-0.178,0,0.984,0.69,7.402,1.437,-0.14,0,0}}},
}
M.lawn = {
{"Paint:90F338",0,0,0,280,0.05,280},
{"Paint:A0FC42",0,0,0,280,0.05,280},
{"Paint:B2FB48",5.166,0,-0.65,263.27,0.05,274.994},
{"Paint:FFF3DC",-1.9,0,1.1,241.085,0.05,275.494},
}
M.crater = {
{"Paint:231C52",0.766,0.121,-0.628,28.8,1.134,33.795},
{"Neon:FFFFFF",0.811,0.098,-0.628,28.71,0.051,33.795},
{"Paint:B19BEF",-0.155,0.28,0.13,18.49,1.45,18.514},
{"Paint:FFF3DC",-0.204,0.464,-0.078,18.212,1.139,18.337},
{"Metal:FFB52E",-0.259,0.405,0,16.643,0.96,16.899},
}
M.arch = {
{"Metal:FFB52E",0,6.741,0,49.691,13.968,3.626},
{"Paint:231C52",0,6.119,0,47.123,12.701,3.35},
{"Paint:FFF3DC",0,7.258,0,45.12,11.484,2.22},
{"Gem:17CDFF",0,5.534,0,47.094,10.492,5.32},
{"Gem:FF368F",0,5.453,0,42.235,5.465,3.38},
{"Metal:FFB52E",0,9.4,0,10.392,12,2.3,{{"spin",0,0,1,0,9.4,0,0.04,0,0}}},
{"Neon:FFD04A",0,9.4,0,10.04,8.695,2.1,{{"spin",0,0,1,0,9.4,0,0.04,0,0}}},
{"Neon:5FE8FF",0,9.4,0,5.98,5.98,3.74},
{"Neon:FFD04A",0,9.4,0,4.884,4.884,3.74},
}
M.plinth = {
{"Paint:231C52",0,-4.5,0,19.68,9,19.68},
{"Metal:FFB52E",0,-4.442,0,20.16,9.115,20.16},
{"Paint:3843CF",0,-4.28,0,17.9,8.56,17.9},
{"Paint:FFF3DC",0,-3.863,0,19.26,7.955,19.26},
{"Neon:5FE8FF",0,-3.32,0,15.34,6.64,15.34},
{"Gem:17CDFF",0,-1.06,0,20.58,1.28,20.58},
{"Gem:FF368F",0,-1.06,0,19.013,1.28,19.013},
{"Neon:FFD04A",0,0.026,0,17.66,0.098,17.66},
}
M.egg = {
{"Metal:FFB52E",0,4.89,0,8.296,9.78,8.296},
{"Paint:5733C9",0,4.8,0,8.2,8.94,8.2},
{"Paint:FFAC30",0,5.915,0,8.36,8.17,8.36},
{"Paint:FFF3DC",0,5.94,0,8.4,6.74,8.4},
}
M.egg_cracks = {
{"Neon:FFF3A0",0.036,5.16,0.034,8.396,6.336,8.419},
}
M.drop = {
{"Glass:FF9216",0,0,0,9.78,11.2,9.78},
{"Neon:FFF5B2",0.003,1.706,0.002,4.861,2.974,8.596},
{"Paint:FFF3DC",-0.103,-0.293,0,7.876,6.439,9.058},
{"Gem:FFCD35",-0.093,-0.525,-0.206,7.921,7.105,7.726},
}
M.thread = {
{"Glass:FFB040",0,12,0.004,0.877,24,0.891},
{"Neon:FFD04A",0,9,0.18,0.132,14,0.09},
}
M.crystal = {
{"Gem:3E8BFF",0,1.47,0,2.078,2.94,2.4},
{"Gem:86DEFF",0,2,0,2.078,4,2.4},
{"Neon:FFFFFF",0,2.34,0,2.078,2.44,2.42},
}
M.crystal_deep = {
{"Paint:3843CF",0,1.47,0,2.078,2.94,2.4},
{"Gem:3E8BFF",0,2,0,2.078,4,2.4},
{"Neon:5FE8FF",0,2.34,0,2.078,2.44,2.42},
}
M.shard = {
{"Era:FFFFFF",0,0,0,1.16,1.16,1.16},
}
M.chunk = {
{"Era:FFFFFF",0,0,0,1.7,1.7,1.7},
}
M.kite = {
{"Era:FFFFFF",0,1.695,0,2.243,3.668,0.27},
{"Metal:FFB52E",0,1.86,0,1.6,2.72,0.412},
{"Paint:231C52",0,1.86,0,1.24,2.18,0.464},
{"Neon:FFFFFF",0,1.86,0,0.66,1.62,0.5},
}
M.star = {
{"Era:FFFFFF",0,0.109,0,2.168,2.062,0.432},
{"Metal:FFB52E",0,0.04,0,1.04,1.24,0.476},
{"Neon:5FE8FF",0,0.04,0,0.48,0.7,0.5},
}
M.spark = {
{"Era:FFFFFF",0,0,0,2,2,2},
}
M.accretion = {
{"Neon:763AFF",0,-0.006,0,12.687,0.408,14.645},
{"Neon:5FE8FF",0,-0.006,0,12.687,0.132,14.285},
{"Neon:FFFFFF",-0.103,0.023,0.081,14.818,0.315,14.392},
{"Neon:FF6AD0",0,0.006,0,15.348,0.408,15.348},
{"Neon:FF9D35",0,0.006,0,14.285,0.132,12.687},
{"Neon:FFD04A",-0.243,0.066,-0.231,13.182,0.23,14.501},
}
M.dial = {
{"Paint:231C52",0,0,-0.075,17.494,17.494,0.61},
{"Paint:3843CF",0,0,-0.135,17.8,17.8,0.831},
{"Metal:FFB52E",0,0,-0.066,19.42,19.42,0.972},
{"Paint:FFF3DC",0,0,-0.108,19.06,19.06,0.635},
{"Neon:5FE8FF",0,0,-0.178,15.745,15.745,0.746},
{"Paint:7227CD",0,0,0.105,17.1,17.1,0.35},
{"Neon:FF6AD0",0,0,0.045,15.745,15.745,0.3},
}
M.hand_long = {
{"Metal:FFB52E",0,3.01,-0.02,1.12,8.14,0.36},
{"Paint:231C52",0,3.069,0.11,0.862,6.962,0.153},
{"Neon:5FE8FF",0,2.955,0.131,0.64,6.59,0.138},
{"Paint:FFF3DC",0,2.255,0.06,0.174,4.25,0.082},
}
M.hand_short = {
{"Metal:EE9670",0,1.96,-0.03,1.34,6.04,0.22},
{"Paint:231C52",0,3.52,0.069,1.032,2.08,0.072},
{"Neon:FF6AD0",0,3.52,0.101,0.616,1.48,0.078},
{"Paint:FFF3DC",0,1.26,0.06,0.174,2.26,0.082},
}
M.pane = {
{"Era:FFFFFF",0.158,0.099,0,0.157,0.119,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.158,0.127,0,0.157,0.154,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.073,0.133,0,0.113,0.166,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.022,0.133,0,0.117,0.166,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.004,0.076,0,0.168,0.14,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.004,-0.003,0,0.168,0.105,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.028,-0.028,0,0.103,0.156,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.083,-0.028,0,0.096,0.156,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.173,-0.018,0,0.186,0.135,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.173,0.018,0,0.186,0.064,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.352,0.12,0,0.243,0.277,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.302,0.277,0,0.343,0.237,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.107,0.341,0,0.267,0.274,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.105,0.312,0,0.243,0.332,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.171,0.184,0,0.269,0.374,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.165,-0.112,0,0.283,0.236,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.118,-0.18,0,0.306,0.25,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.052,-0.209,0,0.244,0.248,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.272,-0.173,0,0.282,0.319,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.335,-0.036,0,0.209,0.151,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.604,0.256,0,0.33,0.548,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.505,0.553,0,0.529,0.587,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.089,0.621,0,0.499,0.451,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.249,0.525,0,0.445,0.309,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.472,0.173,0,0.491,0.662,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.494,-0.274,0,0.448,0.543,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.287,-0.428,0,0.435,0.396,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.147,-0.562,0,0.522,0.513,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.518,-0.465,0,0.688,0.707,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.638,-0.107,0,0.448,0.222,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.093,0.297,0,0.673,0.938,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.884,0.886,0,1.091,0.712,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.205,0.972,0,0.856,0.584,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.549,0.884,0,0.777,0.76,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.961,0.478,0,0.978,1.274,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.977,-0.486,0,0.945,0.655,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-0.557,-0.814,0,0.886,0.537,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.004,-0.861,0,0.806,0.47,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.884,-0.657,0,1.045,0.878,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.081,-0.294,0,0.65,0.595,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.972,0.733,0,1.456,1.81,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.497,1.694,0,1.727,1.855,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.042,1.932,0,1.746,1.379,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-1.183,1.775,0,1.919,1.319,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-1.54,0.694,0,1.205,2.366,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-1.49,-0.944,0,0.98,1.571,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",-1.033,-1.77,0,1.269,1.913,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",0.19,-1.905,0,1.816,1.644,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.471,-1.619,0,2.218,2.055,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
{"Era:FFFFFF",1.972,-0.469,0,1.456,0.679,0.05,{{"still",0,1,0,0,0,0,0,0,0}}},
}
M.cracks_1 = {
{"Neon:FFFFFF",0.089,0.055,0,0.362,0.33,0.05},
{"Neon:5FE8FF",0.088,0.056,0.002,0.356,0.324,0.05},
}
M.cracks_2 = {
{"Neon:FFFFFF",0.072,0.015,0,1.592,1.675,0.05},
{"Neon:5FE8FF",0.071,0.012,0.003,1.582,1.667,0.05},
}
M.cracks_3 = {
{"Neon:FFFFFF",0.279,-0.053,0,4.861,5.366,0.05},
{"Neon:5FE8FF",0.279,-0.053,0.004,4.843,5.348,0.05},
}
M.house = {
{"Paint:7A3E1C",0,0.5,0,1.68,1,1.68},
{"Metal:FFB52E",0,1.67,0,2.06,2.96,2.06},
{"Paint:FFF3DC",0,1.025,0,1.5,1.47,1.5},
{"Era:FFFFFF",0,2.41,0,2.06,1.1,2.06},
{"Neon:FFD04A",0,1.125,0,1.648,1.07,1.688},
}
M.tower = {
{"Metal:FFB52E",0,1.545,0,2.101,3.09,2.2},
{"Paint:FFF3DC",0,1.615,0,1.786,2.59,1.87},
{"Paint:3843CF",0,2.72,0,1.662,0.42,1.74},
{"Era:FFFFFF",0,3.845,0,2.101,1.51,2.2},
{"Neon:FFD04A",0,1.61,0,1.557,1.16,1.63},
}
M.pine = {
{"Paint:7A3E1C",0,0.33,0.02,0.399,0.66,0.38},
{"Paint:FFF3DC",0,1.65,0.023,0.924,0.27,0.901},
{"Paint:00B481",0,0.74,0.039,1.521,0.56,1.483},
{"Paint:39EC85",0,1.295,0.031,1.228,0.59,1.198},
{"Paint:B7FF40",0,2.025,0.024,0.936,1.05,0.912},
}
M.town = {
{"Paint:70ED43",0,-0.52,0,92,1,92},
{"Paint:A6FA42",0,-0.262,0,92,0.636,92},
{"Paint:FFCD69",0,-0.005,0,69.282,0.15,80},
{"Paint:FFF3DC",0,0.015,0,67.317,0.11,75},
}
M.fissures = {
{"Neon:FFD04A",-1.123,0.1,-0.91,34.214,0.08,40.024},
{"Neon:FF9316",-1.123,0.1,-0.91,34.214,0.08,40.024},
}
M.era_grandpa = {
{"Paint:6CC644",-0.268,1.5,0.04,56.645,3,34.995},
{"Paint:B0713A",1.358,20.051,3.4,47.731,37.519,26.6},
{"Paint:FFF3DC",-6.011,19.972,1.481,41.248,37.311,25.962},
{"Paint:7A3E1C",0.305,20.418,0.442,50.959,38.26,23.084},
{"Paint:15958E",-10.554,22.843,-1.407,28.012,38.897,12.6},
{"Metal:FFB52E",1.514,24.021,5.706,48.292,41.835,15.763},
{"Neon:FFD04A",-4.996,18.931,4.167,28.501,26.195,3.567},
{"Paint:E2355A",4.724,23.097,0.237,38.155,33.724,26.274},
{"Paint:F4FAFF",14.393,40.15,-5,4.985,7.3,3.742,{{"bob",0,1,0,13.4,41,-5,0.6,0.2,0}}},
{"Paint:231C52",-17.208,27.151,4.266,2.587,3.223,0.47,{{"spin",0.12,0,0.993,-17.923,26.203,4.126,-0.1,0,0}}},
{"Paint:231C52",-18.526,26.504,4.199,2.666,1.861,0.48,{{"spin",0.12,0,0.993,-17.923,26.203,4.126,-0.008,0,0}}},
{"Paint:231C52",20.254,7.457,6.903,6.552,0.349,6.552,{{"spin",0,1,0,20.254,7.43,6.903,-0.35,0,0}}},
{"Paint:2F9A57",0.748,4.35,-0.992,58.496,6,17.924},
}
M.era_pirate = {
{"Paint:1E7FE0",0,2.229,0,57.84,4.458,34,{{"bob",0,1,0,0,0,0,0.35,0.25,0}}},
{"Paint:F4FAFF",1.024,3.561,0,56.693,3.223,32.905,{{"bob",0,1,0,0,0,0,0.35,0.25,0}}},
{"Paint:2CC8BE",0.418,2.781,0,52.131,1.871,32.932,{{"bob",0,1,0,0,0,0,0.35,0.25,0}}},
{"Paint:7A3E1C",-6.995,9.202,-3.094,37.579,19.738,35.236},
{"Metal:FFB52E",-3.59,12.103,-3.817,43.118,18.959,35.689},
{"Paint:B0713A",-0.963,24.836,-0.651,41.712,44.365,35.058},
{"Paint:231C52",4.127,15.868,-1.531,39.089,21.757,24.189},
{"Neon:FFD04A",-8.22,19.194,-6.041,33.883,11.354,30.981},
{"Paint:FFF3DC",-2.767,28.023,-0.976,24.551,24.63,23.825},
{"Paint:E2355A",-0.235,45.015,-2.851,9.022,4.202,2.644,{{"swing",-0.053,0.998,-0.026,-4.636,45.011,-2.136,0.22,0.5,0}}},
{"Paint:9A8FB0",18.36,12.295,-5.961,22.144,24.591,18.853},
{"Neon:5FE8FF",17.694,16.106,2.65,8.095,2.248,2.004},
{"Paint:F3E6CB",18.044,9.181,0.835,7.382,4.357,2.229},
{"Paint:2F9A57",19.34,24.8,-4.665,12.868,16.934,14.342},
}
M.era_castle = {
{"Paint:6CC644",0.012,1.5,-0.572,59.394,3,33.299},
{"Paint:8F83B8",0.566,14.4,-0.223,46.381,26.8,34.045},
{"Paint:7CCB3F",0.516,8.55,-3.929,36.322,0.7,19.994},
{"Paint:C6BBDD",0.956,18.3,1.175,43.02,31.4,31.95},
{"Paint:FFF3DC",7.738,27.261,2.972,24.426,19.522,10.244},
{"Metal:FFB52E",3.246,25.545,-4.051,47.501,42.51,22.749},
{"Paint:231C52",9.689,29.87,2.46,21.779,19.601,8.12},
{"Paint:2B4FD6",-8.112,35.6,-7.832,24.52,16.8,13.408},
{"Neon:FFD04A",1.592,25.514,-2.441,39.636,29.049,17.515},
{"Paint:7A3E1C",-0.735,9.15,3.001,53.467,13.5,18.799},
{"Paint:E03A3A",7.433,20.879,-0.699,46.867,40.485,27.088},
{"Paint:E03A3A",1.3,45.6,-8,4.6,2.4,0.2,{{"swing",0,1,0,-1,45.6,-8,0.3,0.4,0}}},
{"Paint:FF9A3D",17.019,33.84,-8.933,27.681,12.249,4.988},
{"Paint:2F9A57",-0.686,7.293,2.907,56.747,7.462,21.619},
}
M.era_pharaoh = {
{"Paint:F6C667",0.516,1.9,-0.233,57.843,5.2,34.312},
{"Paint:E8932F",-1.118,15.64,-1.881,56.693,26.88,37.29},
{"Paint:FFD582",-1.173,14.518,-1.367,54.792,24.236,35.946},
{"Metal:FFB52E",-3.011,13.509,-0.437,48.144,21.718,22.501},
{"Metal:FFB52E",-5,35.4,-5,7.431,7,7.431,{{"bob",0,1,0,-5,32.8,-5,0.8,0.18,0}}},
{"Neon:FFD04A",-14.584,19.217,0.669,23.559,28.366,15.728},
{"Metal:FFB52E",-5,35.5,-8.5,17.8,17.8,0.975,{{"spin",0,0,1,-5,35.5,-8.5,0.02,0,0}}},
{"Neon:FFD04A",-5,35.5,-8.5,24.8,24.8,1.5,{{"spin",0,0,1,-5,35.5,-8.5,0.02,0,0}}},
{"Paint:231C52",6.093,11.483,8.434,21.399,18.167,1.668},
{"Paint:1F3FB8",-3.24,12.595,5.603,48.77,19.99,9.74},
{"Gem:FF3158",-2.198,12.4,8.945,1.854,1.9,1.854},
{"Paint:FFF3DC",14.788,19.62,8.265,3.527,0.773,1.414},
{"Paint:B0713A",3.106,5.76,3.253,49.974,7.7,19.287},
{"Paint:2F9A57",2.718,8.274,2.131,55.617,6.286,26.037},
}
M.era_ice = {
{"Gem:3E8BFF",-0.303,15.677,0.313,60.143,31.354,34.697},
{"Paint:F4FAFF",0.487,21.42,-0.932,57.906,40.184,34.708},
{"Gem:86DEFF",-1.234,20.949,-3.247,53.673,38.904,25.693},
{"Metal:FFB52E",-13.531,15.245,0.653,13.668,17.986,4.136},
{"Paint:FFF3DC",6.477,10.936,10.176,51.329,15.672,21.216},
{"Paint:8E4E2B",4.526,12.171,6.486,46.596,18.142,19.87},
{"Paint:5C2E1B",13.261,14.862,6.257,22.007,16.288,16.846},
{"Glass:9BE4FF",6.721,13.965,1.847,18.419,21.73,18.202},
{"Neon:46F2A0",-5.007,26.988,-14.084,48.054,12.981,3.893,{{"bob",1,0,0,0,0,0,1.6,0.1,0}}},
{"Neon:5FE8FF",6.356,31.694,-15.507,45.07,13.226,3.843,{{"bob",1,0,0,0,0,0,1.6,0.1,2.4}}},
{"Neon:A66BFF",-0.814,38.692,-16.938,50.015,12.528,3.847,{{"bob",1,0,0,0,0,0,1.6,0.1,4.4}}},
}
M.era_dino = {
{"Paint:4FA83A",0.59,1.5,0.025,57.633,3,33.941},
{"Paint:1E7FE0",13.3,12.45,4.412,20.909,21.094,20.203},
{"Paint:9A8FB0",19.561,12,-8.466,25.122,21,19.823},
{"Paint:2F9A57",1.407,13.153,-1.078,61.305,21.695,36.006},
{"Paint:F4FAFF",18.626,12.437,1.254,7.051,21.135,11.198},
{"Paint:19B5A0",-9.49,21.596,0.574,37.427,38.791,23.749},
{"Paint:FFE9A8",-9.848,19.873,2.236,36.677,35.87,22.991},
{"Paint:FF8A3D",-9.787,20.699,4.666,30.884,34.056,18.865},
{"Paint:0B7C86",-4.409,22.13,5.2,27.178,31.61,14.47},
{"Paint:FFF3DC",-8.103,22.07,9.4,18.828,36.888,5.535},
{"Paint:231C52",2.334,22.74,11.209,13.467,34.665,6.937},
{"Paint:B0713A",0.705,9.207,2.338,50.682,14.758,25.747},
{"Paint:F3E6CB",2.823,4.881,14.054,17.756,5.765,11.813},
{"Paint:7CCB3F",-11.087,4.1,4.332,27.487,3.631,24.726},
{"Paint:E2355A",15.71,33.005,0.893,3.445,3.354,9.489,{{"spin",0,1,0,3,32,-1,-0.05,0,0}}},
{"Paint:E2355A",20.798,31.953,-0.335,9.097,1.381,4.454,{{"spin",0,1,0,3,32,-1,-0.05,0,0},{"flap",-0.296,0,0.955,16.785,32.48,-0.819,0.3,0.7,0}}},
{"Paint:E2355A",11.888,33.139,-2.212,8.902,1.381,5.22,{{"spin",0,1,0,3,32,-1,-0.05,0,0},{"flap",-0.296,0,0.955,15.741,32.612,-1.142,-0.3,0.7,0}}},
}
M.era_lava = {
{"Paint:3A2C44",-0.064,16.042,-1.972,60.587,32.084,39.312},
{"Neon:FF6A1A",-1.095,13.606,3.656,57.422,30.994,23.081},
{"Paint:5B4260",-0.115,8.393,2.273,57.434,13.587,26.265},
{"Neon:FFC53D",-3,14.34,2.327,9.454,27.73,22.334},
{"Neon:FF6A1A",-0.844,33.055,-6.063,19.705,15.054,8.913,{{"bob",0,1,0,-3,28,-5,0.9,0.7,0}}},
{"Neon:FFC53D",-1.066,33.032,-7.011,22.72,14.813,9.527,{{"bob",0,1,0,-3,28,-5,0.9,0.7,0}}},
{"Paint:6A5470",-3.35,36.878,-9,38.1,13.109,7.695,{{"bob",1,0,0,-3,0,-9,1,0.12,0}}},
{"Metal:C4622D",0.491,6.232,9.404,34.625,14.424,6.699},
{"Metal:FFB52E",0.718,6.116,10.063,30.63,11.686,4.936},
{"Paint:5B4260",1.435,20.96,1.098,51.154,8.08,7.391,{{"bob",0,1,0,0,0,0,0.8,0.2,0}}},
{"Neon:FF6A1A",1.534,23.325,0.963,49.419,3.85,5.892,{{"bob",0,1,0,0,0,0,0.8,0.2,0}}},
{"Paint:5B4260",1.956,21.435,1.45,34.647,12.13,13.459,{{"bob",0,1,0,0,0,0,0.8,0.2,3.142}}},
{"Neon:FF6A1A",1.877,23.375,1.609,33.347,8.75,12.055,{{"bob",0,1,0,0,0,0,0.8,0.2,3.142}}},
}
M.era_space = {
{"Paint:4B3B9E",0.358,10.3,1.02,46.988,20.6,30.786},
{"Paint:6E5AD0",3.431,24.454,1.123,43.062,33.04,15.165},
{"Paint:F6EFE6",-0.602,15.93,3.268,16.678,15.061,16.536},
{"Metal:FFB52E",0.251,16.76,4.155,15.502,13.921,15.309},
{"Neon:FFD04A",0.153,16.545,4.038,14.707,13.29,14.475},
{"Paint:1F3FB8",-0.995,18.2,2.991,11.59,5.8,11.576},
{"Neon:FF6AD0",0.028,25.58,-6.219,39.794,17.679,16.338,{{"spin",0.218,0.568,0.794,0,25.5,-6,0.035,0,0}}},
{"Neon:A66BFF",0.025,25.574,-5.895,34.09,32.702,16.125,{{"spin",0.218,0.568,0.794,0,25.5,-6,0.035,0,0}}},
{"Neon:5FE8FF",0.029,25.364,-6.15,39.135,18.711,17.411,{{"spin",0.218,0.568,0.794,0,25.5,-6,0.035,0,0}}},
{"Neon:FFFFFF",0.078,27.111,-6.358,41.057,32.502,21.309,{{"spin",0.218,0.568,0.794,0,25.5,-6,0.035,0,0}}},
{"Neon:FFFFFF",0,25.5,-6,20.958,24.2,8.314},
{"Metal:FFB52E",0,25.5,-6,31.322,34.689,17.958,{{"spin",0.479,-0.174,0.86,0,25.5,-6,0.03,0,0}}},
{"Metal:FFB52E",0,25.5,-6,29.272,15.377,30.102,{{"spin",-0.389,-0.874,0.29,0,25.5,-6,-0.045,0,0}}},
{"Paint:FF8A3D",-23,26.159,2.083,8.668,27.39,10.822},
{"Paint:FFE9A8",-1.951,25.957,1,58.548,27.464,16.575},
{"Paint:2CC8BE",22.5,26.659,-0.584,9.347,28.443,16.25},
}
M.gate_ring = {
{"Gem:2FB4FF",14.318,9.104,0.423,9.931,9.254,3.205,{{"still",0.866,0.5,0,15.588,9,0,0,0,0}}},
{"Metal:FFB52E",9.104,15.271,0.485,9.254,8.024,3.33,{{"still",0.5,0.866,0,9,15.588,0,0,0,0}}},
{"Metal:C4622D",0,11.653,0,8.997,16.993,2.36,{{"still",0,1,0,0,18,0,0,0,0}}},
{"Gem:2FB4FF",-9.104,14.318,0.423,9.254,9.931,3.205,{{"still",-0.5,0.866,0,-9,15.588,0,0,0,0}}},
{"Metal:FFB52E",-15.271,9.104,0.485,8.024,9.254,3.33,{{"still",-0.866,0.5,0,-15.588,9,0,0,0,0}}},
{"Metal:C4622D",-11.653,0,0,16.993,8.997,2.36,{{"still",-1,0,0,-18,0,0,0,0,0}}},
{"Gem:2FB4FF",-14.318,-9.104,0.423,9.931,9.254,3.205,{{"still",-0.866,-0.5,0,-15.588,-9,0,0,0,0}}},
{"Metal:FFB52E",-9.104,-15.271,0.485,9.254,8.024,3.33,{{"still",-0.5,-0.866,0,-9,-15.588,0,0,0,0}}},
{"Metal:C4622D",0,-11.653,0,8.997,16.993,2.36,{{"still",0,-1,0,0,-18,0,0,0,0}}},
{"Gem:2FB4FF",9.104,-14.318,0.423,9.254,9.931,3.205,{{"still",0.5,-0.866,0,9,-15.588,0,0,0,0}}},
{"Metal:FFB52E",15.271,-9.104,0.485,8.024,9.254,3.33,{{"still",0.866,-0.5,0,15.588,-9,0,0,0,0}}},
{"Metal:C4622D",11.653,0,0,16.993,8.997,2.36,{{"still",1,0,0,18,0,0,0,0,0}}},
{"Metal:FFB52E",0,0,0,9.6,9.492,1.84,{{"still",1,0,0,0,0,0,0,0,0}}},
}
M.icon_book = {
{"Paint:8C39FF",0.036,0.113,0.006,1.476,1.755,1.212},
{"Metal:FFB52E",0.04,0.081,0.04,1.52,1.695,1.279},
{"Paint:FFFAE6",0.103,0.082,0.113,1.299,1.575,1.105},
{"Paint:231C52",-0.116,0.143,0.013,1.164,1.686,1.227},
{"Paint:FF2657",0.268,-0.757,0.023,0.287,0.486,0.227},
{"Gem:22DCFF",0.007,0.053,0.358,0.167,1.485,0.293},
}
M.icon_trade = {
{"Paint:BF1148",0.13,-0.443,-0.194,1.619,0.871,0.751},
{"Paint:FFDC36",0.103,-0.445,-0.042,1.614,0.87,0.743},
{"Paint:FFFAE6",-0.067,-0.017,0.193,1.498,1.036,0.246},
{"Paint:00A96A",-0.106,0.444,0.045,1.621,0.871,0.751},
{"Paint:48F554",-0.133,0.441,0.198,1.614,0.871,0.744},
}
M.icon_codes = {
{"Paint:BF1148",0.009,0,-0.036,1.962,1.48,0.808},
{"Paint:FFDC36",-0.027,-0.013,0.067,1.925,1.452,0.747},
{"Paint:8C39FF",-0.253,-0.066,0.086,0.987,0.984,0.371},
{"Metal:FFB52E",-0.282,-0.038,0.154,0.772,0.756,0.329},
{"Paint:FFFAE6",-0.301,-0.055,0.211,0.559,0.545,0.252},
}
M.icon_missions = {
{"Metal:FFB52E",-0.01,0,0.005,1.711,1.94,1.47},
{"Paint:FFFAE6",-0.01,0,-0.165,1.521,1.867,1.009},
{"Paint:FF2657",-0.01,0,-0.165,1.8,1.764,0.918},
{"Paint:231C52",0.017,-0.005,0.147,1.287,1.199,1.072},
{"Gem:22DCFF",0.576,0.176,0.601,0.668,0.533,0.379},
}
M.icon_top = {
{"Paint:8C39FF",-0.001,-0.093,0.017,0.954,1.674,1.424},
{"Paint:231C52",-0.001,-0.789,-0.152,0.969,0.248,1.117},
{"Metal:FFB52E",0,0.034,0.081,1.74,1.772,1.333},
{"Paint:FFDC36",-0.001,0.607,0.064,1.057,0.279,1.219},
{"Paint:FFFAE6",-0.001,0.337,0.055,0.51,0.748,1.451},
{"Gem:22DCFF",-0.018,-0.773,0.445,0.111,0.225,0.093},
}
M.icon_rebirth = {
{"Paint:231C52",0.012,0.002,-0.052,1.796,1.936,0.857},
{"Paint:8C39FF",-0.025,-0.011,0.078,1.77,1.919,0.803},
{"Paint:FFFAE6",-0.056,-0.021,0.184,1.416,1.63,0.566},
{"Gem:22DCFF",-0.006,-0.004,0.01,0.509,0.771,0.625},
{"Metal:FFB52E",-0.006,-0.004,0.01,0.745,0.992,0.888},
{"Paint:FFDC36",-0.069,-0.045,0.194,0.375,0.522,0.294},
}
M.icon_golden = {
{"Paint:FF7816",0.03,0.001,-0.003,1.679,1.678,0.714},
{"Paint:FFDC36",0.12,0.11,0.01,1.3,1.343,0.82},
{"Paint:FFFAE6",-0.079,0.219,0.264,0.286,0.321,0.138},
{"Paint:FF2657",-0.265,-0.276,-0.09,1.35,1.409,0.56},
{"Neon:FFFFFF",0.036,0.025,0.07,1.441,1.464,0.507},
}
M.icon_reach = {
{"Paint:231C52",0.011,0.033,0.008,1.738,1.594,1.105},
{"Gem:22DCFF",-0.014,-0.025,0.14,1.139,1.065,0.718},
{"Paint:2755F6",0.147,0.127,0.004,1.233,1.183,0.924},
{"Metal:FFB52E",-0.036,-0.012,0.025,1.788,1.656,1.15},
{"Neon:FFFFFF",0.573,0.471,-0.113,0.556,0.631,0.738},
{"Paint:FFFAE6",0.399,0.136,0.343,0.383,0.384,0.224},
}
M.icon_luck = {
{"Paint:00A96A",0.003,-0.045,-0.07,1.653,1.85,0.72},
{"Paint:48F554",-0.026,0.106,0.063,1.609,1.491,0.657},
{"Paint:FFFAE6",-0.057,0.098,0.153,1.208,1.16,0.494},
{"Metal:FFB52E",-0.06,0.098,0.161,0.424,0.378,0.241},
{"Paint:FFDC36",-0.092,0.102,0.242,0.363,0.328,0.183},
}
M.icon_cash = {
{"Paint:FFDC36",-0.03,-0.072,0.044,1.672,0.995,1.412},
{"Paint:FF7816",-0.03,-0.069,0.004,1.68,1.002,1.348},
{"Metal:FFB52E",0.156,-0.078,0.582,0.854,0.855,0.132},
{"Paint:FFFAE6",-0.153,0.175,0.446,1.309,0.79,0.515},
}
M.icon_auto = {
{"Paint:231C52",0.016,0.003,-0.053,1.807,1.914,0.973},
{"Paint:2755F6",-0.073,-0.513,0.045,1.693,0.895,0.845},
{"Paint:FFFAE6",-0.071,-0.025,0.19,1.319,1.496,0.623},
{"Gem:22DCFF",0.01,0.488,0.117,1.693,0.895,0.845},
{"Paint:FF7816",0.037,0.005,0.013,0.778,0.773,0.645},
{"Paint:FFDC36",-0.026,-0.015,0.188,0.677,0.714,0.411},
}
M.icon_gift = {
{"Paint:FF2657",0,-0.225,-0.011,1.82,1.47,1.879},
{"Paint:FFDC36",0.009,-0.054,-0.022,1.444,1.788,1.598},
{"Paint:BF1148",0,-0.001,0.009,1.751,0.585,1.654},
{"Metal:FFB52E",-0.287,0.291,0.489,1.103,0.701,0.921},
{"Gem:22DCFF",0.08,0.435,0.397,0.213,0.343,0.153},
{"Paint:FFFAE6",0,-0.369,-0.112,1.457,0.625,1.523},
}
M.icon_friends = {
{"Paint:FFDC36",-0.005,0.006,-0.061,1.79,1.007,1.658},
{"Paint:231C52",0.111,0.05,0.439,1.344,0.546,0.787},
{"Paint:FFFAE6",0.018,-0.094,0.523,1.093,0.785,0.775},
{"Paint:FF2657",0.081,0.276,0.41,1.483,0.969,0.827},
{"Paint:2755F6",-0.392,-0.282,-0.174,0.788,0.301,1.014},
{"Paint:8C39FF",0.289,-0.511,0.368,0.828,0.377,1.067},
}
M.icon_museum = {
{"Paint:2755F6",0,-0.047,-0.064,1.913,1.886,1.611},
{"Paint:FFFAE6",0,0.034,-0.005,1.98,1.812,1.589},
{"Paint:8C39FF",0.054,-0.205,-0.162,1.339,0.973,1.011},
{"Paint:231C52",-0.117,0,0.274,0.613,1.354,0.768},
{"Metal:FFB52E",0,-0.035,0.039,1.843,1.388,1.438},
}
M.sun_core = {
{"Neon:FFD45A",0,0,0.046,25.2,25.2,0.591},
{"Neon:FFE68C",0,0,0.15,22.8,22.8,0.5},
{"Neon:FFF4C4",0,0,0.3,18.8,18.8,0.5},
}
M.sun_flames = {
{"Neon:FFA22E",0.307,0.172,0,32.77,32.014,0.12},
}
M.sun_rays = {
{"Neon:FF6A1E",-1.184,-0.69,0,40.328,42.861,0.12},
}
M.moon = {
{"Paint:0B0718",0,0,0,25.171,25.2,3.021},
{"Paint:171030",0.685,0.45,1.185,19.389,18.445,0.738},
{"Paint:100A22",0.686,0.421,1.185,18.99,18.002,0.708},
}
M.corona_a = {
{"Neon:FFF6E4",-0.216,-0.219,0,33.077,32.398,0.12},
{"Neon:FFFFFF",0,0,0.1,25.6,25.6,0.346},
}
M.corona_b = {
{"Neon:FFD9A0",1.703,-0.036,0,46.521,34.57,0.12},
}
M.corona_c = {
{"Neon:B07CFF",-0.939,0.952,0,65.892,42.189,0.12},
}
M.flare = {
{"Neon:FFFFFF",0,0,-0.248,18,18,1.705},
}
M.trilith = {
{"Paint:8D8798",0.064,5.98,-0.013,10.592,12.219,2.896},
{"Paint:6A6478",0,0.2,0.857,9.243,1.346,1.299},
}
M.glyphs = {
{"Era:FFFFFF",-0.015,7.135,1.198,6.45,9.77,0.327},
}
M.halo_ring = {
{"Era:FFFFFF",0,0,0,14.8,0.228,14.8},
}
M.tile = {
{"Era:FFFFFF",0,1.444,0,10,8.661,0.12},
}
M.crane = {
{"Era:FFFFFF",0,0.5,0.2,1,2.5,4.9},
}
M.crane_wing = {
{"Era:FFFFFF",1.8,0.175,0,3.6,0.25,1.7},
}
M.fold_peak = {
{"Era:FFFFFF",0,4.5,0,14,9,14},
}
M.fold_snow = {
{"Paint:DDE4F6",0,7.173,0,6.716,4.255,6.716},
}
M.fan = {
{"Era:FFFFFF",3.8,2.687,0.175,7.6,5.374,0.55},
{"Paint:F1D9BE",7.487,3.394,0.175,4.226,6.788,0.55},
{"Metal:FFB52E",8.794,3.818,0.175,4.012,7.637,0.55},
}
M.leaf_fold = {
{"Era:FFFFFF",0,4,0.35,5,8,0.7},
{"Paint:F6B3C2",0,4.03,0.28,5.04,8.06,0.7},
}
M.bill = {
{"Era:FFFFFF",0,0,0.125,1,1.8,0.25},
}
M.phoenix = {
{"Paint:D2320A",0,1.356,0.131,3.277,7.42,3.278},
{"Neon:FF8A1E",0.077,2.946,0.564,2.7,8.363,2.364},
{"Neon:FFD04A",-0.176,2.671,0.537,2.504,8.913,2.211},
{"Metal:FFB52E",0,0.937,1.37,1.556,8.19,2.13},
{"Neon:FFFFFF",0,4.86,1.42,1.39,0.4,0.371},
{"Paint:2A0612",0,4.87,1.57,1.32,0.22,0.22},
{"Neon:FFF0B0",-0.022,6.416,-0.099,0.502,2.681,1.526},
}
M.phoenix_tail = {
{"Neon:E8360C",0.058,-4.2,0,1.304,8.4,0.1},
{"Neon:FF8A1E",0,-4.57,0.1,1.576,9.14,0.461},
{"Neon:FFD04A",0,-4.375,0.24,1,8.75,0.3},
{"Neon:5FE8FF",0,-8.1,0.38,0.468,0.624,0.134},
}
M.wing_in_r = {
{"Neon:E8360C",2.322,-2.797,-0.511,5.11,5.639,0.724},
{"Neon:FF7A14",2.299,-2.237,-0.432,4.796,4.514,0.806},
{"Neon:FFB02A",2.277,-1.54,-0.348,4.745,3.115,0.917},
{"Neon:FFE27A",2.258,-0.837,0.076,4.552,1.709,0.349},
{"Paint:C62A08",2.192,0.052,0.221,4.468,0.919,0.798},
}
M.wing_in_l = {
{"Neon:E8360C",-2.322,-2.797,-0.511,5.11,5.639,0.724},
{"Neon:FF7A14",-2.299,-2.237,-0.432,4.796,4.514,0.806},
{"Neon:FFB02A",-2.277,-1.54,-0.348,4.745,3.115,0.917},
{"Neon:FFE27A",-2.258,-0.837,0.076,4.552,1.709,0.349},
{"Paint:C62A08",-2.192,0.052,0.221,4.468,0.919,0.798},
}
M.wing_mid_r = {
{"Neon:E8360C",3.429,-2.871,-0.516,6.455,5.961,0.739},
{"Neon:FF7A14",3.181,-2.295,-0.436,5.852,4.775,0.817},
{"Neon:FFB02A",2.86,-1.571,-0.349,5.454,3.3,0.923},
{"Neon:FFE27A",2.541,-0.843,0.075,4.843,1.831,0.354},
{"Paint:C62A08",2.192,0.052,0.221,4.468,0.919,0.798},
}
M.wing_mid_l = {
{"Neon:E8360C",-3.429,-2.871,-0.516,6.455,5.961,0.739},
{"Neon:FF7A14",-3.181,-2.295,-0.436,5.852,4.775,0.817},
{"Neon:FFB02A",-2.86,-1.571,-0.349,5.454,3.3,0.923},
{"Neon:FFE27A",-2.541,-0.843,0.075,4.843,1.831,0.354},
{"Paint:C62A08",-2.192,0.052,0.221,4.468,0.919,0.798},
}
M.wing_out_r = {
{"Neon:E8360C",5.168,-2.015,-0.452,10.163,6.816,0.682},
{"Neon:FF7A14",4.471,-1.601,-0.389,8.703,5.476,0.744},
{"Neon:FFB02A",3.59,-1.052,-0.301,6.971,3.924,0.839},
{"Neon:FFE27A",2.706,-0.479,0.122,5.177,2.334,0.273},
{"Paint:C62A08",1.69,0.053,0.221,3.487,0.917,0.798},
}
M.wing_out_l = {
{"Neon:E8360C",-5.168,-2.015,-0.452,10.163,6.816,0.682},
{"Neon:FF7A14",-4.471,-1.601,-0.389,8.703,5.476,0.744},
{"Neon:FFB02A",-3.59,-1.052,-0.301,6.971,3.924,0.839},
{"Neon:FFE27A",-2.706,-0.479,0.122,5.177,2.334,0.273},
{"Paint:C62A08",-1.69,0.053,0.221,3.487,0.917,0.798},
}
M.feather = {
{"Era:FFFFFF",-0.035,1.1,0,0.773,2.2,0.05},
{"Neon:FFD04A",-0.015,0.75,0,0.329,1.5,0.1},
}
M.blaze = {
{"Era:FFFFFF",0.011,1.446,0,2.013,3.125,1.225},
{"Neon:FFD04A",0.045,0.928,0.5,0.818,1.96,0.728},
}
M.ash = {
{"Paint:3B343E",0,0.67,0.062,8.537,1.66,8.475},
{"Paint:57505C",0.602,0.656,0.154,6.946,1.631,7.043},
}
M.embers = {
{"Era:FFFFFF",-0.147,1.001,-0.056,6.602,1.247,6.899},
}
M.chalet = {
{"Paint:E9CF9E",0,9.41,0,13.3,20.12,1.1},
{"Paint:5A2C14",0,10.039,-1.4,16.081,21.278,7.4},
{"Neon:FFC24A",0,8.65,-3.325,12,17.9,3.75},
{"Paint:7A3E1C",0,0.1,-2.6,12,0.4,5},
{"Metal:FFB52E",0,10.566,1.435,16.534,20.692,2.13},
{"Paint:C63E50",0,16.491,-0.674,16.568,8.011,8.149},
{"Paint:A92B42",0,16.491,-0.674,16.568,8.011,8.149},
{"Paint:2F9A57",0,16.661,1.915,15.215,12.51,2.222},
{"Paint:7CCB3F",0,16.493,2.114,14.245,11.254,1.991},
{"Gem:FF3158",0,15.88,2.243,12.502,7.48,2.554},
{"Paint:E2355A",0,4.995,0.85,11.584,1.224,0.449},
{"Paint:231C52",0,11.4,0.85,5.9,5.9,0.3},
{"Neon:FFD04A",0,11.4,1.05,5.7,5.7,0.12},
}
M.door_l = {
{"Paint:B0713A",1.925,3.976,0,3.95,8.051,0.5},
{"Paint:7A3E1C",1.95,2.3,0.26,2.07,4.4,0.1},
{"Metal:FFB52E",1.895,2.35,0.319,3.59,3.7,0.315},
{"Paint:E2355A",2.5,5.495,0.26,1.284,1.224,0.349},
}
M.door_r = {
{"Paint:B0713A",-1.925,3.976,0,3.95,8.051,0.5},
{"Paint:7A3E1C",-1.95,2.3,0.26,2.07,4.4,0.1},
{"Metal:FFB52E",-1.895,2.35,0.319,3.59,3.7,0.315},
{"Paint:E2355A",-2.5,5.495,0.26,1.284,1.224,0.349},
}
M.bird = {
{"Paint:1F9BE8",0,0.466,-0.575,2.3,3.288,4.345},
{"Paint:FFE07A",0,-0.22,0.42,1.785,1.866,2.049},
{"Neon:FFFFFF",0,1.45,1.42,1.48,0.6,0.6},
{"Paint:231C52",0,1.46,1.66,1.271,0.34,0.315},
{"Paint:FF7FA0",0,1.08,1.34,1.76,0.32,0.2},
{"Paint:E2355A",-0.021,1.175,-1.038,0.932,3.84,3.629},
{"Gem:FF9A1E",0,1.243,1.933,0.773,0.392,1.056},
{"Metal:FFB52E",0,0.72,0.52,1.5,0.799,1.351},
}
M.bird_jaw = {
{"Paint:E2355A",0,0,0.372,0.653,0.22,0.809},
}
M.bird_wing = {
{"Paint:1677C4",1.05,0.037,0,2.1,0.821,0.12},
{"Paint:35B4F5",0.887,-0.243,-0.06,1.855,0.905,0.12},
{"Paint:FFE07A",0.581,-0.385,-0.12,1.315,0.995,0.12},
}
M.spring = {
{"Metal:DCE4F2",0,0,4.007,1.316,1.317,8.189},
}
M.bell = {
{"Metal:FFB52E",0,-1.426,0,4.169,4.248,4.2},
{"Metal:EE9670",0,-2.977,0,3.56,2.745,3.534},
}
M.cog = {
{"Era:FFFFFF",0,0,0,7.97,7.97,0.8},
{"Metal:FFB52E",0,0,0.134,3.1,3.1,1.368},
}
M.cart = {
{"Paint:E2355A",0,0.12,0,10.4,0.28,10.4},
{"Metal:FFB52E",0,0.14,0,10.6,0.39,10.6},
{"Neon:FFD04A",0,0.14,0,11.2,0.6,10.93},
{"Gem:FF3158",0,0.14,0,10.347,0.6,10.24},
}
M.cart_wheel = {
{"Metal:FFB52E",0,0,0,2.4,2.4,0.39},
{"Metal:EE9670",0,0,0,0.663,0.68,0.631},
{"Paint:B0713A",0,0,0,2,1.802,0.14},
}
M.rails = {
{"Metal:DCE4F2",0,0,0,7.1,0.26,13},
{"Paint:B0713A",0,-0.16,0.015,8.4,0.16,12.53},
}
M.cloche = {
{"Metal:FFB52E",0,3.7,0,10.3,7.4,10.3},
{"Metal:EE9670",0,1.914,0,10.38,3.597,10.38},
{"Gem:FF3158",0,5.53,0,9.489,7.54,9.489},
{"Neon:FFD04A",0,2.06,0,9.82,1.148,9.82},
}
M.pinecone = {
{"Metal:D8963A",0,-1.439,0,2.265,2.939,2.265},
{"Paint:7A3E1C",0,-1.939,0,2.124,2.939,2.124},
{"Metal:FFB52E",0,4.81,0,0.52,9.34,0.52},
}
M.great_wave = {
{"Paint:1660C8",-2.657,8.481,-1.22,54.687,16.962,24.712},
{"Paint:2A8CE6",0.01,8.473,-1.259,57.353,16.946,24.609},
{"Paint:58C0F4",0.01,8.282,-1.309,54.687,16.563,23.897},
{"Paint:1F74D6",2.677,8.479,-1.218,54.687,16.959,24.711},
{"Paint:CFE6F2",0.22,13.313,3.629,60.52,7.364,11.446},
{"Paint:DCEEF6",0.162,12.88,6.775,59.755,7.468,7.364},
}
M.waterline = {
{"Glass:2FB6E8",0,0,0,120,0.3,120},
}
M.shaft = {
{"Era:FFFFFF",0,15,0,6.8,30,0.1},
}
M.swirl = {
{"Gem:1E86E0",0,7.508,0,19.297,15.313,19.297},
{"Gem:43C6F2",0,7.502,0,18,15.239,18},
{"Neon:FFFFFF",0,7.701,0,18.83,15.495,18.83},
}
M.foam_ring = {
{"Paint:CFE6F2",0.02,0.312,-0.089,22.796,1.749,23.148},
}
M.shell_half = {
{"Era:FFFFFF",0,1.421,5.163,17.198,3.282,12.29},
{"Paint:F2C9C0",0,1.201,5.654,17.198,3.282,11.308},
{"Metal:FFB52E",0,0.03,5.199,17.536,1.86,12.599},
{"Paint:FFC2BE",0,1.677,5.803,17.165,2.995,10.896},
}
M.fish = {
{"Era:FFFFFF",0,0.057,-0.007,0.922,1.594,2.74},
{"Paint:E8EEF4",0,0.04,0.125,0.974,1.714,1.043},
{"Neon:FFD04A",0,0.064,-0.123,0.14,2.778,1.396},
{"Neon:FFFFFF",-0.005,0.2,0.95,0.93,0.34,0.335},
{"Paint:231C52",0,0.2,1,0.98,0.2,0.2},
}
M.fish_tail = {
{"Neon:FFD04A",0,0,-0.472,0.16,1.769,1.004},
}
M.whale = {
{"Paint:2C5FB8",0,-0.011,-0.177,10.915,5.716,11.71},
{"Paint:CFE6FF",0,-1.147,1.557,4.293,4.197,8.066},
{"Paint:231C52",0,0.1,4,4.469,0.44,0.408},
{"Paint:8FB8E8",0,-2.303,2.958,2.195,1.001,3.92},
}
M.whale_tail = {
{"Paint:2C5FB8",0,0,-1.928,5.898,1.045,4.515},
}
M.coral = {
{"Era:FFFFFF",-0.053,1.988,-0.046,4.102,4.08,2.286},
}
M.ruin = {
{"Paint:CDB98E",0,6.15,0,4,12.3,4},
{"Metal:FFB52E",0,6.114,0,4.136,10.773,4.2},
{"Paint:22B58A",-0.005,2.97,0.189,3.73,4.644,3.696},
{"Paint:2F9A57",-0.18,2.9,-0.139,3.579,3.644,3.596},
}
M.visitor_grandpa = {
{"Paint:FFBC88",0,3.805,0.161,2.738,2.25,2.721,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:F4FAFF",0,3.455,0.052,2.656,3.469,2.926,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:2A62E8",0.03,3.419,0.037,2.236,3.738,2.578,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:231C52",0.009,3.323,-0.068,3.023,5.206,3.154,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:E2355A",0.213,3.304,0,2.517,4.608,2.18,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Metal:FFB52E",0.012,3.119,-0.071,3.08,4.717,3.214,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:E2355A",1.084,2.105,0.17,1.082,1.38,0.981,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.825,2.58,0,0.5,1.6,3.142}}},
{"Paint:F4FAFF",1.268,1.299,0.359,0.672,0.697,0.655,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.825,2.58,0,0.5,1.6,3.142}}},
{"Paint:E2355A",-1.084,2.105,0.17,1.082,1.38,0.981,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.825,2.58,0,0.5,1.6,0}}},
{"Paint:F4FAFF",-1.268,1.299,0.359,0.672,0.697,0.655,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.825,2.58,0,0.5,1.6,0}}},
{"Metal:FFB52E",-1.291,0.947,0.643,0.144,1.72,0.659,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.825,2.58,0,0.5,1.6,0}}},
{"Paint:231C52",0.47,0.745,0.186,0.94,1.49,1.352,{{"swing",1,0,0,0.47,1.35,0,0.5,1.6,0}}},
{"Paint:231C52",-0.47,0.745,0.186,0.94,1.49,1.352,{{"swing",1,0,0,-0.47,1.35,0,0.5,1.6,3.142}}},
}
M.visitor_pirate = {
{"Paint:231C52",0.037,3.758,0.099,3.744,4.647,2.639,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Metal:FFB52E",0.011,3.426,0.039,3.687,5.354,2.713,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Paint:FFBC88",0.037,3.752,0.082,2.505,2.219,2.342,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Paint:F4FAFF",0.178,3.734,0.094,1.208,3.759,2.717,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Paint:2A62E8",0.037,2.43,0.085,2.252,3.439,2.583,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Paint:E2355A",-0.295,3.428,0.082,3.228,4.885,2.577,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0}}},
{"Paint:E2355A",1.105,2.1,0.189,0.882,1.301,0.742,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0},{"swing",1,0,0,0.872,2.544,0.082,0.5,1.6,3.142}}},
{"Metal:FFB52E",1.346,1.326,0.365,0.727,0.976,0.689,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0},{"swing",1,0,0,0.872,2.544,0.082,0.5,1.6,3.142}}},
{"Paint:E2355A",-1.061,2.076,0.248,1.096,1.361,0.958,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0},{"swing",1,0,0,-0.798,2.544,0.082,0.5,1.6,0}}},
{"Paint:FFBC88",-1.247,1.281,0.433,0.681,0.687,0.639,{{"bob",0,1,0,0.037,0,0.082,0.06,3.2,0},{"swing",1,0,0,-0.798,2.544,0.082,0.5,1.6,0}}},
{"Paint:231C52",0.513,0.735,0.263,0.952,1.469,1.319,{{"swing",1,0,0,0.513,1.331,0.082,0.5,1.6,0}}},
{"Metal:FFB52E",-0.439,0.739,0.082,0.913,1.479,0.917,{{"swing",1,0,0,-0.439,1.331,0.082,0.5,1.6,3.142}}},
}
M.visitor_castle = {
{"Paint:FFBC88",0,3.828,-0.139,2.559,2.263,2.239,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Paint:F4FAFF",0,2.687,-0.309,3.313,3.25,2.961,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Paint:2A62E8",0,2.62,-0.307,3.178,3.227,2.81,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Paint:231C52",0,4.176,0.808,2.866,1.849,0.974,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Paint:E2355A",0,3.491,-0.29,2.637,5.533,2.695,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Metal:DCE4F2",0,3.745,-0.178,3.194,3.336,2.961,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Metal:FFB52E",0,3.496,-0.22,3.276,5.463,3.119,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0}}},
{"Paint:2A62E8",1.122,2.118,0.019,1.119,1.388,0.916,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0},{"swing",1,0,0,0.853,2.595,-0.139,0.5,1.6,3.142}}},
{"Metal:DCE4F2",1.312,1.307,0.196,0.695,0.701,0.611,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0},{"swing",1,0,0,0.853,2.595,-0.139,0.5,1.6,3.142}}},
{"Paint:2A62E8",-1.122,2.118,0.019,1.119,1.388,0.916,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0},{"swing",1,0,0,-0.853,2.595,-0.139,0.5,1.6,0}}},
{"Metal:DCE4F2",-1.312,1.307,0.196,0.695,0.701,0.611,{{"bob",0,1,0,0,0,-0.139,0.06,3.2,0},{"swing",1,0,0,-0.853,2.595,-0.139,0.5,1.6,0}}},
{"Metal:DCE4F2",0.486,0.749,0.034,0.972,1.499,1.261,{{"swing",1,0,0,0.486,1.358,-0.139,0.5,1.6,0}}},
{"Metal:DCE4F2",-0.486,0.749,0.034,0.972,1.499,1.261,{{"swing",1,0,0,-0.486,1.358,-0.139,0.5,1.6,3.142}}},
}
M.visitor_pharaoh = {
{"Paint:D98549",0,3.854,-0.032,2.335,2.279,2.279,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Paint:F4FAFF",0,2.677,0.059,2.196,3.329,2.486,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Paint:2A62E8",0,3.075,-0.099,3.253,4.667,3.177,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Paint:231C52",0,4.401,1.175,1.276,2.253,0.727,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Paint:E2355A",0,3.378,-0.032,2.652,2.614,2.784,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Metal:FFB52E",0,3.09,-0.101,3.188,5.1,3.276,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0}}},
{"Paint:D98549",1.023,2.132,0.129,1.021,1.398,0.932,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0},{"swing",1,0,0,0.778,2.614,-0.032,0.5,1.6,3.142}}},
{"Metal:FFB52E",1.197,1.316,0.309,0.634,0.706,0.622,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0},{"swing",1,0,0,0.778,2.614,-0.032,0.5,1.6,3.142}}},
{"Paint:D98549",-1.023,2.132,0.129,1.021,1.398,0.932,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0},{"swing",1,0,0,-0.778,2.614,-0.032,0.5,1.6,0}}},
{"Metal:FFB52E",-1.197,1.316,0.309,0.634,0.706,0.622,{{"bob",0,1,0,0,0,-0.032,0.06,3.2,0},{"swing",1,0,0,-0.778,2.614,-0.032,0.5,1.6,0}}},
{"Metal:FFB52E",0.443,0.755,0.145,0.887,1.509,1.284,{{"swing",1,0,0,0.443,1.368,-0.032,0.5,1.6,0}}},
{"Metal:FFB52E",-0.443,0.755,0.145,0.887,1.509,1.284,{{"swing",1,0,0,-0.443,1.368,-0.032,0.5,1.6,3.142}}},
}
M.visitor_ice = {
{"Paint:FFBC88",0,4.027,0.495,3.448,2.647,3.253,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Paint:F4FAFF",0,3.533,0.269,2.561,4.869,2.82,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Paint:2A62E8",0,2.857,0.147,2.101,2.778,2.392,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Paint:231C52",0,4.255,1.46,1.504,2.23,1.091,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Paint:BF552B",0,3.255,0.356,3.63,4.492,3.652,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Metal:FFB52E",0,2.051,0.882,2.048,1.277,1.008,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Neon:5FE8FF",0,2.26,1.315,0.35,0.632,0.241,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0}}},
{"Paint:BF552B",1.065,2.124,0.21,1.063,1.392,0.962,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0},{"swing",1,0,0,0.81,2.603,0.044,0.5,1.6,3.142}}},
{"Paint:2A62E8",1.246,1.311,0.396,0.66,0.703,0.641,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0},{"swing",1,0,0,0.81,2.603,0.044,0.5,1.6,3.142}}},
{"Paint:BF552B",-1.065,2.124,0.21,1.063,1.392,0.962,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0},{"swing",1,0,0,-0.81,2.603,0.044,0.5,1.6,0}}},
{"Paint:2A62E8",-1.246,1.311,0.396,0.66,0.703,0.641,{{"bob",0,1,0,0,0,0.044,0.06,3.2,0},{"swing",1,0,0,-0.81,2.603,0.044,0.5,1.6,0}}},
{"Paint:F4FAFF",0.462,0.752,0.226,0.923,1.503,1.325,{{"swing",1,0,0,0.462,1.362,0.044,0.5,1.6,0}}},
{"Paint:F4FAFF",-0.462,0.752,0.226,0.923,1.503,1.325,{{"swing",1,0,0,-0.462,1.362,0.044,0.5,1.6,3.142}}},
}
M.visitor_dino = {
{"Paint:44DD67",0,2.688,-0.531,2.606,4.602,4.556,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:F4FAFF",0,4.226,1.263,1.603,2.483,0.729,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:009E83",0,2.777,-0.428,2.676,3.353,4.359,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:231C52",0,4.231,0.936,2.032,2.616,1.526,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:FFD271",0.002,3.419,-0.015,3.078,4.781,3.284,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:E2355A",0.019,3.793,0.068,2.33,3.148,2.761,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Metal:FFB52E",0.019,3.893,-0.062,2.397,4.07,2.813,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0}}},
{"Paint:44DD67",1.087,1.937,0.348,0.807,1.299,0.762,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0},{"swing",1,0,0,0.77,2.423,-0.016,0.5,1.6,3.142}}},
{"Paint:F4FAFF",1.224,1.449,0.563,0.42,0.326,0.106,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0},{"swing",1,0,0,0.77,2.423,-0.016,0.5,1.6,3.142}}},
{"Paint:44DD67",-1.087,1.937,0.348,0.807,1.299,0.762,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0},{"swing",1,0,0,-0.77,2.423,-0.016,0.5,1.6,0}}},
{"Paint:F4FAFF",-1.224,1.449,0.563,0.42,0.326,0.106,{{"bob",0,1,0,0,0,-0.016,0.06,3.2,0},{"swing",1,0,0,-0.77,2.423,-0.016,0.5,1.6,0}}},
{"Paint:44DD67",0.495,0.754,0.169,0.99,1.508,1.346,{{"swing",1,0,0,0.495,1.366,-0.016,0.5,1.6,0}}},
{"Paint:44DD67",-0.495,0.754,0.169,0.99,1.508,1.346,{{"swing",1,0,0,-0.495,1.366,-0.016,0.5,1.6,3.142}}},
}
M.visitor_lava = {
{"Paint:5732A0",0,2.955,0.006,2.678,3.833,2.354,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Neon:FFD04A",0,3.399,0.187,2.219,4.552,2.323,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Neon:FF6A1A",0,3.024,0.043,2.853,3.975,2.472,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Paint:231C52",0,3.896,1.214,1.48,0.541,0.207,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Paint:9654FF",0,3.452,0.006,3.308,2.985,2.432,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Paint:9AFF36",0,5.167,0.006,1.126,0.631,0.247,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Paint:FF5287",0.415,5.459,0.006,1.109,1.043,0.239,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0}}},
{"Paint:5732A0",1.408,1.741,0.149,1.083,1.71,1.043,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0},{"swing",1,0,0,1.132,2.578,0.006,0.5,1.6,3.142}}},
{"Neon:FF6A1A",1.408,1.812,0.147,0.708,0.691,0.615,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0},{"swing",1,0,0,1.132,2.578,0.006,0.5,1.6,3.142}}},
{"Paint:5732A0",-1.408,1.741,0.149,1.083,1.71,1.043,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0},{"swing",1,0,0,-1.132,2.578,0.006,0.5,1.6,0}}},
{"Neon:FF6A1A",-1.408,1.812,0.147,0.708,0.691,0.615,{{"bob",0,1,0,0,0.06,0.006,0.06,3.2,0},{"swing",1,0,0,-1.132,2.578,0.006,0.5,1.6,0}}},
{"Paint:5732A0",0.497,0.85,0.101,1.179,1.6,1.066,{{"swing",1,0,0,0.497,1.378,0.006,0.5,1.6,0}}},
{"Paint:5732A0",-0.497,0.85,0.101,1.179,1.6,1.066,{{"swing",1,0,0,-0.497,1.378,0.006,0.5,1.6,3.142}}},
}
M.visitor_space = {
{"Paint:4CF5AB",0,4.098,0,2.616,2.809,2.289,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:F4FAFF",0.034,3.036,0.041,2.378,4.061,2.597,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:8444FF",0,2.707,-0.03,3.162,3.225,2.589,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:231C52",0,3.07,1.077,1.429,2.783,0.46,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Metal:FFB52E",0,2.882,-0.137,3.239,2.556,2.522,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Neon:5FE8FF",0,3.403,-0.037,3.401,4.515,2.592,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Glass:D8F2FF",0,3.809,0,3.102,3.049,2.918,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:F4FAFF",1.107,2.116,0.162,1.144,1.387,0.936,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.832,2.593,0,0.5,1.6,3.142}}},
{"Paint:8444FF",1.302,1.305,0.343,0.711,0.7,0.624,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.832,2.593,0,0.5,1.6,3.142}}},
{"Paint:F4FAFF",-1.107,2.116,0.162,1.144,1.387,0.936,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.832,2.593,0,0.5,1.6,0}}},
{"Paint:8444FF",-1.302,1.305,0.343,0.711,0.7,0.624,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.832,2.593,0,0.5,1.6,0}}},
{"Paint:8444FF",0.497,0.749,0.177,0.994,1.497,1.289,{{"swing",1,0,0,0.497,1.357,0,0.5,1.6,0}}},
{"Paint:8444FF",-0.497,0.749,0.177,0.994,1.497,1.289,{{"swing",1,0,0,-0.497,1.357,0,0.5,1.6,3.142}}},
}
M.visitor_samurai = {
{"Metal:FFB52E",0.019,3.583,-0.054,3.442,4.973,3.31,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:FFBC88",0.019,3.832,0.09,2.541,2.266,2.087,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:F4FAFF",0.019,3.845,-0.093,2.338,2.982,2.809,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:2A62E8",0.019,3.883,0.032,2.724,3.136,3.26,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:231C52",0.019,3.255,-0.05,3.332,4.496,2.664,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:E2355A",0.019,3.505,-0.011,3.485,4.239,2.877,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0}}},
{"Paint:E2355A",1.133,2.12,0.238,1.111,1.39,0.854,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0},{"swing",1,0,0,0.866,2.598,0.09,0.5,1.6,3.142}}},
{"Paint:231C52",1.322,1.308,0.402,0.69,0.701,0.569,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0},{"swing",1,0,0,0.866,2.598,0.09,0.5,1.6,3.142}}},
{"Paint:E2355A",-1.4,2.018,0.238,1.721,1.593,0.854,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0},{"swing",1,0,0,-0.828,2.598,0.09,0.5,1.6,0}}},
{"Paint:231C52",-1.284,1.308,0.402,0.69,0.701,0.569,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0},{"swing",1,0,0,-0.828,2.598,0.09,0.5,1.6,0}}},
{"Metal:FFB52E",-1.482,1.72,0.576,1.492,1.189,0.455,{{"bob",0,1,0,0.019,0,0.09,0.06,3.2,0},{"swing",1,0,0,-0.828,2.598,0.09,0.5,1.6,0}}},
{"Paint:231C52",0.502,0.75,0.252,0.965,1.5,1.176,{{"swing",1,0,0,0.502,1.359,0.09,0.5,1.6,0}}},
{"Paint:231C52",-0.464,0.75,0.252,0.965,1.5,1.176,{{"swing",1,0,0,-0.464,1.359,0.09,0.5,1.6,3.142}}},
}
M.visitor_viking = {
{"Paint:FFBC88",0,3.805,0.03,2.469,2.25,2.421,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:F4FAFF",0,3.484,-0.251,4.238,4.859,2.901,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:2A62E8",0,3.326,-0.084,2.842,4.652,2.715,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:231C52",0,3.006,-0.084,3.006,3.101,2.871,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:E2355A",0,2.821,-0.072,2.544,4.202,3.105,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:FF7324",0,3.096,-0.051,2.738,2.561,2.525,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Metal:FFB52E",0,3.262,-0.131,2.915,5.003,3.12,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0}}},
{"Paint:2A62E8",1.082,2.105,0.071,1.08,1.38,0.897,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0},{"swing",1,0,0,0.823,2.58,-0.084,0.5,1.6,3.142}}},
{"Paint:FFBC88",1.266,1.299,0.244,0.671,0.697,0.598,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0},{"swing",1,0,0,0.823,2.58,-0.084,0.5,1.6,3.142}}},
{"Paint:2A62E8",-1.082,2.105,0.071,1.08,1.38,0.897,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0},{"swing",1,0,0,-0.823,2.58,-0.084,0.5,1.6,0}}},
{"Paint:FFBC88",-1.266,1.299,0.244,0.671,0.697,0.598,{{"bob",0,1,0,0,0,-0.084,0.06,3.2,0},{"swing",1,0,0,-0.823,2.58,-0.084,0.5,1.6,0}}},
{"Paint:231C52",0.469,0.745,0.086,0.938,1.49,1.235,{{"swing",1,0,0,0.469,1.35,-0.084,0.5,1.6,0}}},
{"Paint:231C52",-0.469,0.745,0.086,0.938,1.49,1.235,{{"swing",1,0,0,-0.469,1.35,-0.084,0.5,1.6,3.142}}},
}
M.visitor_atlantis = {
{"Paint:FFBC88",0,3.94,0.101,2.595,2.295,2.414,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:F4FAFF",-0.027,3.402,0.23,3.781,5.024,2.567,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:2A62E8",0,4.516,0.158,2.376,1.774,2.552,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:231C52",0,3.91,1.236,1.418,1.354,0.485,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:FF5287",0,3.822,-0.121,3.072,3.162,2.954,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Metal:FFB52E",0,3.94,0.07,2.849,3.808,2.336,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:08CFC3",0,3.281,0.07,2.439,3.533,2.439,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Glass:D8F2FF",0,2.905,0,4.602,5.61,4.402,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0}}},
{"Paint:08CFC3",0.141,1.485,0.1,1.702,1.908,1.524,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,0,2.273,0.101,0.16,0.8,0}}},
{"Paint:F4FAFF",0.63,1.239,0.258,2.221,1.7,1.171,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,0,2.273,0.101,0.16,0.8,0}}},
{"Paint:FFBC88",0.967,2.727,0.271,1.135,1.408,0.987,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,0.694,3.211,0.101,0.5,0.8,3.142}}},
{"Metal:FFB52E",1.16,1.904,0.462,0.705,0.71,0.658,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,0.694,3.211,0.101,0.5,0.8,3.142}}},
{"Paint:FFBC88",-0.967,2.727,0.271,1.135,1.408,0.987,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,-0.694,3.211,0.101,0.5,0.8,0}}},
{"Metal:FFB52E",-1.311,2.196,0.48,1.008,2.582,0.694,{{"bob",0,1,0,0,2.905,0,0.16,0.45,0},{"swing",1,0,0,-0.694,3.211,0.101,0.5,0.8,0}}},
}
M.visitor_neon = {
{"Paint:FFBC88",0,3.733,0.08,2.454,2.207,2.111,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0}}},
{"Paint:231C52",0,3.562,0.527,3.076,4.251,1.775,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0}}},
{"Paint:FF5287",0,3.227,0.021,4.742,4.121,2.445,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0}}},
{"Neon:5FE8FF",0,3.257,0.05,3.283,4.378,2.781,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0}}},
{"Paint:8444FF",0,2.845,0.057,4.047,3.729,2.65,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0}}},
{"Paint:231C52",1.075,2.065,0.229,1.073,1.354,0.864,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0},{"swing",1,0,0,0.818,2.531,0.08,0.5,1.6,3.142}}},
{"Paint:FF5287",1.123,1.626,0.222,0.936,1.388,0.924,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0},{"swing",1,0,0,0.818,2.531,0.08,0.5,1.6,3.142}}},
{"Paint:231C52",-1.075,2.065,0.229,1.073,1.354,0.864,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0},{"swing",1,0,0,-0.818,2.531,0.08,0.5,1.6,0}}},
{"Paint:FF5287",-1.123,1.626,0.222,0.936,1.388,0.924,{{"bob",0,1,0,0,0,0.08,0.06,3.2,0},{"swing",1,0,0,-0.818,2.531,0.08,0.5,1.6,0}}},
{"Paint:8444FF",0.466,0.731,0.244,0.932,1.462,1.189,{{"swing",1,0,0,0.466,1.324,0.08,0.5,1.6,0}}},
{"Paint:8444FF",-0.466,0.731,0.244,0.932,1.462,1.189,{{"swing",1,0,0,-0.466,1.324,0.08,0.5,1.6,3.142}}},
}
M.visitor_robot = {
{"Paint:0DDCCA",0,2.982,-0.118,2.899,3.935,1.849,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Metal:FFB52E",0,3.566,-0.043,3.071,4.465,2.15,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Paint:231C52",0,2.964,0.863,2.452,3.543,0.707,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Neon:5FE8FF",0,2.874,0.484,3.379,2.893,1.535,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Paint:2A62E8",0,3.814,0.013,1.534,0.857,2.311,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Paint:E2355A",0,4.051,0.334,3.246,4.002,1.482,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0}}},
{"Metal:FFB52E",0,2.046,-1.13,1.516,0.874,0.842,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0},{"spin",0,0,1,0,2.046,-0.91,0.3,0,0}}},
{"Paint:2A62E8",1.196,1.896,-0.074,0.784,1.143,0.57,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0},{"swing",1,0,0,1.038,2.391,-0.118,0.5,1.6,3.142}}},
{"Metal:FFB52E",1.318,1.206,-0.019,0.627,0.765,0.569,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0},{"swing",1,0,0,1.038,2.391,-0.118,0.5,1.6,3.142}}},
{"Paint:2A62E8",-1.196,1.896,-0.074,0.784,1.143,0.57,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0},{"swing",1,0,0,-1.038,2.391,-0.118,0.5,1.6,0}}},
{"Metal:FFB52E",-1.318,1.206,-0.019,0.627,0.765,0.569,{{"bob",0,1,0,0,0,-0.118,0.06,3.2,0},{"swing",1,0,0,-1.038,2.391,-0.118,0.5,1.6,0}}},
{"Paint:2A62E8",0.476,0.744,0.055,0.953,1.487,1.26,{{"swing",1,0,0,0.476,1.347,-0.118,0.5,1.6,0}}},
{"Paint:2A62E8",-0.476,0.744,0.055,0.953,1.487,1.26,{{"swing",1,0,0,-0.476,1.347,-0.118,0.5,1.6,3.142}}},
}
M.visitor_mars = {
{"Paint:FFBC88",0,3.805,0.104,2.487,2.25,2.301,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Paint:F4FAFF",0,3.445,-0.036,3.49,4.891,2.973,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Paint:2A62E8",0,3.294,-0.077,3.15,4.118,2.904,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Paint:231C52",0,3.055,1.187,1.359,2.769,0.462,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Paint:FF7324",-0.001,3.572,-0.14,3.382,4.967,3.019,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Metal:FFB52E",0,3.835,-0.177,2.371,4.478,2.82,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Neon:5FE8FF",0,3.685,-0.138,1.924,5.091,3.015,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0}}},
{"Paint:F4FAFF",1.139,2.075,0.267,1.088,1.38,0.941,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0},{"swing",1,0,0,0.878,2.55,0.104,0.5,1.6,3.142}}},
{"Paint:FF7324",1.324,1.269,0.448,0.676,0.697,0.628,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0},{"swing",1,0,0,0.878,2.55,0.104,0.5,1.6,3.142}}},
{"Paint:F4FAFF",-1.139,2.075,0.267,1.088,1.38,0.941,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0},{"swing",1,0,0,-0.878,2.55,0.104,0.5,1.6,0}}},
{"Paint:FF7324",-1.324,1.269,0.448,0.676,0.697,0.628,{{"bob",0,1,0,0,0,0.104,0.06,3.2,0},{"swing",1,0,0,-0.878,2.55,0.104,0.5,1.6,0}}},
{"Paint:F4FAFF",0.472,0.745,0.282,0.945,1.49,1.296,{{"swing",1,0,0,0.472,1.35,0.104,0.5,1.6,0}}},
{"Paint:F4FAFF",-0.472,0.745,0.282,0.945,1.49,1.296,{{"swing",1,0,0,-0.472,1.35,0.104,0.5,1.6,3.142}}},
}
M.visitor_end = {
{"Paint:231C52",0,3.155,0.055,2.722,4.568,2.832,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Neon:FFFFFF",0,3.293,0.062,2.389,4.532,2.887,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Paint:8444FF",0.119,4.102,-0.07,3.081,4.233,3.115,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Neon:FF6AD0",0.167,3.346,0,3.093,4.638,2.389,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Metal:FFB52E",0.13,3.519,-0.069,3.184,5.319,3.205,{{"bob",0,1,0,0,0,0,0.06,3.2,0}}},
{"Neon:FFFFFF",0,1.75,0.076,3.528,1.383,3.684,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"spin",-0.238,0.971,0,0,1.75,0,0.12,0,0}}},
{"Paint:231C52",1.062,2.105,0.17,1.128,1.38,0.981,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.791,2.58,0,0.5,1.6,3.142}}},
{"Paint:8444FF",1.254,1.299,0.359,0.701,0.697,0.655,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,0.791,2.58,0,0.5,1.6,3.142}}},
{"Paint:231C52",-1.062,2.105,0.17,1.128,1.38,0.981,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.791,2.58,0,0.5,1.6,0}}},
{"Paint:8444FF",-1.254,1.299,0.359,0.701,0.697,0.655,{{"bob",0,1,0,0,0,0,0.06,3.2,0},{"swing",1,0,0,-0.791,2.58,0,0.5,1.6,0}}},
{"Paint:8444FF",0.529,0.816,0.051,0.924,1.436,0.91,{{"swing",1,0,0,0.49,1.35,0,0.5,1.6,0}}},
{"Paint:8444FF",-0.529,0.816,0.051,0.924,1.436,0.91,{{"swing",1,0,0,-0.49,1.35,0,0.5,1.6,3.142}}},
}
M.pedestal_eclipse = {
{"Paint:100A38",0,1.824,0,7.74,3.647,7.74},
{"Metal:FFB52E",0,1.906,0,7.84,3.621,7.84},
{"Neon:FFF1C4",0,2.076,0,7.38,3.231,7.38},
{"Neon:FF901F",0,1.68,0,6.17,2.759,6.288},
{"Neon:FF901F",0,1.72,0,4.212,1.851,4.406,{{"spin",0,1,0,0,1.72,0,0.12,0,0}}},
{"Neon:FFF1C4",0,1.75,0.042,4.912,1.424,5.079,{{"spin",-0.199,0.98,0,0,1.75,0,0.09,0,0}}},
{"Neon:FFF1C4",0,1.75,0.043,5.539,1.867,5.798,{{"spin",0.257,0.966,0,0,1.75,0,-0.07,0,0}}},
{"Neon:FFF1C4",0,3.24,0,9.079,0.183,10.08,{{"spin",0,1,0,0,3.24,0,0.035,0,0}}},
{"Neon:FF901F",0,3.16,0,9.577,0.183,8.648,{{"spin",0,1,0,0,3.16,0,-0.05,0,0}}},
{"Paint:802AFF",0,3.663,0,4.3,0.065,4.3},
{"Neon:FFFFFF",0,3.3,3.308,5.236,0.753,1.542,{{"spin",0,1,0,0,3.3,0,0.06,0,0}}},
}
M.lift_cab = {
{"Paint:231C52",0,4.793,0,10,9.586,10},
{"Metal:FFB52E",0,5.581,0,10.178,10.838,10.178},
{"Paint:FFF3DC",0,4.417,0,9.44,7.835,9.44},
{"Paint:FF2557",0,2.242,0,8.92,3.328,8.92},
{"Gem:FF3158",0,0.416,0,1.22,0.511,1.22},
{"Glass:D8F2FF",0,6.26,-0.025,9.416,9.06,9.45},
{"Paint:2A62E8",0,4.398,-0.856,9.555,7.756,7.928},
{"Neon:5FE8FF",0,4.766,-0.868,9.942,7.823,8.294},
{"Neon:FFD04A",0,7.512,0,9.849,3.683,9.849},
{"Metal:FFB52E",0,9.918,0,2,1.124,2,{{"swing",0,0,1,0,10.4,0,0.05,0.3,0}}},
{"Neon:FFD04A",0,9.37,0,1.033,1.06,0.983,{{"swing",0,0,1,0,10.4,0,0.05,0.3,0}}},
{"Gem:FF3158",0,9.271,0,1.828,0.368,1.828,{{"swing",0,0,1,0,10.4,0,0.05,0.3,0}}},
{"Neon:FFD04A",-2.28,6.3,-3.64,1.53,1.53,0.129,{{"spin",0,0,1,-2.28,6.3,-3.72,0.147,0,0}}},
{"Paint:FF2557",-0.031,7.361,-3.947,1.07,0.951,0.372,{{"spin",0,0,1,0,7.05,-4.32,-0.09,0,0}}},
{"Neon:FFD04A",2.28,6.3,-3.64,1.53,1.53,0.129,{{"spin",0,0,1,2.28,6.3,-3.72,0.147,0,0}}},
}
M.lift_gate = {
{"Paint:2A62E8",0,9.655,0,18.78,19.31,18.78},
{"Paint:FFF3DC",0,9.522,0,17.6,18.444,17.6},
{"Metal:FFB52E",0,10.083,0,18.99,19.835,18.99},
{"Neon:5FE8FF",0,10.287,0,17.155,7.523,17.155},
{"Paint:231C52",0,15.679,0.179,16.26,5.479,16.617},
{"Neon:FFD04A",0,10.98,0,16.078,6.42,16.078},
{"Paint:FF2557",0,11.868,6.784,13.557,12.263,3.407},
{"Gem:FF3158",0,9.303,5.905,12.388,7.132,1.644},
{"Neon:FFD04A",0,20.603,0,2.054,1.954,0.39,{{"spin",0,1,0,0,20.5,0,0.12,0,0}}},
{"Paint:FF2557",0,16.588,8.3,0.85,3.091,0.222,{{"swing",0,0,1,0,15.6,8.3,1.1,0.07,0}}},
{"Metal:FFB52E",0,15.6,8.43,0.706,0.706,0.706,{{"swing",0,0,1,0,15.6,8.3,1.1,0.07,0}}},
{"Neon:FFD04A",-5,16.241,6.5,1.597,1.773,0.4,{{"bob",0,1,0,-5,16.2,6.5,0.22,0.5,3.142}}},
{"Neon:FFD04A",5,16.159,6.5,1.597,1.773,0.4,{{"bob",0,1,0,5,16.2,6.5,0.22,0.5,0}}},
}
M.lift_rail = {
{"Metal:FFB52E",0,6,-0.834,11.974,12,10.312},
{"Neon:5FE8FF",0,6,-0.975,11.882,11.924,9.932},
{"Paint:2A62E8",0,6,-0.704,11.805,8.46,10.398},
{"Neon:FFD04A",0,6,0,8.777,8.589,8.777},
}
M.forge = {
{"Paint:231C52",0,5.635,0,14,11.27,9},
{"Metal:FFB52E",0,6.172,0,13.49,11.632,8.47},
{"Paint:2A62E8",0,5.331,0,13.21,9.519,8.18},
{"Neon:5FE8FF",0,6.583,-1.016,14.235,10.158,5.212},
{"Paint:FFF3DC",0,5.956,-0.212,5.535,7.822,4.401},
{"Neon:FFD04A",0,1.31,0.37,3.853,0.574,3.853},
{"Neon:5FE8FF",-0.07,7.645,-1.329,2.419,2.467,0.841,{{"spin",0,0,1,0,7.1,-2.5,0.06,0,0}}},
{"Neon:FF6A1A",-0.082,6.897,-0.029,12.716,9.929,7.096},
{"Metal:DCE4F2",-3.734,8.767,0.3,4.529,2.966,1.84,{{"swing",0,0,1,-5.3,8,0.3,0.2,0.55,3.142}}},
{"Gem:FF3158",-3.673,8.855,0.3,4.249,2.556,1.788,{{"swing",0,0,1,-5.3,8,0.3,0.2,0.55,3.142}}},
{"Metal:DCE4F2",3.734,8.767,0.3,4.529,2.966,1.84,{{"swing",0,0,1,5.3,8,0.3,0.2,0.55,0}}},
{"Gem:FF3158",3.673,8.855,0.3,4.249,2.556,1.788,{{"swing",0,0,1,5.3,8,0.3,0.2,0.55,0}}},
{"Glass:D8F2FF",0,10.221,-2.631,11.043,3.212,0.793},
{"Neon:FFD04A",-4.9,3.526,1.879,1.727,0.742,1.717,{{"bob",0,1,0,-4.9,3.32,1.9,0.16,0.7,0}}},
{"Paint:FF2557",4.952,2.363,2.019,3.222,1.417,2.858},
{"Metal:FFB52E",5.094,2.754,1.987,3.717,1.692,2.931,{{"swing",-0.343,0,0.939,3.679,1.95,1.554,0.1,0.55,0}}},
}
M.capsule_pit = {
{"Paint:FFF3DC",0,0.722,0,10.14,1.444,10.14},
{"Paint:2A62E8",0,0.794,0,10.286,1.589,10.286},
{"Paint:231C52",0,0.356,0,9.14,0.588,9.14},
{"Metal:FFB52E",0,1.027,0,10.441,1.915,10.441},
{"Neon:FFD04A",0.019,0.985,0.01,8.421,0.589,8.45},
{"Gem:FF3158",0,0.517,0,10.566,0.406,10.566},
{"Neon:5FE8FF",0,0.962,0,10.206,1.295,10.206},
{"Paint:FF2557",-0.017,0.976,0.007,7.758,0.929,8.899},
{"Gem:23D67F",0,0.766,0,8.749,0.66,8.749},
{"Neon:FF6AD0",0.016,0.981,-0.006,8.54,0.93,8.621},
{"Neon:A66BFF",0.002,0.976,-0.011,8.625,0.923,8.504},
}
M.capsule_pod = {
{"Paint:00D8C7",0,1.974,0,4.148,3.947,4.148},
{"Paint:802AFF",0,2.555,0,3.39,2.802,3.39},
{"Neon:FFD04A",0,2.628,0.261,3.994,2.745,4.516},
{"Metal:FFB52E",0,2.002,0.19,5.122,3.997,4.758},
{"Neon:5FE8FF",0,2.813,0.1,4.448,0.785,4.647},
{"Gem:FF3158",0,0.44,0,3.347,0.455,3.347},
{"Paint:231C52",0,2.576,2.177,1.956,1.964,0.336},
{"Glass:D8F2FF",0,2.579,2.215,1.841,1.854,0.761},
}
M.capsule_lid = {
{"Paint:00D8C7",0,4.906,0,3.708,1.559,3.708},
{"Paint:802AFF",0,4.764,0,2.838,1.266,2.838},
{"Metal:FFB52E",0,4.89,0,3.836,1.74,3.836},
{"Neon:FFD04A",0,4.555,0,3.955,1.08,3.955},
{"Paint:2A62E8",0,4.806,0,3.751,0.636,3.751},
{"Gem:86DEFF",0,4.806,0,3.07,0.435,3.07},
{"Gem:FF3158",0,5.656,0,0.837,0.682,0.88},
}
M.stratum = {
{"Paint:47279B",0,15,1.631,28,30,3.261},
{"Era:FFFFFF",0,12.978,1.519,28,19.393,3.038},
{"Paint:7350CC",0,10.604,1.569,28,5.937,3.138},
{"Paint:FF9453",0,14.929,1.423,28,6.636,2.845},
{"Paint:963883",0,23.529,1.432,28,5.906,2.864},
{"Paint:E75C44",0,27.227,1.676,28,5.545,3.352},
{"Paint:FFF3DC",0.44,17.654,2.944,20.62,17.57,1.924},
{"Metal:FFB52E",0.274,15.464,2.43,20.463,25.33,2.638},
{"Paint:231C52",-1.324,18.913,2.865,19.891,18.975,2.06},
{"Gem:86DEFF",-0.172,11.769,2.557,24.819,17.875,2.726},
{"Neon:5FE8FF",-0.137,12.288,2.481,23.505,18.74,2.499},
{"Paint:FF2557",4.22,12.312,2.43,15.609,17.884,2.56},
}
M.cave_lamp = {
{"Metal:FFB52E",0,-2.736,0,2.826,5.472,2.826},
{"Neon:FFD04A",0,-1.878,0,2.408,3.608,2.403},
{"Paint:2A62E8",0,-2.044,0,2.148,0.873,2.148},
{"Era:FFFFFF",0,-3.93,0,2.031,3.26,2.136},
{"Neon:FFFFFF",0,-5.582,0,0.4,0.632,0.28},
{"Metal:FFB52E",0,-2.815,0,4.872,0.921,4.48,{{"spin",0,1,0,0,-3.1,0,0.05,0,0}}},
{"Era:FFFFFF",0.538,-3.932,0,3.753,1.444,4.181,{{"spin",0,1,0,0,-3.1,0,0.05,0,0}}},
{"Neon:FFFFFF",-0.538,-3.726,0,3.753,1.032,4.181,{{"spin",0,1,0,0,-3.1,0,0.05,0,0}}},
{"Neon:FFFFFF",0,-4.2,0,3.248,1.081,3.298,{{"spin",0,0.98,0.199,0,-4.2,0,-0.08,0,0}}},
}
M.rope_stand = {
{"Metal:FFB52E",0,1.584,0,7,3.167,1.36},
{"Paint:2A62E8",0,1.756,0,5.976,1.648,0.336},
{"Neon:5FE8FF",0,3.333,0,6.36,0.558,0.72},
{"Paint:FF2557",0,2.28,0.01,5.429,1.389,0.384},
}
M.gift_shop = {
{"Paint:231C52",0,4.542,0.008,12,9.085,6.016},
{"Paint:2A62E8",0,3.428,0.262,10.72,6.265,4.478},
{"Metal:FFB52E",0,4.784,0.252,12.475,8.869,6.461},
{"Paint:FFF3DC",0,4.755,0.256,11.47,8.196,6.046},
{"Neon:5FE8FF",0,3.6,0.47,9.536,5.476,4.61},
{"Paint:FF2557",0,4.857,0.269,11.99,7.991,6.02},
{"Neon:FFD04A",0,4.974,0.265,9.826,8.405,5.676},
{"Paint:FF66AE",-0.153,5.853,0.754,9.589,5.17,5.395},
{"Paint:00D8C7",-1.443,4.094,0.188,6.959,1.648,4.331},
}
M.icon_forge = {
{"Paint:2755F6",-0.228,-0.456,-0.072,1.463,0.893,0.889},
{"Paint:231C52",0.054,-0.059,0.017,1.575,1.863,1.194},
{"Gem:22DCFF",-0.246,-0.344,-0.053,1.4,0.747,0.896},
{"Metal:FFB52E",0.094,0.049,0.05,1.712,1.843,1.18},
{"Paint:FF2657",0.454,0.52,0.329,0.867,0.786,0.538},
{"Paint:FFDC36",-0.236,0.402,0.239,1.447,0.762,0.686},
}
M.icon_capsule = {
{"Gem:22DCFF",0.013,0.171,0.15,0.969,1.275,1.118},
{"Metal:FFB52E",0.006,0.244,0.142,1.017,1.187,1.243},
{"Paint:2755F6",0,0.186,0.112,1.004,1.15,1.097},
{"Paint:FF2657",0.141,0.79,0.197,0.297,0.219,0.3},
{"Paint:231C52",-0.058,0.026,0.636,0.542,0.576,0.163},
{"Paint:48F554",0.005,-0.472,0.04,1.67,0.836,1.46},
}
M.icon_lift = {
{"Metal:FFB52E",0.027,-0.025,-0.005,1.017,1.25,0.87},
{"Paint:231C52",0.005,-0.037,0.11,1.971,1.047,0.598},
{"Paint:FFFAE6",-0.033,-0.15,0.245,1.504,0.733,0.358},
{"Gem:22DCFF",0.341,0.045,0.202,1.226,1.19,0.453},
{"Paint:8C39FF",0.027,-0.061,-0.005,0.914,0.964,0.778},
{"Paint:48F554",-0.702,0.071,0.052,0.576,0.626,0.232},
}
M.icon_visitor = {
{"Paint:FFDC36",-0.2,-0.146,0.032,1.027,1.267,1.107},
{"Paint:231C52",-0.138,-0.402,0.498,0.515,0.956,0.289},
{"Paint:FFFAE6",0.14,0.13,0.049,1.701,1.72,1.231},
{"Paint:FF2657",0.146,0.245,0.5,1.317,1.167,0.38},
{"Paint:8C39FF",-0.235,-0.136,-0.026,1.269,1.425,1.387},
{"Paint:2755F6",-0.189,-0.753,0.07,0.982,0.473,0.997},
}
M.icon_heart = {
{"Paint:BF1148",0.036,0.004,-0.064,1.697,1.906,0.833},
{"Paint:FF2657",0.02,0.003,0.139,1.668,1.866,0.821},
{"Paint:FFFAE6",-0.005,0.101,0.116,1.95,1.209,0.768},
{"Paint:FFDC36",0,0.02,0.099,1.881,1.94,0.861},
}
M.icon_companion = {
{"Paint:FF7816",0.067,0.044,-0.022,1.299,1.431,1.175},
{"Paint:A34A24",0.045,0.104,0.091,1.73,1.225,0.614},
{"Paint:FFFAE6",0.054,-0.019,0.486,0.745,1.47,0.548},
{"Paint:231C52",0.062,0.133,0.587,0.73,0.457,0.338},
{"Paint:FF2657",-0.019,-0.47,0.077,0.912,0.656,1.071},
{"Metal:FFB52E",-0.268,-0.124,0.408,0.75,1.393,0.259},
}
M.icon_style = {
{"Paint:8C39FF",0.042,0.047,0.01,1.795,1.607,1.12},
{"Paint:FFFAE6",0.004,-0.009,-0.131,1.784,1.524,0.628},
{"Paint:FF2657",-0.223,-0.252,-0.062,1.083,0.728,0.546},
{"Paint:FFDC36",-0.064,-0.022,0.039,1.873,1.596,0.581},
{"Gem:22DCFF",-0.044,0.449,-0.02,0.325,0.344,0.224},
{"Paint:2755F6",0.389,0.286,0.07,0.325,0.344,0.224},
}
M.icon_tree = {
{"Paint:A34A24",0.011,-0.398,-0.096,1.094,1.183,0.621},
{"Paint:00A96A",0.037,0.338,-0.05,1.579,1.244,0.94},
{"Paint:48F554",0,0.292,0.049,1.66,1.263,0.892},
{"Metal:FFB52E",-0.052,0.104,0.19,1.479,1.349,0.816},
{"Paint:231C52",-0.084,0.181,0.397,0.788,0.819,0.406},
{"Paint:FFFAE6",-0.11,0.171,0.444,0.602,0.628,0.223},
}
M.era_viking = {
{"Paint:089DB9",-0.268,15.75,0.04,56.645,31.5,34.995},
{"Paint:F4FAFF",-0.169,19.013,-1.859,57.409,37.025,28.761},
{"Paint:6078A0",1.702,15.46,-2.698,48.391,29.08,31.017},
{"Paint:7A3E1C",0.414,17.102,0.009,50.984,31.465,31.798},
{"Paint:087969",0.205,20.51,-0.574,57.361,33.33,28.36},
{"Paint:B0713A",0.141,14.38,0.523,45.485,21.24,30.495},
{"Paint:D92536",-0.502,17.639,0.118,46.43,26.278,29.303},
{"Metal:FFB52E",1.387,18.864,-1.275,50.901,26.208,30.79},
{"Paint:FFF3DC",4.362,23.6,0.053,38.348,20.105,28.008},
{"Neon:47FFAB",1.245,17.438,-0.5,46.134,26.572,27.988},
{"Neon:FFD04A",-12,12.95,-1.963,17.865,11.9,26.408},
{"Paint:D92536",14.964,26.5,8.033,6.783,2.6,2.127,{{"swing",0,1,0,11.6,26.8,9,0.35,0.48,0}}},
{"Neon:47FFAB",-0.001,39.733,-6.045,56.004,13.052,5.221,{{"bob",0,1,0,0,40,-6,1,0.13,0}}},
{"Neon:5FE8FF",0,45.955,-14.793,56.004,12.426,5.217,{{"bob",0,1,0,0,47,-14.8,1,0.13,0.8}}},
}
M.era_samurai = {
{"Paint:2CC8BE",-0.268,7.694,0.04,56.645,15.389,34.995},
{"Paint:37B88A",-1.359,2.59,-2,53.707,4.02,28.446},
{"Paint:3488DB",-1.835,18.866,-3.841,54.161,36.269,27.488},
{"Paint:FFF3DC",-4.096,22.372,1.368,40.556,39.005,28.866},
{"Paint:999AC3",-7,7.94,-4,23.592,7.98,19.161},
{"Paint:E42723",1.482,21.055,1.654,37.286,37.51,28.409},
{"Metal:FFB52E",-1.917,29.338,-0.852,39.287,47.325,30.761},
{"Metal:263053",0.036,24.51,-0.614,42.018,43.38,30.064},
{"Paint:7A3E1C",17.597,15.759,-0.001,13.583,26.728,11.626},
{"Paint:FFD1DE",17.6,25.906,0,25.584,18.657,17.6},
{"Paint:FF86B6",17.6,24.993,0,21.668,15.133,23.235},
{"Paint:FFD1DE",16.207,13.261,5.183,18.177,12.823,8.837,{{"bob",0,1,0,16,13,5,1.4,0.26,0}}},
{"Metal:263053",11,11.3,10,9.022,5,2.52,{{"swing",0.995,0,-0.1,11,13.3,10,0.21,0.34,0}}},
{"Neon:FFD04A",11,10.9,10,9.89,2.8,3.356,{{"swing",0.995,0,-0.1,11,13.3,10,0.21,0.34,0}}},
}
M.era_atlantis = {
{"Paint:187CAD",-0.268,15.65,0.04,56.645,31.3,34.995},
{"Paint:12C7BA",-1.338,18.3,0.151,53.944,35.4,30.816},
{"Paint:B7FFED",-0.713,15.625,-2.881,50.892,30.55,30.539},
{"Metal:FFCE63",0.575,22.9,-5,52.378,38.8,24.3},
{"Paint:FFF3DC",-9.517,14.515,0.16,31.107,21.32,32.621},
{"Neon:5FE8FF",-0.92,25.86,-0.265,54.968,39.12,21.572},
{"Paint:FFB3BE",-7.45,10.577,9.542,18.6,13.337,14.35},
{"Neon:FFF9CF",-8.011,14.9,11.502,12.4,17.701,9.905},
{"Paint:F4FAFF",-3.611,11.895,15.229,2.365,2.15,1.07},
{"Paint:FA5671",-0.46,8.927,-0.774,54.997,12.697,23.329},
{"Neon:E98AFF",-21.922,32.475,1,8.923,5.739,9.2,{{"bob",0,1,0,-22,31,1,1.25,0.21,-22}}},
{"Neon:5FE8FF",-22.986,27.243,1.046,9.415,10.176,6.064,{{"bob",0,1,0,-22,31,1,1.25,0.21,-22}}},
{"Neon:E98AFF",8,39.543,-5,7.314,3.909,7.36,{{"bob",0,1,0,8,38,-5,1.25,0.21,8}}},
{"Neon:5FE8FF",8.372,35.243,-4.963,7.188,6.585,4.852,{{"bob",0,1,0,8,38,-5,1.25,0.21,8}}},
}
M.era_neon = {
{"Paint:374CD8",0.087,22.5,0.04,57.355,45,34.995},
{"Neon:18F9FF",0,26.5,0,58,51,34.92},
{"Paint:222365",0.452,24,0,57.369,46,36.1},
{"Neon:FF29AC",2.32,26.9,0,53.604,51.8,35.4},
{"Neon:FFEB32",0.435,23.031,-0.028,56.442,44.063,23.999},
{"Paint:884AE5",0,17.5,0,32.649,33,33.418},
{"Paint:F4FAFF",0.011,12.9,-0.001,26.386,3.98,37.749,{{"spin",0,1,0,0,0,0,0.049,0,0}}},
{"Paint:374CD8",0.011,13.1,-0.001,26.021,1.909,37.904,{{"spin",0,1,0,0,0,0,0.049,0,0}}},
{"Neon:18F9FF",0.011,13.15,-0.001,25.401,1,37.715,{{"spin",0,1,0,0,0,0,0.049,0,0}}},
{"Neon:FFEB32",-1.514,30.5,-1.765,47.182,17.969,33.884,{{"bob",0,1,0,0,0,0,1.3,0.28,0}}},
{"Neon:FF29AC",-1.552,30.365,-0.75,53.387,16.762,35.374,{{"bob",0,1,0,0,0,0,1.3,0.28,0}}},
{"Paint:374CD8",-1.514,31.286,-2.233,43.094,18.045,31.21,{{"bob",0,1,0,0,0,0,1.3,0.28,0}}},
{"Neon:18F9FF",24,30,-2,10.7,8.666,10.7,{{"bob",0,1,0,24,30,-2,0.7,0.34,0}}},
{"Neon:FF29AC",24,30,-2,13.938,9.038,14.976,{{"bob",0,1,0,24,30,-2,0.7,0.34,0}}},
}
M.era_robot = {
{"Paint:18A8F6",-0.268,18.29,0.04,56.645,36.579,34.995},
{"Paint:293459",0,22.047,0.141,53.414,42.894,28.761},
{"Gem:F1FCFF",-0.423,20.87,0.963,48.272,39.272,24.925},
{"Paint:FF651A",0,24.782,-0.609,50.3,42.913,28.219},
{"Neon:5FE8FF",-8.116,20.548,9.492,27.393,28.005,7.951},
{"Neon:72FF30",0,11.497,-2.5,50.363,16.351,21.363},
{"Paint:18A8F6",-12,9,9,12.318,12.318,1.8,{{"spin",0,0,1,-12,9,9,-0.08,0,0}}},
{"Paint:FF651A",12,9,9,12.318,12.318,1.8,{{"spin",0,0,1,12,9,9,0.08,0,0}}},
}
M.era_mars = {
{"Paint:C64825",-0.277,21.5,0.04,57.627,43,34.995},
{"Paint:FF9656",-0.515,15.2,0.161,57.687,29.2,32.87},
{"Paint:FFD18C",-0.209,12.132,-0.068,54.727,21.895,31.044},
{"Paint:8045CD",-19,40,-7.871,11.818,12,12.585,{{"bob",0,1,0,-19,40,-8,1,0.09,-19}}},
{"Paint:FFD18C",-6,46,-9.925,6.894,7,7.341,{{"bob",0,1,0,-6,46,-10,1,0.09,-6}}},
{"Paint:F4FAFF",0,21.93,-0.377,43.44,40.14,30.204},
{"Paint:8045CD",-0.437,18.884,-0.424,39.874,29.218,30.467},
{"Neon:5FE8FF",0,18.463,-1.6,49.606,26.989,21.307},
{"Paint:099755",-4.638,12.287,-0.112,28.968,13.293,24.468},
{"Glass:79EBFF",-4.71,11.1,-0.04,29.449,10.5,24.949},
{"Paint:79E736",-3.469,12.902,2.317,24.281,13.177,22.071},
{"Paint:302960",0,14.83,3.867,49.544,22.84,23.682},
}
M.era_end = {
{"Paint:F4FAFF",0.347,26.82,1.019,59.06,53.64,29.504},
{"Metal:FFB52E",0,23.894,1.122,59.048,47.129,29.476},
{"Paint:6650CA",0,14.54,0.839,57.68,13.45,28.251},
{"Gem:60DFFF",-0.399,20.003,-0.114,52.505,39.347,24.141},
{"Neon:FFD04A",0.432,32.245,2.839,54.406,42.851,19.262},
{"Glass:96F8FF",0,14.72,10,5.312,7.72,5.312},
{"Paint:252C79",0.508,28.107,3.274,35.23,36.244,19.891},
{"Neon:FFD04A",1.328,33.374,-3.215,6.071,9.785,9.162,{{"spin",0,0.09,0.996,0,31,-3,-0.018,0,0}}},
{"Neon:FFD04A",-3.282,33.557,-3.233,10.718,9.778,11.238,{{"spin",0,0.09,0.996,0,31,-3,-0.074,0,0}}},
{"Neon:FF86D9",-0.003,36.142,-11.056,58.096,24.741,9.348,{{"bob",0,1,0,0,0,0,1.15,0.105,0}}},
{"Neon:B092FF",-0.005,38.935,-11.049,58.089,24.73,9.369,{{"bob",0,1,0,0,0,0,1.15,0.105,0.8}}},
{"Neon:53FFDF",-0.008,41.803,-11.014,58.077,24.874,9.46,{{"bob",0,1,0,0,0,0,1.15,0.105,1.6}}},
}
M.land_isle = {
{"Era:7CCB42",0.2,-6.934,0.115,261.157,13.868,261.924},
{"Paint:9986AA",0.198,-38.507,0.114,258.545,63.223,259.304},
{"Paint:645983",0.183,-45.107,2.189,256.517,59.787,253.527},
{"Metal:FFB52E",0.73,-24,5.175,256.013,27.132,252.202},
{"Paint:302857",0,-25.043,5.947,248.401,7.075,242.498},
{"Neon:FFD04A",0,-35.76,6.048,247.384,25.308,241.393},
{"Era:36E7F9",-2.739,-43.271,3.393,213.301,28.202,209.566},
{"Neon:5FE8FF",-0.067,-41.61,0.837,209.011,24.332,202.785},
}
M.land_step = {
{"Era:7CCB42",0,-0.366,0,8.4,0.731,8.4},
{"Paint:9986AA",0,-2.057,0,8.316,3.358,8.316},
{"Paint:645983",0.046,-2.54,-0.017,8.007,2.919,8.01},
{"Metal:FFB52E",0,-0.26,0,8.566,0.196,8.566},
{"Era:36E7F9",1.024,-2.292,3.152,0.709,1.33,0.769},
}
M.land_islet = {
{"Era:7CCB42",0,-1.462,0,28,2.925,28},
{"Paint:9986AA",0,-8.227,0,27.72,13.433,27.72},
{"Paint:645983",0.152,-10.162,-0.056,26.689,11.676,26.699},
{"Era:36E7F9",-0.391,-9.762,-0.264,25.463,6.941,24.769},
}
M.land_ledge = {
{"Era:7CCB42",0,-0.914,-0.21,24,1.828,24.42},
{"Paint:9986AA",0,-5.142,-0.885,23.76,8.396,24.451},
{"Paint:645983",0.131,-6.351,-1.668,22.876,7.298,22.885},
{"Era:36E7F9",-0.287,-6.101,-2.711,18.598,4.338,18.181},
}
M.land_bounce = {
{"Paint:302857",0,0.59,0,7.3,1.18,7.3},
{"Metal:FFB52E",0,0.676,0,7.28,1.351,7.28},
{"Era:E33755",0,1.265,0,8,0.59,8,{{"bob",0,1,0,0,0,0,0.07,0.8,0}}},
{"Paint:FFF3DC",0,1.484,0,7.93,0.232,7.93,{{"bob",0,1,0,0,0,0,0.07,0.8,0}}},
}
M.land_gate = {
{"Paint:9986AA",0,0.625,0,12,1.25,6},
{"Metal:FFB52E",0,7.183,0,13.46,13.575,6.08},
{"Paint:302857",0,7.24,0,13.08,13.08,1.32},
{"Paint:5040BC",0,7.24,0,10,10,1.48},
{"Paint:FFF3DC",0,7.24,0,10.758,10.758,3.2},
{"Neon:5FE8FF",-0.611,7.812,0.022,7.561,8.712,2.494,{{"spin",0,0,1,0,7.24,0,-0.16,0,0}}},
}
M.time_shard = {
{"Era:36E7F9",0,0,0.029,1.15,2.2,1.122},
{"Metal:FFB52E",0,0,0,2.188,2.436,1.516,{{"spin",-0.523,0.268,0.809,0,0,0,-0.24,0,0}}},
{"Neon:FFFFFF",0,0,0,0.585,0.858,1.391},
{"Metal:FFB52E",0,0,0,0.431,2.108,0.442},
{"Metal:FFB52E",0,0,0,2.558,2.848,1.771,{{"spin",0.523,-0.268,0.809,0,0,0,0.24,0,0}}},
}
M.grow_grandpa = {
{"Paint:7A3E1C",0.081,5.489,-0.8,7.842,11.004,9.67},
{"Paint:2F9A57",0.001,9.2,-0.8,13.143,7.46,8.721},
{"Paint:7CCB3F",-0.05,10.159,-0.736,13.58,6.3,8.892},
{"Metal:FFB52E",0.1,8.104,-0.8,10.671,6.609,9.12},
{"Neon:FFD04A",0.1,7.661,-0.8,11.36,7.102,9.32},
}
M.grow_castle = {
{"Paint:7A3E1C",0.099,5.353,-0.305,7.331,10.732,5.161},
{"Paint:FF86B6",0.001,9.2,-0.8,13.143,7.46,8.721},
{"Paint:FFD1DE",-0.05,10.159,-0.736,13.58,6.3,8.892},
{"Paint:E2355A",0.1,8.56,-0.8,9.524,5.729,9.286},
{"Metal:FFB52E",0.1,6.905,-0.8,11.813,5.74,4.399},
}
M.grow_samurai = {
{"Paint:302857",0.088,5.73,-0.007,8.348,11.487,4.566},
{"Paint:FF86B6",0.001,8.78,-0.5,14.143,7.36,8.121},
{"Paint:FFD1DE",0.25,9.21,-0.548,14.58,6.84,8.067},
{"Paint:FFF3DC",0.21,8.88,-0.685,14.036,6.16,7.86},
{"Paint:E2355A",0.214,8.88,-0.693,14.252,5.74,8.064},
}
M.grow_atlantis = {
{"Paint:FA5671",0.504,5.584,0.012,9.349,11.195,10.317},
{"Paint:FF86B6",0.709,8.317,-0.127,10.179,6.961,11.553},
{"Neon:5FE8FF",0.656,8.51,-0.116,9.259,7.14,10.531},
}
M.grow_lava = {
{"Paint:554069",0.636,5.186,-0.076,8.461,10.398,9.682},
{"Neon:FF6A1A",0.678,8.684,-0.132,10.341,8.158,11.662},
{"Paint:E2355A",0.563,8.684,-0.07,9.174,8.158,10.347},
{"Neon:FFD04A",0.688,9.147,-0.117,9.293,8.854,10.628},
}
M.grow_space = {
{"Paint:6E5AD0",0.637,5.186,-0.079,8.463,10.398,9.69},
{"Neon:5FE8FF",-0.911,8.835,-0.123,7.045,7.41,8.833},
{"Paint:FFF3DC",0.655,8.18,-0.088,10.569,6.666,11.834},
{"Paint:2CC8BE",0.759,7.323,-0.15,12.322,6.235,13.787},
{"Neon:FF6AD0",1.898,7.53,-0.126,7.707,6.54,11.459},
}
M.grow_pirate = {
{"Paint:B0713A",0.067,5.237,0.137,4.342,10.504,4.277},
{"Paint:2F9A57",-0.605,9.211,0.082,11.19,3.431,11.436},
{"Paint:7CCB3F",-0.327,11.516,-0.169,7.72,3.041,7.44},
{"Paint:7A3E1C",-0.44,9.62,0.093,3.225,1.72,3.135},
}
M.grow_pharaoh = {
{"Metal:FFB52E",0.067,5.237,0.137,4.342,10.504,4.277},
{"Paint:15958E",-0.605,6.173,0.082,11.19,9.507,11.436},
{"Paint:2CC8BE",-0.327,11.516,-0.169,7.72,3.041,7.44},
{"Neon:FFD04A",-0.44,9.62,0.093,3.225,1.72,3.135},
}
M.grow_viking = {
{"Paint:7A3E1C",0.067,4.493,0.137,4.342,9.013,4.277},
{"Paint:087969",0,7.725,0,9.24,10.51,9.24},
{"Paint:F4FAFF",0,8.445,0,10.422,9.71,7.392},
{"Era:E33755",0,5.795,0.192,8.684,7.672,9.068},
{"Metal:FFB52E",0,5.795,-0.298,9.31,7.672,8.287},
}
M.grow_ice = {
{"Gem:3E8BFF",0,6.483,0,9.24,12.993,9.24},
{"Era:36E7F9",0,8.445,0,7.392,9.71,7.392},
{"Paint:F4FAFF",0.268,7.709,0.11,10.085,11.957,10.46},
{"Neon:5FE8FF",-0.305,5.281,-0.439,10.568,7.572,9.807},
}
M.grow_dino = {
{"Paint:FFF3DC",-0.622,5.885,0,10.647,11.796,10.68},
{"Paint:7CCB3F",1.034,4.302,0.147,9.268,2.532,9.705},
{"Paint:2F9A57",0.446,4.302,-0.431,9.268,2.532,8.548},
{"Paint:E2355A",-0.599,10.355,0,10.892,3.954,11.06},
{"Neon:FFD04A",-0.79,11.876,0,4.731,1.119,4.964},
}
M.nook_grandpa = {
{"Paint:7A3E1C",0.129,2.131,-0.303,8.271,4.263,4.543},
{"Era:E33755",-1.83,2.63,-0.069,5.114,4.331,4.752},
{"Metal:FFB52E",0.292,2.765,0.603,7.5,5.56,3.577},
{"Paint:15958E",2.35,2.04,0.2,3.844,4.08,2.872},
{"Paint:FFF3DC",2.916,3.073,0.78,2.42,5.155,1.558},
}
M.nook_pirate = {
{"Paint:7A3E1C",-2.41,0.976,0.127,4.326,1.952,5.408},
{"Metal:FFB52E",-0.448,2.117,-0.097,8.351,4.247,5.949},
{"Paint:B0713A",-0.336,2.123,-0.085,8.229,3.786,5.692},
{"Paint:302857",0.473,2.087,0.429,6.673,4.175,4.515},
{"Neon:5FE8FF",-2.317,2.047,-0.945,3.022,0.904,2.059},
}
M.nook_castle = {
{"Paint:B0713A",0.173,1.54,0.006,7.284,3.08,3.763},
{"Metal:FFB52E",-0.199,2.716,0.218,8.064,5.452,4.169},
{"Paint:2B4FD6",-1,1.949,1.746,6.038,3.171,1.177},
{"Era:E33755",-0.854,3.057,0.341,5.708,3.776,4.035},
{"Paint:FFF3DC",0.71,3.9,-0.4,2.4,1.66,2.4},
}
M.nook_viking = {
{"Paint:6078A0",0.044,2.786,0.051,8.732,5.571,3.939},
{"Neon:47FFAB",-1.487,2.812,-0.788,4.665,3.876,2.268},
{"Metal:FFB52E",0.364,1.613,0.36,8.332,3.282,3.56},
{"Era:E33755",0.176,2.54,0.499,7.552,4.686,2.447},
{"Neon:FFD04A",2.776,3.349,0.195,2.454,2.609,2.394},
}
M.nook_samurai = {
{"Paint:302857",-0.068,2.205,0.173,8.642,4.41,3.235},
{"Neon:FFD04A",-0.057,3.44,0,8.354,1.96,1.628},
{"Era:E33755",-0.09,2.8,0.168,9.219,4.72,3.605},
{"Metal:FFB52E",-0.017,2.935,0.273,7.291,5.19,3.855},
{"Paint:FFF3DC",0,2.38,0.188,5.761,3.58,3.525},
}
M.nook_pharaoh = {
{"Paint:2CC8BE",-0.54,2.505,-0.341,6.813,5.01,3.368},
{"Metal:FFB52E",-0.264,2.935,0.072,8.472,5.663,4.286},
{"Paint:FFF3DC",-1.455,1.205,1.475,1.402,2.41,1.402},
{"Paint:15958E",1.64,0.34,0,4.195,0.68,3.747},
{"Paint:302857",1.389,3.776,1.031,1.864,0.853,0.6},
}
M.nook_atlantis = {
{"Paint:2CC8BE",-2.309,2.666,-1.004,3.094,5.332,3.108},
{"Metal:FFB52E",-2.29,2.714,-0.243,4.239,5.212,4.795},
{"Paint:FA5671",0.716,2.119,0.457,8.142,4.239,4.392},
{"Paint:FFD1DE",1.696,2.258,0.331,7.444,4.197,4.577},
{"Neon:FFF9CF",1.429,2.3,0.753,2.445,2.5,2.445},
}
M.nook_ice = {
{"Gem:3E8BFF",-0.97,2.014,-0.6,6.98,3.952,6.98},
{"Paint:F4FAFF",-0.502,2.165,-0.034,8.277,4.33,8.473},
{"Paint:302857",1.153,1.815,2.537,6.746,3.57,2.877},
{"Metal:FFB52E",2.893,1.34,2.482,1.925,2.68,1.795},
{"Era:E33755",3.04,2.07,2.05,2.06,0.342,2.06},
}
M.nook_dino = {
{"Paint:7A3E1C",0,0.679,0,8.22,1.359,8.22},
{"Paint:B0713A",0,0.95,0,8.82,1.938,8.73},
{"Paint:7CCB3F",0.005,2.968,0,9.161,4.724,9.62},
{"Paint:FFF3DC",0,3.232,0.66,6.722,4.674,3.5},
{"Paint:231C52",0,4.417,1.878,1.82,0.846,0.956},
}
M.nook_lava = {
{"Paint:645983",0.017,1.845,0,8.234,3.69,5.74},
{"Metal:FFB52E",-0.252,2.61,0,9.376,2.669,5.4},
{"Neon:FF6A1A",0.386,2.205,0.373,7.872,4.01,5.387},
{"Neon:FFD04A",0.201,3.279,0.527,6.965,2.894,4.812},
{"Paint:231C52",2.643,1.727,2.464,1.486,1.127,0.826},
}
M.nook_space = {
{"Paint:231C52",-0.318,1.863,-0.134,7.243,3.685,4.406},
{"Paint:FFF3DC",0.22,2.922,-0.148,8.591,5.845,4.561},
{"Paint:2CC8BE",0.627,2.575,-0.252,7.495,4.75,4.11},
{"Era:E33755",-1.633,4.983,-0.717,2.821,1.637,0.57},
{"Neon:5FE8FF",2.47,4.92,0.64,2.753,0.58,1.327},
}
M.pal_ticktock = {
{"Paint:C18B64",0,1.405,0.139,2.059,2.73,1.844},
{"Metal:FFB52E",0,1.782,-0.164,3.228,3.135,1.849},
{"Paint:FF8196",0,2.375,0.338,3.007,1.651,1.113},
{"Paint:FFF3DC",0,1.142,0.506,1.524,2.285,1.371},
{"Paint:20183C",0,1.27,0.966,1.432,1.93,0.596},
{"Paint:FF8196",0.759,0.96,-0.939,1.647,1.26,0.9,{{"swing",0,1,0,0,0.61,-0.54,0.36,1.1,0}}},
}
M.pal_parrot = {
{"Paint:E2355A",0,1.49,0.094,2.478,2.76,2.072},
{"Paint:FFF3DC",0,1.655,0.625,1.593,2.851,1.258},
{"Paint:20183C",0.004,2.502,0.186,2.73,1.695,2.107},
{"Metal:FFB52E",0.016,1.677,0.774,2.595,3.354,1.788},
{"Paint:21D6CF",0,0.69,-1.14,1.183,0.581,1.875,{{"swing",1,0,0,0,0.88,-0.49,0.23,1,0}}},
{"Paint:21D6CF",0,1.544,-0.746,2.534,1.216,1.401},
}
M.pal_dragonet = {
{"Paint:9095BB",0,1.47,0.277,2.178,2.94,2.526},
{"Paint:FFF3DC",0,1.714,0.061,4.119,3.298,2.345},
{"Paint:20183C",0,1.893,1.24,1.623,0.993,0.697},
{"Paint:BB4A82",0,1.779,-0.874,4.157,1.81,0.732},
{"Metal:FFB52E",0,2.542,-0.26,0.447,1.296,1.64},
{"Paint:9095BB",-0.438,0.701,-1.226,1.651,1.001,1.463,{{"swing",0,1,0,0,0.75,-0.72,0.36,1.1,0}}},
}
M.pal_raven = {
{"Paint:4746A1",0,1.49,0.094,2.478,2.76,2.072},
{"Neon:5FE8FF",0,1.514,-0.051,2.534,2.568,2.792},
{"Paint:FFF3DC",0,2.46,0.577,3.107,1.722,1.353},
{"Paint:20183C",0,2.392,0.212,2.05,1.476,2.054},
{"Metal:FFB52E",0,1.514,0.401,2.152,3.028,2.534},
{"Neon:5FE8FF",0,0.69,-1.14,1.183,0.581,1.875,{{"swing",1,0,0,0,0.88,-0.49,0.23,1,0}}},
}
M.pal_scarab = {
{"Metal:FFB52E",0,1.677,0.043,2.744,3.354,2.543},
{"Paint:3154C9",0,1.407,-0.057,2.856,2.626,2.605},
{"Neon:5FE8FF",-1.328,1.674,-0.472,1.611,1.635,0.438,{{"flap",0,0,1,-0.66,1.33,-0.15,-0.4,2,0}}},
{"Neon:5FE8FF",1.328,1.674,-0.472,1.611,1.635,0.438,{{"flap",0,0,1,0.66,1.33,-0.15,0.4,2,0}}},
{"Neon:5FE8FF",0,2.424,0.861,1.542,1.632,1.032},
{"Paint:20183C",0,1.935,1.192,1.474,0.653,0.342},
}
M.pal_mammoth = {
{"Paint:67CDFF",0,1.653,0.379,3.462,3.306,3.952},
{"Paint:A5F3FF",0,1.86,0.44,2.31,2.286,2.079},
{"Paint:F4FAFF",0,1.662,0.316,2.019,3.325,3.271},
{"Paint:FF8196",0,1.905,0.666,3.202,1.052,1.199},
{"Paint:20183C",0,1.587,1.76,1.598,1.492,1.049},
{"Paint:F4FAFF",0,0.876,-1.652,0.337,1.068,0.549,{{"swing",0,1,0,0,1.36,-1.44,0.36,1.1,0}}},
}
M.pal_raptor = {
{"Paint:54D979",0,1.693,0.39,2.132,2.876,2.461},
{"Paint:FFF3DC",0,1.363,0.311,1.95,2.725,2.572},
{"Paint:20183C",0,2.182,1.236,1.728,0.978,0.876},
{"Paint:19A392",0,1.472,0,2.214,2.121,1.95},
{"Paint:FF7137",0,2.893,-0.382,0.287,1.125,1.631},
{"Paint:54D979",0.588,1.368,-1.12,1.876,1.041,1.385,{{"swing",0,1,0,0,1.21,-0.524,0.36,1.1,0}}},
}
M.pal_nebula = {
{"Paint:6652D9",0,1.398,0.324,2.896,2.732,5.23},
{"Neon:92F5FF",0,0.838,1.047,5.287,1.676,3.66},
{"Paint:F4FAFF",0,1.498,2.691,2.086,0.729,0.5},
{"Paint:20183C",0,1.476,2.758,2.066,0.663,0.431},
{"Neon:FFD04A",0,2.461,0.812,2.584,1.945,4.132},
{"Neon:92F5FF",0,2.129,-2.266,2.974,1.437,1.414,{{"swing",1,0,0,0,1.613,-1.771,0.26,0.73,0}}},
}
M.train_engine = {
{"Metal:FFB52E",0,2.33,-7,8.44,3.784,3.666,{{"spin",1,0,0,0,2.33,-7,0.395,0,0}}},
{"Paint:20183C",0,6.5,-0.52,7.91,13,19.6},
{"Paint:D22748",0,6.101,0,9,11.721,22},
{"Metal:FFB52E",0,6.54,-0.004,8.91,12.92,21.831},
{"Paint:087E79",0,5.982,-1.382,8.52,9.261,18.52},
{"Metal:FFB52E",0,2.33,-1.97,8.44,3.784,3.666,{{"spin",1,0,0,0,2.33,-1.97,0.395,0,0}}},
{"Metal:FFB52E",0,2.33,2.96,8.44,3.784,3.666,{{"spin",1,0,0,0,2.33,2.96,0.395,0,0}}},
{"Metal:FFB52E",0,1.57,7.32,8.44,2.55,2.47,{{"spin",1,0,0,0,1.57,7.32,0.586,0,0}}},
{"Neon:FFEE97",0,7.209,-0.93,7.664,5.9,19.229},
{"Paint:FFF3DC",0,6.552,8.683,3.924,3.924,0.226},
}
M.train_car = {
{"Metal:FFB52E",0,1.313,-6.64,8.44,2.132,2.066,{{"spin",1,0,0,0,1.313,-6.64,0.701,0,0}}},
{"Paint:20183C",0,2.943,0,8.431,5.886,17.807},
{"Paint:D22748",0,3.005,0,8.926,5.608,18},
{"Metal:FFB52E",0,3.102,0,9,6.089,17.912},
{"Paint:087E79",0,3.545,0,8.8,4.828,17.59},
{"Metal:FFB52E",0,1.313,-3.746,8.44,2.132,2.066,{{"spin",1,0,0,0,1.313,-3.746,0.701,0,0}}},
{"Metal:FFB52E",0,1.313,3.746,8.44,2.132,2.066,{{"spin",1,0,0,0,1.313,3.746,0.701,0,0}}},
{"Metal:FFB52E",0,1.313,6.64,8.44,2.132,2.066,{{"spin",1,0,0,0,1.313,6.64,0.701,0,0}}},
{"Paint:BA6334",0,3.49,0,8.711,1.465,17.543},
{"Neon:FFEE97",0,5.439,0,8.596,1.132,17.71},
{"Paint:FFF3DC",0,3.897,0,1.31,1.31,17.641},
}
M.train_station = {
{"Paint:087E79",0,9.672,0,29.82,19.345,11.935},
{"Metal:FFB52E",0,8.385,0,30,15.848,12},
{"Paint:FFF3DC",0,6.926,0,29.853,12.57,11.943},
{"Paint:D22748",0,8.596,0,29.67,15.416,11.627},
{"Paint:2CC8BE",0,10.891,0,28.682,2.43,11.989},
{"Paint:20183C",0,9.858,0,26.695,6.399,11.618},
{"Neon:FFEE97",0,7.057,4.422,26.888,1.322,0.888},
{"Neon:FFD04A",0,19.462,0,1.65,1.65,0.409},
{"Metal:FFB52E",0,14.736,0,3.098,2.749,3.098,{{"swing",0,0,1,0,16.11,0,0.21,0.47,0}}},
{"Paint:20183C",0,14.049,0,0.244,1.68,0.244,{{"swing",0,0,1,0,16.11,0,0.21,0.47,0}}},
{"Paint:D22748",0,13.302,0,0.735,0.754,0.699,{{"swing",0,0,1,0,16.11,0,0.21,0.47,0}}},
}
M.giant_longneck = {
{"Paint:28B99B",-1.844,30,-1.446,22.343,60,71.689},
{"Paint:FFDD90",-1.337,30.223,0.002,20.869,54.092,74.576},
{"Paint:F86943",0.718,31.721,-1.844,11.076,50.105,53.726},
{"Paint:95EB58",-1.776,30.814,-0.402,23.461,47.793,51.381},
{"Paint:FFF3DC",-0.772,29.146,15.214,17.438,58.292,36.416},
{"Paint:20183C",0,56.601,34.134,8.805,2.933,4.818},
}
M.giant_mammoth = {
{"Paint:974131",0,19.668,0.424,39.067,39.336,67.525},
{"Paint:DB7334",0,25.386,-7.357,31.092,37.718,53.659},
{"Paint:FFBA60",0,22.5,0.207,23.008,45,37.648},
{"Paint:EE886D",0,30.826,6.651,36.518,12.733,5.745},
{"Paint:FFF3DC",0,23.787,20.446,46.465,20.378,17.582},
{"Paint:20183C",0,31.419,18.098,16.169,4.338,2.548},
}
M.giant_starwhale = {
{"Paint:6652D9",0,14.837,3.649,30.734,28.994,82.702},
{"Neon:92F5FF",0,18.216,11.597,27.427,36.431,64.846},
{"Neon:92F5FF",0,22.392,-36.347,31.562,15.641,17.306,{{"swing",1,0,0,0,17.118,-29.479,0.26,0.26,0}}},
{"Neon:92F5FF",-18.161,11.882,3.103,19.79,5.172,18.601,{{"flap",0,0,1,-9.764,12.396,8.71,-0.33,0.23,0}}},
{"Paint:20183C",0,15.983,35.481,26.426,3.205,3.184},
{"Neon:92F5FF",18.161,11.882,3.103,19.79,5.172,18.601,{{"flap",0,0,1,9.764,12.396,8.71,0.33,0.23,0}}},
}
M.pal_kitsune = {
{"Paint:F4FAFF",0,1.687,0.262,2.604,3.335,2.185},
{"Paint:20183C",0,1.359,1.151,1.46,1.558,0.513},
{"Paint:DE1840",0.002,1.597,0.136,2.112,3.194,1.926},
{"Metal:FFB52E",0,0.792,0.709,0.618,0.596,0.603},
{"Paint:DE1840",0,1.466,-1.145,3.902,2.204,1.332,{{"swing",0,1,0,0,0.539,-0.58,0.21,0.76,0}}},
{"Neon:FFE8A1",0,2.001,-1.424,4.897,2.514,0.782,{{"swing",0,1,0,0,0.539,-0.58,0.21,0.76,0}}},
}
M.pal_seahorse = {
{"Paint:14C9C0",0,1.776,0.352,1.786,2.597,2.038},
{"Gem:FFF1D7",0,2.019,0.158,1.46,2.735,1.747},
{"Paint:20183C",0,2.198,1.04,1.431,0.883,0.675},
{"Paint:FF5866",0,2.298,0.24,2.044,2.268,2.377},
{"Metal:FFB52E",0,1.439,-0.019,1.202,0.49,1.325},
{"Paint:14C9C0",0.468,0.551,-0.23,1.75,1.102,0.868,{{"swing",0,1,0,0,0.918,-0.23,0.38,0.86,0}}},
}
M.pal_salamander = {
{"Paint:594D77",0,1.201,-0.351,2.469,2.315,3.81},
{"Neon:FF6923",0.008,1.074,-0.144,2.786,2.149,3.055},
{"Neon:FFD04A",0,1.489,1.229,2.06,1.56,0.861},
{"Paint:20183C",0,1.583,1.488,1.97,1.253,0.443},
{"Neon:FF6923",0.89,1.69,-1.688,2.462,3.153,1.421,{{"swing",0,1,0,0,0.611,-1.16,0.155,1.1,0}}},
{"Neon:FFD04A",1.547,2.146,-2.01,0.542,1.051,1.156,{{"swing",0,1,0,0,0.611,-1.16,0.155,1.1,0}}},
}
M.pal_hologato = {
{"Paint:9160F4",-0.014,1.687,0.117,2.319,3.313,1.803},
{"Neon:5FE8FF",0,1.739,0.176,2.702,2.988,1.991},
{"Paint:20183C",0,2.292,0.289,2.631,1.822,1.736},
{"Neon:FF49C6",0,1.543,0.137,2.568,3.086,1.882},
{"Neon:5FE8FF",0.89,0.677,-0.97,1.93,0.989,0.945,{{"swing",0,1,0,0,0.652,-0.54,0.265,1.21,0}}},
{"Neon:FF49C6",1.712,1.146,-1.148,0.612,0.6,0.215,{{"swing",0,1,0,0,0.652,-0.54,0.265,1.21,0}}},
}
M.pal_boltpup = {
{"Paint:2677E9",0,1.571,-0.207,3.327,2.564,1.51},
{"Paint:F4FAFF",-0.008,1.372,0.091,2.795,2.743,2.174},
{"Paint:20183C",0,1.713,0.17,1.938,3.047,2.129},
{"Paint:FFB52E",0,1.338,0.317,3.583,2.382,1.596},
{"Neon:64FF87",0,2.585,0.22,1.378,1.632,1.593},
{"Paint:FFB52E",0,1.292,-1.332,0.423,1.12,0.899,{{"swing",0,0,1,0,0.833,-0.912,0.524,1.79,0}}},
}
M.pal_martian = {
{"Paint:20183C",0,1.318,0.052,1.984,2.636,2.088},
{"Paint:FF6043",0,1.724,0,2.294,2.867,2.294},
{"Paint:F4FAFF",0,1.42,0,2.3,2.535,2.3},
{"Paint:F4FAFF",0,1.087,0,3.412,0.529,0.288,{{"flap",1,0,0,0,1.083,0,0.38,1.54,0}}},
{"Glass:D8F2FF",0,2.072,0,2.712,2.712,2.712},
{"Paint:ADF654",0,1.999,0.077,2.154,2.136,1.627},
}
M.pal_eternal = {
{"Paint:F4FAFF",0,1.536,0.135,4.139,3.071,3.085},
{"Paint:20183C",0,2.383,1.539,1.155,0.541,0.282},
{"Metal:FFB52E",0,1.922,0.725,4.403,3.041,2.72},
{"Neon:5FE8FF",0,1.436,-0.12,4.34,2.298,2.861},
{"Neon:FF6AD0",0,1.549,-0.976,4.644,2.298,1.475},
{"Paint:F4FAFF",0,1.313,-1.56,1.523,1.369,1.205,{{"swing",1,0,0,0,0.725,-1.02,0.164,0.711,0}}},
}
M.ahead_a = {
{"Glass:50CCFF",0,0,0,83.08,83.08,6.08},
{"Metal:F3FBFF",0,0,0,83.98,83.98,7.2},
{"Neon:5FE8FF",0,0,0,82.2,82.2,8},
}
M.ahead_b = {
{"Paint:3476E8",0,0,0,67.2,67.2,2.4},
{"Gem:12E5FF",0,0,0,68.664,68.664,5.9},
}
M.ahead_c = {
{"Paint:7044C9",0,0,0,59.86,59.86,3.12},
{"Neon:FF309F",0,0,0,60.311,60.311,3.79},
}
M.ahead_disc = {
{"Paint:091550",0,0,0,55,55,1},
{"Paint:133BA2",0,0,0,43,43,1.12},
{"Paint:007CD8",0,0,0,31,31,1.24},
{"Paint:20D7EF",0,0,0,19,19,1.36},
}
M.ahead_swirl = {
{"Neon:5FE8FF",2.308,-1.594,0.077,47.186,45.742,3.501},
{"Neon:FF309F",-3.049,-0.651,0,43.36,45.227,2.64},
{"Neon:FFFFFF",0.078,-3.343,0,48.323,46.068,4.325},
}
M.grow_neon = {
{"Metal:F3FBFF",-0.462,5.997,0.396,9.576,11.994,9.357},
{"Neon:FF309F",0.567,6.216,-0.31,7.164,11.627,7.402},
{"Paint:7044C9",-0.462,7.504,0.396,9.399,13.107,9.18},
{"Neon:5FE8FF",-0.724,7.331,0.396,8.699,12.678,9.003},
{"Neon:FFFFFF",-0.462,11.374,0.396,9.373,7.293,9.153},
}
M.grow_robot = {
{"Metal:F3FBFF",-0.157,6.181,0.364,8.457,12.363,7.6},
{"Paint:3476E8",-0.115,6.253,0.406,8.576,11.7,7.948},
{"Metal:FFB52E",-0.198,7.451,-1.097,10.642,12.79,6.297},
{"Paint:FF7928",2.013,9.464,0.956,5.566,3.872,6.081},
}
M.grow_mars = {
{"Paint:FF7928",0,0.86,0,8.9,1.72,8.9},
{"Metal:F3FBFF",0,7.146,0,9.36,11.537,9.36},
{"Neon:5FE8FF",0,6.95,0,8.72,12.8,8.72},
{"Glass:91E8FF",0,7.19,0,8.94,11,8.94},
{"Paint:13C99F",0,5.978,0,6.527,8.725,6.527},
{"Neon:FFD04A",0,6.625,0,7.365,9.13,7.365},
{"Neon:FF309F",0,7.839,0,6.368,6.52,6.368},
}
M.grow_end = {
{"Metal:F3FBFF",0,6.635,0,5.1,13.27,5.1},
{"Metal:FFB52E",0.313,7.786,-0.297,9.198,14.767,9.953},
{"Paint:F4FAFF",0.327,9.847,-0.257,9.554,9.098,10.347},
{"Gem:12E5FF",0.269,7.335,-0.409,6.196,6.539,6.943},
}
M.nook_neon = {
{"Paint:7044C9",0,2.833,0,8.18,5.665,4.26},
{"Neon:5FE8FF",0,4.162,0.132,7.36,7.575,3.755},
{"Neon:FF309F",0,4.167,0,8.27,4.525,4.32},
{"Metal:F3FBFF",0,2.34,0,7.59,0.18,3.85},
{"Metal:FFB52E",0,4.49,1.26,6.58,1.63,0.58},
{"Neon:FFD04A",0,3.952,0,7.044,6.315,3.729},
{"Paint:F4FAFF",0,5.169,0.459,4.788,4.55,1.749},
{"Paint:FF7928",0.326,3.293,0.607,4.027,1.02,0.229},
{"Neon:FF6AD0",0,3.06,0.073,5.24,4.531,3.874},
{"Paint:231C52",0,6.46,0,2.64,2.64,0.46},
}
M.nook_robot = {
{"Paint:3476E8",0,3.155,0,7.18,6.31,3},
{"Metal:F3FBFF",0,3.259,0,6.9,5.988,3.17},
{"Paint:FF7928",-0.295,2.875,0,6.94,4.71,3.35},
{"Metal:FFB52E",0,2.12,0,7.94,0.46,3.68},
{"Paint:231C52",-0.363,4.72,0.908,2.463,1.46,0.724},
{"Neon:5FE8FF",-0.333,4.731,1.096,1.451,0.829,0.416},
{"Neon:FF309F",-0.51,6.36,0,0.486,0.5,0.491},
}
M.nook_mars = {
{"Paint:FF7928",0,2.728,0,5.92,4.436,4.84},
{"Metal:F3FBFF",0,3.022,0,5.7,5.485,5.3},
{"Paint:231C52",0,0.93,0,5.49,1.86,5.86},
{"Paint:3476E8",0,2.565,0,9.793,5.22,5.95},
{"Neon:FF309F",0,3.745,-1.86,3,4.63,1.24},
{"Neon:5FE8FF",0,3.218,1.964,3,3.576,1.033},
{"Metal:FFB52E",0,2.84,-0.21,10.143,1.48,3.748},
}
M.nook_end = {
{"Metal:F3FBFF",0,4.28,-0.285,6.82,8.56,1.85},
{"Metal:FFB52E",0,4.318,-0.035,7.96,8.152,2.749},
{"Paint:F4FAFF",0,2.352,-0.022,7.93,1.975,2.695},
{"Gem:12E5FF",0,6.14,-0.94,6.368,6.368,0.68},
}
M.icon_way = {
{"Metal:FFB52E",-0.441,0,0,1.3,1.765,0.659},
{"Paint:F4FAFF",0.439,0,0,1.3,1.765,0.659},
}
M.stall = {
{"Paint:914427",0,5.03,0.025,13,10.06,8.05},
{"Metal:FFB52E",0,6.997,0.195,15.18,12.585,9.89},
{"Paint:DA8040",0,5.165,0.063,12.9,8.55,7.745},
{"Paint:231C52",0,7.325,0.163,13.85,11.39,9.746},
{"Neon:5FE8FF",0,4.729,0.854,13.576,5.458,6.968},
{"Neon:FFD04A",0,8.83,1.404,12.88,7.679,7.128},
{"Paint:FFF3DC",0.621,8.8,0.195,8.523,8.455,9.348},
{"Era:FFFFFF",0,10,0.07,15.117,2.84,9.56},
{"Gem:FF3158",0,5.85,0.535,8.008,2.44,5.644},
{"Gem:23D67F",0.593,5.889,0.415,2.434,2.361,5.403},
}
M.lamp = {
{"Paint:231C52",0,8.34,0,3.5,16.68,3.68},
{"Metal:FFB52E",0,8.362,0,3.7,16.215,3.7},
{"Neon:5FE8FF",0,7.815,0,1.975,13.67,2.28},
{"Neon:FFD04A",0,15.09,0,3.82,4.8,0.72},
}
M.festoon = {
{"Paint:231C52",0,-1.575,0,20.073,3.301,0.337},
{"Metal:FFB52E",0,-2.2,0,19.99,4.219,0.58},
{"Era:FFFFFF",0,-2.147,0,19.911,4.139,0.136},
{"Neon:FFD04A",0,-2.841,0,14.21,1.98,0.86},
{"Paint:FFF3DC",0,-2.725,0,10.744,1.869,0.136},
}
M.tree = {
{"Paint:914427",-0.004,6.03,1.091,11.674,12.06,9.816},
{"Era:FFFFFF",0,11.86,0,12.966,10.48,11.624},
{"Metal:FFB52E",0.004,8.282,1.172,12.121,3.211,9.76},
{"Paint:FFF3DC",0.003,8.174,1.197,12.056,2.666,9.618},
{"Neon:FFD04A",0,10.322,-0.313,10.963,6.676,10.568},
}
M.board = {
{"Paint:231C52",0,9.782,0.383,19,15.965,2.366},
{"Metal:FFB52E",0,9.125,0,21.45,18.25,3.4},
{"Paint:FFF3DC",0,9.151,0.036,17.52,17.371,2.751},
{"Paint:3455A6",0,9.437,0,21.46,17.105,2.4},
{"Era:FFFFFF",0,8.485,0,21.21,15,1.75},
{"Neon:5FE8FF",0,8.415,0,20.84,14.57,3.22},
{"Neon:FFD04A",0,10.95,-0.009,20.5,13.56,2.388},
{"Metal:FFB52E",0,16.4,0.952,3.94,3.94,0.595,{{"spin",0,0,1,0,16.4,0.2,0.06,0,0}}},
}
M.clocktower = {
{"Paint:FFF3DC",0,16.58,0,12.177,33.16,12.177},
{"Paint:3455A6",0,17.307,0,11.66,33.095,11.66},
{"Metal:FFB52E",0,20.355,0,11.98,37.89,11.98},
{"Paint:231C52",0,21.703,0,11.318,37.013,11.318},
{"Paint:914427",0,5.785,4.01,3.18,5.169,0.18},
{"Neon:FFD04A",0,20.66,0,11.86,27.98,11.86},
{"Neon:5FE8FF",0,19.505,0,9.42,32.609,9.42},
{"Era:FFFFFF",0,34.44,0,11.455,9.32,11.455},
{"Neon:FFD04A",0,41.178,0,3.539,3.366,0.966,{{"spin",0,1,0,0,41,0,0.1,0,0}}},
}
M.bench = {
{"Paint:DA8040",0,3.348,-0.31,7.58,3.066,3.49},
{"Metal:FFB52E",0,2.38,-0.263,7.61,4.761,3.626},
{"Paint:231C52",0,2.189,-0.276,7.38,4.269,3.337},
{"Era:FFFFFF",0,3.241,-1.405,7.47,0.863,0.577},
}
M.fountain = {
{"Paint:FFF3DC",0,4.97,0,14.48,9.94,14.48},
{"Paint:3455A6",0,5.227,0,13.56,8.765,13.56},
{"Metal:FFB52E",0,5.672,0,14.58,10.455,14.58},
{"Gem:21BCFA",0,6.025,0,14,8.52,14},
{"Neon:5FE8FF",0,5.652,0,14.4,9.325,14.4},
{"Neon:FFD04A",0,7.68,0,7.125,4.3,7.125},
{"Metal:FFB52E",0,12.6,0,4.44,3.68,2.948,{{"spin",0,1,0,0,12.6,0,0.08,0,0}}},
{"Neon:5FE8FF",0,12.6,0,1.88,3.08,1.88,{{"spin",0,1,0,0,12.6,0,0.08,0,0}}},
}
M.orb = {
{"Gem:1575DD",0,0,0,0.944,0.954,0.944},
{"Neon:FFFFFF",0,0,0,0.78,0.78,1.005},
{"Metal:FFB52E",0,0,0,2.026,2.026,0.294,{{"spin",0,0,1,0,0,0,0.3,0,0}}},
{"Neon:5FE8FF",0,0,0.117,1.836,1.836,0.11,{{"spin",0,0,1,0,0,0,0.3,0,0}}},
{"Neon:5FE8FF",0.022,0,0,1.369,0.512,1.244,{{"spin",0,-0.939,0.343,0,0,0,0.4,0,0}}},
{"Neon:5FE8FF",0.009,0,0,1.345,0.68,1.164,{{"spin",0,-0.878,-0.479,0,0,0,-0.3,0,0}}},
}
M.pedestal_plain = {
{"Metal:FFB52E",0,0.85,0,7.58,1.7,7.58},
{"Paint:FFF3DC",0,0.903,0,7.58,1.595,7.58},
{"Paint:303071",0,1.17,0,7.254,1.06,7.254},
}
M.pedestal_amber = {
{"Paint:B63A19",0,1.05,0,7.66,2.1,7.66},
{"Metal:FFB52E",0,1.05,0,7.66,2.1,7.66},
{"Gem:FF7615",0,1.22,0,7.86,1.76,7.86},
{"Neon:FFF47A",0,1.361,0,7.74,1.477,7.74},
}
M.pedestal_crystal = {
{"Paint:3443B4",0,1.12,0,7.3,2.24,7.3},
{"Metal:DCE4F2",0,1.2,0,7.3,2.4,7.3},
{"Gem:3E8BFF",-0.233,1.242,0,7.908,2.516,7.945},
{"Gem:86DEFF",-0.226,1.227,0,7.774,2.371,7.627},
{"Neon:FFFFFF",-0.233,1.455,0,7.908,1.915,7.945},
}
M.pedestal_cosmic = {
{"Paint:272065",0,1.4,0,7.6,2.8,7.6},
{"Paint:7641DA",0,1.4,0,7.58,2.8,7.58},
{"Neon:5FE8FF",0,1.47,0,7.6,2.66,7.6},
{"Neon:FF6AD0",0,1.68,0,7.4,2.24,7.4},
{"Neon:5FE8FF",0,1.01,0.018,5.187,0.64,5.726,{{"bob",0,1,0,0,1,0,0.1,0.3,0}}},
{"Paint:7641DA",0,1.77,0.031,4.269,0.48,4.238,{{"bob",0,1,0,0,1.79,0,0.1,0.3,2}}},
{"Neon:FF6AD0",0.033,1.8,0.018,4.746,0.64,5.083,{{"bob",0,1,0,0,1.79,0,0.1,0.3,2}}},
{"Neon:5FE8FF",0.081,1.401,0,8.311,1.375,8.254,{{"spin",-0.159,0.987,0,0,1.4,0,0.22,0,0}}},
{"Neon:FF6AD0",-0.095,1.437,-0.068,8.308,1.777,7.252,{{"spin",-0.159,0.987,0,0,1.4,0,0.22,0,0}}},
{"Neon:FF6AD0",0,1.4,0.225,8.697,1.815,9.325,{{"spin",0.199,0.98,0,0,1.4,0,-0.15,0,0}}},
{"Neon:5FE8FF",-0.949,1.604,0.055,6.784,1.707,9.299,{{"spin",0.199,0.98,0,0,1.4,0,-0.15,0,0}}},
}
M.pedestal_paradox = {
{"Paint:191430",0,0.278,0,8.46,0.545,8.46,{{"spin",0,1,0,0,0,0,-0.05,0,0}}},
{"Neon:FF2295",0,0.278,0,8.46,0.545,8.46,{{"spin",0,1,0,0,0,0,-0.05,0,0}}},
{"Neon:5FE8FF",0,0.49,0,6.58,0.05,6.58,{{"spin",0,1,0,0,0,0,-0.05,0,0}}},
{"Neon:FF2295",0,2.978,0,8.3,0.615,8.3,{{"spin",0,1,0,0,2.95,0,0.06,0,0}}},
{"Paint:191430",0,2.978,0,8.6,0.615,8.6,{{"spin",0,1,0,0,2.95,0,0.06,0,0}}},
{"Neon:5FE8FF",0,3.028,0,8.6,0.515,8.6,{{"spin",0,1,0,0,2.95,0,0.06,0,0}}},
{"Paint:191430",0.041,1.59,-0.005,3.757,1.75,3.5,{{"spin",0,1,0,0,0,0,-0.16,0,0}}},
{"Neon:FF2295",-0.061,1.674,0.003,3.596,1.768,3.558,{{"spin",0,1,0,0,0,0,-0.16,0,0}}},
{"Paint:191430",-0.013,1.8,0,8.322,2.169,8.458,{{"spin",0,1,0,0,0,0,0.16,0,0}}},
{"Neon:5FE8FF",0.001,1.616,0,7.961,2.19,8.25,{{"spin",0,1,0,0,0,0,0.16,0,0}}},
}
M.column = {
{"Paint:FFF3DC",0,7.85,0,4.4,15.7,4.4},
{"Metal:FFB52E",0,7.575,0,4.4,14.99,4.4},
}
M.banner = {
{"Metal:FFB52E",0,-4.7,0,7.12,10.08,0.734},
{"Paint:303071",0,-4.325,-0.015,5.88,9.049,0.59},
{"Era:FFFFFF",0,-4.3,-0.015,4.8,8.6,0.59},
{"Neon:FFD04A",0,-3.64,0,1.32,1.32,0.744},
}
M.finial = {
{"Metal:FFB52E",0,2.435,0,2.925,4.87,3},
{"Metal:FFE171",0,3.791,0,3.804,3.618,1.56,{{"spin",0,1,0,0,3.6,0,0.12,0,0}}},
}
M.beam = {
{"Paint:FFF3DC",0,1.08,0,12.99,2.16,4.86},
{"Metal:FFB52E",0,1.265,0,13,2.47,5.1},
{"Paint:303071",0,1.24,0,12.977,1.88,5.02},
{"Gem:28CFFF",0,1.24,0,1.34,1.48,5.11},
}
M.rotunda = {
{"Paint:FFF3DC",0,8.26,0,21.4,16.52,21.4},
{"Metal:FFB52E",0,11.48,0,21.4,22.96,21.4},
{"Paint:303071",0,11.82,0,17.36,20.84,17.36},
{"Gem:28CFFF",0,12.065,0,18.44,19.93,18.44},
{"Glass:84EDFF",0,21.065,0,4.48,0.69,4.48},
{"Neon:FFD04A",0,24.178,0,3.538,3.365,1.06,{{"spin",0,1,0,0,24,0,0.1,0,0}}},
{"Metal:FFB52E",0,7.5,0,7.22,7.22,4.902,{{"spin",0,1,0,0,7.5,0,-0.08,0,0}}},
{"Neon:FF539A",0,7.5,0,6.58,6.58,2.56,{{"spin",0,1,0,0,7.5,0,-0.08,0,0}}},
}
M.portal_base = {
{"Paint:FFF3DC",0,14.5,0,81.192,29,70.315},
{"Paint:231C52",0,14.721,0,79.28,28.801,68.658},
{"Metal:FFB52E",0,15.163,0,81.617,27.945,70.682},
{"Gem:2FB4FF",0,14.762,0,76.299,28.825,67.334},
{"Metal:FFB52E",17.5,12.5,0,2.31,16.74,16.672,{{"spin",1,0,0,17.5,12.5,0,0.05,0,0}}},
{"Metal:FFB52E",-17.5,12.5,0,2.31,16.74,16.672,{{"spin",-1,0,0,-17.5,12.5,0,-0.05,0,0}}},
{"Gem:2FB4FF",36,28,0,2.715,4.92,2.715,{{"bob",0,1,0,36,28,0,0.8,0.25,0}}},
{"Gem:2FB4FF",18,28,31.177,3.709,4.92,3.709,{{"bob",0,1,0,18,28,31.177,0.8,0.25,1.047}}},
{"Gem:2FB4FF",-18,28,31.177,3.709,4.92,3.709,{{"bob",0,1,0,-18,28,31.177,0.8,0.25,2.094}}},
{"Gem:2FB4FF",-36,28,0,2.715,4.92,2.715,{{"bob",0,1,0,-36,28,0,0.8,0.25,3.142}}},
{"Gem:2FB4FF",-18,28,-31.177,3.709,4.92,3.709,{{"bob",0,1,0,-18,28,-31.177,0.8,0.25,4.189}}},
{"Gem:2FB4FF",18,28,-31.177,3.709,4.92,3.709,{{"bob",0,1,0,18,28,-31.177,0.8,0.25,5.236}}},
{"Gem:359CFF",1.326,67.748,-0.34,104.464,25.846,108.545,{{"spin",0,1,0,0,66,0,0.012,0,0}}},
{"Gem:A46BFF",1.95,83.748,0.34,115.217,25.846,117.855,{{"spin",0,1,0,0,82,0,-0.009,0,0}}},
}
M.portal_a = {
{"Paint:FFF3DC",0,0,0,84,84,6.5},
{"Metal:FFB52E",0,0,0,85.08,85.08,8.14},
{"Paint:231C52",0,0.031,0,81.644,81.581,8.44},
{"Gem:1471E9",0,0,0,79.399,79.399,10.642},
{"Neon:FFFFFF",0,0,0,77.805,77.805,10.74},
}
M.portal_b = {
{"Paint:231C52",0,0,0,69.58,69.58,4.4},
{"Metal:FFB52E",0,-0.029,0,65.02,65.619,4.86},
{"Neon:FFD04A",0,0,0,68.58,68.58,5.2},
{"Paint:FFF3DC",0,0,0,68.928,68.928,5.2},
}
M.portal_c = {
{"Metal:FFB52E",0,0,0,60.38,60.38,4},
{"Paint:231C52",0,0,1.98,55.48,55.48,0.26},
{"Gem:FF286B",0,0,1.781,55.08,55.08,1.643},
{"Paint:FFF3DC",0,0,0,59.024,59.024,4},
{"Gem:2FB4FF",0,0,0.301,55.599,55.599,4.603},
}
M.portal_swirl = {
{"Neon:8046FF",0,0,-1.235,53.408,53.408,1.815},
{"Neon:317AFF",0,0,-0.98,50.869,50.869,1.358},
{"Neon:5FE8FF",0,0,-0.11,48.871,48.871,0.982},
{"Neon:FFFFFF",1.194,0.599,0.774,41.101,42.497,1.432},
{"Neon:FF6AD0",0,0,0.125,48.468,48.468,0.747},
{"Neon:E297FF",0,0,0.35,41.902,41.902,0.564},
{"Neon:FFD04A",-0.502,-0.471,1.15,49.974,49.82,0.657},
}
M.portal_disc = {
{"Paint:101458",0,0,0,55,55,1.06},
{"Paint:192790",0,0,0,46.6,46.6,1.12},
{"Paint:2F37BE",0,0,0,36,36,1.18},
{"Paint:5348DC",0,0,0,24.4,24.4,1.24},
{"Paint:8961FF",0,0,0,14.6,14.6,1.3},
{"Paint:CDA0FF",0,0,0,7.4,7.4,1.36},
}
M.bag_1 = {
{"Paint:FFA438",0,1.843,0.073,2.954,3.687,2.898},
{"Paint:D95323",0,1.843,-0.073,2.954,3.687,2.898},
{"Neon:FFD04A",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:FFD04A",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Paint:00D8C7",0,2.499,0.241,2.032,1.574,1.908},
{"Paint:FFF3DC",0.057,1.761,0.045,2.968,2.701,3.104},
{"Metal:FFB52E",0,1.34,1.528,1.16,1.164,0.275},
{"Paint:231C52",0,1.347,1.567,0.939,0.936,0.114},
{"Paint:FF2557",0.043,1.246,-0.127,2.954,0.799,2.76},
}
M.bag_2 = {
{"Paint:DA4926",0,1.843,0.073,3.477,3.687,2.898},
{"Paint:8F213B",0,1.843,0,3.191,3.687,3.084},
{"Neon:FFD04A",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:FFD04A",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Metal:FFB52E",0,1.99,0.053,3.323,2.591,3.361},
{"Paint:FFF3DC",0,1.951,1.318,2.463,2.32,0.661},
{"Paint:231C52",0,1.348,1.616,1.019,1.015,0.128},
{"Paint:00D8C7",0,1.14,0.409,3.522,0.391,0.262},
}
M.bag_3 = {
{"Paint:FF2557",0,1.843,0.073,2.954,3.687,2.898},
{"Paint:A00E57",0,1.843,-0.004,3.026,3.687,3.035},
{"Neon:FFD04A",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:FFD04A",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Metal:FFB52E",0,1.685,0.11,3.023,3.611,3.259},
{"Neon:FFD04A",0,2.368,-0.084,3.052,2.261,2.903},
{"Gem:FF3158",0,1.419,0.012,3.256,1.983,3.279},
{"Paint:FFF3DC",0,1.496,1.541,1.228,1.229,0.165},
{"Paint:231C52",0,1.5,1.592,1.131,1.126,0.154},
}
M.bag_4 = {
{"Paint:2A62E8",0,1.843,0.073,2.954,3.687,2.898},
{"Gem:12CFFF",0.184,1.889,-0.117,3.762,3.975,3.497},
{"Neon:5FE8FF",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:5FE8FF",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Metal:DCE4F2",0,1.665,0.145,3.023,3.651,3.33},
{"Neon:5FE8FF",0,1.709,0,3.491,3.579,3.604},
{"Paint:231C52",0,1.498,1.56,1.228,1.231,0.181},
{"Gem:86DEFF",-0.166,1.81,-0.089,3.59,3.817,3.75},
{"Neon:5FE8FF",-0.352,1.907,0.202,3.369,0.828,3.877,{{"spin",0,1,0,0,2.05,0,0.1,0,0}}},
{"Gem:86DEFF",0.352,2.281,-0.469,3.369,0.651,2.535,{{"spin",0,1,0,0,2.05,0,0.1,0,0}}},
}
M.bag_5 = {
{"Paint:802AFF",0,1.843,0.073,2.954,3.687,2.898},
{"Paint:231C52",0,1.843,0.064,3.026,3.687,3.173},
{"Neon:FF6AD0",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:FF6AD0",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Metal:FFB52E",0,1.695,0.145,3.023,3.591,3.33},
{"Neon:FF6AD0",0,1.963,0.046,3.256,3.07,3.349},
{"Neon:FFFFFF",0.037,1.566,0,3.073,1.41,3.037},
{"Neon:A66BFF",0.042,1.603,-0.018,2.999,0.778,2.931},
{"Metal:FFB52E",0.201,1.35,0,4.666,1.672,4.156,{{"spin",-0.199,0.936,0.29,0,1.35,0,0.07,0,0}}},
{"Neon:A66BFF",0,1.35,0,4.567,1.672,4.452,{{"spin",-0.199,0.936,0.29,0,1.35,0,0.07,0,0}}},
{"Gem:B05CFF",2.078,1.752,0.124,0.589,0.6,0.596,{{"spin",-0.199,0.936,0.29,0,1.35,0,0.07,0,0}}},
{"Neon:5FE8FF",-2.078,0.948,-0.124,0.42,0.416,0.407,{{"spin",-0.199,0.936,0.29,0,1.35,0,0.07,0,0}}},
{"Neon:FFD04A",0,0.723,2.025,0.25,0.269,0.289,{{"spin",-0.199,0.936,0.29,0,1.35,0,0.07,0,0}}},
}
M.bag_6 = {
{"Paint:7612DB",0,1.843,0.073,2.954,3.687,2.898},
{"Paint:B440FF",0,1.843,-0.004,3.026,3.687,3.035},
{"Neon:FFD04A",0,3.505,0,1,0.54,1,{{"bob",0,1,0,0,3.5,0,0.09,0.5,0}}},
{"Neon:FFD04A",-0.072,4.048,-0.05,1.114,0.677,1.006,{{"spin",0,1,0,0,3.7,0,0.16,0,0}}},
{"Metal:FFB52E",0,2.131,0.113,3.09,4.542,3.394},
{"Neon:FFD04A",0,2.533,1.094,1.853,1.157,0.213},
{"Paint:FFF3DC",0,2.106,0.034,3.166,2.571,3.234},
{"Gem:FF3158",0,2.472,0.001,3.256,4.089,3.258},
{"Paint:231C52",0,2.093,0.35,2.04,2.307,2.74},
{"Neon:5FE8FF",0,3.864,0,2.46,0.691,2.46},
{"Neon:FFD04A",0,2.32,0.437,3.817,0.981,3.305,{{"spin",0,1,0,0,2.3,0,0.09,0,0}}},
{"Gem:FF3158",0,2.3,-0.523,3.828,0.926,3.374,{{"spin",0,1,0,0,2.3,0,0.09,0,0}}},
}
M.tent_pole = {
{"Paint:231C52",0,0.521,0,3.42,1.358,7.47},
{"Metal:FFB52E",0,8.916,0,3.47,17.582,7.475},
{"Neon:5FE8FF",0,0.669,0,2.648,0.609,2.784},
{"Paint:FFF3DC",0,8.45,0,1.076,14.64,1.076},
{"Paint:FF2557",0,8.45,0,1.076,14.64,1.076},
{"Paint:2A62E8",0,16.89,0,1.38,1.38,0.64},
{"Neon:FFD04A",0,16.946,0,1.117,1.062,0.881},
}
M.tent_awning = {
{"Era:FFFFFF",0,1.276,0,14,4.249,9.306},
{"Paint:FFF3DC",0,1.276,0,13.976,4.249,9.306},
{"Metal:FFB52E",0,1.269,0,14.038,4.685,9.478},
{"Paint:FF2557",0,1.414,0,14,4.063,9.391},
{"Neon:FFD04A",0,0.58,0,12.255,0.255,9.555},
{"Metal:FFB52E",-4.6,1.09,0,0.875,2.723,0.92,{{"swing",1,0,0,-4.6,2.4,0,0.16,0.22,-4.6}}},
{"Neon:FFD04A",-4.6,0.745,0,1.3,1.39,1.3,{{"swing",1,0,0,-4.6,2.4,0,0.16,0.22,-4.6}}},
{"Paint:FFF3DC",-4.6,0.8,0,1.169,0.696,1.35,{{"swing",1,0,0,-4.6,2.4,0,0.16,0.22,-4.6}}},
{"Metal:FFB52E",0,1.09,0,0.875,2.723,0.92,{{"swing",1,0,0,0,2.4,0,0.16,0.22,0}}},
{"Gem:FF3158",0,0.745,0,1.3,1.39,1.3,{{"swing",1,0,0,0,2.4,0,0.16,0.22,0}}},
{"Paint:FFF3DC",0,0.8,0,1.169,0.696,1.35,{{"swing",1,0,0,0,2.4,0,0.16,0.22,0}}},
{"Metal:FFB52E",4.6,1.09,0,0.875,2.723,0.92,{{"swing",1,0,0,4.6,2.4,0,0.16,0.22,4.6}}},
{"Neon:FFD04A",4.6,0.745,0,1.3,1.39,1.3,{{"swing",1,0,0,4.6,2.4,0,0.16,0.22,4.6}}},
{"Paint:FFF3DC",4.6,0.8,0,1.169,0.696,1.35,{{"swing",1,0,0,4.6,2.4,0,0.16,0.22,4.6}}},
}
M.tent_top = {
{"Paint:FF2557",0,3.175,0,15.259,10.09,15.259},
{"Metal:FFB52E",0,5.355,0,15.449,15.068,15.449},
{"Paint:FFF3DC",0,3.175,0,15.259,10.09,15.259},
{"Neon:FFD04A",0,0,0,15.436,0.322,15.436},
{"Paint:2A62E8",0,3.264,0,14.748,9.63,14.748},
{"Paint:2A62E8",1.953,11.225,0,3.971,2.335,0.204,{{"swing",0,1,0,0,11.4,0,0.28,0.35,0}}},
{"Neon:FFD04A",1.6,11.37,0,2.268,1.487,0.342,{{"swing",0,1,0,0,11.4,0,0.28,0.35,0}}},
}
M.tent_flags = {
{"Metal:FFB52E",0,-1.587,0.005,14.041,3.266,0.11},
{"Paint:FF2557",0,-1.648,0,14.033,3.083,0.056},
{"Neon:FFD04A",0,-1.606,0,13.446,2.161,0.102},
{"Paint:802AFF",0,-1.558,0,10.811,1.62,0.056},
{"Paint:FFF3DC",0,-1.856,0,10.265,1.482,0.102},
{"Paint:2A62E8",0,-2.026,0,7.567,1.595,0.056},
{"Paint:00D8C7",0,-2.322,0,4.406,1.552,0.056},
}
M.voyage_ship = {
{"Paint:C98438",0,1.05,0,4.1,1.9,4.1},
{"Paint:8A5320",0,1,0,4.266,1.073,4.266},
{"Paint:FF4F9A",0,6.418,0,10.563,10.011,10.563},
{"Metal:FFB52E",0,9.315,0,10.283,14.729,10.283},
{"Paint:FFF1CF",0,8.25,0,9.943,15.5,9.943},
{"Neon:FFD04A",0,6.287,0,10.183,11.318,10.967},
{"Paint:7A3BFF",0,10.7,0,9.943,10.6,9.943},
{"Gem:FF3158",0,16.95,0,0.68,0.68,0.68},
{"Paint:FFF1CF",-3.36,1.919,0,2.72,1.738,0.3,{{"swing",0,0,1,-2.05,1.6,0,-0.16,0.7,0}}},
{"Paint:16C7B7",-3.006,1.939,0,1.992,1.068,0.38,{{"swing",0,0,1,-2.05,1.6,0,-0.16,0.7,0}}},
{"Paint:FFF1CF",3.36,1.919,0,2.72,1.738,0.3,{{"swing",0,0,1,2.05,1.6,0,0.16,0.7,0}}},
{"Paint:16C7B7",3.006,1.939,0,1.992,1.068,0.38,{{"swing",0,0,1,2.05,1.6,0,0.16,0.7,0}}},
{"Metal:FFB52E",0,17.3,0,0.139,1.6,0.16,{{"swing",0,1,0,0,16.9,0,0.3,0.5,0}}},
{"Paint:FF4F9A",1.014,17.726,0,1.948,0.892,0.14,{{"swing",0,1,0,0,16.9,0,0.3,0.5,0}}},
}
M.voyage_dock = {
{"Paint:2A2370",0,0.35,0,11.2,0.7,11.2},
{"Metal:FFB52E",0,3.93,0,10.84,6.86,10.84},
{"Paint:2F8BFF",0,0.74,0,9.6,0.16,9.6},
{"Paint:FFF1CF",-0.21,3.459,0,9.896,5.429,7},
{"Neon:FFD04A",-0.906,2.523,0,9.612,3.426,7.8},
{"Paint:B0713A",0,1.675,0,7.568,1.95,7.568},
{"Paint:D9A65B",0,1.886,0,9.345,0.795,9.345},
{"Paint:7A3E1C",-4.9,3.7,-1.6,0.506,6.2,0.506},
{"Paint:FF4F9A",-0.817,4.29,-1.843,9.827,4.42,2.256},
{"Paint:16C7B7",-5.183,4.793,-1.137,2.738,1.171,1.837},
{"Paint:C98438",4.2,1.35,-2.6,2.15,1.3,2.044},
{"Paint:8A5320",4.2,1.485,-2.6,2.281,1.33,2.175},
}
M.voyage_chest = {
{"Paint:7A3BFF",0,1.45,0,5,2.3,3.2},
{"Metal:FFB52E",0,1.567,0,5.94,3.254,4.08},
{"Gem:2FB4FF",-2.322,1.45,1.644,0.68,0.68,0.527},
{"Gem:23D67F",2.322,1.45,1.644,0.68,0.68,0.527},
{"Neon:FFD04A",0,2.55,0,4.4,0.2,2.7},
}
M.voyage_lid = {
{"Paint:7A3BFF",0,0.583,1.72,5,1.166,3.24},
{"Metal:FFB52E",0,0.216,1.84,5.46,2.132,3.8},
{"Neon:FFD04A",0,0.536,3.149,1.346,2.096,1.563},
}
M.icon_voyage = {
{"Paint:C98438",0,0.21,0,0.82,0.38,0.82},
{"Paint:8A5320",0,0.2,0,0.853,0.215,0.853},
{"Paint:FF4F9A",0,1.284,0,2.113,2.002,2.113},
{"Metal:FFB52E",0,1.863,0,2.057,2.946,2.057},
{"Paint:FFF1CF",0,1.65,0,1.989,3.1,1.989},
{"Neon:FFD04A",0,1.257,0,2.037,2.264,2.193},
{"Paint:7A3BFF",0,2.14,0,1.989,2.12,1.989},
{"Gem:FF3158",0,3.39,0,0.136,0.136,0.136},
}
M.guardian_face = {
{"Paint:6A46E8",0,0.633,-0.321,9.396,9.864,6.756},
{"Paint:160F3C",0.001,0.139,2.039,6.695,9.269,3.271},
{"Paint:9A7BFF",0,-0.202,2.725,8.293,3.796,3.845},
{"Metal:FFB52E",0.431,3.752,1.158,11.976,12.504,5.376},
{"Paint:17C9BC",0.384,6.65,-0.293,11.272,5.293,1.638},
{"Gem:FF3158",0.259,5.77,1.464,10.307,4.254,3.639},
{"Paint:3A2596",0,0.2,-0.2,9.4,2,2},
{"Neon:FFD04A",0,0.268,-0.2,9.824,1.28,1.346},
{"Paint:FFEFC8",0,0.861,2.83,3.92,7.867,1.618},
{"Gem:2FB4FF",-1.825,4.838,2.011,1.83,0.979,0.748},
}
M.guardian_eyes = {
{"Gem:FF9A1E",0,0.5,2.75,6.207,2.419,1.397},
{"Neon:FFD04A",0,0.5,3.148,5.949,2.168,0.364},
{"Paint:160F3C",0,0.5,3.387,4.94,1.456,0.378},
{"Paint:FFEFC8",-0.418,1,3.466,4.174,0.34,0.408},
}
M.guardian_brow = {
{"Metal:FFB52E",-0.005,2.017,2.68,7.901,2.558,2.572},
}
M.guardian_jaw = {
{"Paint:6A46E8",0,-1.595,1.689,6.795,3.582,4.365},
{"Paint:FFEFC8",0,-0.92,2.86,3.78,0.84,0.94},
{"Paint:FFC65A",0.001,-3.507,2.381,5.801,3.934,1.672},
{"Metal:FFB52E",0,-3.767,2.681,4.379,4.254,1.672},
}
M.guardian_left = {
{"Paint:6A46E8",2.138,0,-0.489,4.015,4.887,5.716},
{"Paint:9A7BFF",0.328,0.66,1.249,5.343,7.191,3.681},
{"Metal:FFB52E",1.047,0.098,0.502,6.692,6.451,5.452},
{"Gem:FF3158",-0.294,2.373,3.077,0.592,0.6,0.489},
{"Gem:2FB4FF",-0.294,-0.757,3.077,0.592,0.6,0.489},
{"Paint:17C9BC",2.827,-0.125,-1.253,3.276,3.067,1.319},
}
M.guardian_right = {
{"Paint:6A46E8",-2.138,0,-0.489,4.015,4.884,5.715},
{"Paint:9A7BFF",-0.328,0.659,1.247,5.343,7.191,3.684},
{"Metal:FFB52E",-1.047,0.098,0.502,6.692,6.451,5.452},
{"Gem:FF3158",0.294,2.373,3.077,0.592,0.6,0.489},
{"Gem:2FB4FF",0.294,-0.757,3.077,0.592,0.6,0.489},
{"Paint:17C9BC",-2.827,-0.125,-1.253,3.276,3.067,1.319},
}
M.time_hand = {
{"Metal:FFB52E",0,0,-11.235,4.315,0.98,25.87},
{"Paint:2A1A66",0,0,-10.96,2.991,0.96,24.421},
{"Paint:17C9BC",0,0,-11.708,1.788,0.98,20.297},
{"Paint:FFF0C9",0,0,-13.9,2.16,0.8,2.16},
{"Gem:FF3158",0,0,-13.9,1.37,2.032,1.44},
{"Neon:FFD04A",0,0,0,3.64,1.61,3.64},
{"Gem:FF9A1E",0,0,-10.6,0.72,2.153,21.92},
{"Gem:2FB4FF",0,0.36,-13.8,3.9,0.4,4.8},
}
M.sky_1 = {
{"Paint:4A2BB0",0,50.506,71.855,186.66,82.446,28.043},
{"Paint:9A3BC4",0,43.624,75.603,182.604,69.089,38.072},
{"Paint:F0457E",0,35.566,76.468,178.548,53.381,42.336},
{"Paint:FF7D4D",0,28.669,77.709,174.492,40.826,47.353},
{"Paint:FFB63D",0,19.218,76.637,170.573,27.446,47.656},
{"Metal:FFB52E",0,52.595,77.188,187.697,83.987,41.067},
{"Gem:FF9A1E",0,56.479,78.159,113.478,62.93,34.714},
{"Gem:FF3158",0,91.189,59.261,5.2,5.2,5.2},
{"Neon:FFD04A",0,43.477,85.591,30.928,28.522,15.26},
{"Paint:231C52",0,41.969,81.246,11.089,6.094,3.218},
{"Paint:FF7A8A",0,41.18,81.695,18.039,1.82,1.131},
{"Paint:FFE9A8",-6.582,58.033,73.408,132.582,47.658,19.211},
{"Paint:FFD3C2",-2.045,28.465,82.033,117.023,32.345,27.454},
}
M.sky_2 = {
{"Paint:151B5C",0,50.506,72.21,186.66,82.446,28.753},
{"Paint:1F2F8A",0,44.395,74.713,182.604,70.631,36.292},
{"Paint:2450B8",0,37.189,77.391,178.548,56.626,44.182},
{"Paint:1E86B0",0,29.045,77.849,174.492,41.793,47.633},
{"Paint:27B79B",0,19.122,76.637,170.573,27.255,47.656},
{"Metal:FFB52E",0,52.595,71.226,187.697,83.987,29.141},
{"Gem:FF9A1E",0,76.846,63.399,113.478,22.197,5.194},
{"Gem:FF3158",0,91.189,59.261,5.2,5.2,5.2},
{"Paint:4DF0A8",-1.731,54.314,68.88,152.738,16.118,45.226},
{"Paint:6BE3FF",0.276,63.328,61.988,137.226,15.326,39.288},
{"Paint:B58CFF",2.212,70.794,58.422,129.111,13.091,39.613},
{"Paint:FFF0B8",0.275,42.153,85.134,37.44,36.438,20.526},
{"Paint:231C52",10.175,41.826,81.946,5.694,3.563,2.196},
{"Paint:FF7A8A",11.52,38.673,83.518,3.456,1.846,1.133},
{"Paint:E9F4FF",-0.036,62.01,73.92,140.29,44.184,22.703},
{"Paint:A9C8F2",-1.688,20.807,82.303,113.072,11.32,13.979},
}
M.sky_3 = {
{"Paint:2B1070",0,50.506,71.146,186.66,82.446,26.624},
{"Paint:5A22B8",0,44.441,74.939,182.604,70.723,36.745},
{"Paint:A034D6",0,36.592,77.014,178.548,55.433,43.429},
{"Paint:F0479E",0,28.158,77.6,174.492,40.223,47.135},
{"Paint:FF86BE",0,19.279,76.637,170.573,27.569,47.656},
{"Metal:FFB52E",0,52.595,76.611,187.697,83.987,39.912},
{"Gem:FF9A1E",0,76.846,63.399,113.478,22.197,5.194},
{"Gem:FF3158",0,91.189,59.261,5.2,5.2,5.2},
{"Paint:38D6E8",0,41.213,81.133,26.039,26.08,25.97},
{"Paint:FFF3B0",15.029,37.011,78.84,53.125,31.756,22.698},
{"Paint:FF9ED2",0,42.27,80.657,26.355,13.066,25.044},
{"Paint:7C5CFF",0,36.453,83.276,24.241,12.199,23.117},
{"Paint:FFD1EC",0,41.213,81.133,47.845,39.517,36.013},
{"Paint:231C52",0,35.442,69.951,8.119,4.461,2.356},
{"Paint:FF7A8A",0,34.877,70.309,13.207,1.333,0.828},
{"Paint:FFB52E",-45.636,49.191,72.791,7.151,7.199,7.188},
{"Paint:FFF6E0",1.207,36.704,77.65,90.211,26.942,16.99},
{"Paint:7CFF9E",45.411,47.463,74.068,8.736,8.8,8.776},
{"Paint:FFE27A",-6.375,58.426,73.874,131.769,43.094,25.37},
}
M.sky_4 = {
{"Paint:6E1C5E",0,50.506,71.541,186.66,82.446,27.415},
{"Paint:B8323F",0,44.551,74.844,182.604,70.944,36.554},
{"Paint:EE6A1F",0,36.785,77.085,178.548,55.819,43.569},
{"Paint:FFA51F",0,28.275,77.67,174.492,40.71,47.275},
{"Paint:FFD24A",0,19.404,76.637,170.573,27.817,47.656},
{"Metal:FFB52E",0,52.595,77.724,187.697,83.987,42.139},
{"Gem:FF9A1E",0,57.061,78.149,113.478,61.766,34.694},
{"Gem:FF3158",-0.435,66.745,70.412,6.069,54.087,27.502},
{"Neon:FFD04A",0,42.861,84.223,33.9,31.093,15.492},
{"Paint:FFF0C9",0,42.8,84.086,28.2,26.084,12.397},
{"Paint:231C52",0,42.067,83.733,24.778,21.126,10.514},
{"Paint:FFF0B0",-4.005,58.462,75.039,137.01,42.861,22.9},
{"Paint:FFE2B0",1.051,26.556,82.855,116.789,27.15,26.295},
}
M.owner_halo = {
{"Metal:FFB52E",0.004,0.011,0,2.168,0.421,2.161,{{"spin",0,1,0,0,0,0,-0.035,0,0}}},
{"Gem:28E8FF",0,0.064,0,2.091,0.321,2.091,{{"spin",0,1,0,0,0,0,-0.035,0,0}}},
{"Gem:9850FF",0.973,0.087,-0.256,0.278,0.38,0.478,{{"spin",0,1,0,0,0,0,-0.035,0,0}}},
{"Metal:FFB52E",0,0,0,3.034,0.89,3.034,{{"spin",0,1,0,0,0,0,0.035,0,0}}},
{"Paint:FFE463",0,0.006,0,3.4,0.438,3.4,{{"spin",0,1,0,0,0,0,0.035,0,0}}},
{"Gem:FF389E",0,0,0,3.088,0.723,3.088,{{"spin",0,1,0,0,0,0,0.035,0,0}}},
{"Gem:28E8FF",0,0,0,2.674,0.569,2.674,{{"spin",0,1,0,0,0,0,0.035,0,0}}},
}
M.owner_dial = {
{"Metal:FFB52E",0,0.04,0,9,0.08,9,{{"spin",0,1,0,0,0,0,0.012,0,0}}},
{"Gem:28E8FF",0,0.069,0,8.093,0.101,8.093,{{"spin",0,1,0,0,0,0,0.012,0,0}}},
{"Paint:231C52",0,0.06,0,8.6,0.08,8.6,{{"spin",0,1,0,0,0,0,0.012,0,0}}},
{"Gem:FF389E",0,0.069,0,8.34,0.101,8.34,{{"spin",0,1,0,0,0,0,0.012,0,0}}},
{"Paint:FFE463",0,0.059,0,8.132,0.08,8.132,{{"spin",0,1,0,0,0,0,0.012,0,0}}},
{"Metal:FFB52E",0.654,0.075,-0.611,2.917,0.05,2.722,{{"spin",0,1,0,0,0,0,-0.075,0,0}}},
{"Gem:28E8FF",0.62,0.09,-0.578,2.665,0.06,2.487,{{"spin",0,1,0,0,0,0,-0.075,0,0}}},
{"Metal:FFB52E",-0.466,0.015,-0.253,2.829,0.05,1.7,{{"spin",0,1,0,0,0,0,-0.006,0,0}}},
{"Gem:FF389E",-0.425,0.03,-0.246,2.531,0.06,1.493,{{"spin",0,1,0,0,0,0,-0.006,0,0}}},
{"Metal:FFB52E",0,0.065,0,0.74,0.09,0.74},
{"Gem:9850FF",0,0.092,0,0.68,0.056,0.68},
}
M.owner_shard_1 = {
{"Metal:FFB52E",0,0,0,1.64,0.962,0.594},
{"Paint:A1FAFF",0,0,0,1.493,0.644,0.384},
{"Gem:28E8FF",0,0,0,1.427,0.78,0.356},
{"Paint:6433CD",0,0,0,0.593,0.856,0.608},
{"Gem:FF389E",0,0,0,0.592,1.07,0.296},
}
M.owner_shard_2 = {
{"Metal:FFB52E",0,0,0,0.625,0.616,0.362},
{"Gem:9850FF",0,0,0.001,1.064,1.064,0.297},
{"Gem:28E8FF",0,0,0,0.59,0.59,0.55},
{"Gem:FF389E",0,0,0,0.554,0.554,0.094},
{"Paint:A1FAFF",0,0,0,0.188,0.188,0.574},
}
M.owner_shard_3 = {
{"Metal:FFB52E",0,-0.033,0,1.189,0.961,0.404},
{"Paint:6433CD",0,-0.332,0,0.908,0.2,0.33},
{"Gem:FF389E",0,-0.045,0,1.363,0.624,0.672},
{"Gem:28E8FF",0,0.064,0,0.794,0.899,0.438},
{"Paint:231C52",0,-0.136,0,0.366,0.53,0.452},
{"Paint:A1FAFF",0,-0.078,0,0.18,0.11,0.658},
}
M.owner_plinth = {
{"Paint:231C52",0,1.3,0,12.94,2.6,12.94},
{"Metal:FFB52E",0,7.491,0,15.721,14.656,13},
{"Paint:6433CD",0,7.287,0.162,12.03,13.335,12.125},
{"Gem:28E8FF",0,6.852,0.086,15.132,12.838,12.812},
{"Paint:FFE463",0,7.466,0.368,15.154,13.489,12.035},
{"Gem:FF389E",0,7.762,-1.382,11.844,13.338,9.08},
{"Gem:9850FF",0,5.79,1.191,10.787,1.281,1.422},
{"Paint:A1FAFF",0,6.15,1.502,9.64,1.12,0.224},
}
M.icon_owner = {
{"Metal:FFB52E",0,0,0.005,1.785,1.64,0.928},
{"Paint:6433CD",0,-0.347,-0.066,1.47,0.704,0.704},
{"Gem:FF389E",0,0.362,0.034,2,0.621,0.607},
{"Gem:28E8FF",0,-0.395,-0.027,1.228,0.486,0.884},
{"Paint:231C52",-0.044,-0.333,0.267,0.688,0.687,0.206},
}
M.icon_shop = {
{"Paint:8C39FF",0.004,-0.512,0.133,1.645,0.764,1.15},
{"Metal:FFB52E",0.004,-0.141,0.13,1.8,1.537,1.291},
{"Paint:FFDC36",-0.066,-0.332,0.203,1.195,0.879,1.185},
{"Paint:FF2657",0,0.392,-0.009,1.96,1.034,1.573},
{"Paint:FFFAE6",0,0.242,0.008,1.247,1.317,1.496},
{"Paint:FF7816",-0.071,-0.362,0.586,0.79,0.79,0.263},
}
M.icon_menu = {
{"Paint:2755F6",0.02,0.005,-0.061,1.921,1.63,1.029},
{"Gem:22DCFF",-0.03,-0.017,0.077,1.9,1.605,0.996},
{"Paint:FFFAE6",-0.439,0.032,0.082,0.792,1.232,0.46},
{"Paint:FFDC36",0.567,-0.03,0.432,0.237,1.447,0.28},
}
M.icon_pets = {
{"Paint:8C39FF",0.01,0,-0.063,1.932,1.959,0.819},
{"Paint:FF2657",-0.019,-0.01,0.085,1.913,1.939,0.774},
{"Paint:FFFAE6",-0.12,0.459,0.265,1.535,0.701,0.4},
{"Paint:FFDC36",-0.195,-0.472,0.234,0.539,0.523,0.22},
}
M.icon_season = {
{"Paint:8C39FF",0,-0.39,-0.121,1.635,1.181,1.479},
{"Paint:231C52",0,-0.243,-0.014,1.746,0.894,1.655},
{"Paint:FF2657",0,0.272,-0.07,1.847,0.441,1.604},
{"Paint:FFDC36",0.007,0.004,0.034,1.525,1.951,1.676},
{"Paint:FFFAE6",-0.12,0.03,0.353,1.175,1.48,0.518},
{"Metal:FFB52E",-0.144,0.008,0.301,0.903,1.537,0.978},
}
M.icon_train = {
{"Gem:22DCFF",-0.276,0,0,1.066,1.692,1.143},
{"Metal:FFB52E",-0.233,0,0,1.438,1.96,1.425},
{"Paint:231C52",0.007,0,0,1.891,1.64,1.398},
{"Paint:FFDC36",-0.322,-0.011,0.368,0.67,1.259,0.619},
{"Paint:FFFAE6",-0.313,0.021,0.448,0.711,1.356,0.213},
{"Paint:48F554",0.515,0.041,0.367,0.85,1.387,0.226},
}
M.icon_bag = {
{"Paint:8C39FF",0,-0.217,-0.076,1.676,1.346,1.669},
{"Metal:FFB52E",0,0.025,0.097,1.501,1.696,1.765},
{"Paint:231C52",0,-0.255,0.117,1.342,1.164,1.669},
{"Paint:FFFAE6",-0.09,-0.379,0.79,0.715,0.714,0.161},
{"Paint:FFDC36",-0.001,0.126,-0.398,1.178,1.327,1.165},
{"Gem:22DCFF",-0.064,0.17,0.35,1.27,1.44,0.66},
}
M.icon_settings = {
{"Paint:231C52",0,0,-0.046,1.896,1.96,0.94},
{"Paint:FFFAE6",-0.031,0.007,0.081,1.811,1.535,0.852},
{"Gem:22DCFF",-0.282,-0.653,0.067,0.576,0.61,0.382},
{"Paint:FFDC36",0.399,-0.036,0.325,0.576,0.61,0.382},
{"Paint:FF2657",-0.57,0.631,0.129,0.576,0.61,0.382},
}
M.icon_lock = {
{"Metal:FFB52E",0.005,0,-0.037,1.631,1.96,1.21},
{"Paint:FFDC36",-0.081,-0.326,0.07,1.48,1.124,1.143},
{"Paint:231C52",-0.166,-0.387,0.385,0.362,0.566,0.278},
{"Paint:FFFAE6",-0.607,-0.024,0.219,0.177,0.349,0.142},
}
M.icon_check = {
{"Paint:00A96A",0.011,0.002,-0.075,1.939,1.516,0.961},
{"Paint:48F554",-0.032,-0.015,0.113,1.897,1.489,0.884},
{"Paint:FFFAE6",-0.231,0.205,0.199,1.214,0.555,0.457},
}
M.icon_fire = {
{"Paint:BF1148",0,0,-0.295,1.439,1.959,0.585},
{"Paint:FF2657",0.005,0.016,-0.025,1.419,1.927,0.528},
{"Paint:FF7816",0.026,-0.172,0.135,1.048,1.411,0.486},
{"Paint:FFDC36",0.037,-0.392,0.327,0.628,0.836,0.418},
{"Paint:FFFAE6",0.001,-0.532,0.533,0.152,0.255,0.11},
}
M.icon_rocket = {
{"Paint:FFFAE6",0.189,0.156,0,1.219,1.295,1.184},
{"Paint:FF2657",0,0.016,-0.044,1.813,1.928,0.779},
{"Metal:FFB52E",0.105,0.013,0.01,1.373,1.496,1.041},
{"Paint:231C52",-0.008,-0.058,0.01,1.068,1.134,0.945},
{"Gem:22DCFF",0.195,0.161,0.01,0.496,0.535,1.141},
{"Paint:FF7816",-0.445,-0.625,0.11,0.654,0.711,0.473},
}
M.icon_gem = {
{"Gem:22DCFF",0,-0.016,0,1.96,1.52,1.919},
{"Gem:7DFAFF",-0.073,0.447,-0.023,1.814,0.594,1.873},
{"Paint:2755F6",0,0.221,0,1.96,0.307,1.919},
{"Gem:1986FF",0,-0.02,0,1.96,1.513,1.919},
{"Paint:FFFAE6",-0.408,0.51,0.603,0.414,0.534,0.231},
}
M.icon_star = {
{"Paint:FF7816",0.019,0.003,-0.109,1.91,1.954,1.043},
{"Paint:FFDC36",-0.042,-0.019,0.149,1.864,1.921,0.964},
{"Paint:FFFAE6",-0.337,0.098,0.311,0.348,0.415,0.207},
{"Metal:FFB52E",0.102,0.028,-0.328,1.002,1.042,0.483},
}
M.icon_crown = {
{"Paint:FFDC36",0.018,-0.021,0.021,1.713,1.492,1.736},
{"Paint:FF2657",-0.049,-0.486,-0.058,1.629,0.47,1.63},
{"Metal:FFB52E",0.01,0,0.003,1.86,1.609,1.905},
{"Gem:22DCFF",0,-0.049,-0.008,1.887,0.703,1.932},
{"Paint:FFFAE6",0.007,0.017,0,1.87,0.4,1.96},
}
M.icon_power = {
{"Paint:F36A27",0,-0.002,-0.027,1.96,1.793,0.905},
{"Paint:FFB440",0.007,0.008,0.151,1.932,1.781,0.658},
{"Paint:2755F6",-0.653,0.231,-0.029,0.582,0.314,0.752},
{"Paint:FFDC36",-0.624,0.248,0.337,0.235,0.237,0.098},
{"Paint:FFFAE6",0.118,-0.089,0.375,0.457,0.203,0.097},
}
M.icon_bolt = {
{"Paint:FF7816",0.009,0,-0.055,1.28,1.96,0.825},
{"Paint:FFDC36",-0.025,-0.009,0.084,1.247,1.93,0.768},
{"Paint:FFFAE6",-0.223,0.345,0.194,0.521,0.898,0.293},
}
M.icon_infinity = {
{"Metal:FFB52E",0,0,0,1.96,1.292,0.727},
{"Paint:FFFAE6",-0.01,0.004,0.101,1.675,0.735,0.26},
{"Paint:FFDC36",-0.015,-0.001,0.202,1.696,0.723,0.222},
}
M.icon_paradox = {
{"Paint:231C52",0.014,0.005,-0.027,1.933,1.933,0.747},
{"Paint:FF2657",0.012,-0.454,0.086,1.843,1.035,0.666},
{"Paint:FFFAE6",-0.048,-0.026,0.193,1.409,1.399,0.528},
{"Paint:8C39FF",0.042,0.019,-0.109,1.659,1.058,0.697},
{"Gem:22DCFF",-0.058,0.426,0.123,1.843,1.035,0.666},
{"Paint:FFDC36",0.004,0,0.006,0.285,0.493,0.21},
}
M.icon_potion_cash = {
{"Paint:48F554",0,-0.169,-0.096,1.588,1.621,1.576},
{"Paint:00A96A",-0.029,-0.143,0.129,1.035,1.355,1.223},
{"Metal:FFB52E",0.102,0.062,0.122,1.001,1.439,1.417},
{"Paint:FF7816",0.026,0.11,0.147,1.026,1.729,1.251},
{"Paint:FFDC36",-0.069,0.066,0.2,1.336,1.828,1.368},
{"Paint:FFFAE6",-0.204,-0.099,0.565,1.02,0.639,0.577},
}
M.icon_potion_luck = {
{"Paint:8C39FF",0,-0.169,-0.1,1.587,1.622,1.575},
{"Paint:00A96A",-0.022,-0.142,0.155,1.034,1.355,1.305},
{"Metal:FFB52E",-0.161,0.677,-0.159,0.881,0.594,0.885},
{"Paint:FFDC36",0.042,0.065,0.191,1.335,1.829,1.392},
{"Paint:FFFAE6",-0.246,-0.201,0.564,0.922,0.585,0.572},
{"Paint:48F554",-0.035,-0.245,0.765,0.947,0.947,0.144},
}
M.icon_world_luck = {
{"Paint:2755F6",-0.039,0,0,1.606,1.619,1.605},
{"Paint:48F554",0.082,0.024,-0.012,1.792,1.318,1.683},
{"Metal:FFB52E",-0.039,0,0,1.85,0.835,1.807},
{"Paint:00A96A",0.523,-0.16,0.57,0.913,1.006,0.38},
{"Paint:FFFAE6",-0.106,0.137,0.378,1.748,0.958,0.809},
{"Paint:FFDC36",0.547,-0.118,0.715,0.191,0.199,0.138},
}
M.icon_trail = {
{"Paint:8C39FF",0,0,-0.05,1.96,1.811,0.448},
{"Gem:22DCFF",-0.336,-0.28,-0.11,1.222,1.077,0.316},
{"Paint:48F554",-0.332,-0.196,-0.108,1.164,1.07,0.309},
{"Paint:FFDC36",0.036,0.123,0.008,1.836,1.532,0.531},
{"Paint:FF2657",-0.323,-0.028,-0.104,1.052,1.055,0.296},
{"Paint:FFFAE6",-0.25,0.324,0.031,1.229,0.361,0.479},
}
M.icon_cash_1 = {
{"Paint:00A96A",0,0,-0.02,1.96,1.429,0.995},
{"Paint:48F554",-0.01,-0.012,0.034,1.91,1.38,0.909},
{"Paint:FFDC36",0.009,0.025,0.033,0.726,1.273,0.968},
{"Paint:FF7816",-0.042,-0.037,0.349,0.628,0.626,0.22},
{"Metal:FFB52E",-0.052,-0.048,0.411,0.499,0.496,0.152},
{"Paint:FFFAE6",-0.055,-0.052,0.43,0.454,0.185,0.119},
}
M.icon_cash_2 = {
{"Paint:48F554",0,0,-0.105,1.725,1.96,1.736},
{"Paint:00A96A",0.052,0.022,0.252,1.296,1.846,1.161},
{"Metal:FFB52E",0.095,-0.066,0.212,1.074,1.348,1.421},
{"Paint:FFDC36",0.067,-0.351,0.665,1.187,0.952,0.616},
{"Paint:FF7816",-0.045,-0.351,0.765,0.977,0.971,0.194},
{"Paint:FFFAE6",-0.02,-0.322,0.65,1.453,0.464,0.605},
}
M.icon_cash_3 = {
{"Paint:8C39FF",-0.115,-0.091,0,1.479,1.17,1.96},
{"Metal:FFB52E",0.142,-0.092,0.372,1.372,1.059,1.207},
{"Paint:231C52",0.109,-0.093,0.392,1.164,0.949,1.08},
{"Paint:48F554",0.275,-0.008,0.189,0.991,0.898,0.555},
{"Paint:FFDC36",0.367,0.054,0.27,0.975,1.244,0.843},
}
M.icon_medal_1 = {
{"Paint:FF2657",-0.021,0.248,-0.072,1.019,1.464,0.444},
{"Paint:FFFAE6",-0.033,0.333,0.076,0.819,1.198,0.391},
{"Metal:FFB52E",0,-0.226,-0.033,1.498,1.509,0.623},
{"Paint:231C52",-0.026,-0.241,0.081,1.199,1.214,0.405},
{"Paint:FFDC36",-0.03,-0.243,0.125,1.3,1.369,0.439},
}
M.icon_medal_2 = {
{"Paint:2755F6",0.086,0.215,-0.069,1.044,1.53,0.475},
{"Paint:FFFAE6",0.079,0.577,0.037,0.839,0.719,0.296},
{"Metal:DCE4F2",0,-0.262,0,1.55,1.436,0.675},
{"Paint:231C52",-0.027,-0.288,0.081,1.234,1.133,0.386},
{"Gem:22DCFF",-0.044,-0.298,0.158,0.177,0.895,0.199},
}
M.icon_medal_3 = {
{"Paint:8C39FF",-0.016,0.261,-0.092,0.991,1.439,0.425},
{"Paint:FFFAE6",-0.03,0.605,-0.003,0.796,0.662,0.272},
{"Metal:FF8939",0,-0.247,0,1.341,1.466,0.656},
{"Paint:231C52",-0.018,-0.277,0.083,1.066,1.127,0.397},
}
M.icon_comet = {
{"Paint:2755F6",-0.118,-0.139,-0.108,1.627,1.681,1.111},
{"Gem:22DCFF",-0.019,-0.036,0.013,1.665,1.753,1.096},
{"Paint:FFFAE6",0.097,0.104,0.007,1.669,1.753,1.206},
{"Paint:FFDC36",-0.256,0.09,0.225,0.544,1.371,0.877},
}
M.icon_statue = {
{"Paint:231C52",0,0,-0.007,1.85,1.96,1.58},
{"Paint:9CB8EF",-0.014,-0.032,0.039,1.729,1.687,1.454},
{"Paint:FFFAE6",-0.158,0.112,0.559,0.779,0.109,0.216},
{"Paint:FF2657",-0.109,-0.159,0.481,1.098,0.128,0.276},
{"Metal:FFB52E",0,0.331,0,1.851,1.091,1.612},
{"Gem:22DCFF",-0.149,0.63,0.701,0.287,0.496,0.209},
}
M.icon_clock = {
{"Metal:FFB52E",-0.02,0.013,0.01,1.44,1.934,0.744},
{"Paint:231C52",0,-0.182,-0.016,1.502,1.595,0.733},
{"Paint:FFFAE6",-0.032,-0.238,0.076,1.15,1.147,0.317},
{"Gem:22DCFF",-0.036,-0.238,0.1,1.349,0.387,0.275},
}
M.icon_vase = {
{"Paint:2755F6",-0.03,-0.053,0.002,1.268,1.848,1.273},
{"Metal:FFB52E",0,0,0,1.763,1.96,1.392},
{"Paint:231C52",-0.035,0.05,0,0.579,0.525,1.463},
{"Paint:FFDC36",-0.035,0.05,0,0.407,0.411,1.537},
{"Gem:22DCFF",-0.036,0.039,0,1.349,0.498,1.352},
}
M.icon_train_car = {
{"Paint:231C52",-0.01,-0.417,0,1.813,1.077,1.96},
{"Paint:FF2657",-0.015,-0.194,0.022,1.809,1.403,1.893},
{"Paint:2755F6",0.071,0.031,-0.025,1.698,1.222,1.816},
{"Gem:22DCFF",0.295,0.167,-0.33,0.891,0.447,0.84},
{"Metal:FFB52E",-0.029,-0.136,0.046,1.721,1.252,1.749},
{"Paint:FFDC36",-0.281,0.259,0.402,0.963,1.393,1.027},
}
M.icon_stop = {
{"Paint:BF1148",0,0,-0.08,1.96,1.96,0.865},
{"Paint:FFFAE6",-0.037,-0.014,0.099,1.864,1.882,0.826},
{"Paint:FF2657",-0.038,-0.022,-0.026,1.691,1.667,0.957},
{"Metal:FFB52E",-0.092,-0.198,0.349,0.175,0.304,0.127},
}
M.icon_sprout = {
{"Paint:A34A24",0,-0.71,0,1.774,0.54,1.071},
{"Paint:FFDC36",0.043,0.094,0.176,1.328,1.772,0.678},
{"Paint:00A96A",0.067,0.028,-0.103,1.629,1.538,0.408},
{"Paint:48F554",0.061,0.246,0.054,1.604,1.086,0.386},
{"Paint:FFFAE6",-0.077,0.26,0.142,0.857,0.766,0.202},
}
M.icon_target = {
{"Paint:231C52",-0.013,-0.135,0.001,1.814,1.69,0.975},
{"Metal:FFB52E",0.012,-0.112,0.121,1.814,1.693,0.779},
{"Paint:FF2657",-0.101,-0.166,-0.056,1.479,1.478,0.324},
{"Paint:FFFAE6",-0.1,-0.165,-0.051,1.17,1.168,0.227},
{"Gem:22DCFF",0.687,0.518,0.364,0.408,0.925,0.341},
{"Paint:FFDC36",-0.11,-0.13,-0.463,0.803,0.764,0.144},
}
M.icon_vip = {
{"Paint:8C39FF",0,-0.453,0,1.403,1.053,1.351},
{"Gem:22DCFF",-0.059,0.205,-0.009,1.286,0.932,1.334},
{"Paint:FF2657",0,0.001,0,1.403,0.644,1.351},
{"Paint:FFFAE6",0,-0.183,0,1.434,1.594,1.351},
{"Paint:FFDC36",0.007,0.482,0.038,1.037,0.897,1.045},
{"Metal:FFB52E",-0.001,0.496,0.024,1.105,0.968,1.187},
}

return Meshes
