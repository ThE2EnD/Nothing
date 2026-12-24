Config = {}
Config.Locale = 'en' -- Language

Config.ServiceExtensionOnEscape = 8 -- Escape Extension
Config.DistanceExtension = 36.0 -- Escape Distance

-- Service Location
Config.ServiceLocation = {x = 1731.39, y = 2530.18, z = 45.56}
-- Release Location
Config.ReleaseLocation = {x = -255.97, y = -973.38, z = 31.22}

-- Each completed marker becomes available again after this delay (per player).
Config.MarkerCooldownSeconds = 30
-- Draw all available service markers within this distance.
Config.MarkerDrawDistance = 100.0

-- Service Locations
Config.ServiceLocations = {
	{ type = "cleaning", coords = vector3(1758.7718505859,2531.3657226562,45.564979553223) },
	{ type = "cleaning", coords = vector3(1733.4659423828,2547.7502441406,45.564907073975) },
	{ type = "cleaning", coords = vector3(1711.5367431641,2537.9167480469,45.564903259277) },
	{ type = "cleaning", coords = vector3(1714.416015625,2515.1762695312,45.564907073975) },
	{ type = "cleaning", coords = vector3(1738.9294433594,2509.693359375,45.564971923828) },
	{ type = "cleaning", coords = vector3(1749.7523193359,2516.4567871094,45.564971923828) },
	{ type = "gardening", coords = vector3(1744.1722412109,2530.884765625,45.565032958984) },
	{ type = "gardening", coords = vector3(1733.3854980469,2540.6928710938,45.564903259277) },
	{ type = "gardening", coords = vector3(1742.4353027344,2541.1435546875,45.564975738525) },
	{ type = "gardening", coords = vector3(1739.6361083984,2563.2924804688,45.565029144287) },
	{ type = "gardening", coords = vector3(1699.5581054688,2518.2888183594,45.56489944458) },
	{ type = "gardening", coords = vector3(1703.0610351562,2549.5341796875,45.56489944458) },
	{ type = "cleaning", coords = vector3(1725.70,2521.80,45.56) },
	{ type = "gardening", coords = vector3(1750.50,2543.00,45.56) }
}

-- Uniforms
Config.Uniforms = {
	prison_wear = {
		male = {
			['tshirt_1'] = 15,  ['tshirt_2'] = 0,
			['torso_1']  = 146, ['torso_2']  = 0,
			['decals_1'] = 0,   ['decals_2'] = 0,
			['arms']     = 74, 	['pants_1']  = 3,
			['pants_2']  = 7,   ['shoes_1']  = 5,
			['shoes_2']  = 0,  ['chain_1']  = 0,
			['chain_2']  = 0
		},
		female = {
			['tshirt_1'] = 15,  ['tshirt_2'] = 3,
			['torso_1']  = 0,  	['torso_2']  = 0,
			['decals_1'] = 0,   ['decals_2'] = 0,
			['arms']     = 85,  ['pants_1']  = 3,
			['pants_2']  = 15,  ['shoes_1']  = 16,
			['shoes_2']  = 0, 	['chain_1']  = 0,
			['chain_2']  = 0
		}
	}
}