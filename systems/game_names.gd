class_name GameNames
## Every name in HerdSong lives here. A hard-coded name is a bug.
##
## The names rule (pinned): every species, biome, predator, and rider
## name lives in this one file. Nothing else in the repo spells a name
## out; everything else reads it from here. A name changes in one
## place, and one place only.

# Creature families — five, expand or shrink later (Adam, 2026-12-04).
# The dino-hybrid look is the endorsed starting style for all of them.
const FAMILY_LONGNECKS := "Longnecks"
const FAMILY_FLOATERS := "Floaters"
const FAMILY_DELVERS := "Delvers"
const FAMILY_LANTERNS := "Lanterns"
const FAMILY_SINGERS := "Singers"

const FAMILIES: Array[String] = [
	FAMILY_LONGNECKS,
	FAMILY_FLOATERS,
	FAMILY_DELVERS,
	FAMILY_LANTERNS,
	FAMILY_SINGERS,
]

# The rare four — one wonder per region (pinned).
const RARE_FLOATER := "floater"
const RARE_LULLER := "Luller"
const RARE_BURROWER := "burrower"
const RARE_LANTERN_BEARER := "lantern-bearer"

const RARE_CREATURES: Array[String] = [
	RARE_FLOATER,
	RARE_LULLER,
	RARE_BURROWER,
	RARE_LANTERN_BEARER,
]

# First companion — Pupback-scale start, dog-sized or smaller (pinned).
const FIRST_COMPANION := "Pupback"

# The predator stand-in — placeholder name, flagged as such. Real
# carnivores get real names in their own phase; carnivores are
# deferred out of level 1 (pinned), and this one only proves the
# borrowed-power moment in the greybox.
const PREDATOR_STANDIN := "Snapjaw"

# Biomes — the first is the greybox savanna (step 2).
const BIOME_SAVANNA := "Savanna"

# Rider roles — OK for now, revisit later (Adam, 2026-12-04).
const RIDER_HERDER := "Herder"
const RIDER_WANDERER := "Wanderer"
const RIDER_SEEDKEEPER := "Seedkeeper"

const RIDER_ROLES: Array[String] = [
	RIDER_HERDER,
	RIDER_WANDERER,
	RIDER_SEEDKEEPER,
]
