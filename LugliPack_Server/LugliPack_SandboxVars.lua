SandboxVars = {
    VERSION = 6,
    -- Changing this also sets the "Population Multiplier" in Advanced Zombie Options. Default = Normal
    -- 1 = Insane
    -- 2 = Very High
    -- 3 = High
    -- 4 = Normal
    -- 5 = Low
    -- 6 = None
    Zombies = 4,
    -- How zombies are distributed across the map. Default = Urban Focused
    -- 1 = Urban Focused
    -- 2 = Uniform
    Distribution = 1,
    -- Controls whether some randomization is applied to zombie distribution.
    ZombieVoronoiNoise = true,
    -- How frequently new zombies are added to the world. Default = None
    -- 1 = High
    -- 2 = Normal
    -- 3 = Low
    -- 4 = None
    ZombieRespawn = 4,
    -- Zombie allowed to migrate to empty cells.
    ZombieMigrate = true,
    -- Default = 1 Hour, 30 Minutes
    -- 1 = 15 Minutes
    -- 2 = 30 Minutes
    -- 3 = 1 Hour
    -- 4 = 1 Hour, 30 Minutes
    -- 5 = 2 Hours
    -- 6 = 3 Hours
    -- 7 = 4 Hours
    -- 8 = 5 Hours
    -- 9 = 6 Hours
    -- 10 = 7 Hours
    -- 11 = 8 Hours
    -- 12 = 9 Hours
    -- 13 = 10 Hours
    -- 14 = 11 Hours
    -- 15 = 12 Hours
    -- 16 = 13 Hours
    -- 17 = 14 Hours
    -- 18 = 15 Hours
    -- 19 = 16 Hours
    -- 20 = 17 Hours
    -- 21 = 18 Hours
    -- 22 = 19 Hours
    -- 23 = 20 Hours
    -- 24 = 21 Hours
    -- 25 = 22 Hours
    -- 26 = 23 Hours
    -- 27 = Real-time
    DayLength = 4,
    StartYear = 1,
    -- Month in which the game starts. Default = July
    -- 1 = January
    -- 2 = February
    -- 3 = March
    -- 4 = April
    -- 5 = May
    -- 6 = June
    -- 7 = July
    -- 8 = August
    -- 9 = September
    -- 10 = October
    -- 11 = November
    -- 12 = December
    StartMonth = 7,
    -- Day of the month in which the games starts.
    StartDay = 9,
    -- Hour of the day in which the game starts. Default = 9 AM
    -- 1 = 7 AM
    -- 2 = 9 AM
    -- 3 = 12 PM
    -- 4 = 2 PM
    -- 5 = 5 PM
    -- 6 = 9 PM
    -- 7 = 12 AM
    -- 8 = 2 AM
    -- 9 = 5 AM
    StartTime = 2,
    -- Whether the time of day changes naturally, or it's always day/night. Default = Normal
    -- 1 = Normal
    -- 2 = Endless Day
    -- 3 = Endless Night
    DayNightCycle = 1,
    -- Whether weather changes or remains at a single state. Default = Normal
    -- 1 = Normal
    -- 2 = No Weather
    -- 3 = Endless Rain
    -- 4 = Endless Storm
    -- 5 = Endless Snow
    -- 6 = Endless Blizzard
    ClimateCycle = 1,
    -- Whether fog occurs naturally, never occurs, or is always present. Default = Normal
    -- 1 = Normal
    -- 2 = No Fog
    -- 3 = Endless Fog
    FogCycle = 1,
    -- How long after the default start date (July 9, 1993) that plumbing fixtures (eg. sinks) stop being infinite sources of water. Default = 0 - 30 Days
    -- 1 = Instant
    -- 2 = 0 - 30 Days
    -- 3 = 0 - 2 Months
    -- 4 = 0 - 6 Months
    -- 5 = 0 - 1 Year
    -- 6 = 0 - 5 Years
    -- 7 = 2 - 6 Months
    -- 8 = 6 - 12 Months
    -- 9 = Disabled
    WaterShut = 2,
    -- How long after the default start date (July 9, 1993) that the world's electricity turns off for good. Default = 14 - 30 Days
    -- 1 = Instant
    -- 2 = 14 - 30 Days
    -- 3 = 14 Days - 2 Months
    -- 4 = 14 Days - 6 Months
    -- 5 = 14 Days - 1 Year
    -- 6 = 14 Days - 5 Years
    -- 7 = 2 - 6 Months
    -- 8 = 6 - 12 Months
    -- 9 = Disabled
    ElecShut = 2,
    -- How long alarm batteries can last for after the power shuts off. Default = 0 - 30 Days
    -- 1 = Instant
    -- 2 = 0 - 30 Days
    -- 3 = 0 - 2 Months
    -- 4 = 0 - 6 Months
    -- 5 = 0 - 1 Year
    -- 6 = 0 - 5 Years
    AlarmDecay = 2,
    -- How long after the default start date (July 9, 1993) that plumbing fixtures (eg. sinks) stop being infinite sources of water. Min: -1 Max: 2147483647 Default: 14
    WaterShutModifier = 14,
    -- How long after the default start date (July 9, 1993) that the world's electricity turns off for good. Min: -1 Max: 2147483647 Default: 14
    ElecShutModifier = 14,
    -- How long alarm batteries can last for after the power shuts off. Min: -1 Max: 2147483647 Default: 14
    AlarmDecayModifier = 14,
    -- Any food that can rot or spoil. Min: 0.00 Max: 4.00 Default: 0.80
    FoodLootNew = 0.3,
    -- All other items that can be read, including books, fliers, and newspapers. Min: 0.00 Max: 4.00 Default: 0.60
    LiteratureLootNew = 0.3,
    -- Books that provide skill XP multipliers. Min: 0.00 Max: 4.00 Default: 0.60
    SkillBookLoot = 0.3,
    -- Items that teach recipes. Min: 0.00 Max: 4.00 Default: 0.60
    RecipeResourceLoot = 0.3,
    -- Medicine, bandages and first aid tools. Min: 0.00 Max: 4.00 Default: 0.60
    MedicalLootNew = 0.3,
    -- Fishing Rods, Tents, camping gear etc. Min: 0.00 Max: 4.00 Default: 0.60
    SurvivalGearsLootNew = 0.3,
    -- Canned and dried food, beverages. Min: 0.00 Max: 4.00 Default: 0.60
    CannedFoodLootNew = 0.3,
    -- Weapons that are not tools in other categories. Min: 0.00 Max: 4.00 Default: 0.60
    WeaponLootNew = 0.3,
    -- Also includes weapon attachments. Min: 0.00 Max: 4.00 Default: 1.20
    RangedWeaponLootNew = 0.48,
    -- Loose ammo, boxes and magazines. Min: 0.00 Max: 4.00 Default: 0.60
    AmmoLootNew = 0.5,
    -- Vehicle parts and the tools needed to install them. Min: 0.00 Max: 4.00 Default: 0.60
    MechanicsLootNew = 0.3,
    -- Everything else. Also affects foraging for all items in Town/Road zones. Min: 0.00 Max: 4.00 Default: 0.80
    OtherLootNew = 0.3,
    -- All wearable items that are not containers. Min: 0.00 Max: 4.00 Default: 0.60
    ClothingLootNew = 0.3,
    -- Backpacks and other wearable/equippable containers, eg. cases. Min: 0.00 Max: 4.00 Default: 0.60
    ContainerLootNew = 0.3,
    -- Keys for buildings/cars, key rings, and locks. Min: 0.00 Max: 4.00 Default: 0.40
    KeyLootNew = 0.16,
    -- VHS tapes and CDs. Min: 0.00 Max: 4.00 Default: 0.60
    MediaLootNew = 0.3,
    -- Spiffo items, plushies, and other collectible keepsake items eg. Photos. Min: 0.00 Max: 4.00 Default: 0.60
    MementoLootNew = 0.3,
    -- Items that are used in cooking, including those (eg. knives) which can be weapons. Does not include food. Includes both usable and unusable items. Min: 0.00 Max: 4.00 Default: 0.60
    CookwareLootNew = 0.3,
    -- Items and weapons that are used as ingredients for crafting or building. This is a general category that does not include items belonging to other categories such as Cookware or Medical. Does not include Tools. Min: 0.00 Max: 4.00 Default: 0.60
    MaterialLootNew = 0.3,
    -- Items and weapons which are used in both animal and plant agriculture, such as Seeds, Trowels, or Shovels. Min: 0.00 Max: 4.00 Default: 0.60
    FarmingLootNew = 0.3,
    -- Items and weapons which are Tools but don't fit in other categories such as Mechanics or Farming. Min: 0.00 Max: 4.00 Default: 0.60
    ToolLootNew = 0.3,
    -- <BHC> [!] It is recommended that you DO NOT change this. [!] <RGB:1,1,1>   Can be used to adjust the number of rolls made on loot tables when spawning loot. Will not reduce the number of rolls below 1. Can negatively affect performance if set to high values. It is highly recommended that this not be changed. Min: 0.10 Max: 100.00 Default: 1.00
    RollsMultiplier = 1.0,
    -- A comma-separated list of item types that won't spawn as ordinary loot.
    LootItemRemovalList = "",
    -- If enabled, items on the Loot Item Removal List, or that have their rarity set to 'None', will not spawn in randomised world stories.
    RemoveStoryLoot = false,
    -- If enabled, items on the Loot Item Removal List, or that have their rarity set to 'None', will not spawn worn by, or attached to, zombies.
    RemoveZombieLoot = false,
    -- If greater than 0, the spawn of loot is increased relative to the number of nearby zombies,  with the effect multiplied by this number. Min: 0 Max: 20 Default: 0
    ZombiePopLootEffect = 0,
    -- Min: 0.00 Max: 0.20 Default: 0.05
    InsaneLootFactor = 0.05,
    -- Min: 0.05 Max: 0.60 Default: 0.20
    ExtremeLootFactor = 0.2,
    -- Min: 0.20 Max: 1.00 Default: 0.60
    RareLootFactor = 0.6,
    -- Min: 0.60 Max: 2.00 Default: 1.00
    NormalLootFactor = 1.0,
    -- Min: 1.00 Max: 3.00 Default: 2.00
    CommonLootFactor = 2.0,
    -- Min: 2.00 Max: 4.00 Default: 3.00
    AbundantLootFactor = 3.0,
    -- The global temperature. Default = Normal
    -- 1 = Very Cold
    -- 2 = Cold
    -- 3 = Normal
    -- 4 = Hot
    -- 5 = Very Hot
    Temperature = 3,
    -- How often it rains. Default = Normal
    -- 1 = Very Dry
    -- 2 = Dry
    -- 3 = Normal
    -- 4 = Rainy
    -- 5 = Very Rainy
    Rain = 3,
    -- Number of days until the erosion system (which adds vines, long grass, new trees etc. to the world) will reach 100% growth. Default = Slow (200 Days)
    -- 1 = Very Fast (20 Days)
    -- 2 = Fast (50 Days)
    -- 3 = Normal (100 Days)
    -- 4 = Slow (200 Days)
    -- 5 = Very Slow (500 Days)
    ErosionSpeed = 4,
    -- For a custom Erosion Speed. Zero means use the Erosion Speed option. Maximum is 36,500 days (approximately 100 years). Min: -1 Max: 36500 Default: 0
    ErosionDays = 0,
    -- The speed of plant growth. Default = Normal
    -- 1 = Very Fast
    -- 2 = Fast
    -- 3 = Normal
    -- 4 = Slow
    -- 5 = Very Slow
    Farming = 3,
    -- How long it takes for food to break down in a composter. Default = 2 Weeks
    -- 1 = 1 Week
    -- 2 = 2 Weeks
    -- 3 = 3 Weeks
    -- 4 = 4 Weeks
    -- 5 = 6 Weeks
    -- 6 = 8 Weeks
    -- 7 = 10 Weeks
    -- 8 = 12 Weeks
    CompostTime = 2,
    -- How fast the player's hunger, thirst, and fatigue will decrease. Default = Normal
    -- 1 = Very Fast
    -- 2 = Fast
    -- 3 = Normal
    -- 4 = Slow
    -- 5 = Very Slow
    StatsDecrease = 3,
    -- The abundance of items found in Foraging mode. Default = Normal
    -- 1 = Very Poor
    -- 2 = Poor
    -- 3 = Normal
    -- 4 = Abundant
    -- 5 = Very Abundant
    NatureAbundance = 3,
    -- How likely the player is to activate a house alarm when breaking into a new house. Default = Sometimes
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    Alarm = 4,
    -- How frequently the doors of homes and buildings will be locked when discovered. Default = Very Often
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    LockedHouses = 6,
    -- Spawn with Chips, a Water Bottle, a Small Backpack, a Baseball Bat, and a Hammer.
    StarterKit = false,
    -- Nutritional value of food affects the player's condition. Turning this off will stop the player gaining or losing weight.
    Nutrition = true,
    -- How fast that food will spoil, inside or outside of a fridge. Default = Normal
    -- 1 = Very Fast
    -- 2 = Fast
    -- 3 = Normal
    -- 4 = Slow
    -- 5 = Very Slow
    FoodRotSpeed = 3,
    -- How effective a fridge will be at keeping food fresh for longer. Default = Normal
    -- 1 = Very Low
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    -- 6 = No decay
    FridgeFactor = 3,
    -- When greater than 0, loot will not respawn in zones that have been visited within this number of in-game hours. Min: 0 Max: 2147483647 Default: 0
    SeenHoursPreventLootRespawn = 0,
    -- When greater than 0, after X hours, all containers in towns and trailer parks in the world will respawn loot. To spawn loot a container must have been looted at least once. Loot respawn is not impacted by visibility or subsequent looting. Min: 0 Max: 2147483647 Default: 0
    HoursForLootRespawn = 0,
    -- Containers with a number of items greater, or equal to, this setting will not respawn. Min: 0 Max: 2147483647 Default: 5
    MaxItemsForLootRespawn = 5,
    -- Items will not respawn in buildings that players have barricaded or built in.
    ConstructionPreventsLootRespawn = true,
    -- A comma-separated list of item types that will be removed after HoursForWorldItemRemoval hours.
    WorldItemRemovalList = "Base.Hat, Base.Glasses, Base.Maggots, Base.Slug, Base.Slug2, Base.Snail, Base.Worm, Base.Dung_Mouse, Base.Dung_Rat",
    -- Number of hours since an item was dropped on the ground before it is removed.  Items are removed the next time that part of the map is loaded.   Zero means items are not removed. Min: 0.00 Max: 2147483647.00 Default: 24.00
    HoursForWorldItemRemoval = 24.0,
    -- If true, any items *not* in WorldItemRemovalList will be removed.
    ItemRemovalListBlacklistToggle = false,
    -- How long after the end of the world to begin. This will affect starting world erosion and food spoilage. Does not affect the starting date. Default = 0
    -- 1 = 0
    -- 2 = 1
    -- 3 = 2
    -- 4 = 3
    -- 5 = 4
    -- 6 = 5
    -- 7 = 6
    -- 8 = 7
    -- 9 = 8
    -- 10 = 9
    -- 11 = 10
    -- 12 = 11
    -- 13 = 12
    TimeSinceApo = 1,
    -- How much water plants will lose per day, and their ability to avoid disease. Default = Normal
    -- 1 = Very High
    -- 2 = High
    -- 3 = Normal
    -- 4 = Low
    -- 5 = Very Low
    PlantResilience = 3,
    -- The yield of plants when harvested. Default = Normal
    -- 1 = Very Poor
    -- 2 = Poor
    -- 3 = Normal
    -- 4 = Abundant
    -- 5 = Very Abundant
    PlantAbundance = 3,
    -- Recovery from being tired after performing actions. Default = Normal
    -- 1 = Very Fast
    -- 2 = Fast
    -- 3 = Normal
    -- 4 = Slow
    -- 5 = Very Slow
    EndRegen = 3,
    -- How regularly a helicopter passes over the Event Zone. Default = Once
    -- 1 = Never
    -- 2 = Once
    -- 3 = Sometimes
    -- 4 = Often
    Helicopter = 3,
    -- How often zombie-attracting metagame events like distant gunshots will occur. Default = Sometimes
    -- 1 = Never
    -- 2 = Sometimes
    -- 3 = Often
    MetaEvent = 2,
    -- How often events during the player's sleep, like nightmares, occur. Default = Never
    -- 1 = Never
    -- 2 = Sometimes
    -- 3 = Often
    SleepingEvent = 1,
    -- How much fuel is consumed by generators per in-game hour. Min: 0.00 Max: 100.00 Default: 0.10
    GeneratorFuelConsumption = 0.5,
    -- The chance of electrical generators spawning on the map. Default = Rare
    -- 1 = None (not recommended)
    -- 2 = Insanely Rare
    -- 3 = Extremely Rare
    -- 4 = Rare
    -- 5 = Normal
    -- 6 = Common
    -- 7 = Abundant
    GeneratorSpawning = 3,
    -- How often a looted map will have notes on it, written by a deceased survivor. Default = Sometimes
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    AnnotatedMapChance = 4,
    -- Adds free points during character creation. Min: -100 Max: 100 Default: 0
    CharacterFreePoints = 0,
    -- Gives player-built constructions extra hit points so they are  more resistant to zombie damage. Default = Normal
    -- 1 = Very Low
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    ConstructionBonusPoints = 3,
    -- The level of ambient lighting at night. Default = Normal
    -- 1 = Pitch Black
    -- 2 = Dark
    -- 3 = Normal
    -- 4 = Bright
    NightDarkness = 2,
    -- The time from dusk to dawn. Default = Normal
    -- 1 = Always Night
    -- 2 = Long
    -- 3 = Normal
    -- 4 = Short
    -- 5 = Always Day
    NightLength = 3,
    -- If survivors can get broken limbs from impacts, zombie damage, falls etc.
    BoneFracture = true,
    -- The impact that injuries have on your body, and their healing time. Default = Normal
    -- 1 = Low
    -- 2 = Normal
    -- 3 = High
    InjurySeverity = 2,
    -- How long, in hours, before dead zombie bodies disappear from the world.  If 0, maggots will not spawn on corpses. Min: -1.00 Max: 2147483647.00 Default: 216.00
    HoursForCorpseRemoval = 216.0,
    -- The impact that nearby decaying bodies has on the player's health and emotions. Default = Normal
    -- 1 = None
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Insane
    DecayingCorpseHealthImpact = 3,
    -- Whether nearby "living" zombies have the same impact on the player's health and emotions.
    ZombieHealthImpact = false,
    -- How much blood is sprayed on floors and walls by injuries. Default = Normal
    -- 1 = None
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Ultra Gore
    BloodLevel = 3,
    -- How quickly clothing degrades, becomes dirty, and bloodied. Default = Normal
    -- 1 = Disabled
    -- 2 = Slow
    -- 3 = Normal
    -- 4 = Fast
    ClothingDegradation = 3,
    -- If fires spread when started.
    FireSpread = true,
    -- Number of in-game days before rotten food is removed from the map.  -1 means rotten food is never removed. Min: -1 Max: 2147483647 Default: -1
    DaysForRottenFoodRemoval = -1,
    -- If enabled, generators will work on exterior tiles.  This will allow, for example, the powering of gas pumps.
    AllowExteriorGenerator = true,
    -- Maximum intensity of fog. Default = Normal
    -- 1 = Normal
    -- 2 = Moderate
    -- 3 = Low
    -- 4 = None
    MaxFogIntensity = 1,
    -- Maximum intensity of rain. Default = Normal
    -- 1 = Normal
    -- 2 = Moderate
    -- 3 = Low
    MaxRainFxIntensity = 1,
    -- If snow will accumulate on the ground.  If disabled, snow will still show on vegetation and rooftops.
    EnableSnowOnGround = true,
    -- If melee attacking slows you down.
    AttackBlockMovements = true,
    -- The chance of finding randomized buildings on the map (eg. burnt out houses,  ones containing loot stashes or dead bodies). Default = Rare
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    -- 7 = Always Tries
    SurvivorHouseChance = 3,
    -- The chance of road stories (eg. police roadblocks) spawning. Default = Rare
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    -- 7 = Always Tries
    VehicleStoryChance = 3,
    -- The chance of stories specific to map zones (eg. a campsite in a forest) spawning. Default = Rare
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    -- 7 = Always Tries
    ZoneStoryChance = 3,
    -- Allows you to select from every piece of clothing in the game when customizing your character
    AllClothesUnlocked = false,
    -- If tainted water will show a warning marking it as such.
    EnableTaintedWaterText = true,
    -- If vehicles will spawn.
    EnableVehicles = true,
    -- How frequently vehicles can be discovered on the map. Default = Low
    -- 1 = None
    -- 2 = Very Low
    -- 3 = Low
    -- 4 = Normal
    -- 5 = High
    CarSpawnRate = 3,
    -- General engine loudness to zombies. Min: 0.00 Max: 100.00 Default: 1.00
    ZombieAttractionMultiplier = 1.0,
    -- Whether found vehicles are locked, need keys to start etc.
    VehicleEasyUse = false,
    -- How full the gas tank of discovered vehicles will be. Default = Low
    -- 1 = Very Low
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    -- 6 = Full
    InitialGas = 2,
    -- If enabled, gas pumps will never run out of fuel
    FuelStationGasInfinite = false,
    -- The minimum amount of gasoline that can spawn in gas pumps. Check the "Advanced" box below to use a custom amount. Min: 0.00 Max: 1.00 Default: 0.00
    FuelStationGasMin = 0.0,
    -- The maximum amount of gasoline that can spawn in gas pumps. Check the "Advanced" box below to use a custom amount. Min: 0.00 Max: 1.00 Default: 0.80
    FuelStationGasMax = 0.8,
    -- The chance, as a percentage, that individual gas pumps will initially have no fuel. Min: 0 Max: 100 Default: 20
    FuelStationGasEmptyChance = 20,
    -- How likely cars will be locked Default = Sometimes
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    LockedCar = 5,
    -- How gas-hungry vehicles are. Min: 0.00 Max: 100.00 Default: 1.00
    CarGasConsumption = 1.0,
    -- General condition discovered vehicles will be in. Default = Normal
    -- 1 = Very Low
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    CarGeneralCondition = 2,
    -- The amount of damage dealt to vehicles that crash. Default = Normal
    -- 1 = Very Low
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    CarDamageOnImpact = 3,
    -- Damage received by the player from being crashed into. Default = None
    -- 1 = None
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    -- 5 = Very High
    DamageToPlayerFromHitByACar = 1,
    -- If traffic jams consisting of wrecked cars  will appear on main roads.
    TrafficJam = true,
    -- How frequently discovered vehicles have active alarms. Default = Rare
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    CarAlarm = 3,
    -- If the player can get injured from being in a car accident.
    PlayerDamageFromCrash = true,
    -- How many in-game hours before a wailing siren shuts off. Min: 0.00 Max: 168.00 Default: 0.00
    SirenShutoffHours = 0.0,
    -- The chance of finding a vehicle with gas in its tank. Default = Normal
    -- 1 = Low
    -- 2 = Normal
    -- 3 = High
    ChanceHasGas = 2,
    -- Whether a player can discover a car that has been cared for  after the Knox infection struck. Default = Low
    -- 1 = None
    -- 2 = Low
    -- 3 = Normal
    -- 4 = High
    RecentlySurvivorVehicles = 2,
    -- If certain melee weapons will be able to strike multiple zombies in one hit.
    MultiHitZombies = false,
    -- Chance of being bitten when a zombie attacks from behind. Default = High
    -- 1 = Low
    -- 2 = Medium
    -- 3 = High
    RearVulnerability = 3,
    -- If zombies will head towards the sound of vehicle sirens.
    SirenEffectsZombies = true,
    -- Speed at which animals stats (hunger, thirst etc.) reduce. Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalStatsModifier = 4,
    -- Speed at which animals stats (hunger, thirst etc.) reduce while in meta. Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalMetaStatsModifier = 4,
    -- How long animals will be pregnant for before giving birth. Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalPregnancyTime = 4,
    -- Speed at which animals age. Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalAgeModifier = 4,
    -- Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalMilkIncModifier = 4,
    -- Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalWoolIncModifier = 4,
    -- The chance of finding animals in farm. Default = Often
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    -- 7 = Always
    AnimalRanchChance = 5,
    -- The number of hours grass will regrow after being  eaten by an animal or cut by the player. Min: 1 Max: 9999 Default: 240
    AnimalGrassRegrowTime = 240,
    -- If a meta (ie. not actually visible in-game) fox may attack  your chickens if the hutch's door is left open at night.
    AnimalMetaPredator = false,
    -- If on, animals will only mate during their breeding season (if any).  Otherwise they can reproduce/lay eggs all year round.
    AnimalMatingSeason = true,
    -- How long before baby animals will hatch from eggs. Default = Normal
    -- 1 = Ultra Fast
    -- 2 = Very Fast
    -- 3 = Fast
    -- 4 = Normal
    -- 5 = Slow
    -- 6 = Very Slow
    AnimalEggHatch = 4,
    -- If true, animal calls will attract nearby zombies.
    AnimalSoundAttractZombies = true,
    -- The chance of animals leaving tracks. Default = Sometimes
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    AnimalTrackChance = 4,
    -- The chance of creating a path for animals to be hunted. Default = Sometimes
    -- 1 = Never
    -- 2 = Extremely Rare
    -- 3 = Rare
    -- 4 = Sometimes
    -- 5 = Often
    -- 6 = Very Often
    AnimalPathChance = 4,
    -- The frequency and intensity of eg. rats in infested buildings. Min: 0 Max: 50 Default: 25
    MaximumRatIndex = 25,
    -- How long it takes for the Maximum Vermin Index to be reached. Min: 0 Max: 365 Default: 90
    DaysUntilMaximumRatIndex = 90,
    -- If a piece of media hasn't been fully seen or read, this setting determines whether it's displayed fully, displayed as "???", or hidden completely. Default = Completely hidden
    -- 1 = Fully revealed
    -- 2 = Shown as ???
    -- 3 = Completely hidden
    MetaKnowledge = 3,
    -- If true, you will be able to see any recipes that can be done with a station, even if you haven't learnt them yet.
    SeeNotLearntRecipe = true,
    -- If a building has more than this amount of rooms it will not be looted. Min: 0 Max: 200 Default: 50
    MaximumLootedBuildingRooms = 50,
    -- If poison can be added to food. Default = True
    -- 1 = True
    -- 2 = False
    -- 3 = Only bleach poisoning is disabled
    EnablePoisoning = 1,
    -- If/when maggots can spawn in corpses. Default = In and Around Bodies
    -- 1 = In and Around Bodies
    -- 2 = In Bodies Only
    -- 3 = Never
    MaggotSpawn = 1,
    -- The higher the value, the longer lightbulbs last before breaking.  If 0, lightbulbs will never break.  Does not affect vehicle headlights. Min: 0.00 Max: 1000.00 Default: 2.00
    LightBulbLifespan = 2.0,
    -- The abundance of fish in rivers and lakes. Default = Poor
    -- 1 = Very Poor
    -- 2 = Poor
    -- 3 = Normal
    -- 4 = Abundant
    -- 5 = Very Abundant
    FishAbundance = 2,
    -- When a skill is at this level or above, television/VHS/other media  will not provide XP for it. Min: 0 Max: 10 Default: 3
    LevelForMediaXPCutoff = 3,
    -- When a skill is at this level or above, scrapping furniture does not provide XP for the relevant skill. Does not apply to Electrical. Min: 0 Max: 10 Default: 0
    LevelForDismantleXPCutoff = 0,
    -- Number of days before old blood splats are removed. Removal happens when map chunks are loaded. 0 means they will never disappear. Min: 0 Max: 365 Default: 0
    BloodSplatLifespanDays = 0,
    -- Number of days before one can benefit from reading previously read literature items. Min: 1 Max: 365 Default: 45
    LiteratureCooldown = 45,
    -- If there are diminishing returns on bonus trait points provided from selecting multiple negative traits. Default = None
    -- 1 = None
    -- 2 = 1 point penalty for every 3 negative traits selected
    -- 3 = 1 point penalty for every 2 negative traits selected
    -- 4 = 1 point penalty for every negative trait selected after the first
    NegativeTraitsPenalty = 1,
    -- The number of in-game minutes it takes to read one page of a skill book. Min: 0.00 Max: 60.00 Default: 2.00
    MinutesPerPage = 0.21,
    -- When enabled, crops and herbs grown inside buildings will die. Does not affect houseplants.
    KillInsideCrops = true,
    -- When enabled, the growth of plants is affected by seasons.
    PlantGrowingSeasons = true,
    -- <BHC> [!] It is recommended that you DO NOT change this. Changing this can result in performance issues. [!] <RGB:1,1,1>   When enabled, dirt can be placed, and farming performed on other than the ground level.
    PlaceDirtAboveground = false,
    -- The speed of plant growth. Min: 0.10 Max: 100.00 Default: 1.00
    FarmingSpeedNew = 1.0,
    -- The abundance of harvested crops. Min: 0.10 Max: 10.00 Default: 1.00
    FarmingAmountNew = 1.0,
    -- The chance that any building will already be looted when found. Check the "Advanced" box below to use a custom number. Min: 0 Max: 200 Default: 25
    MaximumLooted = 25,
    -- How long it takes for Maximum Looted Building Chance to be reached. Min: 0 Max: 3650 Default: 90
    DaysUntilMaximumLooted = 90,
    -- The chance that any rural building will already be looted when found. Check the "Advanced" box below to use a custom number. Min: 0.00 Max: 2.00 Default: 0.50
    RuralLooted = 0.5,
    -- The maximum loot that won't spawn when Days Until Maximum Diminished Loot is reached. Check the "Advanced" box below to use an exact percentage. Min: 0 Max: 100 Default: 20
    MaximumDiminishedLoot = 20,
    -- How long it takes for Maximum Diminished Loot Percentage to be reached. Min: 0 Max: 3650 Default: 3650
    DaysUntilMaximumDiminishedLoot = 3650,
    -- Functions as a multiplier when applying muscle strain from swinging weapons or carrying heavy loads. Min: 0.00 Max: 10.00 Default: 0.70
    MuscleStrainFactor = 0.7,
    -- Functions as a multiplier when applying discomfort from worn items. Min: 0.00 Max: 10.00 Default: 0.80
    DiscomfortFactor = 0.8,
    -- If greater than zero damage can be taken from serious wound infections. Min: 0.00 Max: 10.00 Default: 1.00
    WoundInfectionFactor = 1.0,
    -- If true clothing with randomized tints will not be so dark to be virtually black.
    NoBlackClothes = true,
    -- Disables the failure chances when climbing sheet ropes or over walls.
    EasyClimbing = false,
    -- The maximum hours of fuel that can be placed in a campfire, wood stove etc. Min: 1 Max: 168 Default: 8
    MaximumFireFuelHours = 8,
    -- Replaces Chance-To-Hit mechanics with Chance-To-Damage calculations.  This mode prioritizes player aiming. Default = Zombies only
    -- 1 = Disabled
    -- 2 = Zombies only
    -- 3 = All types of target
    FirearmUseDamageChance = 2,
    -- A multiplier for the distance at which zombies can hear gunshots. Min: 0.20 Max: 2.00 Default: 1.00
    FirearmNoiseMultiplier = 1.0,
    -- Multiplier for firearm jamming chance. 0 disables jamming. Min: 0.00 Max: 10.00 Default: 1.00
    FirearmJamMultiplier = 1.0,
    -- Multiplier for Moodle effects on hit chance. 0 disables Moodle penalty. Min: 0.00 Max: 10.00 Default: 1.00
    FirearmMoodleMultiplier = 1.0,
    -- Multiplier for the effects of weather (wind, rain and fog) on hit chance. 0 disables weather effect. Min: 0.00 Max: 10.00 Default: 1.00
    FirearmWeatherMultiplier = 1.0,
    -- Enable to have headgear like welding masks affect hit chance
    FirearmHeadGearEffect = true,
    -- Chance to turn a dirt floor into a clay floor. Applies to lakes. Min: 0.00 Max: 1.00 Default: 0.05
    ClayLakeChance = 0.05,
    -- Chance to turn a dirt floor into a clay floor. Applies to rivers. Min: 0.00 Max: 1.00 Default: 0.05
    ClayRiverChance = 0.05,
    -- Min: 1 Max: 100 Default: 20
    GeneratorTileRange = 20,
    -- How many levels both above and below a generator it can provide with electricity. Min: 1 Max: 15 Default: 3
    GeneratorVerticalPowerRange = 3,
    -- Base XP awarded by Simple practice recipes. Min: 0.00 Max: 500.00 Default: 30.00
    CSP_XPSimpleBase = 30.0,
    -- Base XP awarded by Intermediate practice recipes. Min: 0.00 Max: 500.00 Default: 60.00
    CSP_XPIntermediateBase = 60.0,
    -- Base XP awarded by Advanced practice recipes. Min: 0.00 Max: 500.00 Default: 100.00
    CSP_XPAdvancedBase = 100.0,
    -- Required skill level for Simple practice recipes (0-10). Min: 0 Max: 10 Default: 0
    CSP_LevelSimple = 0,
    -- Required skill level for Intermediate practice recipes (0-10). Min: 0 Max: 10 Default: 2
    CSP_LevelIntermediate = 2,
    -- Required skill level for Advanced practice recipes (0-10). Min: 0 Max: 10 Default: 4
    CSP_LevelAdvanced = 4,
    -- Enable practice recipes for Knapping. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableKnapping = true,
    -- Enable wood carving practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableCarvingWood = true,
    -- Enable bone carving practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableCarvingBone = true,
    -- Enable surface pottery practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnablePotterySurface = true,
    -- Enable pottery wheel practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnablePotteryWheel = true,
    -- Enable practice recipes for Blacksmithing. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableBlacksmithing = true,
    -- Enable practice recipes for Carpentry. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableCarpentry = true,
    -- Enable practice recipes for Electronics. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableElectronics = true,
    -- Enable practice recipes for Glassmaking. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableGlassmaking = true,
    -- Enable practice recipes for Masonry. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableMasonry = true,
    -- Enable practice recipes for Mechanics. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableMechanics = true,
    -- Enable sewing practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableTailoringSewing = true,
    -- Enable knitting practice recipes. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableTailoringKnitting = true,
    -- Enable practice recipes for Welding. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableWelding = true,
    -- Enable practice recipes for First Aid. When disabled, recipes are hidden in the vanilla crafting menu, inventory context menus, and Neat Crafting only.
    CSP_EnableFirstAid = true,
    -- Sets the chance (in %) that taking vitamins will heal you. Higher values mean a greater chance for a health boost. Min: 0 Max: 100 Default: 10
    HephasVitamins_HealPercent = 10,
    -- Determines how much health you recover when the healing effect triggers. Higher values restore more health. Min: 0 Max: 100 Default: 5
    HephasVitamins_HealAmount = 5,
    -- Controls how many times each vitamin item can be used. For example, a value of 1 means the item is consumed in one use, 0.5 allows two uses, 0.25 allows four uses, and so on. Lower values increase reusability. Min: 0.00 Max: 1.00 Default: 0.50
    HephasVitamins_UseDelta = 0.5,
    -- Adjusts how much fatigue is reduced when taking vitamins. Min: 0 Max: 100 Default: 10
    HephasVitamins_FatigueChange = 10,
    -- Adjusts how much stress is added when taking vitamins. Default is 1 means taking a pill increases stress by 0.01. Min: 0 Max: 100 Default: 1
    HephasVitamins_StressChange = 1,
    -- If enabled, your character will say immersive/funny lines when getting healed by the vitamins intake.
    HephasVitamins_EnableSayings = true,
    Basement = {
        -- How frequently basements spawn at random locations. Default = Sometimes
        -- 1 = Never
        -- 2 = Extremely Rare
        -- 3 = Rare
        -- 4 = Sometimes
        -- 5 = Often
        -- 6 = Very Often
        -- 7 = Always
        SpawnFrequency = 4,
    },
    Map = {
        -- If enabled, a mini-map window will be available.
        AllowMiniMap = true,
        -- If enabled, the world map can be accessed.
        AllowWorldMap = true,
        -- If enabled, the world map will be completely filled in on starting the game.
        MapAllKnown = true,
        -- If enabled, maps can't be read unless there's a source of light available.
        MapNeedsLight = true,
    },
    ZombieLore = {
        -- How fast zombies move. Default = Random
        -- 1 = Sprinters
        -- 2 = Fast Shamblers
        -- 3 = Shamblers
        -- 4 = Random
        Speed = 4,
        -- If Random Speed is enabled, this controls what percentage of zombies are Sprinters. Check the "Advanced" box below to use a custom percentage. Min: 0 Max: 100 Default: 0
        SprinterPercentage = 4,
        -- The damage zombies inflict per attack. Default = Normal
        -- 1 = Superhuman
        -- 2 = Normal
        -- 3 = Weak
        -- 4 = Random
        Strength = 2,
        -- The difficulty of killing a zombie. Default = Random
        -- 1 = Tough
        -- 2 = Normal
        -- 3 = Fragile
        -- 4 = Random
        Toughness = 4,
        -- How the Knox Virus spreads. Default = Blood and Saliva
        -- 1 = Blood and Saliva
        -- 2 = Saliva Only
        -- 3 = Everyone's Infected
        -- 4 = None
        Transmission = 1,
        -- How quickly the infection takes effect. Default = 2-3 Days
        -- 1 = Instant
        -- 2 = 0-30 Seconds
        -- 3 = 0-1 Minutes
        -- 4 = 0-12 Hours
        -- 5 = 2-3 Days
        -- 6 = 1-2 Weeks
        -- 7 = Never
        Mortality = 4,
        -- How quickly infected corpses rise as zombies. Default = 0-1 Minutes
        -- 1 = Instant
        -- 2 = 0-30 Seconds
        -- 3 = 0-1 Minutes
        -- 4 = 0-12 Hours
        -- 5 = 2-3 Days
        -- 6 = 1-2 Weeks
        Reanimate = 3,
        -- Zombie intelligence. Default = Basic Navigation
        -- 1 = Navigate and Use Doors
        -- 2 = Navigate
        -- 3 = Basic Navigation
        -- 4 = Random
        Cognition = 3,
        -- Min: 0 Max: 100 Default: 0
        DoorOpeningPercentage = 33,
        -- How often zombies can crawl under parked vehicles. Default = Often
        -- 1 = Crawlers Only
        -- 2 = Extremely Rare
        -- 3 = Rare
        -- 4 = Sometimes
        -- 5 = Often
        -- 6 = Very Often
        -- 7 = Always
        CrawlUnderVehicle = 5,
        -- How long zombies remember a player after seeing or hearing them. Default = Normal
        -- 1 = Long
        -- 2 = Normal
        -- 3 = Short
        -- 4 = None
        -- 5 = Random
        -- 6 = Random between Normal and None
        Memory = 2,
        -- Zombie vision radius. Default = Random between Normal and Poor
        -- 1 = Eagle
        -- 2 = Normal
        -- 3 = Poor
        -- 4 = Random
        -- 5 = Random between Normal and Poor
        Sight = 2,
        -- Zombie hearing radius. Default = Random between Normal and Poor
        -- 1 = Pinpoint
        -- 2 = Normal
        -- 3 = Poor
        -- 4 = Random
        -- 5 = Random between Normal and Poor
        Hearing = 2,
        -- Activates the new advanced stealth mechanics, which allows you to hide from zombies behind cars, takes traits and weather into account, and much more.
        SpottedLogic = true,
        -- If zombies that have not seen/heard player can attack doors and constructions while roaming.
        ThumpNoChasing = false,
        -- If zombies can destroy player constructions and defenses.
        ThumpOnConstruction = true,
        -- Whether zombies are more "active" during the day or night.  "Active" zombies will use the speed set in the "Speed" setting.  "Inactive" zombies will be slower, and tend not to give chase. Default = Both
        -- 1 = Both
        -- 2 = Night
        -- 3 = Day
        ActiveOnly = 1,
        -- If zombies trigger house alarms when breaking through windows or doors.
        TriggerHouseAlarm = true,
        -- If multiple attacking zombies can drag you down and kill you.  Dependent on zombie strength.
        ZombiesDragDown = true,
        -- If crawler zombies beside a player contribute to the chance of being dragged down and killed by a group of zombies.
        ZombiesCrawlersDragDown = false,
        -- If zombies have a chance to lunge at you after climbing over a fence or through a window if you're too close.
        ZombiesFenceLunge = true,
        -- Serves as a multiplier when determining the effectiveness of armor worn by zombies. Min: 0.00 Max: 100.00 Default: 2.00
        ZombiesArmorFactor = 2.0,
        -- The maximum defense percentage that any worn protective garments can provide to a zombie. Min: 0 Max: 100 Default: 85
        ZombiesMaxDefense = 85,
        -- Percentage chance of having a random attached weapon. Min: 0 Max: 100 Default: 6
        ChanceOfAttachedWeapon = 6,
        -- How much damage zombies take when falling from height. Min: 0.00 Max: 100.00 Default: 1.00
        ZombiesFallDamage = 1.0,
        -- Whether some dead-looking zombies will reanimate and attack the player. Default = World Zombies
        -- 1 = World Zombies
        -- 2 = World and Combat Zombies
        -- 3 = Never
        DisableFakeDead = 1,
        -- Zombies will not spawn where players spawn. Default = Inside the building and around it
        -- 1 = Inside the building and around it
        -- 2 = Inside the building
        -- 3 = Inside the room
        -- 4 = Zombies can spawn anywhere
        PlayerSpawnZombieRemoval = 1,
        -- How many zombies it takes to damage a tall fence. Min: -1 Max: 100 Default: 25
        FenceThumpersRequired = 25,
        -- How quickly zombies damage tall fences. Min: 0.01 Max: 100.00 Default: 1.00
        FenceDamageMultiplier = 1.0,
    },
    ZombieConfig = {
        -- Set by the "Zombie Count" population option, or by a custom number here. Insane = 2.5, Very High = 1.6, High = 1.2, Normal = 0.65, Low = 0.15, None = 0.0. Min: 0.00 Max: 4.00 Default: 0.65
        PopulationMultiplier = 0.7,
        -- A multiplier for the desired zombie population at the start of the game. Insane = 3.0, Very High = 2.0, High = 1.5, Normal = 1.0, Low = 0.5, None = 0.0. Min: 0.00 Max: 4.00 Default: 1.00
        PopulationStartMultiplier = 1.0,
        -- A multiplier for the desired zombie population on the peak day. Insane = 3.0, Very High = 2.0, High = 1.5, Normal = 1.0, Low = 0.5, None = 0.0. Min: 0.00 Max: 4.00 Default: 1.50
        PopulationPeakMultiplier = 1.5,
        -- The day when the population reaches its peak. Min: 1 Max: 365 Default: 28
        PopulationPeakDay = 28,
        -- The number of hours that must pass before zombies may respawn in a cell. If 0, spawning is disabled. Min: 0.00 Max: 8760.00 Default: 0.00
        RespawnHours = 0.0,
        -- The number of hours that a chunk must be unseen before zombies may respawn in it. Min: 0.00 Max: 8760.00 Default: 0.00
        RespawnUnseenHours = 0.0,
        -- The fraction of a cell's desired population that may respawn every RespawnHours. Min: 0.00 Max: 1.00 Default: 0.00
        RespawnMultiplier = 0.0,
        -- The number of hours that must pass before zombies migrate  to empty parts of the same cell. If 0, migration is disabled. Min: 0.00 Max: 8760.00 Default: 12.00
        RedistributeHours = 12.0,
        -- The distance a zombie will try to walk towards the last sound it heard. Min: 10 Max: 1000 Default: 100
        FollowSoundDistance = 100,
        -- The size of groups real zombies form when idle. 0 means zombies don't form groups. Groups don't form inside buildings or forest zones. Min: 0 Max: 1000 Default: 20
        RallyGroupSize = 20,
        -- The amount, as a percentage, that zombie groups can vary in size from the default (both larger and smaller).   For example, at 50% variance with a default group size of 20, groups will vary in size from 10-30. Min: 0 Max: 100 Default: 50
        RallyGroupSizeVariance = 50,
        -- The distance real zombies travel to form groups when idle. Min: 5 Max: 50 Default: 20
        RallyTravelDistance = 20,
        -- The distance between zombie groups. Min: 5 Max: 25 Default: 15
        RallyGroupSeparation = 15,
        -- How close members of a zombie group stay to the group's "leader". Min: 1 Max: 10 Default: 3
        RallyGroupRadius = 3,
        -- Controls the maximum number of zombies tracked before cleanup occurs. 0 means zombies will not be cleaned up. The default value (300) is strongly recommended. Increasing this value or setting to 0 may cause severe performance problems. For troubleshooting and bug-report purposes, please reproduce any issue with the default setting before submitting a report. Min: 0 Max: 5000 Default: 300
        ZombiesCountBeforeDelete = 300,
    },
    MultiplierConfig = {
        -- The rate at which all skills level up. Min: 0.00 Max: 1000.00 Default: 1.00
        Global = 1.0,
        -- When enabled, all skills will use the Global Multiplier.
        GlobalToggle = true,
        -- Rate at which Fitness skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Fitness = 1.0,
        -- Rate at which Strength skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Strength = 1.0,
        -- Rate at which Sprinting skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Sprinting = 1.0,
        -- Rate at which Lightfooted skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Lightfoot = 1.0,
        -- Rate at which Nimble skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Nimble = 1.0,
        -- Rate at which Sneaking skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Sneak = 1.0,
        -- Rate at which Axe skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Axe = 1.0,
        -- Rate at which Long Blunt skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Blunt = 1.0,
        -- Rate at which Short Blunt skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        SmallBlunt = 1.0,
        -- Rate at which Long Blade skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        LongBlade = 1.0,
        -- Rate at which Short Blade skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        SmallBlade = 1.0,
        -- Rate at which Spear skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Spear = 1.0,
        -- Rate at which Maintenance skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Maintenance = 1.0,
        -- Rate at which Carpentry skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Woodwork = 1.0,
        -- Rate at which Cooking skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Cooking = 1.0,
        -- Rate at which Agriculture skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Farming = 1.0,
        -- Rate at which First Aid skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Doctor = 1.0,
        -- Rate at which Electrical skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Electricity = 1.0,
        -- Rate at which Welding skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        MetalWelding = 1.0,
        -- Rate at which Mechanics skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Mechanics = 1.0,
        -- Rate at which Tailoring skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Tailoring = 1.0,
        -- Rate at which Aiming skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Aiming = 1.0,
        -- Rate at which Reloading skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Reloading = 1.0,
        -- Rate at which Fishing skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Fishing = 1.0,
        -- Rate at which Trapping skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Trapping = 1.0,
        -- Rate at which Foraging skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        PlantScavenging = 1.0,
        -- Rate at which Knapping skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        FlintKnapping = 1.0,
        -- Rate at which Masonry skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Masonry = 1.0,
        -- Rate at which Pottery skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Pottery = 1.0,
        -- Rate at which Carving skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Carving = 1.0,
        -- Rate at which Animal Care skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Husbandry = 1.0,
        -- Rate at which Tracking skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Tracking = 1.0,
        -- Rate at which Blacksmithing skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Blacksmith = 1.0,
        -- Rate at which Butchering skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Butchering = 1.0,
        -- Rate at which Glassmaking skill levels up. Min: 0.00 Max: 1000.00 Default: 1.00
        Glassmaking = 1.0,
        -- Rate at which the Lockpicking skill levels up. Default 1. Same scale as the other skill multipliers (0 to 1000). Min: 0.00 Max: 1000.00 Default: 1.00
        Lockpicking = 1.0,
        -- Used only when the game's global XP multiplier is switched off, like the game's own per-skill multipliers. Min: 0.00 Max: 1000.00 Default: 1.00
        Mining = 1.0,
    },
    VFluidLib = {
        -- Min: 2 Max: 40 Default: 6
        TransferRange = 6,
        MountedHandContainers = false,
        DrinkHarmful = false,
        PumpsEnabled = false,
        HitchedRefuel = false,
        ServiceOverride = false,
        TankCleaning = 3,
        VanillaRules = false,
        -- Min: 0 Max: 100 Default: 35
        SpawnOrigin = 35,
        -- Min: 0 Max: 100 Default: 10
        SpawnFlavor = 10,
        -- Min: 0 Max: 100 Default: 30
        SpawnMixSmall = 30,
        -- Min: 0 Max: 100 Default: 23
        SpawnMixMedium = 23,
        -- Min: 0 Max: 100 Default: 2
        SpawnMixLarge = 2,
    },
    SPNCharCustom = {
        -- Admins or players holding an Appearance Changer ignore this Default = Disabled
        -- 1 = Face and Details
        -- 2 = Face only
        -- 3 = Details only
        -- 4 = Disabled
        AllowCustomisationChange = 4,
        -- Customisation categories that are hidden to normal players. Comma separated, eg: joke,halloween,special
        AdminLockedCustomisation = "",
        -- Set to 0 to disable growth Min: 0 Max: 20 Default: 10
        BodyHairGrowth = 10,
        -- Set to 0 to disable growth Min: 0 Max: 20 Default: 6
        StubbleHeadGrowth = 6,
        -- Set to 0 to disable growth Min: 0 Max: 20 Default: 3
        StubbleBeardGrowth = 3,
        -- Body hair and stubble grows in-game Default = Enabled for everyone
        -- 1 = Enabled for everyone
        -- 2 = Disabled for everyone
        -- 3 = Player Choice
        BodyHairGrowthEnabled = 1,
        -- Display visible muscles on character depending on strength level Default = Enabled for everyone
        -- 1 = Enabled for everyone
        -- 2 = Disabled for everyone
        -- 3 = Player Choice
        MuscleVisuals = 1,
        -- Players with missing eye customisation will have a vision penalty - Set to 1.0 to disable Min: 0.10 Max: 1.00 Default: 0.50
        MissingEyeVisionModifier = 0.5,
        -- In vanilla washing yourself will also wash off makeup
        WashMakeup = true,
    },
    HB = {
        -- Casings will stay in the floor after landing. Turn this off to make casings only visible while active.
        PermanentCasings = true,
        -- Enable custom icons for casings and bullets.
        CustomIcons = true,
        -- Enable sounds for casings hitting the floor.
        CasingSounds = true,
        -- Bandits will drop casings when shooting their guns.
        BanditsCasings = false,
        -- Racking will be required to be done by the player, no longer automatic. Recommended to be used only in Singleplayer only.
        ManualRacking = false,
    },
    MarzGuns = {
        -- Enable Vanilla Weapon Replacement with GoM counterpart.
        VanillaWeaponReplacement = true,
        -- Enable Vanilla Ammo Replacement with GoM counterpart.
        VanillaAmmoReplacement = true,
        -- Enable Vanilla Attachments Replacement with GoM counterpart.
        VanillaAttachmentReplacement = true,
        -- Scales how often Guns of Marz weapons, attachments and magazines are injected into world loot, vehicles and bags. 1.0 = default, higher = more common, 0 = disable GoM loot injection. Min: 0.00 Max: 100.00 Default: 1.00
        LootMultiplier = 1.0,
        -- Allow extended / drum magazines (50+ round AR, Russian drums, big pistol/SMG sticks) to appear in loot. Disable for a more grounded game.
        SpawnHighCapMags = true,
        -- Allow fragmentation grenades, smoke and incendiary devices to spawn in military and police loot. Off by default.
        SpawnExplosives = true,
        -- Weapons will be automatically re-equipped after performing an upgrade or removing an upgrade.
        AutoRequipt = false,
    },
    ammomakerOptions = {
        -- Activate primers as additional ammo component and full process tree to produce them
        Primers = false,
        -- Adjust crafting speed for all Ammo Maker recipes Min: 1 Max: 10 Default: 1
        CraftingSpeed = 1,
        -- Bulk size for produce ammo recipes (reloading press) Min: 10 Max: 100 Default: 10
        ProduceAmmoBulkSize = 10,
        -- Bulk size for disassemble ammo bulk recipe (reloading press) Min: 10 Max: 100 Default: 10
        DisassembleAmmoBulkSize = 10,
        -- Bulk size for make primer recipe Min: 10 Max: 100 Default: 10
        MakePrimerBulkSize = 10,
        -- Nitre per pot of bird excrement Min: 1 Max: 100 Default: 20
        NitreYield = 10,
        -- Bird excrement yield per 20g of seed and insect items (bird feeder) Min: 1 Max: 5 Default: 1
        BirdExYield = 1,
        -- Days until nitre-rich material decomposes into nitre (nitre bed) Min: 1 Max: 365 Default: 7
        NitreBedDays = 7,
        -- Multiplier for the amount of nitre produced (nitre bed) Min: 1 Max: 10 Default: 1
        NitreBedYield = 1,
        -- Minimum spawn amount per pile (foraging) Min: 1 Max: 200 Default: 8
        BirdExSpawnMin = 8,
        -- Maximum spawn amount per pile (foraging) Min: 1 Max: 200 Default: 24
        BirdExSpawnMax = 24,
        -- Minimum spawn amount per pile (foraging) Min: 1 Max: 10 Default: 1
        BirdFeatherSpawnMin = 1,
        -- Maximum spawn amount per pile (foraging) Min: 1 Max: 10 Default: 3
        BirdFeatherSpawnMax = 3,
        -- Minimum spawn amount per stack (foraging) Min: 1 Max: 20 Default: 1
        CasingsSpawnMin = 1,
        -- Maximum spawn amount per stack (foraging) Min: 1 Max: 20 Default: 3
        CasingsSpawnMax = 3,
        -- Hours until dropped casings are removed (0: Never remove them) Min: 0 Max: 720 Default: 168
        DroppedCasingsLifetime = 168,
        -- Percentage of old casings returned when firing regular firearms or reloading revolvers and break-action firearms Min: 0 Max: 100 Default: 10
        OldCasingsPercentage = 10,
        -- Drops casings on ground when reloading revolvers or break-action firearms instead of adding them to player inventory
        DropCasingsReload = false,
        -- Uses calibre specific world models for ejected casings instead of calibre class models
        CasingModelsCalibre = true,
        -- Uses calibre specific item icons for ejected casings instead of calibre class icons
        CasingIconsCalibre = true,
        -- Adds additional seeds to the player inventory when using the collect seeds recipe from the base game
        CollectAdditionalSeeds = true,
        -- Consider base game doorknobs as brass and adjust doorknob forge recipe accordingly
        BrassDoorknobs = true,
        -- Allow ammo conversion recipes of supported mods
        AllowConvertRecipes = false,
        -- Shows inactive recipes as N/A in the crafting menu
        ShowHiddenRecipes = false,
        -- Add recipe magazines to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnRecipeMagazines = true,
        -- Add regular ammo parts to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnRegularAmmoParts = true,
        -- Add boxed ammo parts to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnBoxedAmmoParts = true,
        -- Add old ammo parts to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnOldAmmoParts = true,
        -- Add bagged ammo parts to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnBaggedAmmoParts = true,
        -- Add military ammo parts to the Ammo Maker loot distribution (doesn't affect base game loot)
        SpawnMilitaryAmmoParts = true,
        -- Number of times the system rolls the dice for military ammo parts in army storage Min: 0 Max: 10 Default: 2
        RollsMilitaryArmystorage = 2,
        -- Probability for military ammo parts to spawn on each dice roll in army storage Min: 1 Max: 10 Default: 4
        ChanceMilitaryArmystorage = 4,
        -- Maximum count of military ammo parts items that get added on each dice roll in army storage Min: 1 Max: 100 Default: 2
        MaxMilitaryArmystorage = 2,
        -- Number of times the system rolls the dice for military ammo parts in army surplus Min: 0 Max: 10 Default: 2
        RollsMilitaryArmysurplus = 2,
        -- Probability for military ammo parts to spawn on each dice roll in army surplus Min: 1 Max: 10 Default: 3
        ChanceMilitaryArmysurplus = 3,
        -- Maximum count of military ammo parts items that get added on each dice roll in army surplus Min: 1 Max: 100 Default: 1
        MaxMilitaryArmysurplus = 1,
        -- Number of times the system rolls the dice for old ammo parts in army tent Min: 0 Max: 10 Default: 3
        RollsOldArmytent = 3,
        -- Probability for old ammo parts to spawn on each dice roll in army tent Min: 1 Max: 10 Default: 3
        ChanceOldArmytent = 3,
        -- Maximum count of old ammo parts items that get added on each dice roll in army tent Min: 1 Max: 100 Default: 10
        MaxOldArmytent = 10,
        -- Number of times the system rolls the dice for regular ammo parts in gun storage Min: 0 Max: 10 Default: 3
        RollsRegularGunstorage = 3,
        -- Probability for regular ammo parts to spawn on each dice roll in gun storage Min: 1 Max: 10 Default: 5
        ChanceRegularGunstorage = 5,
        -- Maximum count of regular ammo parts items that get added on each dice roll in gun storage Min: 1 Max: 100 Default: 10
        MaxRegularGunstorage = 10,
        -- Number of times the system rolls the dice for boxed ammo parts in gun storage Min: 0 Max: 10 Default: 2
        RollsBoxGunstorage = 2,
        -- Probability for boxed ammo parts to spawn on each dice roll in gun storage Min: 1 Max: 10 Default: 4
        ChanceBoxGunstorage = 4,
        -- Maximum count of boxed ammo parts items that get added on each dice roll in gun storage Min: 1 Max: 100 Default: 2
        MaxBoxGunstorage = 2,
        -- Number of times the system rolls the dice for old ammo parts in gun storage Min: 0 Max: 10 Default: 2
        RollsOldGunstorage = 2,
        -- Probability for old ammo parts to spawn on each dice roll in gun storage Min: 1 Max: 10 Default: 3
        ChanceOldGunstorage = 3,
        -- Maximum count of old ammo parts items that get added on each dice roll in gun storage Min: 1 Max: 100 Default: 10
        MaxOldGunstorage = 10,
        -- Number of times the system rolls the dice for bagged ammo parts in gun storage Min: 0 Max: 10 Default: 2
        RollsBagGunstorage = 2,
        -- Probability for bagged ammo parts to spawn on each dice roll in gun storage Min: 1 Max: 10 Default: 3
        ChanceBagGunstorage = 3,
        -- Maximum count of bagged ammo parts items that get added on each dice roll in gun storage Min: 1 Max: 100 Default: 1
        MaxBagGunstorage = 1,
        -- Number of times the system rolls the dice for regular ammo parts in gunstore Min: 0 Max: 10 Default: 3
        RollsRegularGunstore = 3,
        -- Probability for regular ammo parts to spawn on each dice roll in gunstore Min: 1 Max: 10 Default: 5
        ChanceRegularGunstore = 5,
        -- Maximum count of regular ammo parts items that get added on each dice roll in gunstore Min: 1 Max: 100 Default: 10
        MaxRegularGunstore = 10,
        -- Number of times the system rolls the dice for boxed ammo parts in gunstore Min: 0 Max: 10 Default: 2
        RollsBoxGunstore = 2,
        -- Probability for boxed ammo parts to spawn on each dice roll in gunstore Min: 1 Max: 10 Default: 4
        ChanceBoxGunstore = 4,
        -- Maximum count of boxed ammo parts items that get added on each dice roll in gunstore Min: 1 Max: 100 Default: 2
        MaxBoxGunstore = 2,
        -- Number of times the system rolls the dice for regular ammo parts in gunstore storage Min: 0 Max: 10 Default: 3
        RollsRegularGunstorestorage = 3,
        -- Probability for regular ammo parts to spawn on each dice roll in gunstore storage Min: 1 Max: 10 Default: 5
        ChanceRegularGunstorestorage = 5,
        -- Maximum count of regular ammo parts items that get added on each dice roll in gunstore storage Min: 1 Max: 100 Default: 10
        MaxRegularGunstorestorage = 10,
        -- Number of times the system rolls the dice for boxed ammo parts in gunstore storage Min: 0 Max: 10 Default: 2
        RollsBoxGunstorestorage = 2,
        -- Probability for boxed ammo parts to spawn on each dice roll in gunstore storage Min: 1 Max: 10 Default: 5
        ChanceBoxGunstorestorage = 5,
        -- Maximum count of boxed ammo parts items that get added on each dice roll in gunstore storage Min: 1 Max: 100 Default: 2
        MaxBoxGunstorestorage = 2,
        -- Number of times the system rolls the dice for old ammo parts in gunstore storage Min: 0 Max: 10 Default: 2
        RollsOldGunstorestorage = 2,
        -- Probability for old ammo parts to spawn on each dice roll in gunstore storage Min: 1 Max: 10 Default: 3
        ChanceOldGunstorestorage = 3,
        -- Maximum count of old ammo parts items that get added on each dice roll in gunstore storage Min: 1 Max: 100 Default: 10
        MaxOldGunstorestorage = 10,
        -- Number of times the system rolls the dice for bagged ammo parts in gunstore storage Min: 0 Max: 10 Default: 2
        RollsBagGunstorestorage = 2,
        -- Probability for bagged ammo parts to spawn on each dice roll in gunstore storage Min: 1 Max: 10 Default: 3
        ChanceBagGunstorestorage = 3,
        -- Maximum count of bagged ammo parts items that get added on each dice roll in gunstore storage Min: 1 Max: 100 Default: 1
        MaxBagGunstorestorage = 1,
        -- Number of times the system rolls the dice for regular ammo parts in outdoor supply (shotgun only) Min: 0 Max: 10 Default: 2
        RollsRegularOutdoorsupply = 2,
        -- Probability for regular ammo parts to spawn on each dice roll in outdoor supply (shotgun only) Min: 1 Max: 10 Default: 4
        ChanceRegularOutdoorsupply = 4,
        -- Maximum count of regular ammo parts items that get added on each dice roll in outdoor supply (shotgun only) Min: 1 Max: 100 Default: 5
        MaxRegularOutdoorsupply = 5,
        -- Number of times the system rolls the dice for boxed ammo parts in outdoor supply (shotgun only) Min: 0 Max: 10 Default: 1
        RollsBoxOutdoorsupply = 1,
        -- Probability for boxed ammo parts to spawn on each dice roll in outdoor supply (shotgun only) Min: 1 Max: 10 Default: 3
        ChanceBoxOutdoorsupply = 3,
        -- Maximum count of boxed ammo parts items that get added on each dice roll in outdoor supply (shotgun only) Min: 1 Max: 100 Default: 1
        MaxBoxOutdoorsupply = 1,
        -- Number of times the system rolls the dice for regular ammo parts in police archive Min: 0 Max: 10 Default: 4
        RollsRegularPolicearchive = 4,
        -- Probability for regular ammo parts to spawn on each dice roll in police archive Min: 1 Max: 10 Default: 2
        ChanceRegularPolicearchive = 2,
        -- Maximum count of regular ammo parts items that get added on each dice roll in police archive Min: 1 Max: 100 Default: 4
        MaxRegularPolicearchive = 4,
        -- Number of times the system rolls the dice for old ammo parts in police archive Min: 0 Max: 10 Default: 4
        RollsOldPolicearchive = 4,
        -- Probability for old ammo parts to spawn on each dice roll in police archive Min: 1 Max: 10 Default: 2
        ChanceOldPolicearchive = 2,
        -- Maximum count of old ammo parts items that get added on each dice roll in police archive Min: 1 Max: 100 Default: 4
        MaxOldPolicearchive = 4,
        -- Number of times the system rolls the dice for bagged ammo parts in police archive Min: 0 Max: 10 Default: 4
        RollsBagPolicearchive = 4,
        -- Probability for bagged ammo parts to spawn on each dice roll in police archive Min: 1 Max: 10 Default: 1
        ChanceBagPolicearchive = 1,
        -- Maximum count of bagged ammo parts items that get added on each dice roll in police archive Min: 1 Max: 100 Default: 2
        MaxBagPolicearchive = 2,
        -- Number of times the system rolls the dice for regular ammo parts in police gun storage Min: 0 Max: 10 Default: 4
        RollsRegularPolicegunstorage = 4,
        -- Probability for regular ammo parts to spawn on each dice roll in police gun storage Min: 1 Max: 10 Default: 2
        ChanceRegularPolicegunstorage = 2,
        -- Maximum count of regular ammo parts items that get added on each dice roll in police gun storage Min: 1 Max: 100 Default: 4
        MaxRegularPolicegunstorage = 4,
        -- Number of times the system rolls the dice for old ammo parts in police gun storage Min: 0 Max: 10 Default: 4
        RollsOldPolicegunstorage = 4,
        -- Probability for old ammo parts to spawn on each dice roll in police gun storage Min: 1 Max: 10 Default: 2
        ChanceOldPolicegunstorage = 2,
        -- Maximum count of old ammo parts items that get added on each dice roll in police gun storage Min: 1 Max: 100 Default: 4
        MaxOldPolicegunstorage = 4,
        -- Number of times the system rolls the dice for bagged ammo parts in police gun storage Min: 0 Max: 10 Default: 3
        RollsBagPolicegunstorage = 3,
        -- Probability for bagged ammo parts to spawn on each dice roll in police gun storage Min: 1 Max: 10 Default: 1
        ChanceBagPolicegunstorage = 1,
        -- Maximum count of bagged ammo parts items that get added on each dice roll in police gun storage Min: 1 Max: 100 Default: 2
        MaxBagPolicegunstorage = 2,
        -- Number of times the system rolls the dice for regular ammo parts in safehouse Min: 0 Max: 10 Default: 4
        RollsRegularSafehouseLoot = 4,
        -- Probability for regular ammo parts to spawn on each dice roll in safehouse Min: 1 Max: 10 Default: 3
        ChanceRegularSafehouseLoot = 3,
        -- Maximum count of regular ammo parts items that get added on each dice roll in safehouse Min: 1 Max: 100 Default: 20
        MaxRegularSafehouseLoot = 20,
        -- Number of times the system rolls the dice for regular ammo parts in safehouse late Min: 0 Max: 10 Default: 4
        RollsRegularSafehouseLootLate = 4,
        -- Probability for regular ammo parts to spawn on each dice roll in safehouse late Min: 1 Max: 10 Default: 3
        ChanceRegularSafehouseLootLate = 3,
        -- Maximum count of regular ammo parts items that get added on each dice roll in safehouse late Min: 1 Max: 100 Default: 20
        MaxRegularSafehouseLootLate = 20,
        -- Number of times the system rolls the dice for regular ammo parts in safehouse mid Min: 0 Max: 10 Default: 4
        RollsRegularSafehouseLootMid = 4,
        -- Probability for regular ammo parts to spawn on each dice roll in safehouse mid Min: 1 Max: 10 Default: 3
        ChanceRegularSafehouseLootMid = 3,
        -- Maximum count of regular ammo parts items that get added on each dice roll in safehouse mid Min: 1 Max: 100 Default: 20
        MaxRegularSafehouseLootMid = 20,
    },
    GunsOfTien = {
        -- Plain (full metal jacket) .30-06, 7.62x51mm and .308 rounds can pass through a zombie and hit the one behind it in every gun that fires them, as they would in reality. Guns of Marz lets only some of those guns pierce. Soft points never pierce but hit harder, so choosing between them is always a trade-off. Plain .30-30 rounds are flat-nosed soft points in reality (pointed bullets are unsafe in a tube magazine), so they no longer pierce. Off = Guns of Marz's own piercing.
        RealisticPiercing = true,
        -- Guns held like a pistol (the MP7s and the P90 of the Post-93 add-on) hang the right way up on every attachment slot that takes rifles, also the slots other mods add, such as Plysken Attachments Reborn's backpack slots. Sawn-off shotguns do the same in every holster slot. Off = only the vanilla back and holster slots turn them, and other mods' slots show them upside down. A change takes effect the next time the game is loaded.
        ModdedSlotsUpright = true,
        -- The Soviet US subsonic round burns too little powder to work an AK's gas system, so the gun has to be racked by hand after every shot. A PBS-1 suppressor traps gas and raises the pressure in the barrel, which pushes enough gas into the gas port to cycle the gun. The round and the suppressor were made as a pair. Default = Rack unless a PBS-1 is fitted
        -- 1 = Always rack after every shot
        -- 2 = Rack unless a PBS-1 is fitted
        -- 3 = Never rack
        SubsonicRackRule = 2,
        -- Filling the M249's 200-round box or Guns of Marz's M60 100-round box takes one belt link per round. Unloading a round gives its link back, and a fired round's link comes out with its casing. Link boxes are found in the M249 and M60 kits and in army ammunition storage, and links can be made from sheet metal. Off = the belt boxes load like any magazine, no link boxes are found and the link recipes are hidden. Links already in the world stay. A change takes effect the next time the game is loaded.
        BeltLinks = true,
        -- With Ammo Maker, 15 boxes or bags of one kind of ammunition part (bullets, casings, fired casings and hulls, primers, hulls, slugs, pellets or filler) can be packed into a carton, and 5 cartons into a crate. They are made by players only and never found as loot.
        -- Off = no packing. Cartons and crates already packed can still be opened. Without Ammo Maker this does nothing. A change takes effect the next time the game is loaded.
        AmmoPartCartons = true,
        -- How critical hits are decided when one shot hits several targets, such as shotgun pellets or rounds that pierce. A critical hit does at least double damage, knocks a zombie down and makes a head hit more likely. A shot that hits one target is the same under every choice.
        -- Default is the game's own rule since Build 42.22. One roll when the trigger is pulled decides every target, so a shotgun blast crits with every pellet or with none.
        -- Old is the rule from before Build 42.22. Every target rolls at its own chance.
        -- Enhanced lets every target roll, led by the trigger pull. A critical pull raises the other targets' chance and a plain pull lowers it, as far as Trigger Pull Lead for Gun Critical Hits sets, so on average each target still crits at its own chance. Default = Default
        -- 1 = Default
        -- 2 = Old
        -- 3 = Enhanced
        FirearmCritRule = 1,
        -- Only used when Gun Critical Hits is set to Enhanced. How strongly the trigger pull's roll pulls the other targets' rolls along, from 0 (each target rolls on its own) to 100 (every target copies the trigger pull). At 50, a target with a 30% chance crits at 65% after a critical trigger pull and at 15% after a plain one, so on average it still crits at its own chance. Min: 0 Max: 100 Default: 50
        FirearmCritLead = 50,
        -- Since Build 42.22, a gun's failed hit roll on a zombie only staggers it and does no damage. This sets how much damage such a hit still does, as a share of what the same hit would have done had it landed. The share applies to the final damage, after the body part hit (a foot takes far less than the head), clothing and range. A failed roll never gets the critical hit bonus.
        -- 0 is the game's own rule.
        -- 100 makes every hit that reaches a zombie do full damage, the same as Build 42.21. There it came from a bug, which Build 42.22 fixed.
        -- Hits on players and animals are not changed. Nothing changes while Firearms Use Damage Chance is set to Disabled, where a failed roll is a clean miss. Hits from a failed roll still give Aiming experience. Min: 0 Max: 100 Default: 0
        FirearmMinimumDamage = 0,
        -- A gun with a bayonet fitted (or the SKS's folding one) becomes a spear with Use Bayonet, from its own key (Z by default), the firearm radial or the gun's menu. While the bayonet is in use, the gun cannot fire. It stabs with Gunworks' bayonet stats, trains Spear, Strength and Fitness (on a server too) and wears the bayonet. Stop Using Bayonet gives the gun back as it was.
        -- Off = Gunworks' own bayonet: a shove or a sprint stabs while the gun stays ready to fire, but on a server those stabs give no experience. A change takes effect at once. A gun whose bayonet is in use can still be given back with Stop Using Bayonet.
        FixedBayonets = false,
        -- Zombies carry guns far more often, and every gun, Guns of Marz's included, turns up in more places that bend reality but still make sense in game. Most police officers, soldiers, bandits, hunters, park rangers, survivalists and militia carry a gun (the game arms about one police zombie in four and one soldier or hunter in fifty), ghillie snipers always their rifle. Guns of Marz's post-1993 guns reach gun stores, SWAT armouries and police and civilian zombies, its short submachine guns shoulder holsters and drug labs, its imported pistols holsters, its Russian rifles criminals and survivalists, its M79 and M60 more soldiers, its Double Deuce hunters and its cowboy rifles gun stores and ranger stations. Guns that were still rare are found far more often: crowded spawners turn up more, and a gun that shared one slot with its siblings gets one of its own. With the Post-93 add-on, regular police also carry submachine guns, criminals Grozas, UMP45s and Vector 9mms, survivalists SCAR-Ls, HK416s and Groza-1s, civilians Five-seveNs and Vector SDPs, and the Post-93 civilian rifles can take the place of the game's own semi-automatic rifle wherever it spawns, homes included (only while Guns of Marz's vanilla weapon replacement is on). Guns of Marz's own guns get rarer in the spawners other guns join.
        -- Off = guns only turn up where they would in reality. A change takes effect the next time the game is loaded.
        ExtendLootAreas = false,
        -- Guns saved with a part they no longer take have it taken off and put beside them (Guns of Marz's bipod on the G36C, M4A1, XM177 and MP5s, the foregrips on the CAR-15). The old 9x19mm SMG Family Muzzle Mounting Device is swapped for the 9x19mm Family Muzzle Mounting Device, on guns and loose. Each area is checked as it loads, each player's inventory 10 seconds after joining and each vehicle once loaded, and again whenever they load again.
        -- Off = nothing is checked, which saves that work once a world has been played through. Parts not changed yet stay as they are (an old mount still works as the new one). A change takes effect at once.
        UpdateSavedParts = true,
        -- How often guns turn up, from every mod: Guns of Marz's, Guns of Tien's, the game's own and any other mod's, in containers and on zombies. 100% is the normal amount, 200% about doubles it and 0% means no guns spawn at all. Magazines, ammunition and gun parts are not changed. Guns of Marz's own Loot Multiplier still applies to its guns on top of this.
        -- A change takes effect the next time the game is loaded. Min: 0 Max: 200 Default: 100
        GunLootPercent = 100,
    },
    DAMN = {
        AllowPowerChadSpawns = true,
        AllowPro440Spawns = true,
        AllowDemonChildSpawns = false,
        AllowEV6spawns = true,
        AllowTBCspawns = true,
        AllowUBCspawns = true,
        AllowWreckyMcChevySpawns = true,
        AllowShitSpawns = true,
        AllowCloudSpawns = true,
        AllowManlyMANSpawns = true,
        AllowGreatScottSpawns = false,
        AllowOinkerSpawns = true,
        AllowMrBusSpawns = true,
        AllowChonkerSpawns = true,
        AllowCashcowSpawns = true,
        AllowMcBoxySpawns = true,
        AllowSuckyMcSuckfaceSpawns = true,
        AllowBushmasterSpawns = true,
        AllowContainerSpawns = true,
        AllowBabySpawns = true,
    },
    CF8KSweeper = {
        AllowTiles = true,
        -- You can list exact sprite names or the start of tilepacks. Separate them with ;
        SpriteWhitelist = "brokenglass_1_;trash_01_;d_trash_;street_decoration_01_26;street_decoration_01_27;damaged_objects_01_26;damaged_objects_01_27;damaged_objects_01_18;damaged_objects_01_19;damaged_objects_01_20;damaged_objects_01_21",
        AllowBlood = true,
        AllowGrime = true,
        AllowAshes = true,
        AllowItems = true,
        AllowCorpses = true,
        -- WARNING: items and corpses will be gone forever. This has enormous griefing potential so it is disabled by default.
        AllowUserAutoDelete = false,
    },
    JordanalSpawns = {
        -- Its percentual, but it does share its chance with other outfits, so at 100 you will never get only zombies with this outfits Min: 0.00 Max: 100.00 Default: 0.04
        SWAT_UnitChance = 0.04,
        -- Its percentual, but it does share its chance with other outfits, so at 100 you will never get only zombies with this outfits Min: 0.00 Max: 100.00 Default: 0.02
        SWAT_UnitChance_General = 0.02,
        -- Min: 0.00 Max: 100.00 Default: 0.04
        THORNUnitChance = 0.04,
    },
    B42PackMule = {
        -- Enables attaching lanterns to belt slots.
        Attachment1 = true,
        -- Enables attaching welding torches to back slot.
        Attachment2 = true,
        -- Enables slings to be worn in the satchel slot.
        Satchel1 = true,
        -- Enables cloth gun cases to be worn in the satchel slot.
        Satchel2 = false,
        -- Enables dedicated bracelet slot, can be worn with watches and forearm armor.
        Bracelet = true,
        -- Enabled dedicated watch slot, can be worn with bracelets and forearm armor.
        Watch = true,
        -- If enabled watches and bracelets will be forced to share a slot, but maintain their ability to be worn with forearm armor.
        Exclusion1 = true,
        -- Enables dedicated canteen slot, can be worn with satchels.
        Canteen = true,
        -- Enables dedicated ear protector slot, cannot be worn with full helmets or suit heads.
        Ear = true,
        -- Enables dedicated shoulder slot with the ability to equip alongside backpacks and SCBA gear.
        Shoulder = true,
        -- Enables dedicated slot for duffel and golf bags, can be worn with backpacks.
        Back1 = false,
        -- Enables dedicated cloth gun case slot, can be worn with backpacks and duffels (will overwrite 'Satchel: Sling' if both enabled).
        Back2 = false,
        -- (Singleplayer only) Enables dedicated pouch slot.
        Pouch1 = false,
        -- (Singleplayer only) Enables dedicated wallet slot.
        Wallet1 = false,
        -- If enabled wallets and pouches will be forced to share a slot.
        Exclusion2 = false,
        -- Increases wallet weight reduction from 0 to 30.
        WalletFix = true,
        -- (Does not work with 'Slot: Pouch') Enables keyring auto-equipping behavior to pouches.
        Pouch2 = false,
        -- (Does not work with 'Slot: Wallet') Enables keyring auto-equipping behavior to wallets.
        Wallet2 = false,
        -- Enables carry capacity on all hunting vests and converts them from a clothing item to a container item. If changed mid-game any already existing vests will disappear.
        Vest1 = false,
        -- Enables two new vest attachment slots and allows for firearm magazines/cd players to equip to them.
        Vest2 = false,
        -- (Does not work with 'Vest: Capacity') Enables patching holes on hunting vests.
        Vest3 = false,
        -- Disables the ability to gain holes on all hunting vests (will overwrite 'Vest: Repair' if both enabled).
        Vest4 = false,
        -- Enables webbing slots on all small backpacks.
        Webbing1 = false,
        -- Enables webbing slots on all hiking backpacks.
        Webbing2 = false,
        -- Enables webbing slots on all military and survivor backpacks.
        Webbing3 = false,
        -- Enables webbing slots on all small crafted backpacks.
        Webbing4 = false,
        -- Enables webbing slots on all framepacks.
        Webbing5 = false,
    },
    B42Survival = {
        -- Adds 'Carve Button' recipe to 'Magazine: Pioneering Carvers'.
        LearnedRecipe = true,
        -- Allows smoking Cigarettes, Cigarillos, and Cigars with a lit Torch.
        -- Compatible:
        -- -[B42] Horticulture
        TorchSmoking = true,
    },
    BCGRareWeapons = {
        -- The Viking Axe will not spawn in loot until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 0
        VikingAxeMinDays = 0,
        -- The Reinforced Baseball Bat will not spawn in loot until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 0
        ReinforcedBaseballBatMinDays = 0,
        -- The katana will not spawn in loot until this many days have been survived in the current world. Zero leaves vanilla untouched, which has no day limit on containers. Min: 0 Max: 3650 Default: 0
        KatanaMinDays = 0,
    },
    BetterFireExtinguishers = {
        -- How long an extinguisher lasts while spraying Min: 1 Max: 10 Default: 2
        SprayDurationMultiplier = 2,
    },
    CauseOfDeath = {
        -- Turns the whole mod on or off. Off behaves exactly like vanilla, no death-screen line added.
        Enabled = true,
        -- Includes the vehicle's speed in km/h when the cause of death was a crash.
        ShowCrashSpeed = true,
        -- Names the player who killed you instead of just saying another survivor did.
        ShowKillerName = true,
        -- Shows "You drank bleach" instead of the generic "You were poisoned" when bleach was the cause.
        ShowBleachCause = true,
        -- Also writes the cause of every death (with player name and position) to Zomboid\Logs\<date>_CauseOfDeath.txt and the server console. Always in English. For server admins.
        LogDeaths = true,
    },
    ChevalDeFrise = {
        -- Health of the wooden cheval de frise before the skill bonus.
        -- Total health = base + bonus x Carpentry level (3 to 10). Min: 1 Max: 99999 Default: 300
        WoodBaseHealth = 200,
        -- Extra health for each Carpentry level of the builder (3 to 10). Min: 0 Max: 9999 Default: 10
        WoodScaleHealth = 10,
        -- Health of the metal cheval de frise before the skill bonus.
        -- Total health = base + bonus x Metalworking level (3 to 10). Min: 1 Max: 99999 Default: 600
        MetalBaseHealth = 1000,
        -- Extra health for each Metalworking level of the builder (3 to 10). Min: 0 Max: 9999 Default: 20
        MetalScaleHealth = 20,
    },
    CocaColaICEFreezer = {
        -- Choose how often ICE freezers use the Coca-Cola look.
        -- 10 options; default: 100%. Min: 0 Max: 100 Default: 100
        Chance = 35,
    },
    CyesPushDoors = {
        -- Scales damage dealt to zombies.
        -- 0 disables damage but keeps other effects. Default: 1.0. Min: 0.00 Max: 2.00 Default: 1.00
        ZombieDamageMultiplier = 1.0,
        -- Scales targets per regular impact for all supported doors.
        -- Forced opening always affects its entire eligible crowd; sliding glass doors remain capped at 3. Min: 0.25 Max: 2.00 Default: 1.00
        ZombiesAffectedMultiplier = 1.0,
        -- Scales how many eligible zombies a character can push through before an entrance blocks.
        -- It also changes the pressure used to calculate regular and forced door wear. Garages are excluded. Default: 1.0. Min: 0.50 Max: 2.00 Default: 1.00
        DoorBlockCapacityMultiplier = 1.0,
        -- Chance for a selected eligible zombie to fall during regular, closing, or forced impacts; otherwise it staggers.
        -- Arm strain can reduce it. Sliding glass doors never knock zombies down. Default: 35%. Min: 0 Max: 100 Default: 35
        ZombieKnockdownChance = 35,
        -- Scales every durability loss caused by Push Doors!.
        -- 0 disables regular, forced, and garage wear, including random garage failure. Default: 1.0. Min: 0.00 Max: 3.00 Default: 1.00
        DoorWearMultiplier = 1.0,
        -- Extra wear multiplier for successful forced openings.
        -- Stacks with Door Wear; 0 disables only forced-opening wear. Default: 1.0. Min: 0.00 Max: 3.00 Default: 1.00
        ForcedOpeningDoorWearMultiplier = 1.0,
        -- Extra wear multiplier for garage doors.
        -- Stacks with Door Wear. Default: 1.0. Min: 0.25 Max: 3.00 Default: 1.00
        GarageDoorWearMultiplier = 1.0,
        -- Scales garage failure from Strength and existing damage while Door Wear is above 0.
        -- 0 disables random failure, not normal wear. Default: 1.0. Min: 0.00 Max: 3.00 Default: 1.00
        GarageFailureChanceMultiplier = 1.0,
        -- Scales vanilla Endurance consumed by successful CPD impacts.
        -- 0 disables CPD drain; current Endurance still affects CPD. Default: 1.0. Min: 0.00 Max: 3.00 Default: 1.00
        EnduranceCostMultiplier = 1.0,
        -- Scales the normal chance of fracturing one healthy part of the selected arm: hand, forearm, or upper arm.
        -- At critical endurance, with both arms already at the strain limit, or when the selected arm reaches the limit after the action, fracture risk is always 100%. Default: 1.0. Min: 0.00 Max: 2.00 Default: 1.00
        ForcedOpeningFractureRiskMultiplier = 1.0,
        -- Scales strain added to both arms by regular successful impacts and to the selected arm during forced opening.
        -- It also applies before garage-specific strain. Min: 0.00 Max: 3.00 Default: 1.00
        ArmStrainGainMultiplier = 1.0,
        -- Scales the 20.00 limit and every penalty threshold.
        -- Both arms at the limit block CPD effects. Default: 1.0. Min: 0.25 Max: 5.00 Default: 1.00
        ArmStrainUsageLimitMultiplier = 1.0,
        -- Extra strain multiplier for garage impacts.
        -- Stacks with Arm Strain Gain. Default: 1.0. Min: 0.25 Max: 3.00 Default: 1.00
        GarageArmStrainMultiplier = 1.0,
        -- Scales how arm strain reduces damage and knockdown chance.
        -- Default: 1.0. Min: 0.00 Max: 2.00 Default: 1.00
        ArmStrainPenaltyMultiplier = 1.0,
        -- Scales the anti-spam recovery between CPD impacts: 1.60s at 0-4.99 arm strain, 2.00s light, and 2.50s medium/high.
        -- Low Endurance can add extra recovery time. Default: 1.0. Min: 0.25 Max: 3.00 Default: 1.00
        ArmStrainRecoveryMultiplier = 1.0,
        -- Allows impacts to damage other valid PvP players. On normal doors, fence gates, and double entrances, a stronger target blocks the regular interaction but can be hit through forced opening. Sliding and garage doors do not use the player Strength block.
        DamagePlayers = true,
        -- Allows eligible door impacts to knock down other valid PvP players. Regular impacts use Player Knockdown Chance; forced opening has a 100% knockdown chance across its two-square impact band.
        KnockDownPlayers = true,
        -- Maximum chance for regular impacts after comparing Strength and Fitness.
        -- Winning one stat halves it; winning neither sets it to 0. Forced opening uses 100% while Knock Down Players is enabled. Default: 25%. Min: 0 Max: 100 Default: 25
        PlayerKnockdownChance = 25,
        -- Allows door impacts to damage and stun crawling zombies.
        AffectCrawlers = true,
        -- Allows doors, fences, and double doors to apply mod effects from either side.
        -- Disabled by default. Garages and sliding doors are unaffected.
        AllowImpactsFromBothSides = false,
        -- In MP, locks each player's personal feedback controls and enforces Global Impact Feedback.
        -- The forced-opening shortcut remains available.
        HideIndividualOptions = false,
        -- When personal feedback controls are locked, controls messages, custom animations, and sound effects for everyone.
        GlobalImpactFeedback = true,
    },
    DGMC_Bolt_Cutters = {
        -- whether the lock on garage doors can be cut open
        Allow_Garage_Doors = true,
        -- whether the lock on fence gates can be cut open
        Allow_Fence_Gates = true,
        -- whether bolt cutters can be used to destroy fence sections
        Allow_Fences = true,
        -- the percentage chance to drop a resource when destroying a fence section, 0 to disable Min: 0 Max: 100 Default: 0
        Fence_Wire_Chance = 0,
        -- whether the lock on security shutters over doors and windows can be cut open, the shutters will be destroyed
        Allow_Shutters = true,
        -- a character must have at least this level of strength to perform easy actions, like cutting thin wire fences Min: 0 Max: 10 Default: 3
        Easy_Strength_Req = 3,
        -- a character must have at least this level of strength to perform moderate actions, like cutting locks Min: 0 Max: 10 Default: 5
        Medium_Strength_Req = 5,
        -- a character must have at least this level of strength to perform challenging actions, like cutting thick fences Min: 0 Max: 10 Default: 7
        Hard_Strength_Req = 7,
        -- how many seconds it will take, before strength is factored in Min: 0 Max: 60 Default: 22
        Base_Duration = 22,
        -- how much muscle strain will be applied, before strength is factored in Min: 0.00 Max: 40.00 Default: 4.00
        Base_Muscle_Strain = 4.0,
        Debug_Logging = false,
    },
    DGMC_Cleaning_Wipes = {
        -- Whether you can clean your body with cleaning wipes.
        Clean_Body = true,
        -- Whether you can clean clothing with cleaning wipes.
        Clean_Clothing = true,
        -- Whether you can clean melee weapons with cleaning wipes.
        Clean_Weapons = true,
        -- Whether to remove makeup when cleaning your body.
        Remove_Makeup = true,
        -- How long it takes to clean with wipes, relative to washing with water only.  Lower for faster, higher for slower. Min: 0.00 Max: 10.00 Default: 1.00
        Speed_Mult = 1.0,
        -- When cleaning clothes, their wetness level will be set to a maximum of this value or its current level.  For example with the default value, clothes at 0 wetness would be set to 25, while clothes already at 50 wetness would stay at 50. Min: 0 Max: 100 Default: 25
        Wetness = 25,
        Debug_Logging = false,
    },
    BetterContainers = {
        -- Enables the Proximity Inventory system for this server.
        ProximityEnabled = true,
        -- Forces Proximity Inventory to operate in corpse-only mode. Players cannot switch modes.
        ForceCorpseOnly = false,
        -- Allows players to enable or disable Proximity Inventory via keybind or mod options.
        AllowToggleProximity = true,
        -- Allows players to switch between all-containers mode and corpse-only mode.
        AllowSwitchMode = true,
        -- Enables the Auto-Lock feature. When active, Proximity Inventory will snap back to the selected container unless intentionally changed.
        AutoLockEnabled = true,
        -- Allows players to enable or disable Auto-Lock via mod options.
        AllowToggleAutoLock = true,
    },
    Explosives = {
        -- Off by default. When enabled, the mod's custom throw arc and ground-target marker also apply to vanilla Pipe Bombs, Aerosol Bombs, Smoke Bombs, Flame Traps, Noise Traps, Firecrackers, and Molotov Cocktails (including their sensor, remote, and timer variants where they exist), instead of only this mod's own grenades.
        VanillaBallisticsEnabled = false,
        -- Multiplies the spawn chance of all grenades and mines in loot containers. 0.5 = half as frequent, 1.0 = default, 2.0 = twice as frequent. Min: 0.01 Max: 5.00 Default: 1.00
        LootMultiplier = 1.0,
        -- When enabled, zombies take additional damage while on fire, regardless of the fire source. Disable to use vanilla fire behavior.
        FireDamageEnabled = true,
        -- Multiplies the additional fire damage dealt to burning zombies. 0.5 = about 30% faster than vanilla, 1.0 = about twice as fast, 5.0 = about five times faster than vanilla. Min: 0.50 Max: 5.00 Default: 1.00
        FireDamageMultiplier = 1.0,
        -- Off by default. When enabled, this mod's own grenades (Mk2, M26, M67, M84 Flashbang, M14 TH3) land and sit armed for a few seconds before exploding, instead of detonating immediately on impact. Does not affect mines/Claymores (which already land as placed traps) or vanilla throwables.
        DelayedFuseEnabled = false,
        -- How many seconds a landed grenade sits armed before exploding, when Delayed Fuse on Landing is enabled. Min: 0.50 Max: 10.00 Default: 4.00
        DelayedFuseSeconds = 4.0,
        -- Off by default. When enabled, Shift + Numpad "+" (rebindable in Mod Options) spawns a single flashbang directly into your inventory for quick trajectory testing.
        DebugSpawnKeyEnabled = false,
    },
    FancyHandwork = {
        -- Aiming skill at which the character switches to the tactical aiming animation. <LINE> Set to 0 to always use it. Set to 11 to never use it. Min: 0 Max: 11 Default: 3
        ExperiencedAim = 3,
        -- While standing still, the character turns to face the object being interacted with after this many seconds. <LINE> Requires the turn delay option to be enabled. Min: 0.01 Max: 60.00 Default: 1.00
        TurnDelaySec = 1.0,
        -- Controls when your character is forced to turn towards objects during a world interaction. Default = Do forced turn after turn delay
        -- 1 = Never do forced turn
        -- 2 = Do forced turn after turn delay
        -- 3 = Always do forced turn
        DisableTurn = 2,
        -- How often the character reaches behind instead of turning around. <LINE> The character still turns towards objects that have no rear animation, unless forced turning is disabled. <LINE> Turn delay or disabled turning must be selected for rear animations to appear - 'Always do forced turn' prevents them. Default = Do rear animations until turn delay
        -- 1 = Never do rear animations
        -- 2 = Do rear animations until turn delay
        -- 3 = Always do rear animations
        TurnBehavior = 2,
        -- Hides the progress bar shown while opening or closing a vehicle door, and while entering or exiting a vehicle.
        HideDoorProgressBar = false,
        -- Hides the progress bar shown while the character walks over to a vehicle to interact with it.
        HideVehicleWalkProgressBar = false,
        -- Poses the item held in the off hand instead of leaving it to the vanilla animation. <LINE> Turn this off if you use another animation mod such as Tactical Hold and the two fight over the left arm.
        EnableLeftHandAiming = true,
    },
    FastHoodOpening = {
        -- Value in seconds, where 1.0 equals one second. The lower the number, the faster the hood opens. Recommended: 0.7 Min: 0.10 Max: 30.00 Default: 0.70
        HoodTime = 0.7,
    },
    GasPumpIndicator = {
        -- Adds the pump's remaining fuel to its right-click menu.
        -- Vanilla shows this number in debug mode only.
        ShowFuelAmount = true,
    },
    grin = {
        -- Min: 0 Max: 100 Default: 100
        grin_normal = 90,
        -- Min: 0 Max: 100 Default: 25
        grin_lift = 25,
    },
    H_E_C_U = {
        -- Box used only as a section separator. <LINE><LINE>(Marker without function).
        EmptyBox0 = false,
        -- Box used only as a section category separator. <LINE><LINE>(Marker without function).
        ClothingCategoryDivider = false,
        -- The option to allow H.E.C.U. items to spawn in the world. <LINE><LINE>(will disable the other options in this category.)
        ClothingSelection = true,
        -- Multiplier to increase or decrease the spawn of the clothing. <LINE><LINE>(The value will define the weight that will appear compared to other items.) Min: 0.01 Max: 100.00 Default: 1.00
        ClothingSpawnMult = 1.0,
        -- A list of predefined zones that will spawn in the world. <LINE><LINE> <RGB:0.8,1,0.8> -Wardrobes-:  <RGB:1,1,1> WardrobeGeneric;WardrobeRedneck;ClosetShelfGeneric <LINE> <RGB:0.8,1,0.8> -Gun Store-:  <RGB:1,1,1> GunStoreShelf;CampingStoreClothes <LINE> <RGB:0.8,1,0.8> -Police-:  <RGB:1,1,1> PoliceOutfit;PoliceLockers;PoliceStorageOutfit;PoliceTruckBed <LINE> <RGB:0.8,1,0.8> -Truck Beds-:  <RGB:1,1,1> ArmyLightTruckBed;ArmyHeavyTruckBed;AdventurerTruckBed <LINE> Default = none
        -- 1 = none
        -- 2 = Gun Stores
        -- 3 = Police
        -- 4 = Truck Beds
        -- 5 = Wardrobes
        -- 6 = Gun Stores, Police
        -- 7 = Gun Stores, Truck Beds
        -- 8 = Gun Stores, Wardrobes
        -- 9 = Police, Truck Beds
        -- 10 = Police, Wardrobes
        -- 11 = Truck Beds, Wardrobes
        -- 12 = Gun Stores, Police, Truck Beds
        -- 13 = Gun Stores, Police, Wardrobes
        -- 14 = Gun Stores, Truck Beds, Wardrobes
        -- 15 = Police, Truck Beds, Wardrobes
        -- 16 = Gun Stores, Police, Truck Beds, Wardrobes
        ClothingMoreSpawns = 1,
        -- Manually define Distribution lists. Separate names with ";" or ",". <LINE> <RGB:1,0.8,0.8> It is important to respect capital letters! <LINE> <RGB:1,1,1> You can stack locations if you want them to be more frequent in one location. <LINE><LINE>(-Example-: AmbulanceDriverOutfit <RGB:1,0.8,0> ; <RGB:1,1,1> AmbulanceDriverTools <RGB:1,0.8,0> ; <RGB:1,1,1> Antiques)
        ClothingMoreSpawnsCustom = "",
        -- Box used only as a section separator. <LINE><LINE>(Marker without function).
        EmptyBox0 = false,
        -- Box used only as a section category separator. <LINE><LINE>(Marker without function).
        ZedsCategoryDivider = false,
        -- The option to allow all H.E.C.U. Zeds to spawn in the world. <LINE><LINE>(will disable the other options in this category.)
        ZedsCustomSpawn = true,
        -- Multiplier to increase or decrease the spawn of the Zeds. <LINE><LINE>(The value will define the weight that will appear compared to other Zeds spawn.) Min: 0.01 Max: 100.00 Default: 1.00
        ZedSpawnMult = 1.0,
        -- A list of predefined zones that will spawn in the world. <LINE><LINE> <RGB:0.8,1,0.8> -Default-:  <RGB:1,1,1> Default;Survivalist <LINE> <RGB:0.8,1,0.8> -Police-:  <RGB:1,1,1> Prison;Police;PoliceState <LINE> <RGB:0.8,1,0.8> -Gas Station-:  <RGB:1,1,1> Fossoil;Gas2Go;ThunderGas <LINE> <RGB:0.8,1,0.8> -Hospital-:  <RGB:1,1,1> NursingHome;Doctor;Pharmacist <LINE> Default = none
        -- 1 = none
        -- 2 = Default
        -- 3 = Police
        -- 4 = Gas Station
        -- 5 = Hospital
        -- 6 = Default, Police
        -- 7 = Default, Gas Station
        -- 8 = Default, Hospital
        -- 9 = Police, Gas Station
        -- 10 = Police, Hospital
        -- 11 = Gas Station, Hospital
        -- 12 = Default, Police, Gas Station
        -- 13 = Default, Police, Hospital
        -- 14 = Default, Gas Station, Hospital
        -- 15 = Police, Gas Station, Hospital
        -- 16 = Default, Police, Gas Station, Hospital
        ZedsMoreSpawns = 1,
        -- Manually define "Zombies Zone". Separate names with ";" or ",".<LINE> <RGB:1,0.8,0.8> It is important to respect capital letters! <LINE> <RGB:1,1,1> You can stack zones if you want them to be more frequent in one zone. <LINE><LINE>(-Example-: Default <RGB:1,0.8,0> ; <RGB:1,1,1> Forest <RGB:1,0.8,0> ; <RGB:1,1,1> GunStore)
        ZedsMoreSpawnsCustom = "",
        -- The option for H.E.C.U. Zeds to spawn with items attached to their models, such as radios or knives. <LINE><LINE> Disabling this option will remove radio sound effects from zeds.
        ZedAttachedItems = true,
        -- Manually define "Firearms". Separate names with ",".<LINE> <RGB:1,0.8,0.8> It is important to respect capital letters! <LINE> <RGB:1,1,1> You can stack items if you want them to be more frequent in zeds. <LINE><LINE>(-Example-: D97.MP5 <RGB:1,0.8,0> , <RGB:1,1,1> D97.M1Garant <RGB:1,0.8,0> , <RGB:1,1,1> Base.Baguette)
        ZedAttachedItemsRifleCustom = "",
        -- The option for H.E.C.U. Zeds to spawn with firearms items vanilla. <LINE><LINE> Disable this option so vanilla weapon spawns are not taken into account; custom firearms will still spawn.
        ZedAttachedItemsRifleVanilla = true,
        -- The option for H.E.C.U. Zeds to add items to their inventory and bags as extras.
        ZedAddedItems = true,
        -- The option for H.E.C.U. Zeds to have custom sounds applied to the Zeds themselves.
        ZedAddedSounds = true,
        -- Box used only as a section separator. <LINE><LINE>(Marker without function).
        EmptyBox0 = false,
        -- Box used only as a section category separator. <LINE><LINE>(Marker without function).
        AttachmentsCategoryDivider = false,
        -- Unchecking this box will remove the back attachment "Backpack H.E.C.U. Left" from the H.E.C.U. backpack, but the webbing will remain.
        BackpackBackSlot = true,
        -- Unchecking this box will remove the attachments "SmallBeltRight" and "SmallBeltLeft" from the H.E.C.U. Belt.
        BeltSlots = true,
    },
    ISIL = {
        -- Enables configurable suppression strength and optional suppressor durability. Disabled by default to preserve the original mod balance.
        ExtendedMode = false,
        -- Suppressors lose durability whenever the weapon is fired and are destroyed when exhausted. Only applies while Extended Realism Mode is enabled.
        EnableDurability = true,
        -- Adjusts suppressor wear by ammunition caliber. Small calibers consume less durability, while rifle and shotgun ammunition consume more. Unknown ammunition uses the standard 9mm wear rate.
        CaliberBasedWear = true,
        -- Percentage reduction applied to firearm sound radius and volume in Extended Realism Mode. Min: 0 Max: 100 Default: 60
        ProfessionalNoiseReduction = 60,
        -- Percentage reduction applied to firearm sound radius and volume in Extended Realism Mode. Min: 0 Max: 100 Default: 40
        MetalPipeNoiseReduction = 40,
        -- Percentage reduction applied to firearm sound radius and volume in Extended Realism Mode. Min: 0 Max: 100 Default: 30
        HandTorchNoiseReduction = 30,
        -- Percentage reduction applied to firearm sound radius and volume in Extended Realism Mode. Min: 0 Max: 100 Default: 20
        WaterBottleNoiseReduction = 20,
        -- Number of 9mm-equivalent shots before a professional suppressor is destroyed. Min: 1 Max: 10000 Default: 500
        ProfessionalDurability = 500,
        -- Number of 9mm-equivalent shots before a metal pipe suppressor is destroyed. Min: 1 Max: 10000 Default: 100
        MetalPipeDurability = 100,
        -- Number of 9mm-equivalent shots before a hand torch suppressor is destroyed. Min: 1 Max: 10000 Default: 20
        HandTorchDurability = 20,
        -- Number of 9mm-equivalent shots before a water bottle suppressor is destroyed. Min: 1 Max: 10000 Default: 5
        WaterBottleDurability = 5,
    },
    JullesLiquidTankers = {
        -- 100 = normal, 50 = half as many, 200 = twice as many, 0 = none.
        -- 
        -- Most tankers park near their own company: Fossoil depots, fire and ranger stations, the airport, farms, distilleries, Spiffo's, construction sites and so on. Any of them can also turn up in parking lots, traffic jams and junkyards.
        -- 
        -- Only changes areas you haven't explored yet, after a game restart. Min: 0 Max: 1000 Default: 100
        SpawnPercent = 100,
        -- How much a tanker's tank holds. If you lower it, tanks that hold more lose the extra. Min: 100 Max: 10000 Default: 2000
        TankCapacity = 2000,
        -- How far apart two vehicles can be when you pump between them. You need a rubber hose. Min: 2 Max: 10 Default: 6
        HoseReach = 6,
        -- Kimble Konstruction and March Ridge trucks spawn with wet concrete or wet plaster. Turned off, they spawn empty.
        SpawnConstruction = true,
        -- Everything propane in this mod: the propane trucks, the big propane storage tanks you can fill a truck from, and refilling your propane tanks, blowtorches and lanterns from a truck or a storage tank.
        -- 
        -- Turned off partway through a game, trucks already parked stay where they are and propane already in a tank can still be dumped on the ground. Storage tanks keep what they held for if you turn it back on.
        Propane = true,
        -- How much the big propane tanks at gas stations and industrial yards hold. They start full. The small single tanks hold a quarter of that. For scale, a propane tank you carry holds 20 L. Min: 20 Max: 20000 Default: 3000
        PropaneDepotCapacity = 3000,
        -- Turns up anywhere: parking lots, traffic jams and junkyards. Painted a random colour and usually carrying water, dirty water or gasoline. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryPlain = true,
        -- Parks at Fossoil depots and turns up at random elsewhere. Usually carries gasoline. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryFossoil = true,
        -- Parks on farms and turns up at random elsewhere. Usually carries cow's milk. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryOvo = true,
        -- Parks in tradespeople's driveways and turns up at random elsewhere. Carries sewage (dirty water). Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryUncloggers = true,
        -- Parks at McCoy Logging yards and turns up at random elsewhere. Usually carries gasoline. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryMccoy = true,
        -- Parks at the airport's service lots and turns up at random elsewhere. Usually carries gasoline. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryAirport = true,
        -- Parks at fire stations and turns up at random elsewhere. Usually carries water. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryFire = true,
        -- Parks at ranger stations and turns up at random elsewhere. Usually carries water. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryRanger = true,
        -- Turns up at random. Usually carries gasoline. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryArmy = true,
        -- Parks at the Knox Distillery and turns up at random elsewhere. Usually carries whiskey. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryKnoxdisti = true,
        -- Parks at the Scarlet Oak distillery and turns up at random elsewhere. Usually carries brandy. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryScarletoak = true,
        -- Parks at Mass Gen Fac and turns up at random elsewhere. Usually carries cleaning liquid. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryMassgenfac = true,
        -- Parks at Spiffo's restaurants and turns up at random elsewhere. Usually carries Spiffo's Juice. Turned off, other trucks take its place in areas you haven't explored yet.
        LiverySpiffo = true,
        -- Turns up at random. Usually carries beer. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryCharlemange = true,
        -- Turns up at random. Usually carries beer. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryGenuinebeer = true,
        -- Turns up at random. Usually carries orange soda. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryCitr8 = true,
        -- Parks at carpenters' and construction sites and turns up at random elsewhere. Carries wet concrete or wet plaster. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryKimble = true,
        -- Parks at construction sites and turns up at random elsewhere. Carries wet concrete or wet plaster. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryMarchridge = true,
        -- Parks at LectroMax utility yards and turns up at random elsewhere. Carries propane. Only while Propane is on. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryKnobcreek = true,
        -- Parks at business lots and turns up at random elsewhere. Carries propane. Only while Propane is on. Turned off, other trucks take its place in areas you haven't explored yet.
        LiveryDirectflame = true,
    },
    KI5GF = {
        -- Raises the MAN KAT1's suspension travel and rest length so it climbs back out of the ground instead of staying sunk, and stiffens it so the extra travel does not turn into a bounce. Turn off to leave the truck exactly as KI5 ships it.
        FixKat1Suspension = false,
    },
    KillCount = {
        -- May provoke stutters.
        doExport = false,
        -- Includes all kills into the final value in Post Death floating text.
        includePostDeathUI = true,
        -- Target time (in milliseconds) between two updates in multiplayer. Small value gives reactivity. High value reduces network use and server workload. Min: 0 Max: 10000000 Default: 500
        MaxUpdateDelay = 1000,
        -- Each client can see every character score. Deactivate on (very large) servers to reduce Global Mod Data transfer load.
        shareOnServer = true,
        -- Dead characters are kept and count toward server kills. Deactivate for server that never wipe.
        keepTrackOfDead = true,
    },
    LanternsOnTheFloorFix = {
        -- Min: 0.00 Max: 1.00 Default: 0.50
        FlameR = 0.5,
        -- Min: 0.00 Max: 1.00 Default: 0.40
        FlameG = 0.4,
        -- Min: 0.00 Max: 1.00 Default: 0.33
        FlameB = 0.33,
        -- Min: 25 Max: 300 Default: 100
        FloorLightSize = 100,
    },
    DynamicBackpacks = {
        -- Allows items with the SharpKnife tag to remove upgrades.
        KnivesCanRemove = true,
        -- Base amount of upgrades every Inventory Container item will have Min: 0 Max: 10 Default: 1
        BaseUpgradeSlots = 1,
        -- Extra/Less Upgrade slots for containers that can go on the back Min: -20 Max: 10 Default: 1
        BackSlotModifier = 1,
        -- Extra/Less upgrade slots for containers that go on the fanny pack front/back spots Min: -20 Max: 10 Default: 0
        FannySlotModifier = 0,
        -- Extra/Less upgrade slots for containers that are either not equipped or equipped in other locations. Min: -20 Max: 10 Default: 0
        OtherSlotModifier = 0,
        -- Every X levels of tailoring will give all containers another upgrade slot. 
        -- (0 to disable) Min: 0 Max: 10 Default: 10
        TailoringModifier = 10,
        -- Percentage bonus of the containers original capacity. Min: 0.00 Max: 1.00 Default: 0.10
        ClothCapacityPercentage = 0.1,
        -- Additive bonus to container capacity. Min: -100 Max: 100 Default: 1
        ClothCapacityBonus = 1,
        -- Weight Efficiency bonus, applies to missing weight reduction of bag 
        -- (50% bonus on an 80% bag results in 90% total reduction)
        -- (30% bonus on a 70% bag results in 79% total reduction) Min: 0.01 Max: 1.00 Default: 0.15
        ClothReductionPercentage = 0.15,
        -- Multiplier applied to loot spawns for all Cloth upgrades. Min: 0.00 Max: 100.00 Default: 1.00
        ClothLootSpawns = 1.0,
        -- Percentage bonus of the containers original capacity. Min: 0.00 Max: 1.00 Default: 0.20
        JeanCapacityPercentage = 0.2,
        -- Additive bonus to container capacity. Min: -100 Max: 100 Default: 1
        JeanCapacityBonus = 1,
        -- Weight Efficiency bonus, applies to missing weight reduction of bag 
        -- (50% bonus on an 80% bag results in 90% total reduction)
        -- (30% bonus on a 70% bag results in 79% total reduction) Min: 0.01 Max: 1.00 Default: 0.25
        JeanReductionPercentage = 0.25,
        -- Multiplier applied to loot spawns for all Denim upgrades. Min: 0.00 Max: 100.00 Default: 1.00
        JeanLootSpawns = 1.0,
        -- Percentage bonus of the containers original capacity. Min: 0.00 Max: 1.00 Default: 0.25
        LeatherCapacityPercentage = 0.25,
        -- Additive bonus to container capacity. Min: -100 Max: 100 Default: 2
        LeatherCapacityBonus = 2,
        -- Weight Efficiency bonus, applies to missing weight reduction of bag 
        -- (50% bonus on an 80% bag results in 90% total reduction)
        -- (30% bonus on a 70% bag results in 79% total reduction) Min: 0.01 Max: 1.00 Default: 0.35
        LeatherReductionPercentage = 0.35,
        -- Multiplier applied to loot spawns for all Leather upgrades. Min: 0.00 Max: 100.00 Default: 1.00
        LeatherLootSpawns = 1.0,
        -- Percentage bonus of the containers original capacity. Min: 0.00 Max: 1.00 Default: 0.35
        MilitaryCapacityPercentage = 0.35,
        -- Additive bonus to container capacity. Min: -100 Max: 100 Default: 2
        MilitaryCapacityBonus = 2,
        -- Weight Efficiency bonus, applies to missing weight reduction of bag 
        -- (50% bonus on an 80% bag results in 90% total reduction)
        -- (30% bonus on a 70% bag results in 79% total reduction) Min: 0.01 Max: 1.00 Default: 0.50
        MilitaryReductionPercentage = 0.5,
        -- Multiplier applied to loot spawns for all Military upgrades. Min: 0.00 Max: 100.00 Default: 1.00
        MilitaryLootSpawns = 1.0,
    },
    LightSwitchBacklight = {
        WallSwitchesOnly = true,
    },
    M13ReadingTweaks = {
        -- Enable this to allow you to read a book while walking.
        RWW = true,
        -- Enable this to blur the surrounding area while your character is reading.
        RB = true,
        -- Sets reading overlay darkness from 0% (none) to 100% (maximum darkness). Min: 0.00 Max: 100.00 Default: 50.00
        RBD = 50.0,
        -- This value multiplies reading speed while your character is sitting or resting. Min: 0.01 Max: 100.00 Default: 2.00
        PSM = 2.0,
    },
    MGRS = {
        -- Default = Alpha-Numeric
        -- 1 = Alpha-Numeric
        -- 2 = Numeric-Numeric
        -- 3 = Alpha-Alpha
        style = 1,
    },
    MHP = {
        -- Adds the 'Replace Bandage' context-menu entry for dirty bandages.
        EnableReplaceBandage = true,
        -- Shows the blue indicator when a bandage or splint can be removed safely.
        ShowSafeRemoveIndicator = true,
        -- Shows the purple indicator when stitched wounds should be checked.
        ShowStitchInspectIndicator = true,
    },
    MonsterBlackFridge = {
        -- Choose how often industrial fridges use the Monster look.
        -- 10 options; default: 100%. Min: 1 Max: 11 Default: 5
        Distribution = 10,
    },
    MWPWeapons = {
        -- How often MWP melee weapons spawn in containers. Normal = the pack's default tuning. Scales all weapons equally, so rare weapons stay rare relative to common ones. Stacks with the vanilla loot rarity settings. Custom uses the multiplier below. Default = Normal
        -- 1 = Extremely Rare
        -- 2 = Rare
        -- 3 = Normal
        -- 4 = Common
        -- 5 = Abundant
        -- 6 = None
        -- 7 = Custom
        SpawnRate = 3,
        -- Only used when Weapon Spawn Rate is set to Custom. 1.0 = Normal tuning, 0 = no container spawns, 10 = 2.5x the Abundant preset. For reference: Extremely Rare 0.1, Rare 0.5, Common 2, Abundant 4. Min: 0.00 Max: 10.00 Default: 1.00
        CustomSpawnMultiplier = 1.0,
    },
    NeatCrafting = {
        -- When enabled, Neat Crafting uses ingredients and tools directly from accessible containers instead of transferring them to the character's main inventory first. This differs from vanilla Crafting behavior and can make some crafting actions faster. Default: Off.
        CraftDirectFromAccessibleContainers = false,
    },
    NeatLockpicking = {
        -- When off, vehicles use the vanilla hotwire action instead of the wire minigame.
        EnableHotwire = true,
        -- When on, locked windows can be opened with a lockpick, same as with a crowbar.
        EnableWindowLockpick = false,
        -- Min: 3 Max: 10 Default: 6
        PinCount = 6,
        -- Min: 0 Max: 100 Default: 50
        BreakChanceAtZeroSkill = 50,
        -- Min: 0 Max: 100 Default: 5
        BreakChanceMinimum = 5,
        NoiseOnFail = true,
        ResetPinsOnBreak = true,
        -- Min: 0.10 Max: 5.00 Default: 1.00
        BrokenLockpickDuration = 1.0,
        -- Min: 1 Max: 10 Default: 4
        RandomPinCountMin = 4,
        -- Min: 1 Max: 10 Default: 7
        RandomPinCountMax = 7,
        -- Min: 3 Max: 10 Default: 8
        ReinforcedDoorPinCount = 8,
        -- Degrees per second for the crowbar minigame on normal doors and windows. Default 180. Min: 90 Max: 900 Default: 180
        NormalDoorArrowSpeed = 180,
        -- Degrees per second for the crowbar minigame on security doors. Default 360. Min: 180 Max: 1800 Default: 360
        ReinforcedDoorArrowSpeed = 360,
        -- When on, a hit on a security door reverses the arrow direction.
        ReinforcedReverseArrowOnHit = true,
        -- Progress added per yellow-zone hit on security doors. Default 10%. Min: 1 Max: 100 Default: 10
        ReinforcedYellowHitValue = 10,
        -- Progress added per green-zone hit on security doors. Default 20%. Min: 1 Max: 100 Default: 20
        ReinforcedGreenHitValue = 20,
        -- When on, crowbar minigame progress slowly drops if you wait.
        CrowbarProgressDecayEnabled = true,
        -- Seconds between each decay tick. Default 2. Min: 0.50 Max: 10.00 Default: 2.00
        CrowbarProgressDecayInterval = 2.0,
        -- Progress removed each decay tick. Default 1%. Min: 1 Max: 10 Default: 1
        CrowbarProgressDecayAmount = 1,
        -- Multiplier on endurance lost per crowbar swing. Default 0.5 (half of the old drain). 1.0 is the previous rate. Min: 0.10 Max: 3.00 Default: 0.50
        CrowbarExhaustionMultiplier = 0.5,
        -- When on, pins bind after about 50% lift. The first pin in the sequence is stiffest. Off by default.
        PinResistanceEnabled = false,
    },
    VMZ = {
        -- Determines whether military road stories will spawn in the game.
        RoadStories = true,
        -- Allows you to edit the chances of military road stories appearing. Min: 0.00 Max: 5.00 Default: 1.00
        RoadStoriesMultiplier = 1.0,
        -- Minimum amout of days (since start of apocalypse) after which road stories will begin to spawn. Min: 0 Max: 1000 Default: 5
        RoadStoriesMinDay = 5,
        -- Maximum amout of days (since start of apocalypse) after which road stories will stop spawning. Min: 0 Max: 1000 Default: 90
        RoadStoriesMaxDay = 90,
        -- Determines whether a vehicle can spawn in a regular parking stall (near shops, houses) as police and fire department cars occasionally do.
        SpecCar = false,
        -- Set spawn rate for vehicles in military zone. Min: 0 Max: 100 Default: 16
        SpawnRate = 16,
        -- Set condition of vehicle parts (should be 'damaged') that spawn in military zone. Recommend use it in pair with 'Chance of having a damaged part'. So if you want ~100% vehicle set 'Vehicles condition' = 100 and 'Chance of having a damaged part' = 100. Min: 0 Max: 100 Default: 50
        VehiCond = 50,
        -- Set chance of having a 'damaged' part for vehicles in military zone (the part's condition applies specifically to 'damaged' parts, so if the chance is 100 and the durability is 100, the overall condition indicator of the car will also be ~100%). Min: 0 Max: 100 Default: 0
        PartDamage = 0,
        -- Set chance to spawn a key in vehicle and near it (zombies, floor, buildings). Min: 0 Max: 100 Default: 70
        KeySpawn = 70,
    },
    NestedHealthInfo = {
        -- Viewing status requires the skill level (greater than or equal to this value). Min: 0 Max: 10 Default: 3
        DoctorLevelForInfo = 2,
    },
    StartingInjuriesMod = {
        -- Check to enable the initial fires for the Blackout (CDDA) and Flaming Wreck traits.
        EnableBlackoutExplosions = true,
        -- Check to add adhesive bandages to starting inventory when taking certain challenge traits, reducing initial difficulty.
        EnableBandageAssistance = false,
        -- If unchecked, this trait cannot be chosen when creating a character.
        allscratchedup = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        housefire = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        bleedingout = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        squalor = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        headshot = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        skullfracture = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        brokenarm = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        brokenleg = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        blackout = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        crushedhands = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        mauled = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        carcrash = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        burnpatient = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        flamingwreckage = true,
        -- If unchecked, this trait cannot be chosen when creating a character.
        leftfordead = true,
    },
    PompsItems = {
        -- Enables a mystery food item that can be opened to receive a random, low-tier food off of zombies.
        ZombieLoot = true,
        -- Multiplier for the spawn chance of food and drink on zombies.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        ZombieLootSpawnRate = 1.0,
        -- Enables 'Cosmos Co. Canned Stallion Milk' to spawn in the game world.
        StallionMilk = true,
        -- Enables Easter-themed candies to spawn in the game world.
        EasterStuff = true,
        -- Multiplier for the spawn chance of candy.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        CandySpawnRate = 1.0,
        -- Multiplier for the spawn chance of snack foods.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        SnacksSpawnRate = 1.0,
        -- Multiplier for the spawn chance of canned items.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        CannedGoodsSpawnRate = 1.0,
        -- Multiplier for the spawn chance of foods found in refrigerators.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        RefrigeratedGoodsSpawnRate = 1.0,
        -- Multiplier for the spawn chance of foods found in freezers.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        FrozenGoodsSpawnRate = 1.0,
        -- Multiplier for the spawn chance of miscellaneous foods.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        MiscSpawnRate = 1.0,
        -- Multiplier for the spawn chance of drinks.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        DrinksSpawnRate = 1.0,
        -- Multiplier for the spawn chance of energy drinks.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        EnergyDrinkSpawnRate = 1.0,
        -- Multiplier for the spawn chance of alcoholic items.
        --  Min: 0.00 Max: 100.00 Default: 1.00
        LiquorSpawnRate = 1.0,
    },
    ProjectCook = {
        -- Allows Project Cook to use frozen food in Base Cooking and Cooking by Recipes even when the base-game recipe requires thawed ingredients. Disabled by default. Only affects Project Cook.
        AllowFrozenCooking = false,
    },
    PropaneExchangeCabinet = {
        -- Turn OFF to make the mod completely dormant: no spawning, no recovery, no cabinet visual updates - while the mod stays loaded so your save (especially multiplayer) remains loadable. Use this instead of uninstalling on game 42.20.4+, which cannot cleanly uninstall mods with craftable furniture. Existing cabinets remain as plain containers. A relog may be needed after changing this mid-save.
        Enabled = true,
        -- Chance that a propane exchange cabinet spawns at each eligible location (Fossoil/Gas2Go gas stations, Zippee's convenience stores). Rolled ONCE per station per save - a station that rolls empty stays empty on that save. 0 = never, 100 = always. Min: 0 Max: 100 Default: 50
        SpawnChance = 30,
        -- Upper limit on how many propane tanks a spawned cabinet is stocked with (actual count is random from 0 to this). Min: 0 Max: 6 Default: 6
        MaxTanks = 6,
        -- Relative weight for a tank being near-full (90%-100%). Weighted against the near-empty weight. Tanks are never in the 20%-90% range. Min: 0 Max: 100 Default: 55
        FillWeightFull = 55,
        -- Relative weight for a tank being near-empty (0%-20%). Min: 0 Max: 100 Default: 15
        FillWeightEmpty = 15,
        -- Chance that a stocked propane cabinet includes the recipe-teaching magazine (Welder Special Edition). 0 = never, 100 = always -- subject to the one-per-save limit below, if enabled. Min: 0 Max: 100 Default: 25
        MagazineChance = 25,
        -- If enabled, the magazine stops dropping after the first copy is found on this save (not per player -- see mod notes for the multiplayer caveat). If disabled, it can drop repeatedly at the chance above.
        MagazineOnePerSave = true,
        -- If selected only weathered cabinets will spawn, existing cabinets are not affected.
        RemoveNewCabinets = false,
    },
    PushVehicle = {
        AllowSidePushing = true,
        -- Min: 0.00 Max: 10.00 Default: 1.00
        StaminaCostMultiplier = 1.0,
        -- Min: 0.00 Max: 10.00 Default: 1.00
        PushCooldownSeconds = 1.0,
        -- Min: 0 Max: 100000 Default: 0
        MaximumPushableWeight = 0,
    },
    RealisticRecipes = {
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeBeefJerky = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegar = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeFrenchFries = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamFruit = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamMarmalade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePasta = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePancakeMix = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeWoodenMallet = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeFunnel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRollingPin = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeLongStickFromBranch = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeLongStickFromLargeBranch = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeLongHandleFromBranches = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTreeBranchFromTwigs = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCheese = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeYeast = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegarBeer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegarCider = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegarChampagne = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRopeFromTwine = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRopeFromRags = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTwineFromRags = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCheeseFromCannedMilk = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeGravyRoux = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMarinara = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCandleTallow = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamApple = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamPear = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegarAged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeVinegarBoxed = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeFlourFromWheat = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeDough = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTortilla = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCornmeal = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCornbread = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePopcorn = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamGrape = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamPineapple = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeJamBanana = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMarmaladeLime = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeKetchup = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSeasoningSalt = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCheeseFromPowderMilk = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRippedSheetsFromRoll = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeDenimStripsFromRoll = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCheeseCloth = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSterilizeRippedSheets = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeBroom = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMop = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCheeseGrater = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeFishingHookWire = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeKitchenTongs = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSheetRopeFromRags = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeGaffhook = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeGlueFromBones = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeButter = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRiceVinegarSeasoned = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeBrush = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeFeedingBottle = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeImprovedSpear = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeKatanaBlade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleKatana = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMasterworkSpear = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeKatanaHandle = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeBaseballBat = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMetalBaseballBat = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeViseGrips = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeSheetMetalSnips = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgePliers = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeCalipers = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeWeldingMask = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeLongSpear = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleSledgehammer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleBallPeenHammer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleSmithingHammer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleClubHammer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleHammer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePickles = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTofu = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePeanutButter = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMayo = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSugarFromBeets = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SqueezeOrangeJuice = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTortillaChips = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePretzel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCrackers = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SaltCureHam = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SaltCureBacon = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_DehydrateLegumes = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTomatoPaste = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeAnimalFeed = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeScrews = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeWire = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeHeavyChain = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgePadlock = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeGardenSaw = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeHacksawBlade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeKettle = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeSutureNeedle = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeRakeHead = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleLeafRake = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleWoodAxe = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleMachete = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_CarveMortarPestle = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ChopTwigsFromBranch = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_CarveBobber = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_CarveComb = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeStrainer = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeShovel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRagFilter = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewBathTowel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewOvenMitt = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewBriefcase = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewSatchel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_CarveKnittingNeedlesWood = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewBandana = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_WrapBurlapGloves = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTireFlipFlops = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewSlippers = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleFirstAidKit = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleSewingKit = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeToolbox = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakePencil = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeNotebook = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeMacheteBladeNoTang = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeFireAxeHead = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleFireAxe = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleHandAxe = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssemblePickAxe = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeCrudeMachete = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_HatchetSawblade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeBarbell = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleIronMace = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleLongMace = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeRailroadSpikePuller = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgePipeWrench = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeBoltCutters = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeTireIron = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeNightstick = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_GrindSpikeKnife = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeGardenForkHead = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleGardenFork = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleSpadeForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleGardenHoeForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleRake = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleBallPeenHammerForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleClubHammerForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleHammerForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_AssembleWoodAxeForged = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_CarveGavel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeMetalPipe = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeRailroadSpike = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeNutsBolts = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeCircularSawblade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ForgeSmallSawblade = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeKeyBlank = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_ExtractAluminum = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_FillClaybag = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMayonnaise = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeChocolate = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeChocolateChips = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeGravyMix = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeTortillaChipsFromScratch = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSausage = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeMincedMeat = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSourCream = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeBouillonCube = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeRockCandy = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeSimpleSyrup = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_MakeIcecream = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewLeatherSatchel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewHideSatchel = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewSchoolbag = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewDuffelBag = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewHikingBag = true,
        -- When disabled, this recipe is removed from the crafting menu.
        Enable_SewBigHikingBag = true,
    },
    ReBandaged = {
        -- <GREEN> ENABLED - mod picks the best available bandage and offers it in the context menu. 
        --  <RED> DISABLED - mod shows a submenu with all available bandages for manual selection.
        AutoPick = true,
        -- <GREEN> ENABLED - mod disinfects wounds using the best available disinfectant before replacing a bandage. 
        --  <RED> DISABLED - mod does not disinfect wounds before replacing a bandage.
        AutoDisinfect = false,
        -- <GREEN> ENABLED - mod searches for bandages in all containers (inventory, backpacks, nearby items, etc.). 
        --  <RED> DISABLED - mod searches for bandages in the inventory only.
        AutoSearch = true,
        -- <GREEN> ENABLED - mod tries to translate context menu actions to your local language using in-game translations. 
        --  <RED> DISABLED - mod uses the translations that come in a package. 
        --  <ORANGE> Note: might not work the best for all languages.
        AutoTranslate = false,
        -- <GREEN> ENABLED - mod shows the context menu actions for dirty bandaged body parts only. 
        --  <RED> DISABLED - mod shows the context menu actions for all bandaged body parts.
        OnlyDirty = false,
        -- <GREEN> ENABLED - mod specifies the best bandage in the context menu (e.g. «Replace Bandage (Rag)»). 
        --  <RED> DISABLED - mod does not specify the best bandage in the context menu (e.g. «Replace Bandage»). 
        --  <ORANGE> Note: works only if «Auto-Pick Best Bandage» is ENABLED.
        SpecifyPick = false,
    },
    SaucedCarts = {
        -- Enable or disable the SaucedCarts mod.
        EnableMod = true,
        -- EXPERIMENTAL — off by default. Allows loading and unloading corpses to/from carts via grapple + right-click 'Load into Cart'. Includes vanilla-faithful rot accounting (corpses age in the cart, despawn at the sandbox HoursForCorpseRemoval threshold). Still being tested in MP — opt in if you want to try it; expect rough edges.
        EnableCorpseStorage = false,
        -- Only matters on servers that run world cleanup in keep-list mode (ItemRemovalListBlacklistToggle enabled), where every item type not on the WorldItemRemovalList is deleted at chunk load — including carts left on the ground with all their cargo. When this option is enabled, SaucedCarts adds its cart types to that list in memory at every boot so cleanup can never delete a cart. Off by default because it changes how your cleanup list behaves; nothing is ever written to your config files.
        ProtectFromWorldCleanup = false,
        -- How often carts spawn in the world. 100 = default, 0 = no spawns, 200 = double spawns. Min: 0 Max: 500 Default: 100
        SpawnRate = 50,
        -- Multiplier for cart capacity. 100 = default, 50 = half capacity, 200 = double capacity. Min: 25 Max: 400 Default: 100
        CapacityMultiplier = 100,
        -- Multiplier for cart durability. 100 = default, 50 = breaks faster, 200 = lasts longer. Min: 25 Max: 400 Default: 100
        DurabilityMultiplier = 100,
        -- Maximum number of carts that can spawn in a single building. 1 = default, 5 = max. Min: 1 Max: 5 Default: 1
        MaxCartsPerBuilding = 1,
        -- Percentage of item weight reduced when stored in carts. 95 = items weigh 5% of normal (default), 100 = items weigh nothing, 0 = no reduction. Min: 0 Max: 100 Default: 95
        WeightReduction = 75,
        -- Movement speed penalty while pushing a cart. 100 = default (slightly slower run), 0 = no penalty, 500 = five times the penalty. High values make pushers too slow to sprint, which also disables the stand-on-and-ride sprint animation. Min: 0 Max: 500 Default: 100
        SpeedPenaltyMultiplier = 100,
        -- How much condition is restored per repair. 100 = default, 200 = double repair, 50 = half repair. Min: 25 Max: 400 Default: 100
        RepairAmountMultiplier = 100,
        -- How long repairs take. 100 = default, 50 = faster repairs, 200 = slower repairs. Min: 25 Max: 400 Default: 100
        RepairTimeMultiplier = 100,
        -- When enabled, Maintenance skill improves repair effectiveness and speed, and awards XP.
        MaintenanceSkillBonus = true,
        -- Enable detailed debug logging. Disable for better performance when playing with PZ debug mode on.
        EnableDebugLogs = false,
        -- When enabled, carts only spawn in buildings PZ flags as shops (BuildingDef.isShop). Reduces surprise spawns at the cost of some legitimate spawn locations. Combined with the always-on residential/outdoor filter.
        StrictShopOnly = false,
        -- How often carts spawn outdoors in vehicle zones — store parking lots, residential driveways, and trailer-park parking (the same map zones that spawn cars), like an abandoned 'escaped cart'. Off = indoors only. Scales with Spawn Rate. Default = Medium
        -- 1 = Off
        -- 2 = Low
        -- 3 = Medium
        -- 4 = High
        OutdoorSpawnDensity = 3,
        -- EXPERIMENTAL — off by default. How often a spawned cart comes pre-loaded with loot that fits where it spawned — groceries outside homes and lots, materials/tools in warehouses and stores, and (very rarely) a survivor's cache of weapons and ammo. Most carts stay empty, so a loaded one is a find. Still being tested — opt in if you want to try it; expect rough edges. Off = always empty (default). Default = Off
        -- 1 = Off
        -- 2 = Rare
        -- 3 = Some
        -- 4 = Common
        LoadedCartSpawns = 1,
    },
    ShelterHoldBeehive = {
        -- Allows Zombees to appear while foraging and when disassembling wild honeycombs. When disabled, existing Zombees are kept for save compatibility but cannot be inserted into a hive again after removal.
        EnableZombees = true,
        -- When enabled, bee stings cause temporary pain in the injured body part in addition to the minor scratch. Disabling this option does not change sting chance, scratches, sound, clothing protection or other bee-sting rules. Default: enabled.
        EnableBeeStingPain = true,
        -- When enabled, Bait Hive > Add Bait only shows bait that can attract a Wild Honeycomb: Honey, Beeswax, Sugar, Brown Sugar, Sugar Cubes and Sugar Packet. Disabled by default to preserve standard trapping-menu behavior, which may allow other foods to be added even when they cannot catch anything in this trap.
        HideInvalidBaitHiveBaits = false,
        -- Minimum local air temperature at the Beehive square for Honeybee Queens to produce honey. Default: 12 °C. Min: -50.00 Max: 50.00 Default: 12.00
        HoneybeeMinTemperature = 12.0,
        -- Maximum local air temperature at the Beehive square for Honeybee Queens to produce honey. Default: 32 °C. Min: -50.00 Max: 60.00 Default: 32.00
        HoneybeeMaxTemperature = 32.0,
        -- Minimum local air temperature at the Beehive square for Bumblebee Queens to produce honey. Bumblebees tolerate a wider range than Honeybees. Default: 5 °C. Min: -50.00 Max: 50.00 Default: 5.00
        BumblebeeMinTemperature = 5.0,
        -- Maximum local air temperature at the Beehive square for Bumblebee Queens to produce honey. Bumblebees tolerate a wider range than Honeybees. Default: 35 °C. Min: -50.00 Max: 60.00 Default: 35.00
        BumblebeeMaxTemperature = 35.0,
        -- Multiplies Hive Frame honey production speed after queen, frame, season and indoor/outdoor modifiers. Default: 1.0x. Min: 0.00 Max: 5.00 Default: 1.00
        HoneyProductionSpeedMultiplier = 1.0,
        -- Radius in squares around a Beehive affected by its daily plant growth bonus. Default: 2 squares, producing a 5x5 area centered on the hive. Min: 0 Max: 10 Default: 2
        PlantGrowthBoostRadius = 2,
        -- Multiplies biome abundance weights for Honeybee Queens, Bumblebee Queens, Zombee Queens and Wild Honeycombs found through foraging. Does not change Bait Hive capture chances. Default: 1.0x. Min: 0.00 Max: 5.00 Default: 1.00
        BeeForagingAbundanceMultiplier = 1.0,
    },
    ZCollision = {
        -- Min: 3 Max: 15 Default: 6
        MaxHitboxes = 6,
        -- Min: 3 Max: 15 Default: 6
        MaxDistanceFromPlayer = 6,
        -- Min: 0.01 Max: 0.99 Default: 0.46
        BaseRadius = 0.46,
        -- Min: 0.01 Max: 0.99 Default: 0.05
        BasePushForce = 0.05,
        -- Min: 0.01 Max: 0.99 Default: 0.65
        StunRadius = 0.65,
        -- Min: 0.01 Max: 0.99 Default: 0.19
        StunPushForce = 0.19,
        -- Min: 0.01 Max: 0.99 Default: 0.75
        FallingRadius = 0.75,
        -- Min: 0.01 Max: 0.99 Default: 0.24
        FallingPushForce = 0.24,
        DebugMode = false,
    },
    STA_PryOpen = {
        -- Toggle wheather prying gets easier with consecutive failures. (1% bonus up to 15%)
        PryEnablePity = false,
        -- Base success chance before modifiers. Min: 0.01 Max: 1.00 Default: 0.25
        PryChanceBase = 0.25,
        -- Allows prying while under minimum strength level at a disadvantage.
        PryEnableSoftMin = false,
        -- Success chance multipler for being under minimum strength (applied after other multipliers).  Min: 0.00 Max: 1.00 Default: 0.50
        PryBonusSoftMin = 0.5,
        -- Success chance bonus per Strength level. Min: 0.00 Max: 1.00 Default: 0.03
        PryBonusSkillStrength = 0.03,
        -- Success chance bonus per Carpentry level (only for standard doors and windows). Min: 0.00 Max: 1.00 Default: 0.03
        PryBonusSkillCarpentry = 0.03,
        -- Success chance bonus per Blacksmith level (only for security doors and garage doors). Min: 0.00 Max: 1.00 Default: 0.03
        PryBonusSkillBlacksmith = 0.03,
        -- Success chance bonus per Mechanics level (only for vehicle doors and trunks). Min: 0.00 Max: 1.00 Default: 0.03
        PryBonusSkillMechanics = 0.03,
        -- Success chance bonus for the Burglar trait. Min: 0.00 Max: 1.00 Default: 0.15
        PryBonusTraitBurglar = 0.15,
        -- Time required reduction per Nimble level. Min: 0.00 Max: 5.00 Default: 0.20
        PryBonusSkillNimble = 0.2,
        -- Time required reduction for Dextrous trait. Min: 0.00 Max: 5.00 Default: 1.00
        PryBonusTraitDextrous = 1.0,
        -- Toggle whether Players can pry open building doors.
        PryEnableBuilding = true,
        -- Minimum Strength level at which Players can pry open building doors. Min: 0 Max: 10 Default: 3
        PryLevelBuilding = 3,
        -- Success chance multiplier for building doors (applied after bonuses). Min: 0.01 Max: 5.00 Default: 1.00
        PryChanceMultiplierBuilding = 1.0,
        -- Seconds required to attempt prying open building doors. Min: 1 Max: 30 Default: 8
        PryTimeBuilding = 8,
        -- Toggle whether Players can pry open building windows.
        PryEnableWindow = true,
        -- Minimum Strength level at which Players can pry open building windows. Min: 0 Max: 10 Default: 2
        PryLevelWindow = 2,
        -- Success chance multiplier for building windows (applied after bonuses). Min: 0.01 Max: 5.00 Default: 1.10
        PryChanceMultiplierWindow = 1.1,
        -- Seconds required to attempt prying open building windows. Min: 1 Max: 30 Default: 6
        PryTimeWindow = 6,
        -- Toggle whether Players can pry open garage doors.
        PryEnableGarage = true,
        -- Minimum Strength level at which Players can pry open garage doors. Min: 0 Max: 10 Default: 6
        PryLevelGarage = 6,
        -- Success chance multiplier for garage doors (applied after bonuses). Min: 0.01 Max: 5.00 Default: 0.85
        PryChanceMultiplierGarage = 0.85,
        -- Seconds required to attempt prying open garage doors. Min: 1 Max: 30 Default: 10
        PryTimeGarage = 10,
        -- Toggle whether Players can pry open security doors.
        PryEnableSecure = true,
        -- Minimum Strength level at which Players can pry open security doors. Min: 0 Max: 10 Default: 8
        PryLevelSecure = 8,
        -- Success chance multiplier for security doors (applied after bonuses). Min: 0.01 Max: 5.00 Default: 0.80
        PryChanceMultiplierSecure = 0.8,
        -- Seconds required to attempt prying open security doors. Min: 1 Max: 30 Default: 14
        PryTimeSecure = 14,
        -- Toggle whether Players can pry open vehicle doors.
        PryEnableVehicle = true,
        -- Minimum Strength level at which Players can pry open vehicle doors. Min: 0 Max: 10 Default: 3
        PryLevelVehicle = 3,
        -- Success chance multiplier for vehicle doors (applied after bonuses). Min: 0.01 Max: 5.00 Default: 1.00
        PryChanceMultiplierVehicle = 1.0,
        -- Seconds required to attempt prying open vehicle doors. Min: 1 Max: 30 Default: 10
        PryTimeVehicle = 10,
        -- Toggle whether Players can pry open vehicle trunks.
        PryEnableTrunk = true,
        -- Minimum Strength level at which Players can pry open vehicle trunks. Min: 0 Max: 10 Default: 2
        PryLevelTrunk = 2,
        -- Success chance multiplier for vehicle trunks (applied after bonuses). Min: 0.01 Max: 5.00 Default: 1.05
        PryChanceMultiplierTrunk = 1.05,
        -- Seconds required to attempt prying open vehicle trunks. Min: 1 Max: 30 Default: 8
        PryTimeTrunk = 8,
        -- Percent chance a building window shatters after failing to it pry open. Min: 0.00 Max: 1.00 Default: 0.30
        PryChanceBreakWindow = 0.3,
        -- Percent chance a vehicle window shatters after failing to pry open the door. Min: 0.00 Max: 1.00 Default: 0.20
        PryChanceBreakVehicleWindow = 0.2,
        -- Percent chance a vehicle door lock breaks after failing to pry open the door. Min: 0.00 Max: 1.00 Default: 0.15
        PryChanceBreakVehicleLock = 0.15,
        -- Percent chance of hand injury occurring after failing to pry something open. Min: 0.00 Max: 1.00 Default: 0.08
        PryChanceInjury = 0.08,
        -- Injury chance bonus or penalty for the Thick-Skinned or Thin-Skinned traits. Min: 0.00 Max: 1.00 Default: 0.05
        PryBonusTraitSkin = 0.05,
        -- Percent chance that hand injury is a scratch. Min: 0.00 Max: 1.00 Default: 0.65
        PryChanceInjurySeverity01 = 0.65,
        -- Percent chance that hand injury is a laceration. Min: 0.00 Max: 1.00 Default: 0.30
        PryChanceInjurySeverity02 = 0.3,
        -- Percent chance that hand injury is a deep wound. Min: 0.00 Max: 1.00 Default: 0.05
        PryChanceInjurySeverity03 = 0.05,
        -- How many tiles the crowbar noise travels to attract zomboids. Min: 5 Max: 100 Default: 15
        PryNoiseRadius = 15,
        -- How many tiles the crowbar noise is reduced per Sneaking level. Min: 0.00 Max: 10.00 Default: 0.50
        PryBonusSkillSneak = 0.5,
        -- Toggle disabling alarms after successfully prying something open.
        PryEnableAlarmSuccess = false,
        -- Enable car/building alarms when the Alarm Chance % is triggered (alarms are otherwise only trigger if the Alarm Chance % is triggered and the vehicle/building alarm was previously enabled).
        PryEnableAlarmForce = false,
        -- Percent chance of an alarm being triggered after failing to pry something open. Min: 0.00 Max: 1.00 Default: 0.12
        PryChanceAlarm = 0.12,
        -- Alarm chance reduction per level of Electrical. Min: 0.00 Max: 1.00 Default: 0.01
        PryBonusSkillElectricity = 0.01,
        -- Values for the base chance of items. <LINE>Min: 0.00 Max: 5.00 <LINE>Format as 'Base.Item:1.0' <LINE>Seperate items with ';'
        PryToolItemsList = "",
        -- Values for the base chance of item tags. <LINE>Min: 0.00 Max: 5.00 <LINE>Format as 'base:tag:1.0' <LINE>Seperate tags with ';'
        PryToolTagsList = "base:crowbar:1.0;",
    },
    TacHold = {
        -- Required aiming level before Long gun animations activate. Min: 0 Max: 10 Default: 0
        AimingRequirement = 2,
        -- Required aiming level before pistol animations activate. Min: 0 Max: 10 Default: 0
        PistolAimingRequirement = 2,
    },
    TienCoolers = {
        -- How much of a working refrigerator's cooling an iced cooler manages. 1 makes it the equal of a fridge, 0.5 gets it half way there, and 0 means the ice does nothing at all. It is measured against whatever your Refrigeration Effectiveness setting gives a real fridge, so the two move together; at the default 0.5 and Normal refrigeration, food in a cooler rots at 0.6 of its usual speed. A cooler is never allowed to beat a fridge, which is why the scale stops at 1. Min: 0.00 Max: 1.00 Default: 0.50
        CoolStrength = 0.5,
        -- In-game hours one full bag of ice lasts inside a cooler at 20 C. Hot weather burns through it faster, cold weather slower. Min: 1.00 Max: 1000.00 Default: 48.00
        IceLifeHours = 48.0,
        -- Multiplier applied to ice lifetime when the ice is not in a cooler. 0.2 means it melts five times faster in a backpack. Min: 0.01 Max: 1.00 Default: 0.20
        IceLifeOutsideMult = 0.2,
        -- In-game hours a powered freezer needs to turn water into ice, and to refill a melted bag of ice. With Reworked Ice on, it is the time water set to freeze takes to turn to ice, however much of it there is. Min: 0.25 Max: 72.00 Default: 7.00
        FreezeHours = 7.0,
        -- Units of water consumed per bag of ice produced. Water pools across every container set to freeze in the same fridge, so several small ones can add up to a bag. For scale, a bottle holds 1 unit and a bucket 10. With Reworked Ice on, a full bag of ice also weighs as much as this much water, plus the bag. Min: 0.10 Max: 10.00 Default: 5.00
        WaterPerBag = 5.0,
        -- Beta feature, off by default. Makes ice behave like the water it is made of. Tainted water freezes into a Bag of Ice (Tainted), which cools food just as well but melts into tainted water, and a clean bag topped up with tainted water becomes tainted. Each new bag of ice needs an empty plastic bag or garbage bag in the freezer, given back when the ice is used up. A bottle, pot or other water container inside a cooler can be set to catch the water from the ice melting beside it. Water set to freeze turns to ice a little at a time, filling one bag before starting the next, and water short of a full bag makes a partly filled one. A melted bag fills up again only from water set to freeze beside it, and a bag weighs as much as the water in it. When off, the mod plays as it always has.
        ReworkedIce = false,
        -- Lets the vanilla Cold Pack chill a cooler too, at the strength set below.
        UseColdpacks = true,
        -- How much cooling one Cold Pack is worth, where 1 is a full bag of ice. 0 turns them off, the same as the switch above. Min: 0.00 Max: 1.00 Default: 0.40
        ColdpackPower = 0.4,
        -- Adds bags of ice to freezer loot. Turn off to make freezing your own water the only source.
        SpawnIceInLoot = true,
        -- Chills the items in an iced cooler so the inventory window tints their rows blue, the same cue a powered fridge gives. Turn off to leave item temperature alone.
        ShowColdTint = true,
        -- Adds (Iced) to the name of a cooler that currently holds ice.
        RenameCoolers = true,
    },
    LugliHW = {
        -- How far item weights move from the game's own values toward their real weight. 100 is fully real, 0 keeps the game's values with only obvious errors fixed, such as a broken item weighing more than a whole one. Takes effect the next time the world loads. Min: 0 Max: 100 Default: 100
        Realism = 100,
        -- The game has no item volume, so weight is the only thing that stops a bag holding hundreds of shirts. Bulky light things (coats, pillows, sleeping bags, empty boxes) count as at least this many kilograms per litre they take up when packed, before Scale. Takes effect the next time the world loads. Default = Normal: 0.10 per litre
        -- 1 = Off: real weight only
        -- 2 = Light: 0.05 per litre
        -- 3 = Normal: 0.10 per litre
        -- 4 = Strict: 0.15 per litre
        BulkFloor = 3,
        -- Game weight per real kilogram. The proportions between items stay real at any value. 1.0 is true kilograms, which makes carrying much easier than in the unmodded game. At the default 1.5 clothes and small goods get lighter, and tools and guns a little heavier, up to the Max increase. Liquids keep the game's fixed 1 per litre. Takes effect the next time the world loads. Min: 1.00 Max: 2.50 Default: 1.50
        Scale = 1.5,
        -- The most any item may weigh above its weight in the unmodded game, in percent. Items you carry many of (stone, bricks, logs, sandbags, ammo) or that the game already makes heavy stay playable. 0 means no item ever gets heavier, only lighter. 400 lets nearly every item reach its real weight. Takes effect the next time the world loads. Min: 0 Max: 400 Default: 25
        MaxIncrease = 25,
        -- The game uses a melee weapon's weight for the stamina each swing and each axe chop costs. Off: stamina follows the real weight, so a heavy sledgehammer tires you faster and a light knife slower. On: every weapon costs the same stamina per swing as without this mod. Takes effect the next time the world loads.
        VanillaStamina = false,
    },
    UltimateMarksman = {
        -- Multiplies all PZ Crossbows container loot and foraging spawns, including crossbows, bolt quivers, bolts and bolt parts. This combines with each crossbow's individual multiplier. Min: 0.00 Max: 1000.00 Default: 1.00
        LootSpawnMult = 1.0,
        -- Multiplies how often crude crossbows spawn in container loot and foraging. Min: 0.00 Max: 1000.00 Default: 1.00
        CrudeCrossbowSpawnMult = 1.0,
        -- Multiplies how often improved crossbows spawn in container loot and foraging. Min: 0.00 Max: 1000.00 Default: 1.00
        ImprovedCrossbowSpawnMult = 1.0,
        -- Multiplies how often compound crossbows and full-size bolts spawn in container loot and foraging. Min: 0.00 Max: 1000.00 Default: 1.00
        CompoundCrossbowSpawnMult = 1.0,
        -- Multiplies how often hand crossbows and short bolts spawn in container loot and foraging. Min: 0.00 Max: 1000.00 Default: 1.00
        HandCrossbowSpawnMult = 1.0,
        -- Base chance that a lodged wood bolt is recovered intact instead of broken. Min: 0 Max: 100 Default: 40
        BoltWBaseBreakChance = 40,
        -- Extra intact recovery chance added for each Aiming level. Min: 0 Max: 100 Default: 3
        BoltWBreakChanceScaling = 3,
        -- Base chance that a lodged short wood bolt is recovered intact instead of broken. Min: 0 Max: 100 Default: 50
        BoltSWBaseBreakChance = 50,
        -- Extra intact recovery chance added for each Aiming level. Min: 0 Max: 100 Default: 3
        BoltSWBreakChanceScaling = 3,
        -- Endurance drained while drawing a bow. Min: 0.00 Max: 10.00 Default: 1.00
        BowDrawFatigueMult = 1.0,
        -- Extra endurance drained while holding a bow at full draw. Min: 0.00 Max: 10.00 Default: 1.00
        BowHoldFatigueMult = 1.0,
        -- Multiplies the maximum condition of newly crafted bows. Min: 0.10 Max: 10.00 Default: 1.00
        CraftedBowDurabilityMult = 1.0,
        -- Base chance to recover an intact arrow from a struck target. Min: 0 Max: 100 Default: 45
        ArrowRecoveryChance = 45,
    },
    UndeadSurvivor = {
        -- The chance is a percentage, but it is shared with the other outfits - even at 100 not every zombie will wear this outfit. Min: 0.00 Max: 100.00 Default: 0.04
        StalkerChance = 0.04,
        -- Zombies will not spawn wearing this outfit until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 180
        StalkerMinDays = 180,
        -- The chance is a percentage, but it is shared with the other outfits - even at 100 not every zombie will wear this outfit. Min: 0.00 Max: 100.00 Default: 0.04
        NomadChance = 0.04,
        -- Zombies will not spawn wearing this outfit until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 0
        NomadMinDays = 0,
        -- The chance is a percentage, but it is shared with the other outfits - even at 100 not every zombie will wear this outfit. Min: 0.00 Max: 100.00 Default: 0.04
        PrepperChance = 0.04,
        -- Zombies will not spawn wearing this outfit until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 0
        PrepperMinDays = 0,
        -- The chance is a percentage, but it is shared with the other outfits - even at 100 not every zombie will wear this outfit. Min: 0.00 Max: 100.00 Default: 0.04
        HeadhunterChance = 0.04,
        -- Zombies will not spawn wearing this outfit until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 90
        HeadhunterMinDays = 90,
        -- The chance is a percentage, but it is shared with the other outfits - even at 100 not every zombie will wear this outfit. The Amazona outfit only spawns on female zombies, so for an equal spawn rate set this to twice the value of the other outfits. Min: 0.00 Max: 100.00 Default: 0.08
        AmazonaChance = 0.08,
        -- Zombies will not spawn wearing this outfit until this many days have been survived in the current world. Zero means it can appear from the start. Min: 0 Max: 3650 Default: 180
        AmazonaMinDays = 180,
    },
    UnseasonalWeather = {
        -- If false, this mod's unseasonal weather events are disabled.
        Enabled = true,
        -- Approximate chance per day for an unseasonal weather event to occur. Min: 0 Max: 100 Default: 25
        DailyEventChance = 25,
        -- Shortest possible duration of a single unseasonal weather event. Min: 1 Max: 48 Default: 3
        MinDuration = 3,
        -- Longest possible duration of a single unseasonal weather event. Min: 1 Max: 72 Default: 8
        MaxDuration = 8,
        -- Scales the strength of unseasonal weather events. 1.0 = default. Min: 0.20 Max: 3.00 Default: 1.00
        IntensityMultiplier = 1.0,
        -- If enabled, each winter day rolls against Daily event chance to decide whether hardcore winter temperatures apply, unless Continuous hardcore temperatures is enabled. Default: off.
        HardcoreWinterTemps = false,
        -- If enabled, each summer day rolls against Daily event chance to decide whether hardcore summer temperatures apply, unless Continuous hardcore temperatures is enabled. Default: off.
        HardcoreSummerTemps = false,
        -- If enabled, hardcore temperatures remain active throughout the season without daily rolls, regardless of Daily event chance. Requires Hardcore winter extremes or Hardcore summer extremes to be enabled for the corresponding season. Default: off.
        ContinuousHardcoreTemps = false,
        -- If true, unseasonal weather events keep their temperature, wind, fog and cloud changes but do not generate rain or snow.
        DryEvents = false,
        -- Rain now increases wetness progressively. Prolonged high wetness amplifies cold damage indirectly; rain does not cause direct illness.
        EnhancedRainExposure = true,
        -- If enabled, a lit campfire, fireplace, antique oven or barbecue warms players anywhere in the same enclosed room as strongly as standing beside it. Heat does not spread to other rooms. Default: off.
        RoomWideIndoorHeat = false,
        PauseWhileDriving = true,
        -- If true, lightning strikes emit a strong world sound that attracts zombies like a global meta event. Default: off.
        LightningAttractsZombiesGlobal = false,
        -- If true, Unseasonal Weather uses its custom minute-precision clock UI. If false, it is disabled and the normal clock is used.
        ClockUIEnabled = true,
    },
    UW_RadioForecasting = {
        -- If false, all SPEC radio forecasts are disabled.
        Enabled = true,
        -- If true, schedules broadcasts between 20:00 and 23:00; otherwise between 08:00 and 11:00.
        UseNightWindow = false,
        -- If true, active walkies show subtle WX scanner readings (default: on).
        WalkieHints = true,
        -- If true, print broadcast text to console for verification.
        DebugLogging = false,
    },
    UsefulBarrels = {
        -- Enables additional information for debugging purposes.
        DebugMode = false,
        -- Maximum barrel capacity.
        -- Applied only for new barrels, previously used is unaffected. Min: 1 Max: 9999 Default: 400
        BarrelCapacity = 400,
        -- A Pipe Wrench is required for barrel uncapping.
        RequirePipeWrench = true,
        -- A Rubber Hose is required to take Gas from barrel.
        RequireHoseForTake = true,
        -- A Funnel is required to add Gas to barrel.
        RequireFunnelForFill = false,
        -- Speed up canisters filling by modifier if there is a Funnel nearby.
        -- Example: value 1.25 means 25% bonus or 1.25 times faster operation.
        -- Set to 1 to disable speed bonus. 
        --  Does not work if 'Require Funnel' disabled. Min: 1.00 Max: 2.00 Default: 1.25
        FunnelSpeedUpFillModifier = 1.25,
        -- Acid, Alcohol, Blood, Gasoline, Dye...
        AllowIndustrial = true,
        -- Gasoline
        AllowFuel = true,
        -- Acid, Bleach, Cleaning Liquid...
        AllowHazardous = true,
        -- Seltzer Water, Water, Tainted Water
        AllowWater = true,
        -- Alcohol, Beer, Wine...
        AllowAlcoholic = false,
        -- Blood, Beer, Coffee, Milk, Honey, Soda...
        AllowBeverage = false,
        -- Alcohol
        AllowMedical = false,
        -- Dye, Hair Dye, Wine
        AllowColors = false,
        -- Dye
        AllowDyes = false,
        -- Hair Dye
        AllowHairDyes = false,
        -- No any fluids as for B42.4
        AllowPaint = false,
        -- Potent Poison
        AllowPoisons = false,
        EnableGeneratorRefuel = true,
        GeneratorRefuelRequiresHose = true,
        EnableCarRefuel = true,
        CarRefuelRequiresHose = true,
        EnableFillBarrelFromVehicles = true,
        FillBarrelFromVehiclesRequiresHose = true,
        InitialFluid = true,
        -- Whitespace separated list of fluids that can spawn in barrels.
        InitialFluidPool = "Acid Water TaintedWater Petrol Petrol Bleach PotentPoison",
        -- Max amount of initial fluid.
        -- Won't be greater than the barrel capacity. Min: 0 Max: 9999 Default: 54
        InitialFluidMaxAmount = 54,
        -- Spawn chance of initial fluid. Min: 0.00 Max: 100.00 Default: 25.00
        InitialFluidSpawnChance = 25.0,
        RequireWeldingMask = true,
        RequireBlowTorch = true,
    },
    VFluidKI5 = {
        -- Min: 0 Max: 1000 Default: 100
        SweeperWaterPerHour = 100,
        EnableM49A2C = true,
        EnableM50A3 = true,
        EnableM967Trailer = true,
        EnableIsoTanker = true,
        EnablePierceArrow = true,
        EnablePierceQuint = true,
        EnableP19AUSMC = true,
        EnableP19AKYFD = true,
        EnableP19AFRTR55 = true,
        EnableElgin = true,
        EnableElginSpec = true,
        EnableDorothy = true,
        EnableWreckerC30CC = true,
        EnableWreckerK30CC = true,
        EnableWreckerC30SC = true,
        EnableWreckerK30SC = true,
        EnableType2VanApoc = true,
        EnableManKat1 = true,
    },
    WashSmart = {
        -- When enabled, tainted water can be used to clean bandages, rags, denim strips, and leather strips.
        AllowTaintedWater = true,
        -- Water units used per item when washing dirty bandages, rags, denim strips, and leather strips at a water source. Default: 4.0. Min: 0.50 Max: 10.00 Default: 4.00
        BandageWaterPerItem = 4.0,
    },
    WaterPurificationPlus = {
        -- In-game minutes it takes to purify after using "Purify with Bleach". Set to 0 for instant purification. Min: 0 Max: 1440 Default: 30
        BleachPurifyMinutes = 30,
    },
    workingSeatbelt = {
        -- Min: 0 Max: 100 Default: 50
        seatbeltDamageReduction = 50,
        -- Min: 0 Max: 100 Default: 50
        seatbeltFractureReduction = 50,
        seatbeltCausesChestFracture = true,
        -- Min: 0 Max: 100 Default: 50
        chanceChestFracture = 50,
        -- Min: 0 Max: 100 Default: 60
        chestFractureMinimumCrashStrength = 60,
        -- Min: 0 Max: 100 Default: 3
        chestFractureTime = 3,
        exitVehicleAutoUnfasten = true,
        switchSeatAutoUnfasten = true,
        seatbeltWarningIndicator = true,
        seatbeltWarningChime = true,
        playersToggleChime = true,
        -- Min: 0 Max: 100 Default: 15
        chimeMinimumSpeed = 15,
        airbagModule = true,
        loreFriendlyAirbags = false,
        -- Min: 0 Max: 100 Default: 50
        airbagMinimumCrashStrength = 50,
        -- Min: 0 Max: 100 Default: 50
        airbagDamageReduction = 50,
        -- Min: 0 Max: 100 Default: 50
        airbagFractureReduction = 50,
        airbagsAffectedByCondition = true,
        airbagDeploymentAlert = true,
        canPlayerBeEjected = false,
        -- Min: 0 Max: 100 Default: 65
        ejectMinimumCrashStrength = 65,
        -- Min: 0 Max: 100 Default: 85
        ejectDamage = 85,
    },
    ZeroToChad = {
        -- Each milestone permanently lowers the character's maximum panic. Disable to keep only the trait milestones.
        EnablePanicCap = true,
        -- Zombie kills needed for each milestone. Min: 1 Max: 100000 Default: 100
        KillsPerStep = 100,
        -- Points per milestone, ONLY when Grant Desensitized is disabled. With Desensitized enabled it is spread to reach 100 at its milestone. Min: 0 Max: 100 Default: 8
        CapPerStep = 8,
        -- Grants Brave at its kill milestone. That milestone also counts double toward the reduction, trait owned or not.
        EnableBrave = true,
        -- Zombie kills needed to earn Brave. Min: 1 Max: 100000 Default: 500
        BraveKills = 500,
        -- Grants Desensitized at its milestone and removes the phobias. Ends the progression.
        EnableDesensitized = true,
        -- Zombie kills needed to earn Desensitized. Min: 1 Max: 100000 Default: 1000
        DesensitizedKills = 1000,
        -- The Clumsy trait is lost when reaching the Brave milestone. Combat experience steadies your feet.
        CureClumsy = true,
        -- Shows a floating thought when a milestone is reached (at midnight).
        ShowNotifications = true,
        -- Multiplayer only. The server sometimes sees a zombie die by your hand but does not add the kill. When on, the mod adds those missing kills to the game's counter, so your sheet shows the real count. It only adds kills the server saw you make. It never lowers the counter or undoes other mods. Turn it OFF to leave the game's counter untouched. The mod still counts every kill.
        FixVanillaKills = true,
    },
    HugThePlushie = {
        -- How much unhappiness to remove (negative) or add (positive) every game world minute while you're hugging a plushie.
        --  Min: -100.00 Max: 100.00 Default: -2.22
        UnhappinessPerMinute = -2.22,
        -- If "Unhappiness Per Minute" is negative, this is the minimum unhappiness below which hugging a plushie won't reduce unhappiness.
        -- Otherwise, this is the maximum unhappiness above which hugging a plushie won't add unhappiness.
        --  Min: 0.00 Max: 100.00 Default: 0.00
        UnhappinessLimit = 0.0,
        -- How much stress to remove (negative) or add (positive) every game world minute while you're hugging a plushie.
        -- Note that nicotine stress isn't affected.
        --  Min: -100.00 Max: 100.00 Default: -5.00
        StressPerMinute = -5.0,
        -- If "Stress Per Minute" is negative, this is the minimum stress below which hugging a plushie won't reduce stress.
        -- Otherwise, this is the maximum stress above which hugging a plushie won't add stress.
        --  Min: 0.00 Max: 100.00 Default: 0.00
        StressLimit = 0.0,
        -- All unhappiness and stress you gain from any sources while hugging is multiplied by this.
        -- 
        -- i.e. 0.2 means you get 80% less stressed and unhappy while hugging.
        --  Min: 0.00 Max: 1.00 Default: 0.20
        MoodDecreaseModifier = 0.2,
        -- Whether just holding a plushie in your hand, having it equipped on you or attached to your backpack, has a passive effect.
        -- Doesn't stack with multiple plushies and doesn't apply when you're hugging a plushie.
        -- 
        PassiveEffect = true,
        -- How much unhappiness to remove (negative) or add (positive) every game world minute while you're holding a plushie.
        --  Min: -100.00 Max: 100.00 Default: -0.10
        PassiveUnhappinessPerMinute = -0.1,
        -- If "Unhappiness Per Minute" is negative, this is the minimum unhappiness below which holding a plushie won't reduce unhappiness.
        -- Otherwise, this is the maximum unhappiness above which holding a plushie won't add unhappiness.
        --  Min: 0.00 Max: 100.00 Default: 40.00
        PassiveUnhappinessLimit = 40.0,
        -- How much stress to remove (negative) or add (positive) every game world minute while you're holding a plushie.
        -- Note that nicotine stress isn't affected.
        --  Min: -100.00 Max: 100.00 Default: -0.13
        PassiveStressPerMinute = -0.125,
        -- If "Stress Per Minute" is negative, this is the minimum stress below which holding a plushie won't reduce stress.
        -- Otherwise, this is the maximum stress above which holding a plushie won't add stress.
        --  Min: 0.00 Max: 100.00 Default: 40.00
        PassiveStressLimit = 40.0,
        -- All unhappiness and stress you gain from any sources while holding a plushie is multiplied by this.
        -- 
        -- i.e. 0.85 means you get 15% less stressed and unhappy while holding a plushie.
        --  Min: 0.00 Max: 1.00 Default: 0.85
        PassiveMoodDecreaseModifier = 0.85,
    },
    CurlUp = {
        -- How much unhappiness to remove (negative) or add (positive) every game world minute while you're curled up.
        --  Min: -100.00 Max: 100.00 Default: -1.66
        UnhappinessPerMinute = -1.66,
        -- If "Unhappiness Per Minute" is negative, this is the minimum unhappiness below which curling up won't reduce unhappiness.
        -- Otherwise, this is the maximum unhappiness above which curling up won't add unhappiness.
        --  Min: 0.00 Max: 100.00 Default: 30.00
        UnhappinessLimit = 30.0,
        -- How much stress to remove (negative) or add (positive) every game world minute while you're curled up.
        -- Note that nicotine stress isn't affected.
        --  Min: -100.00 Max: 100.00 Default: -3.33
        StressPerMinute = -3.33,
        -- If "Stress Per Minute" is negative, this is the minimum stress below which curling up won't reduce stress.
        -- Otherwise, this is the maximum stress above which curling up won't add stress.
        --  Min: 0.00 Max: 100.00 Default: 0.00
        StressLimit = 0.0,
        -- You'll only get warm up bonus if your temperature is below this.
        -- 
        -- 36.5 is when "Chilly" moodle appears.
        --  Min: 24.90 Max: 41.10 Default: 36.50
        TemperatureThreshold = 36.5,
        -- Metabolic target when you're curled up, helps you warm up.
        -- 
        -- When you're sitting it's 1.0, walking is 3.1, running is 6.9, sprinting is 9.5.
        --  Min: 1.00 Max: 10.30 Default: 3.00
        WarmUpRate = 3.0,
        -- Turning this on forcefully enables vignette for every player, and makes them use the vignette settings below.
        -- 
        ForceVignette = false,
        -- Alpha of the vignette overlay, forced if "Force Vignette Settings" is ticked.
        --  Min: 0.00 Max: 1.00 Default: 0.99
        ForcedVignetteAlpha = 0.99,
        -- How long it takes for vignette to fade in, forced if "Force Vignette Settings" is ticked.
        --  Min: 0 Max: 60000 Default: 2000
        ForcedVignetteFadeInTime = 2000,
        -- How long it takes for vignette to fade out, forced if "Force Vignette Settings" is ticked.
        --  Min: 0 Max: 60000 Default: 500
        ForcedVignetteFadeOutTime = 500,
    },
    TrueSleep = {
        -- How much faster a solo napper rests compared to world time. 7 means a full night of rest fits into roughly one in-game hour. Min: 1.00 Max: 60.00 Default: 14.00
        SleepSpeed = 14.0,
        -- Solo naps cannot reduce fatigue below this remainder. Full rest is reserved for a proper night when everyone sleeps. Min: 0 Max: 90 Default: 15
        NapFloorPercent = 15,
        -- The server keeps restoring sleepers at normal speed on its own. With this on, Solo nap speed means the total rest speed instead of stacking on top of vanilla.
        CompensateVanilla = true,
        -- Min: 0.00 Max: 10.00 Default: 1.00
        EnduranceMult = 1.0,
        -- Automatically wake a solo napper once they hit the nap limit.
        WakeWhenRested = true,
        -- Small 'Sleeping 2/4' indicator with go-to-bed notifications.
        ShowHud = true,
        -- Min: 0.10 Max: 2.00 Default: 0.60
        FloorMult = 0.6,
        -- Min: 0.10 Max: 2.00 Default: 0.90
        BadBedMult = 0.9,
        -- Min: 0.10 Max: 2.00 Default: 1.00
        AverageBedMult = 1.0,
        -- Min: 0.10 Max: 2.00 Default: 1.10
        GoodBedMult = 1.1,
        -- Min: 0.00 Max: 0.50 Default: 0.05
        PillowBonus = 0.05,
    },
    BadlandsPower = {
        -- Percent of generators found on the map and in generator loot (crates, vehicles) that are Badlands Power machines instead of vanilla ones. 0 turns the mixing off; crafting still works. Min: 0 Max: 90 Default: 33
        WorldShare = 33,
    },
    SmartRadialMenu = {
        -- Add a slice in the crafting submenu to queue ripping all clothing.
        EnableRipAllClothing = false,
        -- Add a slice in the clothing submenu to queue wringing out all wet clothes.
        EnableWringOutAllClothes = false,
        -- Add a slice in the weapons submenu to queue reloading/unloading all magazines.
        EnableReloadUnloadAllMagazines = false,
        -- Add a slice in the alarms submenu to stop all ringing alarms.
        EnableStopAllRingingAlarms = false,
    },
    WoundExpansion = {
        -- Turns every new wound type and condition off without disabling the mod. Existing wounds stop being processed but are not deleted.
        enabled = true,
        -- Fills in the infection odds, internal bleeding skill and every injury switch. Light turns off the permanent and deadly injuries and makes infection rarer. Hardcore makes infection more likely and hides internal bleeding until First Aid 8. You can still change any option afterwards. Default = Default
        -- 1 = Light
        -- 2 = Default
        -- 3 = Hardcore
        preset = 2,
        -- Frostbite risk accumulates while a body part's skin temperature is below this, in degrees Celsius. Normal skin sits around 33. Raise it if frostbite never triggers, lower it if it triggers in mild weather. Min: 0.00 Max: 30.00 Default: 12.00
        skinFreeze = 12.0,
        -- The one-in-N chance per in-game minute for a wound with no infection multiplier. Lower is more dangerous. Punctures, dirty wounds and embedded debris divide this further. Min: 500 Max: 8000 Default: 2200
        infectionBase = 2200,
        -- How often the supplies, cataplasms and herbs this mod adds turn up in containers. 2 doubles their odds, 0 stops them from spawning. Min: 0.00 Max: 10.00 Default: 1.00
        lootAmount = 1.0,
        -- Reset Joint, Remove Debris, Stitching, Emergency Surgery and setting a broken bone start with a minigame. Doing well adds up to 25 to the success chance, doing badly takes up to 25 off, and the procedure itself takes half as long. Turn off to use the plain actions.
        minigames = true,
        -- Off skips the Reset Joint minigame and goes straight to the plain action. Does nothing while Procedure Minigames is off.
        minigameJoint = true,
        -- Off skips the Remove Debris minigame and goes straight to the plain action. Does nothing while Procedure Minigames is off.
        minigameDebris = true,
        -- Off skips the Stitching minigame and goes straight to the plain action. Does nothing while Procedure Minigames is off.
        minigameSuture = true,
        -- Off skips the Emergency Surgery minigame and goes straight to the plain action. Does nothing while Procedure Minigames is off.
        minigameSurgery = true,
        -- Off skips the Set Bone minigame and goes straight to the plain action. Does nothing while Procedure Minigames is off.
        minigameBone = true,
        -- Internal bleeding is hidden in the health panel below this First Aid level. Set to 0 to always show it. Min: 0 Max: 10 Default: 6
        internalBleedFirstAid = 6,
        -- Wounds, bruising, swelling, treatments and scars show on the character itself, on the skin under the clothes. Off shows only the base game marks.
        skinMarks = true,
        -- With The Only Cure installed, a belt tied on an arm works as its tourniquet when the arm is amputated, and its own tourniquet no longer spawns. Off leaves The Only Cure's tourniquet as it is.
        tocTourniquet = true,
        -- Scrapes on bare skin from falls. Off stops it from happening and clears it from anyone who has it.
        allowAbrasion = true,
        -- Deep, narrow wounds from stabbing weapons, thorns and horns. Off stops it from happening and clears it from anyone who has it.
        allowPuncture = true,
        -- Torn flesh from a second bite in the same spot. Needs stitching. Off stops it from happening and clears it from anyone who has it.
        allowAvulsion = true,
        -- Cold injury on wet, exposed hands, feet and face, in three stages. Off stops it from happening and clears it from anyone who has it.
        allowFrostbite = true,
        -- Strained joints from hard landings. Off stops it from happening and clears it from anyone who has it.
        allowSprain = true,
        -- Joints knocked out of place by bad falls. Needs Reset Joint. Off stops it from happening and clears it from anyone who has it.
        allowDislocation = true,
        -- Head injuries that cause stumbling and block reading. Off stops it from happening and clears it from anyone who has it.
        allowConcussion = true,
        -- Permanent damage from repeated or unsplinted fractures. Off stops it from happening and clears it from anyone who has it.
        allowJointDamage = true,
        -- Permanent numbness, and a damaged hand can drop its weapon. Off stops it from happening and clears it from anyone who has it.
        allowNerveDamage = true,
        -- Wounds left undressed swell and heal slower. Off stops it from happening and clears it from anyone who has it.
        allowSwollen = true,
        -- The stage before a wound infection. Off stops it from happening and clears it from anyone who has it.
        allowInflamed = true,
        -- Stitches tearing open from running, fighting or climbing. Off stops it from happening and clears it from anyone who has it.
        allowReopened = true,
        -- Dying tissue from bad infections or severe frostbite. Off stops it from happening and clears it from anyone who has it.
        allowNecrotic = true,
        -- Bad stitching from low skill, no disinfectant or a sewing needle. Off stops it from happening and clears it from anyone who has it.
        allowPoorlyStitched = true,
        -- A spent dressing left on stops the wound under it healing. Off stops it from happening and clears it from anyone who has it.
        allowOverBandaged = true,
        -- Pain and stiffness from blunt hits. Off stops it from happening and clears it from anyone who has it.
        allowBruised = true,
        -- The health panel shows less pain than the part has. Off stops it from happening and clears it from anyone who has it.
        allowNumb = true,
        -- Glass, bullets and grit stuck in a wound. Off stops it from happening and clears it from anyone who has it.
        allowEmbeddedDebris = true,
        -- Dressings tearing when the part is hit or worked hard. Off stops it from happening and clears it from anyone who has it.
        allowTornBandage = true,
        -- Wounds taken through dirty clothes, which infect more easily. Off stops it from happening and clears it from anyone who has it.
        allowDirty = true,
        -- Hidden bleeding from severe falls and crashes. Off stops it from happening and clears it from anyone who has it.
        allowInternalBleeding = true,
        -- Maggots in dead tissue left uncovered. Off stops it from happening and clears it from anyone who has it.
        allowMaggots = true,
        -- An infected wound left without antibiotics brings on a fever. Off stops it from happening and clears it from anyone who has it.
        allowSepticFever = false,
        -- Healed deep wounds, bites and bad burns leave a scar on the body figure. Off stops new ones and clears the ones already there.
        allowScar = true,
    },
    ZomVisFix = {
        -- let zombies revealed by this mod also detect the player (default: true)
        AffectZombieVision = true,
        -- a zombie's entire width needs to be unobscured in order to be revealed by this mod (default: false)
        HardMode = false,
    },
    LugliEL = {
        -- How many in-game hours a cracked glow stick stays lit. It cannot be put out early, so this is the whole of the decision to crack one. Min: 0.25 Max: 72.00 Default: 4.00
        GlowStickHours = 4.0,
        -- How many in-game hours a cracked chem light stays lit. It cannot be put out early, so this is the whole of the decision to crack one. Min: 0.25 Max: 72.00 Default: 8.00
        ChemLightHours = 8.0,
        -- How many in-game hours a cracked road flare stays lit. It cannot be put out early, so this is the whole of the decision to crack one. Min: 0.25 Max: 72.00 Default: 0.50
        RoadFlareHours = 0.5,
        -- How far a burning glow stick throws light. The value is used as written: this mod places its own lights, so the engine's 20-tile clamp does not apply. Min: 1 Max: 40 Default: 5
        GlowStickRadius = 5,
        -- How far a burning chem light throws light. The value is used as written: this mod places its own lights, so the engine's 20-tile clamp does not apply. Min: 1 Max: 40 Default: 10
        ChemLightRadius = 10,
        -- How far a burning road flare throws light. The value is used as written: this mod places its own lights, so the engine's 20-tile clamp does not apply. Min: 1 Max: 40 Default: 15
        RoadFlareRadius = 15,
        -- How bright a burning item's light is, in your hand and on the ground alike. They are the same light: this mod switches off the engine's warm carry torch so that a green stick reads green whether you are holding it or standing next to it. Min: 0.10 Max: 1.50 Default: 1.00
        LightIntensity = 1.0,
        -- How much of its own colour a burning item casts on the world. A real light is never one pure wavelength, and lighting a room with the raw colour of a red chem light drowns it in red. Lower values mix toward white, so it still reads red without everything it touches turning red. 1 is the item's pure colour. Min: 0.00 Max: 1.00 Default: 0.45
        LightSaturation = 0.45,
        -- A burning road flare pulses its light instead of glowing steadily. Turn it off for a small performance saving.
        LightFlicker = true,
        -- Real light is never perfectly steady: a stick shifts as it is carried and a flare's flame breathes. This adds a small, slow variation to every burning light. Deliberately subtle -- anything stronger reads as a fault rather than as life.
        LightIncidence = true,
        -- Scales how far a lit stick can be thrown. Each family has its own base range, so this moves all of them together rather than flattening them to one number. Min: 0.25 Max: 2.00 Default: 1.00
        ThrowRangeMult = 1.0,
        -- How far away zombies hear you crack a stick or strike a flare. Quieter than a wristwatch alarm, which the engine puts at 7. Zero is silent. Min: 0 Max: 60 Default: 3
        CrackNoise = 3,
        -- How far away zombies hear a thrown item hit the ground. The engine's own thrown objects emit 600, a ringing house alarm, which is why this mod places its own items and makes exactly the noise you ask for. Zero is silent. Min: 0 Max: 60 Default: 5
        ThrowNoise = 5,
        -- How far away zombies are drawn to a burning road flare, REPEATED every second for its whole burn. Between an alarm clock and a running generator. A continuous sound at this radius is a much stronger draw than a single shot at the same number, so it does not need to be near the guns to matter. Zero makes flares silent. Min: 0 Max: 120 Default: 12
        FlareNoise = 12,
        -- How far away zombies hear the flare gun fire, once, when you pull the trigger. About a snub revolver, which is the quietest real firearm the engine ships. It is a cartridge discharge, so it is the loudest single noise in this mod. Min: 0 Max: 200 Default: 30
        FlareGunNoise = 30,
        -- How far away zombies are drawn to a fired flare while it burns overhead, REPEATED for its whole life. Louder than a handheld flare because being found is the entire point of firing one. Min: 0 Max: 200 Default: 20
        AerialNoise = 20,
        -- How far from you a fired flare comes down. The aim is clamped to this, so a shot at the horizon lands here instead. Longer shots fly for longer and arc higher. Min: 10 Max: 60 Default: 30
        AerialShotRange = 30,
        -- How long a fired flare stays burning in the sky, in IN-GAME seconds, so it scales with your day length exactly as the burn times above do. Min: 30 Max: 3600 Default: 300
        AerialSeconds = 300,
        -- How far a fired flare lights the ground beneath it. One light, and the value is used as written. Min: 4 Max: 20 Default: 20
        AerialLightRadius = 20,
        -- How far away a fired flare counts as seen. It sets the size of the map marker's circle when that option is on, and it is deliberately far larger than the light on the ground. Min: 10 Max: 400 Default: 150
        AerialRange = 150,
        -- Draws an actual flame on a burning road flare: a white-hot core, a bloom around it, and tongues of fire thrown out of the burning end, wherever that end happens to be pointing. A ground item is rendered once into a texture and then blitted, so nothing inside the mesh can move however it is shaded. Glow sticks and chem lights never get one: they are a cold reaction with no flame at all.
        FlareFire = true,
        -- A burning road flare keeps making noise when it is in your bag rather than in your hand, quietly. Turn it off if a flare you are carrying somewhere is more distracting than atmospheric.
        CarriedFlareSound = true,
        -- A burning flare puts a blinking marker on your world map.
        MapMarker = true,
        -- Draws that marker at the flare's true coverage radius rather than as a small dot. Off by default, because at a long range the circle covers most of the visible map.
        MapRangeCircle = false,
        -- Scales how often these items appear in containers. Zero removes them from loot entirely, leaving them craftable or admin-spawned only. Min: 0.00 Max: 4.00 Default: 1.00
        LootMultiplier = 1.0,
        -- How far around you the mod re-checks burning items it has already found: burning out, swapping to a spent one, refreshing colour. It no longer decides what gets LIT -- items are found as their chunk loads, across the whole streamed world and on every floor -- so this only needs to cover what you can see. Lower costs less. Min: 4 Max: 32 Default: 10
        SweepRadius = 10,
        -- How often that scan runs, in real seconds: this is a frame-time setting, not a world duration, so it does not follow your day length. Raise it to get frame time back. Min: 0.25 Max: 5.00 Default: 1.00
        SweepSeconds = 1.0,
        -- Logs what the mod is doing to the console and the debug log: every throw's aim, landing and error, the pose an item came to rest in, each flare gun shot's apex and wind lean, and every ceiling strike. Off by default because a mod that writes three lines every time you throw something buries everything else in the log. Faults are always reported whatever this is set to.
        DebugLog = false,
        -- Draws every radius this mod uses as a labelled ring on the ground: the noise a burning flare makes, how far its light reaches, how far you can fire the gun, and what a fired flare covers. A number of tiles is hard to picture and a circle around your feet is not, so this is the honest way to decide whether the noise settings above are sensible.
        DebugRanges = false,
    },
    ZombiesHearYourMicrophone = {
        -- If this is toggled on, the mod will respect the settings of the user(s). If toggled off the game will pick up microphone activity no matter what, even if VOIP is turned off/not actively enabled. Note: Obvious exception is if no mic is present.
        respectEnableVOIP = true,
        -- Min: 1.50 Max: 100.00 Default: 1.50
        multiplier = 1.5,
        -- Min: 0.00 Max: 1.00 Default: 0.66
        sneakReduce = 0.66,
        -- Default = No Influence
        -- 1 = No Influence
        -- 2 = Sneaking Only
        -- 3 = Lightfooted Only
        -- 4 = Both Sneaking and Lightfooted
        skillsInfluence = 1,
        -- Negative traits: Conspicuous, and Clumsy. Positive Traits: Graceful, and Inconspicuous Default = No Influence
        -- 1 = No Influence
        -- 2 = Negative Traits Only
        -- 3 = Positive Traits Only
        -- 4 = Both Positive and Negative Traits
        traitsInfluence = 1,
    },
    TheyKnew = {
        -- How common black hazmat zombies are in normal areas (not army bases or labs). Not a percent: 0.3 (default) is about 1 in 1,200 zombies, 1 about 1 in 375, 3 about 1 in 125. 0 turns them off. Min: 0.00 Max: 20.00 Default: 0.30
        HazmatSpawnChance = 0.3,
        -- Same scale as the black hazmat rate, split between the three colours. Default 0.3. 0 turns them off. Army bases and labs use the two settings below instead. Min: 0.00 Max: 20.00 Default: 0.30
        ColouredHazmatSpawnChance = 0.3,
        -- Percent of zombies in army bases, secret bases and army storage rooms that wear a hazmat suit, mostly the army one. Default 2. Works with addon maps that use the vanilla army zones. Min: 0.00 Max: 50.00 Default: 2.00
        MilitaryHazmatChance = 2.0,
        -- Percent of zombies in labs that wear a hazmat suit, mostly the white one. Default 8. Min: 0.00 Max: 50.00 Default: 8.00
        LabHazmatChance = 8.0,
        -- Hazmat spawn rates climb from normal on day 1 to the full multiplier on this day, then stay there. Default 60. 0 turns growth off. Min: 0 Max: 365 Default: 60
        HazmatGrowthDays = 60,
        -- What all hazmat spawn rates are multiplied by once the days above have passed. Default 3 (three times as many). 1 turns growth off. Min: 1.00 Max: 10.00 Default: 3.00
        HazmatGrowthMax = 3.0,
        -- Black hazmat zombies wear the normal yellow suit, so you can't tell who carries the cure.
        DisguisedCarriers = false,
        -- Hazmat zombies see and hear worse through the suit, so you can sneak up on them. Applies to you too while you wear one. Default = Poor
        -- 1 = Normal
        -- 2 = Poor
        -- 3 = Very poor
        HazmatSenses = 2,
        -- Chance a black hazmat zombie carries one. Min: 0 Max: 100 Default: 100
        ZomboxivirLootChance = 100,
        -- Chance a black hazmat zombie carries one. Min: 0 Max: 100 Default: 0
        ZomboxoloneLootChance = 0,
        -- Chance a black hazmat zombie carries one. Min: 0 Max: 100 Default: 0
        ZomboxycyclineLootChance = 0,
        -- Chance a black hazmat zombie carries one. Min: 0 Max: 100 Default: 25
        TestKitLootChance = 25,
        -- Chance a black hazmat zombie carries one. Min: 0 Max: 100 Default: 2
        ZomboxyvaxLootChance = 2,
        -- Chance a black or army hazmat zombie carries one. Min: 0 Max: 100 Default: 3
        BackpackLootChance = 3,
        -- Chance a white lab hazmat zombie carries one. Min: 0 Max: 100 Default: 50
        WhiteZomboxycyclineChance = 50,
        -- Chance a white lab hazmat zombie carries one. Min: 0 Max: 100 Default: 50
        WhiteTestKitChance = 50,
        -- Chance a white lab hazmat zombie carries one. Min: 0 Max: 100 Default: 5
        WhiteZomboxivirChance = 5,
        -- Chance a white lab hazmat zombie carries one. Min: 0 Max: 100 Default: 1
        WhiteZomboxyvaxChance = 1,
        -- Chance an orange containment hazmat zombie carries one. Min: 0 Max: 100 Default: 50
        OrangeZomboxoloneChance = 50,
        -- Chance an orange containment hazmat zombie carries one. Min: 0 Max: 100 Default: 25
        OrangeTestKitChance = 25,
        -- Chance an army CBRN zombie carries one. Min: 0 Max: 100 Default: 40
        OliveZomboxycyclineChance = 40,
        -- Chance an army CBRN zombie carries one. Min: 0 Max: 100 Default: 25
        OliveZomboxoloneChance = 25,
        -- Chance an army CBRN zombie carries one. Min: 0 Max: 100 Default: 10
        OliveZomboxivirChance = 10,
        -- Nausea, pain, exhaustion and a bad mood after the cure. Worse the further the infection got.
        ZomboxivirSideEffects = true,
        -- How long the nausea lingers after a late cure, in game hours. Half as long if you were barely infected. Min: 0 Max: 168 Default: 24
        ZomboxivirRecoveryHours = 24,
        -- Days before an ampule goes stale. It goes bad at twice that and stops working. A fridge slows it down. 0 means it never spoils. Min: 0 Max: 60 Default: 0
        ZomboxivirShelfLifeDays = 0,
        -- Resetting: each pill sets the infection back to the start. Pausing: each pill stops the infection from getting worse for a while, so you need one every day until you find a cure. Default = Resetting the infection
        -- 1 = Resetting the infection
        -- 2 = Pausing the infection
        ZomboxoloneMode = 1,
        -- How long one pill holds the infection, in game hours. Only used when pausing. Min: 1 Max: 168 Default: 24
        ZomboxolonePauseHours = 24,
        -- How long one dose protects you, in game hours. Min: 1 Max: 168 Default: 24
        ZomboxycyclineHours = 24,
        -- How long the vaccine protects you, in game days. 0 means for good. Min: 0 Max: 365 Default: 30
        ZomboxyvaxDays = 30,
        -- How many game hours the Infected moodle stays after a positive test. 0 keeps it until you are cured or test negative. Min: 0 Max: 720 Default: 0
        TestKitMoodleHours = 0,
        -- Only with Extensive Health Rework. Chance a hazmat zombie carries one of its Knox treatments: Phalanx pills, test kits, Immunobooster shots, and very rarely Gene Therapy. Min: 0 Max: 100 Default: 15
        EHRTreatmentChance = 15,
        -- Chance for each container in labs, medical and pharmacy storage and army storage to hold one. Min: 0.00 Max: 100.00 Default: 0.00
        MedicalZomboxivirChance = 0.0,
        -- Chance for each container in labs, medical and pharmacy storage and army storage to hold one. Min: 0.00 Max: 100.00 Default: 0.00
        MedicalZomboxoloneChance = 0.0,
        -- Chance for each container in labs, medical and pharmacy storage and army storage to hold one. Min: 0.00 Max: 100.00 Default: 0.00
        MedicalZomboxycyclineChance = 0.0,
        -- Chance for each container in labs, medical and pharmacy storage and army storage to hold one. Min: 0.00 Max: 100.00 Default: 0.00
        MedicalTestKitChance = 0.0,
        -- Chance for each container in labs, medical and pharmacy storage and army storage to hold one. Min: 0.00 Max: 100.00 Default: 0.00
        MedicalZomboxyvaxChance = 0.0,
        -- How much a Tactical Satchel holds. Only affects satchels spawned after the change. Min: 4 Max: 30 Default: 8
        SatchelCapacity = 8,
        -- Percent of the weight inside the satchel you do not feel. Only affects satchels spawned after the change. Min: 0 Max: 95 Default: 80
        SatchelWeightReduction = 80,
        -- Chance for new Zomboxolone and Zomboxycycline loot packs to have doses missing. Applies to hazmat drops and medical container loot. 0 disables it. Existing packs and single-use medicines are unaffected. Min: 0 Max: 100 Default: 0
        PartialPackChance = 0,
        -- Lowest number of doses left when a pack spawns partially used. Rolls from this number up to 9 doses. Packs hold 10 doses; setting this to 10 keeps them full. Min: 1 Max: 10 Default: 1
        PartialPackMinDoses = 1,
    },
    ItemDetailsPanel = {
        -- When disabled, retain nutrition normally visible for packaged food or Nutritionists; hide other extra nutrition values and charts. Does not alter the original tooltip.
        ExtraNutrition = true,
        -- Controls hidden critical, exertion, knockback, noise and skill values. Keeps basic vanilla damage, condition and ammunition information.
        WeaponDetails = true,
        -- Controls estimated aiming, recoil, reload and magazine filling times. Does not alter gameplay.
        WeaponTimings = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        ExactFoodTimes = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        HiddenFoodRisks = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        ContainerContents = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        WeaponEstimates = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        EquipmentEstimates = true,
        -- The server controls this extra information. When disabled, player presets and display preferences cannot enable it. Does not change gameplay or the original tooltip.
        MediaRewards = true,
        -- Paste an Item Details Panel preset code here to provide the server's display baseline to multiplayer clients. Leave empty to disable the server preset. Also works in single-player sandbox for testing; clearing the code restores the local profile.
        ServerPresetCode = "\"\"",
        -- When enabled and the code is valid, clients use the server preset and cannot change the controlled display settings.
        ForceServerPreset = false,
        -- When disabled, players cannot edit their Item Details Panel display settings. This does not affect the server preset code.
        AllowPlayerCustomization = true,
    },
    ImmersiveSnow = {
        -- Who leaves footprints in ground snow: everyone (players and the zombies near a player), players only, or nobody (no footprints and no snow carried off on the soles). Each player can also show fewer for themselves in Options > Mods. Default = Everyone (players and zombies)
        -- 1 = Everyone (players and zombies)
        -- 2 = Players only
        -- 3 = Nobody (off)
        FootprintsFrom = 1,
        -- Vehicles leave tire tracks in ground snow. Off: no tire tracks and no snow carried off on the tires. Each player can also turn them off for themselves in Options > Mods.
        TireTracks = true,
        -- For weak integrated graphics with little video memory. Turns off snow on zombies, on items in hand and on vehicle doors, hoods and wheels, and the icing on vehicles; fewer footprints and tire tracks (at most 600 / 1200), zombie footprints only within 15 tiles, fewer snow particles blown off cars, half the footprint textures. The same switch is in Options > Mods for each player.
        LowEndMode = false,
        -- In-game hours a player's footprint lasts when no snow is falling. Min: 0.50 Max: 168.00 Default: 6.00
        FootprintHours = 6.0,
        -- In-game hours a zombie's footprint lasts when no snow is falling. Lower it so hordes do not trample the snow for long. Min: 0.50 Max: 168.00 Default: 6.00
        ZombieFootprintHours = 6.0,
        -- How much faster footprints disappear during heavy snowfall. Min: 0.00 Max: 50.00 Default: 8.00
        SnowfallCoverRate = 8.0,
        -- Above this limit the oldest footprints fade out. Players and zombies share it (each keeps at least half); lower it if the game slows down in snow. Min: 10 Max: 10000 Default: 2000
        MaxFootprints = 2000,
        -- Only zombies within this many tiles of the player leave footprints. Min: 5 Max: 60 Default: 25
        ZombieRadius = 25,
        -- B42 animals (deer, rabbits, chickens, cows, pigs, sheep...) and the horses, dogs and cats of the Horse Mod and Companion Dogs leave hoof and paw prints in ground snow, also out of sight, so game can be tracked. Each player can also turn them off for themselves in Options > Mods.
        AnimalTracks = true,
        -- In-game hours an animal's print lasts when no snow is falling. Min: 0.50 Max: 168.00 Default: 12.00
        AnimalTrackHours = 12.0,
        -- Above this limit the oldest animal prints fade out (a limit of their own, apart from the footprints). Lower it if the game slows down by a farm in snow. Min: 10 Max: 10000 Default: 1000
        MaxAnimalTracks = 1000,
        -- Only animals within this many tiles of the player leave prints (the nearest 48 at most). Min: 5 Max: 60 Default: 25
        AnimalTrackRadius = 25,
        -- A player or zombie without shoes leaves the print of a bare foot (heel, ball and toes) instead of a boot sole, in the snow and with the snow carried onto clear ground.
        BarefootPrints = true,
        -- A player or zombie who steps on a corpse leaves red prints for the next steps, each fainter, in the snow and on clear ground (asphalt, floors). Blood on the floor alone does not count. Off with the game's blood decals set to none.
        BloodyFootprints = true,
        -- How many steps after the blood still leave red prints. Min: 1 Max: 40 Default: 8
        BloodyFootprintSteps = 8,
        -- Bloody footprints are also left when no snow lies: red prints on clear ground after stepping on a corpse, in any season, like the bloody tire tracks. Only with Bloody footprints on, and for whoever leaves footprints (players, zombies).
        BloodyFootprintsNoSnow = true,
        -- Drops of blood behind a bleeding player or a wounded zombie, covered by snowfall like the footprints. In multiplayer only for players on this computer and zombies: the game does not tell other clients that a player bleeds. Off with the game's blood decals set to none.
        BloodOnSnow = true,
        -- In-game hours a tire track lasts when no snow is falling. Min: 0.50 Max: 168.00 Default: 12.00
        TireTrackHours = 12.0,
        -- A segment is 0.4 tile of one wheel's track. Hard limit: above it the oldest segments vanish within seconds; lower it if the game slows down in snow. Min: 20 Max: 20000 Default: 4000
        MaxTireTracks = 4000,
        -- Above this many segments the oldest fade out over about 20 seconds, so a spot driven over again and again keeps only its latest laps. Has no effect at or above the max segments. Min: 20 Max: 20000 Default: 1500
        TireTrackSoftLimit = 1500,
        -- A wheel that runs over a corpse leaves a red track that pales out: a red rut in snow, red tread marks on clear ground. Only the wheels that went over it; blood on the ground alone does not count. Follows the vanilla blood settings (none with Blood Level none or blood decals off). Each player can also turn it off for themselves in Options > Mods.
        BloodyTireTracks = true,
        -- Tiles a wheel keeps leaving a red track after the blood, paler and paler. Min: 0.40 Max: 40.00 Default: 2.00
        BloodyTireTrackTiles = 2.0,
        -- Snow builds up on vehicles parked outdoors, melts in warmth and from a running engine, and blows off when driving. Works with modded vehicles.
        VehicleSnow = true,
        -- In-game hours of heavy snowfall until a parked vehicle is fully covered. Min: 0.25 Max: 24.00 Default: 2.00
        VehicleSnowHours = 2.0,
        -- Glazed ice around the snow on the body, the wheels and the glass edges. Off: plain snow only. Frost on the glass is a separate option.
        VehicleSnowIce = true,
        -- Snow settles on the clothes and on what you hold while you are outdoors in snowfall, and melts in warmth: indoors, by a fire, in the rain above freezing. Melting snow wets the clothes. Off: no snow on characters at all, so none melts into the clothes (falling snow and walking through snow still wet them).
        CharSnow = true,
        -- In-game hours of heavy snowfall outdoors a full layer of snow on the clothes would take (players stop at the most snow below). Light snowfall builds up slower. Min: 0.10 Max: 24.00 Default: 3.00
        CharSnowHours = 3.0,
        -- How much snow snowfall leaves on a player's clothes, moving about shakes off as much as falls; the lighter the snowfall, the less. 1: a full layer only in the heaviest snowfall. 1.5: a full layer in heavy snowfall, three quarters in light. Never more than a full layer. Zombies always get a full layer. Min: 0.10 Max: 2.00 Default: 1.50
        CharSnowMax = 1.5,
        -- Game hours a full layer of snow on a character takes to melt at 20 C (indoors, by a fire, in a heated car). At 10 C it takes twice as long; below 0 C it does not melt. Min: 0.10 Max: 24.00 Default: 1.25
        CharSnowMeltHours = 1.25,
        -- Under a roof or in a vehicle just above 0 C a full layer of snow on a character melts in this many game hours, however cold the room; warmer rooms melt it faster still (the option above). Min: 0.10 Max: 24.00 Default: 0.50
        CharSnowIndoorMeltHours = 0.5,
        -- Game hours body heat takes to melt a full layer of snow in the cold while it does not snow. Zombies have no body heat. Min: 1.00 Max: 500.00 Default: 50.00
        CharSnowBodyMeltHours = 50.0,
        -- Game hours of heavy rain above 0 C that wash a full layer of snow off a character or zombie (on top of melting in the warmth). Min: 0.10 Max: 48.00 Default: 3.00
        CharSnowRainMeltHours = 3.0,
        -- Snow on what characters hold and carry on the body: weapons, tools, backpacks on the back. Off: snow on the clothes only. Turn it off if a weapon mod shows the wrong weapon models in the snow.
        CharItemSnow = true,
        -- Darker snow on vehicles, characters and items, and darker snow particles, to match darker ground snow. On by itself with Snow Lands - Darker Snow. Takes effect after loading the save again.
        DarkSnow = false,
        -- Zombies get snow on their clothes too. They have no body heat: the snow melts in warmth above freezing or in the rain, and goes within an hour once the ground outdoors is bare.
        ZombieSnow = true,
        -- Game hours of heavy snowfall until a zombie outdoors is fully covered. Melting works as for players, without body heat; outdoors on bare ground the snow goes within an hour. Min: 0.10 Max: 24.00 Default: 0.50
        ZombieSnowHours = 0.5,
        -- A zombie or player that dies with snow on keeps it on the corpse, and it melts there as on zombies: in warmth above freezing, in the rain, and within an hour once the ground outdoors is bare. No new snow settles on corpses. Off: the snow comes off when a character dies. In multiplayer only on the corpses of deaths this client saw.
        CorpseKeepSnow = false,
        -- While it is 0 C or colder outdoors, no flies buzz over corpses and their stench makes nobody sick: the mod holds the game's "Decaying Corpse Health Impact" at None and sets it back above +1 C. If you set that option yourself while it is held, the mod leaves it as you set it and turns this option off. Before taking the mod out of a save, run ISnow.cleanSave() in the console (see the mod page), or that option may stay at None.
        ColdCorpses = true,
        -- Snow falling on a player and the snow melting on the clothes make them wet, like rain does in vanilla; walking through snow wets the shoes. Water-resistant clothes and boots protect. Wet clothes keep less warm.
        SnowWetness = true,
        -- Multiplier of how fast snow wets the clothes. 1 = wet snow at 0 C soaks an outer layer in about 3 game hours; the colder, the drier the snow. Min: 0.00 Max: 5.00 Default: 1.00
        SnowWetnessRate = 1.0,
        -- Stepping or driving from snow onto a clear square leaves a few fading snowy prints.
        CarriedSnow = true,
        -- How many steps on clear ground after the snow still leave snowy prints. Min: 1 Max: 10 Default: 3
        CarriedSnowSteps = 3,
        -- How far a wheel leaves snowy tread marks on clear ground after the snow. Min: 0.40 Max: 20.00 Default: 3.20
        CarriedSnowTireTiles = 3.2,
        -- Game hours snowy prints and tire marks on clear ground last at 0 C and below. Min: 0.10 Max: 48.00 Default: 2.00
        CarriedSnowHours = 2.0,
        -- Game hours snowy prints and tire marks take to melt at 20 C (a heated house); at 10 C twice as long. Uses the temperature of their square. Min: 0.02 Max: 24.00 Default: 0.25
        CarriedSnowMeltHours = 0.25,
        -- Living players breathe out vapour in the cold: faster and thicker after running, none through a gas mask or respirator, half through cloth over the face. Uses the air temperature at the character (indoors, heaters and the vehicle heater count). Zombies do not breathe.
        Breath = true,
        -- Air temperature at and below which the vapour shows, faint at first. Min: -20.00 Max: 15.00 Default: 7.00
        BreathMaxTemp = 7.0,
        -- Air temperature at and below which the vapour is at full strength. Min: -40.00 Max: 0.00 Default: -20.00
        BreathFullTemp = -20.0,
        -- How thick the vapour is, 0.1 (barely visible) to 1. Min: 0.10 Max: 1.00 Default: 0.85
        BreathOpacity = 0.85,
        -- While the engine is warm, the snow on the hood melts faster than on the roof: the hotter the engine, the faster (vanilla engine temperature: it warms up over the first hour or so of running and stays warm for a while after it stops). Only on vehicles whose hood is a separate model (KI5, Vanilla Vehicles Animated...); on the vanilla cars the hood is part of the body. In multiplayer the server decides; each player can hide it for themselves in Options > Mods.
        VehicleHoodMelt = true,
        -- Game hours a hot engine takes to melt a full layer of snow off the hood. A cold engine melts nothing; half warm, twice as long. In multiplayer always as on the server. Min: 0.10 Max: 24.00 Default: 1.00
        VehicleHoodMeltHours = 1.0,
        -- Running and sprinting through snow throws a little powder back off the feet; a player or zombie that goes down in the snow (knocked down, tripped, killed) raises a puff. Only with footprints on.
        SnowKick = true,
        -- Powder puffs a running step into snow throws (a fraction is the chance of one): 0 none, 0.4 about every other step, 3 a lot. Min: 0.00 Max: 3.00 Default: 0.40
        SnowKickRun = 0.4,
        -- Powder puffs a sprinting step into snow throws, with a chance of a clump. Min: 0.00 Max: 5.00 Default: 1.30
        SnowKickSprint = 1.3,
        -- A player or zombie that goes down in the snow (knocked down, tripped, killed) raises a puff along the body.
        SnowKickFalls = true,
        -- How much snow a fall raises: 1 is 7 puffs and 3 clumps, 2 twice as many. Min: 0.10 Max: 3.00 Default: 1.00
        SnowKickFallAmount = 1.0,
        -- Vehicle wheels in snow throw powder and now and then a clump behind them: more the faster the vehicle goes, more again when it slides sideways. Works with tire tracks off too.
        SnowKickWheels = true,
        -- How much snow the wheels throw: 1 is about 40 puffs a second off a car at 40 km/h and over, 2 twice as many. Min: 0.10 Max: 3.00 Default: 0.80
        SnowKickWheelAmount = 0.8,
        -- Frost creeps in from the edges of the screen with the Hypothermia moodle: further in at each level, in full at level 4. Goes away as the character warms up. In multiplayer each player can hide it for themselves in Options > Mods.
        FrostScreen = true,
        -- How thick the frost at the edges of the screen is at its fullest, 0.1 (barely visible) to 1. In multiplayer always as on the server. Min: 0.10 Max: 1.00 Default: 0.80
        FrostScreenOpacity = 0.8,
        -- Level of the Hypothermia moodle (1-4) at which the first frost shows at the edges of the screen. It reaches further in at each level above, in full at level 4. In multiplayer always as on the server. Min: 1 Max: 4 Default: 1
        FrostScreenFromLevel = 1,
        -- Real seconds the frost takes to creep in to the next stage when the Hypothermia moodle rises. In multiplayer always as on the server. Min: 1.00 Max: 120.00 Default: 12.00
        FrostScreenComeSeconds = 12.0,
        -- Real seconds the frost takes to thaw back when the Hypothermia moodle drops or goes. In multiplayer always as on the server. Min: 1.00 Max: 300.00 Default: 30.00
        FrostScreenGoSeconds = 30.0,
        -- The frost at the edges of the screen trembles while the character shivers with cold, harder at each Hypothermia level. Turn off if screen motion bothers you.
        FrostScreenShiver = true,
        -- Level of the Hypothermia moodle (1-4) at which the frost starts to tremble. Min: 1 Max: 4 Default: 2
        FrostScreenShiverLevel = 2,
        -- A vehicle parked outdoors in the frost gets frost on its windows, on the glass itself. Scrape it off (right-click the vehicle; faster with a scraper, spatula or trowel) or run the engine with the heater on. In multiplayer each player can hide it for themselves in Options > Mods.
        VehicleFrost = true,
        -- Game hours a vehicle parked outdoors at -8 C or colder takes to frost over fully. Slower in a milder frost, none above 0 C. In multiplayer always as on the server. Min: 0.25 Max: 24.00 Default: 3.00
        VehicleFrostHours = 3.0,
        -- Game minutes the heater (with the engine running) takes to clear fully frosted windows. The engine alone takes four times as long. In multiplayer always as on the server. Min: 1.00 Max: 120.00 Default: 10.00
        VehicleFrostHeaterMinutes = 10.0,
        -- Game hours full frost takes to thaw on its own at +5 C; at +10 C half as long. Below 0 C it does not thaw on its own. In multiplayer always as on the server. Min: 0.25 Max: 24.00 Default: 2.50
        VehicleFrostMeltHours = 2.5,
        -- In a strong wind in the frost, low snow dust sweeps along the ground snow with the wind, in gusts. In multiplayer each player can hide it for themselves in Options > Mods.
        DriftingSnow = true,
        -- Wind speed from which snow drifts along the ground; it grows to full 30 km/h above it. Min: 5.00 Max: 100.00 Default: 25.00
        DriftingSnowWind = 25.0,
        -- How much snow dust drifts: 1 is about 30 wisps a second on the screen at full wind, 2 twice as many. Min: 0.10 Max: 3.00 Default: 1.00
        DriftingSnowAmount = 1.0,
        -- A campfire, a fire on the ground or a burning building melts the snow around it into a dark wet patch, with a little steam, while it burns. The patch freezes over and is snowed over after the fire goes out. In multiplayer each player can hide it for themselves in Options > Mods.
        FireThaw = true,
        -- Game hours a fully thawed patch takes to go after the fire is out, if no snow falls (falling snow covers it faster). Min: 0.25 Max: 24.00 Default: 2.00
        FireThawHours = 2.0,
        -- Snow walked over again and again (players and zombies) becomes a trodden path that lasts much longer than footprints: you can see where a horde keeps walking. Counted from the footprints, so only with footprints on. In multiplayer each player can hide them for themselves in Options > Mods.
        TrampledPaths = true,
        -- Footprints on one square that make a path there (older ones count less, half after 3 game hours); the path gets darker with more. About 2 footprints a square each time someone walks through. Min: 3 Max: 100 Default: 12
        TrampledPathSteps = 12,
        -- Game hours a path lasts after the last walker, if no snow falls (falling snow covers it faster). Min: 1.00 Max: 336.00 Default: 48.00
        TrampledPathHours = 48.0,
        -- Only with the Immersive Snow - Viewpoint add-on: depth of the snow on the ground in Viewpoint's 3D view at the highest snow level, less while it is building up or melting. The snow also drifts deeper against buildings, steps run together into a trench and shovelled squares stand as cuttings; from 10 cm it slows you down (3D snow slows you down). Min: 5 Max: 100 Default: 35
        SnowDepth = 35,
        -- Only with the Immersive Snow - Viewpoint add-on (its 3D snow on the ground): from 10 cm of snow (Snow depth) wading through it tires you; no speed limits. Not on squares cleared with a shovel; on trampled paths it is easier. In MP the server decides.
        SnowSlowdown = true,
        -- Game hours of rain that wash a full cover of snow off the ground, in stages: the snow thins out, the prints and the depth go with it; heavy rain is twice as fast. 0: all at once at the next hour, as in vanilla. In MP the server decides. Min: 0.00 Max: 48.00 Default: 3.00
        RainWashHours = 3.0,
        -- Only in the 3D view of Viewpoint with the Immersive Snow - Viewpoint add-on: the snow on vehicles stands out as a layer where it settles on top (the roof, the bonnet: up to about 12 cm at the last stage at 100%); clothes, the vehicles' sides, ice and frost on the glass stay flat. 0: flat, as before. Min: 0 Max: 200 Default: 100
        SnowThickness3D = 100,
        -- Only in the 3D view of Viewpoint with the Immersive Snow - Viewpoint add-on: the snow on the ground has a depth (prints, ruts and furrows pressed into it). Off: the ground snow is flat, as Viewpoint lays it.
        Snow3DGround = true,
        -- Only in the 3D view of Viewpoint with the Immersive Snow - Viewpoint add-on: the snow on vehicles lies on top as a layer with a thickness (roof, bonnet, boot). Off: the snow on vehicles is flat, as in the isometric view.
        Snow3DVehicles = true,
    },
    PhysicalBullets = {
        -- How fast bullets fly. 1 = real speed, 0.25 = a quarter of real speed (default). Min: 0.02 Max: 1.00 Default: 0.25
        BulletSpeed = 0.25,
        -- How far bullets can fly. 1 = the weapon's listed range, 2 = twice that range. Min: 1.00 Max: 4.00 Default: 1.50
        RangeFactor = 1.5,
        -- On uses the round's remaining power for damage. Off bases damage on the gun.
        DamageFromRound = true,
        -- Adjust damage when Damage from the round is on. 0.045 = default. Raise it for deadlier guns, lower it for tougher zombies. Min: 0.00 Max: 1.00 Default: 0.05
        DamageScale = 0.045,
        -- On uses the gun's penetration. Off uses the ammo's penetration.
        PenetrationFromWeapon = false,
        -- Let flying bullets hit zombies, animals, NPCs and players where PvP allows. Turn off to apply flying bullets to zombies only.
        HitAllTargets = true,
        -- Wound the body part the bullet hits.
        HitWhereBulletLands = true,
        -- Let bullets pass through cover such as windows, doors, walls, furniture and vehicles.
        CoverPenetration = true,
        -- Let bullets bounce off hard surfaces.
        Ricochets = true,
        -- How far zombies can hear bullet impacts and the crack of suppressed rounds. 1 = default, 2 = twice as far, 0 = off. Min: 0.00 Max: 3.00 Default: 1.00
        ImpactNoise = 1.0,
        -- How widely shots scatter around where you aim. 1 = default, 2 = twice as wide, 0 = off. Min: 0.00 Max: 5.00 Default: 1.00
        Spread = 1.0,
        -- Shot spread in degrees at Aiming level 0. Min: 0.05 Max: 15.00 Default: 1.60
        ConeAiming0 = 1.6,
        -- Shot spread in degrees at Aiming level 10. Min: 0.01 Max: 15.00 Default: 0.25
        ConeAiming10 = 0.25,
        -- How far misses go past the target when Aiming spread is 0. 1 = default. Raise it for wider misses. Min: 0.00 Max: 5.00 Default: 1.00
        MissSpread = 1.0,
        -- How much each shot spreads out the shots that follow. 0 = off. Min: 0.00 Max: 5.00 Default: 0.60
        RecoilPerShot = 0.6,
        -- Lower it to recover from recoil faster after you stop firing. Min: 0.02 Max: 5.00 Default: 0.35
        RecoilRecovery = 0.35,
        -- The most recoil can add to the scatter, in degrees. Min: 0.00 Max: 15.00 Default: 4.00
        RecoilMax = 4.0,
        -- Let KI5's vehicles keep bullet damage until repaired.
        KI5ArmorOverride = true,
        -- Turn this on to see other players' gun smoke, bullet trails and muzzle flashes only in your vision cone. Off by default.
        OtherPlayerSmokeCone = false,
        -- Turn on ringing ears and muffled hearing from loud shots for everyone. When off, players choose in Mod Options.
        EarRingingForEveryone = false,
        -- Show visible bullets and vapour trails when Project A-Life NPCs shoot.
        ALifeBullets = true,
        -- Show visible bullets and vapour trails when Stay With Me companions shoot.
        StayWithMeBullets = true,
        -- Show visible bullets, vapour trails and muzzle smoke when Last Ones Standing NPCs shoot.
        LastOnesStandingBullets = true,
        -- Show visible bullets, vapour trails and muzzle smoke when Roaming Survivors NPCs shoot.
        RoamingSurvivorsBullets = true,
        -- Show visible bullets, vapour trails and muzzle smoke when Bandits NPCs shoot.
        BanditsBullets = true,
    },
    DeadCanvasTrauma = {
        -- What a killing blow can do to a head: burst it (shotguns up close, rifles, a critical sledgehammer blow), tear it open (rifles, slugs, shotguns from a few metres), crush it on the floor (heavy blunt weapons, wheels) or split it (axes). Off: a head hit bleeds like any other. Blood Only: the head bursts in blood and brain matter and comes off, leaving a headless body with a bloody stump; split skulls spurt. Blood and Gibs: as Blood Only, and pieces of skull and brain fly and stay on the floor (they cost more performance). Default = Blood and Gibs
        -- 1 = Off
        -- 2 = Blood Only
        -- 3 = Blood and Gibs
        HeadBursts = 3,
        -- Players and zombies who step into blood leave bloody footprints that fade with every step. Off: no new footprints.
        BloodyFootprints = true,
        -- Vehicles that drive through blood or over bodies leave bloody tire tracks that fade with distance. Off: no new tire tracks.
        BloodyTireTracks = true,
        -- The mod's own blood on vehicles: where hits, sprays and wheels put it, with runs, drops, ageing and rain. Off: vehicles show the game's own blood, as without the mod; less work for the PCs and nothing to keep for the server. Blood the mod kept on vehicles so far stays saved and shows again when this is turned back on. Each player can also turn it off for their own screen (Mod Options).
        VehicleBlood = true,
        -- The mod's own blood on furniture: tables, counters, stoves, fridges, beds, couches, chairs, cupboards, bathroom fixtures, bins and televisions take what hits them, with runs, aging and rain like the walls, and keep it when they are turned, taken up and put down again. Gibs can lie on their tops. Off: blood flies past furniture as before; less work for the PCs. Blood the mod kept on furniture stays saved and shows again when this is turned back on.
        FurnitureBlood = true,
        -- Gibs (the pieces of a burst head) dry out and vanish after half the corpse removal time, but after 14 days at the latest. On: the 14-day limit is ignored; if corpses never vanish, gibs never vanish either. Not recommended: saves keep growing and long sessions can lose performance.
        IgnoreMaxGibLifetime = false,
        -- How gibs (the pieces of a burst head) are cleaned up; blood is always cleaned with Clean Stains (bleach or cleaning liquid and a mop, rag or towel); old stains the weather washed out only come off with bleach. Vanilla: Clean Stains cleans the gibs too. Exclude Gibs: gibs need an empty garbage bag or plastic bag (right-click where they lie) and turn it into a bloody bag; without one they stay until they rot away. Realistic: as Exclude Gibs, and collecting gibs makes the character unhappy (and stressed, if hemophobic). Default = Vanilla
        -- 1 = Vanilla
        -- 2 = Exclude Gibs
        -- 3 = Realistic
        Cleaning = 1,
        -- How blood ages and weathers: it darkens, cracks and gathers dust, then breaks away in chips and leaves a faint shadow that fades too; outdoors, rain before that washes it out instead. Follow Time Before Corpse Removal (the default): on the clock of the game's Time Before Corpse Removal. With 216 hours, outdoors without rain, it breaks away from about day 7 to 13 and its shadow is gone in about a month. Without rain nothing fades in the first in-game day. If corpses never disappear, as slowly as it gets. Changing it in a running game also changes how old blood looks. Dead Canvas: Fixed: our own pace (it breaks away in about 3 to 6 weeks, its shadow is gone in about 3.5 months). Dead Canvas: Slow: about twice as long. Follow Blood Splat Lifespan Days: all blood, indoors too, is gone after the game's Blood Splat Lifespan Days (at least a day and a half; never if 0). Blood under a roof: see Indoor Weathering. Default = Follow Time Before Corpse Removal
        -- 1 = Dead Canvas: Fixed
        -- 2 = Dead Canvas: Slow
        -- 3 = Follow Blood Splat Lifespan Days
        -- 4 = Follow Time Before Corpse Removal
        Weathering = 4,
        -- Blood under a roof, your base included, with Dead Canvas: Fixed, Dead Canvas: Slow or Follow Time Before Corpse Removal. Stays: it never goes; it darkens, cracks and gathers dust. Fades: it breaks away as outdoors, about 1.2 times as long and without rain, leaving a faint shadow in the floor or wall that fades too (furniture and vehicles keep their blood). Fades Slowly: three times as long as Fades. Not used with Follow Blood Splat Lifespan Days. Default = Stays
        -- 1 = Stays
        -- 2 = Fades Slowly
        -- 3 = Fades
        IndoorWeathering = 1,
        -- Outdoors, rain washes some of the fresh blood away: a pool caught by a shower runs out into a pale, smeared fringe around it. Off: nothing is washed away and pools keep their outline in the rain; the blood still washes out where it lies and fades just as fast (see Blood Weathering).
        RainWashOut = true,
        -- A zombie that was just killed still falls or collapses for a moment. Shots at it then still leave wounds and blood on it: where the bullet or pellet goes through its body, or, as with any target, on the part under your crosshair (with your chance to hit only if the game's Firearms Use Damage Chance is disabled; otherwise a missed roll lands where you aim as a graze, as it does on living ones). Hits on falling or dying targets are only cosmetic and do not block shots: the bullet flies on to whatever it would hit anyway, and the gameplay mechanics are untouched.
        DyingShots = true,
        -- With the game's Firearms Use Damage Chance on (Zombies only or All), a gun hit that rolls no damage only grazes: a small spray and a thin wisp of mist past the body instead of a full shot's spatter, and little blood in the wound. A graze that still kills (a mod that brings back full damage) bleeds as a full hit. Off: every gun hit bleeds as a full hit, as before Build 42.22.
        Grazes = true,
        -- Multiplayer: how many chunks of blood the server keeps for players who come there later (a chunk is 8 x 8 tiles); the oldest go first. Players who saw a chunk keep its blood anyway. Higher values use more of the server's memory and make the first world save after a server start longer. Min: 500 Max: 50000 Default: 5000
        ServerMemoryChunks = 5000,
        -- Multiplayer: how much blood data the server keeps, in its memory and in the world's save; the oldest chunks go first. The first world save after a server start grows steeply with this: about 2 seconds at the default (100), 8 at 200, a few minutes at the maximum, while the server stands still. Min: 20 Max: 1000 Default: 100
        ServerMemoryMB = 100,
        -- Multiplayer: how much blood on vehicles the server keeps, in its memory and in the world's save, for players who see a vehicle later; the oldest go first. A vehicle covered in blood is some 0.1 to 0.3 MB. 0: the server keeps none, players see only the blood they saw happen. Min: 0 Max: 500 Default: 50
        ServerMemoryVehiclesMB = 50,
        -- Multiplayer: how much blood data a player's client may send the server on its own (as its chunks unload or the game saves), as a multiple of the default (24 MB at once, then 200 KB a second). Blood the server asks for does not count. Raise it for servers built for huge fights in one place; 0 turns the limit off. A client over it is named in the server's log. Min: 0 Max: 20 Default: 1
        UploadBudget = 1,
        -- Blood is saved once it has rested for a minute. Blood that keeps changing, a growing pool or a long fight, is saved after this time all the same, in multiplayer also sent to the server. 90 seconds loses the least if the game crashes. On a slow server or with very many players, 120 or 150 seconds save and send less often. Default = 90 Seconds
        -- 1 = 90 Seconds
        -- 2 = 120 Seconds
        -- 3 = 150 Seconds
        BloodSaveWait = 1,
    },
    LugliDMS = {
        -- Some buildings hide a stash box in a back room: a nailed crate, a locked lockbox or a padlocked footlocker, each with its own ways in, that pays out a good haul once you get it open. A lockbox or footlocker has a key, left in the same building or on a zombie nearby. Off: no new box is hidden. Boxes already in this world stay and can still be opened.
        Enabled = true,
        -- Out of every hundred buildings, how many hide a stash box. A remote farm or cabin hides one more often, a crowded city block less often; 100 is every building. Each building is judged once, the first time you come near it. Min: 0.00 Max: 100.00 Default: 7.00
        StashChance = 7.0,
        -- The most stash boxes one building can hide. A building hides one, and one more for every 1,000 tiles of floor plan, up to this number, so a home hides one and a large store a few. Each goes in a different room. Min: 1 Max: 10 Default: 2
        MaxPerBuilding = 2,
        -- A stash box rolls one loot list per step of quality: once when Ordinary, twice when Good, three times when Rich. Each point here adds that many rolls again. 0 is the balanced default. Min: 0 Max: 10 Default: 0
        PayoutRolls = 0,
        -- What opening a box by force does to what is inside: glass and fragile things break, tools and weapons lose condition. Only Smash, Force and a sledgehammer can damage what is inside, and forcing a lid is gentler than smashing. Every other way in never damages anything. Default = Normal
        -- 1 = Off
        -- 2 = Light
        -- 3 = Normal
        -- 4 = Heavy
        BruteDamage = 3,
        -- Scales how far the noise of every way in carries, while the work goes on and when it ends, and of picking a door. Zombies inside that distance hear it. 0 is silent. A safe's alarm is not scaled. Min: 0.00 Max: 3.00 Default: 1.00
        NoiseScale = 1.0,
        -- Scales how long every way of opening a box or a safe takes, and picking a door. Min: 0.25 Max: 4.00 Default: 1.00
        TimeScale = 1.0,
        -- Out of every hundred offices, pawn shops and big houses, how many hide a dial safe. Judged apart from the stash boxes, and never more than one safe per building. Min: 0.00 Max: 100.00 Default: 10.00
        SafeChance = 10.0,
        -- Out of every hundred banks, police stations, jewelry stores, pharmacies and gun stores, how many keep a keypad safe in a back room. They are far fewer than offices, so this is much higher than the safe chance. Out in the country more often, in a crowded city less often. Min: 0.00 Max: 100.00 Default: 60.00
        VaultSafeChance = 60.0,
        -- How many wrong codes a safe takes before it locks you out for a while. Min: 1 Max: 20 Default: 5
        SafeTries = 5,
        -- How many in-game hours a keypad safe refuses every code after too many wrong ones. A dial safe locks for half as long. Never under one in-game minute, even at 0. Min: 0.00 Max: 48.00 Default: 2.00
        SafeLockoutHours = 2.0,
        -- A keypad safe that locks you out, or that you fail to hotwire, sets off a loud alarm that draws zombies from far away.
        SafeAlarm = true,
        -- How many notes with a hint to the code each safe leaves behind, in the same building or on a zombie nearby. One note alone still leaves many codes possible, two together leave a handful (3 to 10) to try, and no set of notes ever gives the whole code. 0: no notes, so drilling, the blow torch, cracking the dial or hotwiring the keypad are the ways in. Min: 0 Max: 3 Default: 2
        CluesPerSafe = 2,
        -- Writes a line to the console for every container sealed and opened. For troubleshooting only.
        DebugLog = false,
    },
    HydeCoUnderGround = {
        -- The sewer under every town: its manholes, side rooms and crawl tunnels, the sewer view on the map and the sewer works map. Off: every manhole is plain street. Decided when the world is made: a world already started keeps the underground it was made with.
        Sewers = true,
        -- The eight caves under the old dry wells, the well ropes and the cave survey map. Off: the wells are ordinary wishing wells. Decided when the world is made: a world already started keeps the underground it was made with.
        Caves = true,
        -- The 22 mines under their shaft entrances and the mine survey map. Digging your own tunnels works either way. Decided when the world is made: a world already started keeps the underground it was made with.
        Mines = true,
        -- An opened manhole lets the sun down into the room below it. The shaft brightens and fades with the time of day and dims under heavy weather. Turn this off to keep the sun out of the sewer; its own lamps are not affected.
        DaylightShafts = true,
        -- How far the light spreads from directly under an open manhole at midday. 6 = current, enough to light the landing and a little of the walkway. Lower it for a narrow beam, raise it to light most of a chamber. Min: 1 Max: 12 Default: 6
        DaylightRadius = 6,
        -- How green and murky the sewer air reads. It tints the view and drains some of its colour while you are in the sewer, and lifts the moment you climb out. 0 leaves the sewer its own colour. Min: 0.00 Max: 1.00 Default: 0.50
        GreenMurk = 0.5,
        -- How bright the sewer reads. 1 is its lamps at full strength; lower darkens the whole view evenly while you are in the sewer, torches included. Min: 0.00 Max: 1.00 Default: 0.60
        UnderAmbient = 0.6,
        -- Hours a body in the sewer takes to grow one stage further, from clean through to fully fruiting. 0 freezes every zombie where it is. Min: 0.00 Max: 720.00 Default: 36.00
        SporeGrowthHours = 36.0,
        -- How badly the spores affect you underground. It builds near fruiting bodies, a mask cuts most of it, and it clears once you are back in clean air. 0 turns it off. Min: 0.00 Max: 4.00 Default: 1.00
        SporeSickness = 1.0,
        -- How many of the sewer's dead have mushrooms growing out of them. 0 turns the bloom off entirely. Min: 0.00 Max: 1.00 Default: 0.35
        FungalChance = 0.35,
        -- How many zombies are sealed into the sewer's side rooms. 0 leaves them empty; 1 is one to three per room. Min: 0.00 Max: 4.00 Default: 1.00
        RoomZombies = 1.0,
        -- The most live rats anywhere at once, across every sewer you have opened. 20 = current, 40 = maximum. They come out of holes in the walls, only below ground and never in view, and go back when you walk away; 0 turns them off. Min: 0 Max: 40 Default: 28
        RatCount = 28,
        -- Whether dynamite or TNT set below ground opens the rock around it. Off, the charges still bang, hurt and burn like any other bomb, and leave the rock standing.
        BlastingEnabled = true,
        -- How many squares of rock one dynamite stick opens. 8 = the eight squares around it. Bigger charges scale from this, but less than in proportion: at 8 a TNT crate opens about 34 and a TNT barrel about 64. Min: 2 Max: 16 Default: 8
        SquaresPerStick = 8,
        -- The most rock any single charge can open, however big it is. 64 = a small room. Raise it if you want a TNT barrel to open a chamber. Min: 8 Max: 128 Default: 64
        BlastCap = 64,
        -- The share of blasted squares that leave their stone, ore or coal on the floor. 1 = every square, as if it had been dug by hand; 0 = the blast leaves nothing to pick up. Min: 0.00 Max: 1.00 Default: 0.50
        BlastSpoil = 0.5,
        -- The chance, per coal square a blast opens, that the coal catches fire. 0 means blasting a seam never lights it. Min: 0 Max: 100 Default: 25
        CoalDustChance = 25,
        -- How fast cracks, vines and weeds take hold in the sewer, on top of the game's own Erosion Speed setting. 1 keeps pace with the world above; 0 leaves the tunnels exactly as they were built. Min: 0.00 Max: 10.00 Default: 1.00
        DecaySpeed = 1.0,
        -- Deep dug tunnels with no shaft near, and the far ends of a cave, have stale air that slowly wears you down; a blast or a burning coal seam fouls the air for hours and makes you sick unless you wear a mask or breathing gear. A canary warns you first. Turn this off and the air below ground is always fresh.
        AirQuality = true,
        -- Caves keep one temperature all year round, and the sewer runs a few degrees warmer. Single player only: on a server the weather above sets the temperature below ground. Min: 0.00 Max: 25.00 Default: 12.00
        UndergroundTemperature = 12.0,
        -- How long a bucket of guano soak steeps before it turns to nitre liquor, ready to boil down for saltpeter. Game hours. Min: 1.00 Max: 720.00 Default: 48.00
        SaltpeterSoakHours = 48.0,
        -- How long a sown mushroom tray takes to fruit while it is kept below ground. Game hours. Bringing a tray up into daylight kills the spawn and the clock starts over. Min: 1.00 Max: 720.00 Default: 72.00
        MushroomGrowHours = 72.0,
        -- Off: the mod's fifteen mushrooms are found only below ground. On: they also turn up when foraging above ground, wherever and whenever the game's own wild mushrooms do. Takes effect when the world loads.
        SurfaceMushrooms = false,
        -- How fast an oxygen tank and a mask filter are used up, against the game's own rate. 1.0 leaves them exactly as the base game spends them; 0 makes them last for ever; 4 empties them four times as fast. Below ground a running tank also uses Oxygen tank drain below ground. Min: 0.00 Max: 4.00 Default: 1.00
        BreathingDrain = 1.0,
        -- How fast a switched-on oxygen tank empties while you are below ground, on top of the breathing gear drain rate. The base game empties a full tank in about five and a half minutes at normal speed, in fresh air or foul; 0.25 makes one last about 22 minutes down here, and 1.0 is the base game's rate. Tanks on the surface are left alone. Min: 0.00 Max: 4.00 Default: 0.25
        TankDrainBelowGround = 0.25,
        -- How likely a square caught in a blast is set alight, at the centre of it, falling off toward the edge. 0 stops a charge starting fires; anything above about 50 will burn out a furnished cellar. Min: 0.00 Max: 100.00 Default: 35.00
        BlastFire = 35.0,
        -- Off: the sewer map fills in as you walk the tunnels. On: every tunnel under every town is on the map from the start.
        SewerMapRevealAll = false,
        -- Off: caves and mines go on the map as you find them, or when you read a survey map. On: every cave and mine, every level, is on the map from the start.
        CaveMineMapRevealAll = false,
        -- On: a manhole cover is pried up with a crowbar. Off: it can be lifted by hand.
        ManholeCrowbar = true,
        -- Off: the Miner is not offered at character creation. A character who already has it keeps it.
        MinerProfession = true,
        -- Off: the two traits are not offered at character creation. A character who already has one keeps it.
        UndergroundTraits = true,
        -- A character saved with a trait from a removed mod will not load. Turn this on, load every character once and save: this mod's traits and the Miner profession come off each character as it loads. Then the mod can be removed from a single-player game. A multiplayer world that has ever run this mod must keep it: the game will not let players join a server it was removed from.
        PrepareToRemove = false,
        -- Servers only. Turn this on to add the mod to a server world that was started without it: back up the server, turn this on, delete map_basements.bin from the server's save folder, and restart. House basements stay as they were, and the sewers and caves appear wherever nobody has been yet. Players who joined before must delete their own copy of map_basements.bin for this server once; the game tells them where. Leave it off on a server that started with the mod. Single player works this out by itself.
        AddedToExistingWorld = true,
        -- Only matters when SMB Steps is on. The game's own ladders are then climbed SMB Steps' way, and this mod's manhole, catwalk and well ladders and wall ropes stay this mod's. Off: this mod climbs the game's ladders too, and both mods offer to climb them.
        SMBStepsLadders = true,
        -- The Strength level a character needs to throw a grappling hook up a wall. Climbing a rope already hung needs none; Strength and Fitness set how fast anyone climbs. Min: 0 Max: 10 Default: 5
        RopeClimbStrength = 5,
        -- Off: throw a grappling hook and climb, no falls. On: you also need a carabiner, and the game's own rope fall check runs, so a tired, heavily loaded or hurt climber can fall.
        RealisticClimbing = false,
        -- What drinking straight from the sewer channel does. Tainted: the game's own tainted water, a little poison, boil it clean. Deadly at once: light poison, food sickness and sickness the moment you drink. Deadly over hours: the same three, building over four hours. Water carried out in a bottle is tainted either way and boils clean. Default = Tainted (boil it)
        -- 1 = Tainted (boil it)
        -- 2 = Deadly, at once
        -- 3 = Deadly, over hours
        SewerWater = 1,
        -- Who can sink a shaft or dig stairs down from the surface. Admins only matters on servers; single player digs as normal. Digging stairs up out of a cave, a sewer or a mine is always allowed, so nobody is ever shut in below ground. Default = Anyone
        -- 1 = Anyone
        -- 2 = Admins only
        -- 3 = Nobody
        StreetMines = 1,
    },
    ButtstrokeOption = {
        -- Min: 0.00 Max: 200.00 Default: 5.00
        Damage = 5.0,
        -- Min: 0.00 Max: 100.00 Default: 0.01
        EnduranceLost = 0.005,
        -- Min: 0 Max: 100 Default: 1
        WeaponConditionLost = 1,
    },
    ButtstrokePlus = {
        -- Damage a rifle buttstroke deals to doors, barricades and player-built structures, scaled by the player's current endurance. 5 is a baseball bat. 0 leaves structures untouched; windows still break. Min: 0 Max: 40 Default: 5
        StructureDamage = 5,
        -- Share of the structure damage dealt by a pistol or revolver grip. Does not affect windows. Min: 0 Max: 100 Default: 50
        PistolFactor = 50,
        -- Chance that one buttstroke breaks a window. 0 turns window breaking off. Min: 0 Max: 100 Default: 100
        WindowBreakChance = 100,
        -- Share of the weapon's maximum condition lost on every buttstroke that hits a zombie, rolled between min and max. Fractions carry over to the next hit. Added on top of Buttstroke's own wear. Min: 0.00 Max: 100.00 Default: 0.10
        ZombieWearMin = 0.1,
        -- Share of the weapon's maximum condition lost on every buttstroke that hits a zombie, rolled between min and max. Fractions carry over to the next hit. Added on top of Buttstroke's own wear. Min: 0.00 Max: 100.00 Default: 0.50
        ZombieWearMax = 0.5,
        -- Share of the weapon's maximum condition lost on every buttstroke that hits a door, barricade or structure, rolled between min and max. Fractions carry over to the next hit. Windows cause no wear. Min: 0.00 Max: 100.00 Default: 0.30
        StructureWearMin = 0.3,
        -- Share of the weapon's maximum condition lost on every buttstroke that hits a door, barricade or structure, rolled between min and max. Fractions carry over to the next hit. Windows cause no wear. Min: 0.00 Max: 100.00 Default: 1.00
        StructureWearMax = 1.0,
        -- Multiplier to Buttstroke's endurance cost for a hit on a door, barricade or structure. Windows cost nothing extra. Min: 1.00 Max: 10.00 Default: 3.00
        StructureEnduranceFactor = 3.0,
        -- With a rifle, carbine or shotgun, a downed zombie is finished with a stock blow to the head instead of a kick.
        FloorStrike = true,
        -- Damage of one rifle buttstroke on a downed zombie, replacing the kick's damage entirely: shoes and leg pain no longer matter. Scaled by Strength, current endurance and arm pain. 0.6 equals a kick in boots at Strength 5; a normal zombie has about 2 health. Min: 0.00 Max: 5.00 Default: 0.60
        FloorStrikeDamage = 0.6,
        -- Chance that one rifle buttstroke kills a downed zombie outright. With skills on, each Strength level adds 2%. Min: 0 Max: 100 Default: 15
        FloorStrikeKillChance = 15,
        -- Swing: an overhead blow with the whole body. Vertical: the player leans down, drives the stock straight down and lifts it straight back up. Default = Vertical
        -- 1 = Swing
        -- 2 = Vertical
        FloorStrikeStyle = 2,
        -- Animation speed of the stock blow on a downed zombie. Higher is faster. Min: 0.30 Max: 3.00 Default: 0.95
        FloorStrikeSpeed = 0.95,
        -- An aimed buttstroke on a zombie from behind uses the two-handed stock blow to the back of the head instead of the swing.
        BehindStrike = true,
        -- Chance that an aimed buttstroke kills a zombie that has not noticed the player, hit from behind. With skills on, each Strength level above 5 adds 2%, each one below takes 2% away. 0 turns it off. Min: 0 Max: 100 Default: 5
        BehindKillChance = 5,
        -- Animation speed of the stock strike from behind. Higher is faster. Min: 0.30 Max: 3.00 Default: 0.95
        BehindSpeed = 0.95,
        -- Animation speed of the aimed rifle buttstroke. Higher is faster. Min: 0.30 Max: 3.00 Default: 1.36
        RifleSpeed = 1.36,
        -- Animation speed of the aimed pistol grip strike. Higher is faster. Min: 0.30 Max: 3.00 Default: 1.05
        PistolSpeed = 1.05,
        -- Strength raises damage to player-built structures and barricades (doors already use it), the stock's damage on a downed zombie and both kill chances; Maintenance lowers weapon wear; Fitness lowers the endurance cost.
        SkillScaling = true,
    },
    BetterPush = {
        -- Min: 0 Max: 10 Default: 5
        MinStrengthLevel = 5,
        -- Min: 0 Max: 10 Default: 10
        MaxStrengthLevel = 10,
        -- Min: 0 Max: 100 Default: 5
        MinChance = 5,
        -- Min: 0 Max: 100 Default: 30
        MaxChance = 30,
        -- Min: 1 Max: 20 Default: 1
        BetterPushMinZombies = 1,
        -- Min: 1 Max: 20 Default: 4
        BetterPushMaxZombies = 4,
        -- Min: 0.60 Max: 5.00 Default: 0.80
        BetterPushLineDistance = 0.8,
        -- Min: 0.60 Max: 5.00 Default: 0.80
        BetterPushLineWidth = 0.8,
    },
    LastingScars = {
        -- New scars start red and fade to pale over this many days. Min: 1 Max: 365 Default: 21
        HealDays = 21,
    },
    GarageWorks = {
        -- Weight of each tire or battery while it is on GarageWorks furniture. The game caps containers on the ground at 100; the maximum (2.6) still lets the 27th tire in, even the heaviest modded ones (30). Never more than the item's own weight. The brake shelf and the suspension rack always use 1. Min: 0.50 Max: 2.60 Default: 2.50
        ItemSlotWeight = 2.5,
        -- In-game hours to charge an empty car battery in a powered battery cabinet (all batteries charge at once). The vanilla charger takes 6 hours. Min: 1 Max: 168 Default: 12
        BatteryChargeHours = 12,
        -- Generator fuel used per in-game hour while the cabinet charges on generator power, multiplied by the world's generator fuel consumption. 0 = free (original behaviour). The vanilla battery charger uses 0.05 whenever it is on. Grid power and power relayed by other mods stay free. Min: 0.00 Max: 1.00 Default: 0.05
        ChargerFuelPerHour = 0.05,
    },
    UsefulPallets = {
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        BrassIngotConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        BrassIngotMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        ClayBrickConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        ClayBrickMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 44. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 44
        ClayTileConstructionCapacity = 44,
        -- Items per military pallet. Default: 64. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 64
        ClayTileMilitaryCapacity = 64,
        -- Items per construction pallet. Default: 12. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 12
        ClayShingleConstructionCapacity = 12,
        -- Items per military pallet. Default: 20. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 20
        ClayShingleMilitaryCapacity = 20,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        CopperIngotConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        CopperIngotMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 70. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 70
        CopperSheetConstructionCapacity = 70,
        -- Items per military pallet. Default: 98. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 98
        CopperSheetMilitaryCapacity = 98,
        -- Items per construction pallet. Default: 112. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 112
        FirewoodConstructionCapacity = 112,
        -- Items per military pallet. Default: 140. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 140
        FirewoodMilitaryCapacity = 140,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        GoldBarConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        GoldBarMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 512. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 512
        GoldSheetConstructionCapacity = 512,
        -- Items per military pallet. Default: 720. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 720
        GoldSheetMilitaryCapacity = 720,
        -- Items per construction pallet. Default: 126. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 126
        IronBarConstructionCapacity = 126,
        -- Items per military pallet. Default: 189. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 189
        IronBarMilitaryCapacity = 189,
        -- Items per construction pallet. Default: 240. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 240
        IronBarHalfConstructionCapacity = 240,
        -- Items per military pallet. Default: 360. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 360
        IronBarHalfMilitaryCapacity = 360,
        -- Items per construction pallet. Default: 1127. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 1127
        IronBarQuarterConstructionCapacity = 1127,
        -- Items per military pallet. Default: 1610. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 1610
        IronBarQuarterMilitaryCapacity = 1610,
        -- Items per construction pallet. Default: 168. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 168
        IronBlockConstructionCapacity = 168,
        -- Items per military pallet. Default: 280. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 280
        IronBlockMilitaryCapacity = 280,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        IronIngotConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        IronIngotMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 54. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 54
        MetalPipeConstructionCapacity = 54,
        -- Items per military pallet. Default: 90. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 90
        MetalPipeMilitaryCapacity = 90,
        -- Items per construction pallet. Default: 8. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 8
        LargeBranchConstructionCapacity = 8,
        -- Items per military pallet. Default: 16. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 16
        LargeBranchMilitaryCapacity = 16,
        -- Items per construction pallet. Default: 54. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 54
        LeadPipeConstructionCapacity = 54,
        -- Items per military pallet. Default: 90. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 90
        LeadPipeMilitaryCapacity = 90,
        -- Items per construction pallet. Default: 8. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 8
        LogConstructionCapacity = 8,
        -- Items per military pallet. Default: 16. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 16
        LogMilitaryCapacity = 16,
        -- Items per construction pallet. Default: 168. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 168
        LongStickConstructionCapacity = 168,
        -- Items per military pallet. Default: 231. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 231
        LongStickMilitaryCapacity = 231,
        -- Items per construction pallet. Default: 48. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 48
        PlankConstructionCapacity = 48,
        -- Items per military pallet. Default: 64. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 64
        PlankMilitaryCapacity = 64,
        -- Items per construction pallet. Default: 33. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 33
        PipeConstructionCapacity = 33,
        -- Items per military pallet. Default: 44. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 44
        PipeMilitaryCapacity = 44,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        SilverBarConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        SilverBarMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 512. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 512
        SilverSheetConstructionCapacity = 512,
        -- Items per military pallet. Default: 720. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 720
        SilverSheetMilitaryCapacity = 720,
        -- Items per construction pallet. Default: 690. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 690
        SmallCopperSheetConstructionCapacity = 690,
        -- Items per military pallet. Default: 980. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 980
        SmallCopperSheetMilitaryCapacity = 980,
        -- Items per construction pallet. Default: 256. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 256
        SmallGoldBarConstructionCapacity = 256,
        -- Items per military pallet. Default: 360. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 360
        SmallGoldBarMilitaryCapacity = 360,
        -- Items per construction pallet. Default: 256. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 256
        SmallSilverBarConstructionCapacity = 256,
        -- Items per military pallet. Default: 360. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 360
        SmallSilverBarMilitaryCapacity = 360,
        -- Items per construction pallet. Default: 512. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 512
        SmallSheetMetalConstructionCapacity = 512,
        -- Items per military pallet. Default: 720. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 720
        SmallSheetMetalMilitaryCapacity = 720,
        -- Items per construction pallet. Default: 126. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 126
        SteelBarConstructionCapacity = 126,
        -- Items per military pallet. Default: 189. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 189
        SteelBarMilitaryCapacity = 189,
        -- Items per construction pallet. Default: 240. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 240
        SteelBarHalfConstructionCapacity = 240,
        -- Items per military pallet. Default: 360. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 360
        SteelBarHalfMilitaryCapacity = 360,
        -- Items per construction pallet. Default: 1127. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 1127
        SteelBarQuarterConstructionCapacity = 1127,
        -- Items per military pallet. Default: 1610. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 1610
        SteelBarQuarterMilitaryCapacity = 1610,
        -- Items per construction pallet. Default: 168. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 168
        SteelBlockConstructionCapacity = 168,
        -- Items per military pallet. Default: 280. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 280
        SteelBlockMilitaryCapacity = 280,
        -- Items per construction pallet. Default: 32. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 32
        SteelIngotConstructionCapacity = 32,
        -- Items per military pallet. Default: 45. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 45
        SteelIngotMilitaryCapacity = 45,
        -- Items per construction pallet. Default: 114. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 114
        MetalBarConstructionCapacity = 114,
        -- Items per military pallet. Default: 152. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 152
        MetalBarMilitaryCapacity = 152,
        -- Items per construction pallet. Default: 228. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 228
        SteelRodHalfConstructionCapacity = 228,
        -- Items per military pallet. Default: 304. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 304
        SteelRodHalfMilitaryCapacity = 304,
        -- Items per construction pallet. Default: 770. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 770
        SteelRodQuarterConstructionCapacity = 770,
        -- Items per military pallet. Default: 1100. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 1100
        SteelRodQuarterMilitaryCapacity = 1100,
        -- Items per construction pallet. Default: 48. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 48
        SheetMetalConstructionCapacity = 48,
        -- Items per military pallet. Default: 69. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 69
        SheetMetalMilitaryCapacity = 69,
        -- Items per construction pallet. Default: 84. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 84
        StoneBlockConstructionCapacity = 84,
        -- Items per military pallet. Default: 126. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 126
        StoneBlockMilitaryCapacity = 126,
        -- Items per construction pallet. Default: 39. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 39
        TreeBranch2ConstructionCapacity = 39,
        -- Items per military pallet. Default: 65. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 65
        TreeBranch2MilitaryCapacity = 65,
        -- Items per construction pallet. Default: 95. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 95
        WoodenStick2ConstructionCapacity = 95,
        -- Items per military pallet. Default: 133. Existing contents are preserved when lowered. Min: 1 Max: 10000 Default: 133
        WoodenStick2MilitaryCapacity = 133,
    },
    LugliModpackFixes = {
        -- Attachments UI's weapon workbench keeps its own flat look beside CleanUI's windows. This draws the workbench, its part picker, presets and patch editor with CleanUI's title bar, background, border and buttons, at CleanUI's opacity, while CleanUI's clean inventory is on. Only active with both mods.
        AuiCleanUI = true,
        -- Better Push's chain rolls on stomps and grapples, picks zombies in any direction, ignores its Link Width option, drops zombies facing you the wrong way, rolls once on every nearby player's game, and never happens in multiplayer (its server code calls a function the game does not have). With this on, only your own shove rolls, the chain runs ahead of the push within Link Distance and Link Width, each zombie falls from the side it was pushed, 0.35 s apart, and in multiplayer the server checks the chain and every player sees it fall. Better Push's own sandbox settings still apply. Only active with Better Push.
        BetterPush = true,
        -- With Guns of Marz active, Better Item Info resets the item tooltip when a world starts, which hides the rows other mods add, such as backpack upgrades, seed seasons and silencer durability. This keeps them. Only active with Better Item Info and Guns of Marz.
        BiiTooltip = true,
        -- Better Pause lets the hotbar keys work while the game is paused, but SwapIt puts vanilla's pause check back. This lets them work while paused again. Only active with Better Pause and SwapIt.
        BpHotbar = true,
        -- Neat Rocco's generator window calls every generator "Gas-powered Generator" and shows the Badlands battery bank as a fuel tank. This keeps the Badlands names in it, and shows the bank's stored charge, batteries, charging and safety the way Badlands Power describes them. Only active with both mods.
        BpNeat = true,
        -- Buttstroke's code runs on every player's game near a gun-stock hit, so in multiplayer the gun's condition is rolled on each game unsynced, whether the hit lands depends on how each game sees your aim, and every nearby game fires a second fake gun hit, which can set off Ultimate Marksman's special arrows from a crossbow stock or cancel the hit through a barricade. With this on, only your own game decides the stroke and tells the server, which checks it, wears your gun once, synced, and passes the damage to the game that runs the zombie. Nothing runs from a vehicle seat. Buttstroke's own sandbox settings still apply. Only active with Buttstroke.
        ButtstrokeSides = true,
        -- The vanilla tutorial makes a container button blink, but CleanUI's inventory window has no way to do that and the tutorial raises an error. This adds it to CleanUI's window. Only active with CleanUI.
        CleanUIBlink = true,
        -- A bag can hold at most 50, however many upgrades it has. Past that limit the mod always offers Fix Upgrades for the bag, and with Fix Always it retries every in-game minute, filling the log with capacity warnings. The bag now counts as fixed at the most the game allows. Only active with Dynamic Backpack Upgrades.
        DbuCeiling = true,
        -- The game does not save a bag's capacity, so after a server restart or a rejoin the server treats every upgraded bag as a plain one and refuses items past its old capacity, while the bag still shows the upgraded number. This puts the upgraded capacity back on the server every in-game minute. Only active with Dynamic Backpack Upgrades.
        DbuRestore = true,
        -- Daily Report Journal is drawn in the game's plain style, the one window in the pack that does not look like the NeatUI ones. With this on its window is drawn as Neat Rocco draws the game's own windows: a NeatUI header with collapse and close buttons, the NeatUI body, resize handle and scroll thumb, accent-lined tabs, pill buttons, Neat list rows with a divider, and Neat Rocco's editors and combo boxes. The journal's own layout, texts and charts are unchanged. Only active with Daily Report Journal, Neat Rocco's UI and the NeatUI Framework.
        DsagNeat = true,
        -- Daily Report Journal opens its window on every new character, on a first day with nothing to report. With this on the journal starts closed for a character who has not opened or closed it yet, and stays as the player leaves it after that. Its key still opens it, and its auto-show after sleep and on death are unchanged. Only active with Daily Report Journal.
        DsagQuiet = true,
        -- Explosives turns a full grenade bandolier into an empty one plus its grenades only in client code, and on a dedicated server containers and zombies are filled by the server, so in multiplayer the bandolier says full and holds nothing. This does the same swap on the server. Only active with Explosives.
        ExBandolier = true,
        -- On 42.22 the Fancy Handwork B42.19 build throws an error on every key press and its swap-hands keys do nothing. This replaces its key handler with a working one. Only active with that build of Fancy Handwork.
        FhKeys = true,
        -- With Gyde's Trait Magazines and its Extended add-on both active, reading the Handy magazine gives the trait but not the four skill levels Extended adds. This lets Extended handle that magazine, as it intends.
        GydeHandy = true,
        -- SwapIt replaces the hotbar's equip step, which turns off Fancy Handwork's modifier + hotbar key (take into the off hand) and H_E_C_U's hotbar key on helmets and masks (put on or take off). This brings both back on top of SwapIt. Only active with SwapIt and at least one of the two.
        HotbarEquip = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, Dynamic Backpack Upgrades' lines (free upgrade slots, the capacity and weight reduction upgrades add, what an upgrade item adds) are gone, and looking at a bag no longer restores its upgraded stats. This shows the lines in Item Details Panel and restores the stats as before. Only active with both mods.
        IdpBags = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, a loaded gun with nothing chambered no longer warns that it needs racking, and spent rounds in a gun are not counted. This shows both in Item Details Panel. Only active with Item Details Panel.
        IdpChamber = true,
        -- Item Details Panel shows its panel beside the vanilla item tooltip. With this on, its Hide vanilla tooltip option starts on, so the panel takes the tooltip's place. A player who already set that option keeps their choice. Only active with Item Details Panel.
        IdpHide = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, the red Information block Guns of Marz adds to a gun's tooltip (ammo, rail slots, muzzle device, bayonet, and Guns of Tien's fitted parts) is gone. This shows it in Item Details Panel. Only active with both mods.
        IdpMarz = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, the coloured lines a Smart Radial Menu slice adds to its item tooltip are gone. This shows them in Item Details Panel. Only active with both mods.
        IdpRadial = true,
        -- Item Details Panel shows a book's campfire Burn time, the only time on its panel, and nothing about how long it takes to read. With this on, books and magazines show their Reading time instead (worked out the way the Read action does, with your skills, traits, glasses and sitting, and mods that change it), and a partly read one says how much is left. Other fuel keeps its Burn time. Only active with Item Details Panel.
        IdpRead = true,
        -- Gunworks guns (Guns of Marz and its add-ons) fire at their own rate, which no tooltip shows. This adds the current rate of fire, in rounds per minute, to Item Details Panel. Only active with both mods.
        IdpRpm = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, Seed Season Indicator's This month row (best, in season, risky or out of season) and its bad months are gone; Item Details Panel already shows the other season rows. This shows them in Item Details Panel. Only active with both mods.
        IdpSeeds = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, Improvised Silencers' noise reduction, suppressor condition bar and suppressor description are gone, for the suppressor and for a gun with one fitted. This shows them in Item Details Panel. Only active with both mods.
        IdpSilencer = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, an item's description (and, if the game's Show item mod info option is on, the mod it comes from) shows nowhere. This shows both in Item Details Panel. Only active with Item Details Panel.
        IdpText = true,
        -- With Item Details Panel's Hide vanilla tooltip option on, some vanilla tooltip rows show nowhere: a clock's time and alarm, raw meat and tainted food warnings, what a magazine or book teaches and whether you read it, a fishing rod's line, hook and bait, an SCBA's tank, and crafting notes. This shows them in Item Details Panel. Only active with Item Details Panel.
        IdpVanilla = true,
        -- Some vehicle loot tables name items by an old or misspelled name (leather gloves, a formal shirt, meat sticks, petrol cans, assault rifles, whiskey, cigarettes, the Oshkosh hoodies, a W460 tire), so those items never spawn, and vanilla's Genuine Beer step van points at a loot table that does not exist, so it spawns empty. The names are corrected and the van gets its own loot. A name is changed only while the old one is unknown and the new one exists.
        LootNames = true,
        -- Nellis remembers where you entered an aircraft or vehicle interior only in your own game, so in multiplayer a relog or a server restart inside one leaves Exit with nowhere to go and no way out. The server keeps that spot too and gives it back; with none known, Exit takes you to Nellis' spawn point. Only active with Nellis Air Force Base.
        NellisExit = true,
        -- Nellis keeps every generator inside its aircraft and vehicle interiors fueled and running from every player's game, so in multiplayer each client keeps sending them to the server, and any generator carried in comes out full. The server does it instead, only for the generator each interior came with, and only when something changed. Only active with Nellis Air Force Base.
        NellisPower = true,
        -- In multiplayer, Nick's Generator Manager lets any player, from anywhere, make any generator pay for any appliance, also a generator inside someone else's safehouse. With this on, the server accepts a change only from a player inside that generator's power range, and not for a generator or appliance in a safehouse the player is not allowed in. Turn it off to let everyone manage every generator.
        NgmClaims = true,
        -- Nick's Generator Manager prints its appliance list as ".0008 L/h" under lines that read "0.0028 L/h", and a Badlands Power battery bank lists every appliance in range instead of what it pays for. This prints Nick's list the way the game prints its own numbers, in every generator's Info text and tooltip. Only active with Nick's Generator Manager.
        NgmInfo = true,
        -- Nick's Manage Power window is a vanilla window next to Neat Rocco's generator window, and it rescans every square around the generator twice a second while it is open. This opens it as a Neat Rocco window with the same rows, checkboxes and buttons, and rescans every 5 seconds instead. Only active with both mods.
        NgmManage = true,
        -- Neat Rocco's generator window lists every appliance in range, also the ones another generator pays for, so the list does not match its Total. This makes it list what Nick's Generator Manager bills to that generator, as Nick's own window does. Only active with both mods.
        NgmNeat = true,
        -- Nick's Generator Manager scans every square around each running generator once a minute, all in one tick, on the server and on each player's game: about 8 ms per generator. This spreads that scan over a few ticks, so bases with generators no longer cause a stall every few seconds. Billing is unchanged.
        NgmSlice = true,
        -- Better Item Transfer renames Place Item to Place, so Picking Meister's Grab and Unpack Contents entry moves to the bottom of the menu or is not offered. This puts it back beside Drop and Place. Only active with both mods.
        P4Place = true,
        -- With an ALICE belt or chest rig worn (or an ammo case equipped), reloading a shotgun or revolver without an ammo strap, or filling or emptying a magazine while holding anything that is not a weapon, throws an error and skips the reload speed. They work as vanilla means them to. Works beside Reload Those Weapons Again. Off while Reload Strap Fix is active.
        ReloadStrap = true,
        -- The LAV-300's seats and the Step Van SWAT's crew seats can never be opened, yet SpecLoot rolls loot into them and moving items between the LAV-300's seats pushes them into the next one, and a seat holding items can never be sat in. The '63 Beetle Buggy's inner trunk cannot be opened either, yet gets loot. Nothing goes into any of them any more, and what is already there is moved to the vehicle's trunk when it loads. Only active with the LAV-300, the '85 Chevy Step Van or the '63 Beetle.
        SealedSeats = true,
        -- KI5's seat UI replaces the seat diagram's drawing and drops Clear Driver View Fix's guard, so the diagram can flash when you start driving. This keeps it hidden while you drive with the engine on. Only active with both mods.
        SeatView = true,
        -- Super Gore settles a hit a moment later, and a zombie it kills that way (a severed head, a burst chest) is not added to your zombie kill count. This adds it, in single player and multiplayer. Only active with Super Gore.
        SgKills = true,
        -- Super Gore and the Special Zombies Tank both hold back a hit's damage, and together a Tank dies to almost any weapon hit, or gains health when a limb is cut. This leaves Tanks to their own mod, without Super Gore's gore. Other zombies are unchanged. Only active with both mods.
        SgTank = true,
        -- Cancelling a hotbar attach halfway (for example by running) can leave the weapon model hanging on the body without it being on the hotbar. This takes the model off again, as vanilla does. Only active with Weapon Sling.
        SlingStop = true,
        -- For finding the mod behind network lag on a dedicated server. Does nothing until the server's admin creates the file Lua/serverprof-on.txt in the server's cache folder; then, once a minute, it writes how many messages each mod sent to players, to how many players, and roughly how many bytes, to Lua/serverprof-sends.txt. Delete the file to stop.
        SrvProf = true,
        -- More Damaged Objects and Raven Creek replace whole vanilla tilesets with older copies, so some street lights stop lighting, hedges cannot be picked up, ladders, fences and signs lose properties, and town signs lose their two-tile pickup. This puts every lost vanilla property back when the tiles load, and keeps what those mods add.
        TileProps = true,
        -- In multiplayer, Undead Survivor's outfit zombies get extra random loot on every client, which shows in the corpse but cannot be taken until the corpse is moved. This leaves the loot to the server, so a corpse shows what can really be looted. Only active with Undead Survivor.
        UsDrops = true,
        -- Undead Survivor's three gas masks are deleted once their filter is removed, and its Stalker knife cannot be sharpened. This makes the masks stay like vanilla gas masks and lets the sharpening recipes take the knife. Only active with Undead Survivor.
        UsItems = true,
        -- damnlib's seat repairs name seats that do not exist, so the seats of its military vehicles (M35A2, M998, M911 and others) can never be repaired with duct tape or needle and thread. This makes both repairs accept the real seats, with damnlib's own tools and skills. Only active with damnlib.
        UsmilSeats = true,
        -- SpecLoot's rewritten loot files leave six burnt wrecks, seven Ford F350/F450 work trucks, the '49 Power Wagon PA and the '63 Type 2 Van Apocalypse with empty containers. This gives the wrecks their live vehicle's loot and the two KI5 variants the loot their own mods give them, and the work trucks vanilla work, mechanic, construction or ambulance loot. Only active with SpecLoot.
        VehicleLoot = true,
        -- Vehicle Military Zones still ships an old zone script that calls library functions which no longer exist, so it throws an error every time a world loads. Its zone changes already come from the mod's newer script, so this stops only the old one. Only active with Vehicle Military Zones.
        VmzLegacy = true,
        -- Zero to Chad lowers your maximum panic only in your own game, but in multiplayer the server works out panic itself, so the hits it settles still take the full panic penalty. The server holds panic to the same cap. Only active with Zero to Chad.
        ZtcPanic = true,
        -- In multiplayer the game sends the server your login-time copy of Zero to Chad's kill record every time you change clothes, so kills made since stop counting toward its milestones, and a modified client can send any record or kill total it likes. The server keeps its own record and checks reported kills against its own count. Only active with Zero to Chad.
        ZtcRecord = true,
    },
}
