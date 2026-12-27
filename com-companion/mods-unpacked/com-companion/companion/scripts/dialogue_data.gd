extends RefCounted

const TRIGGER := {
	&"stage_waterpark": {
		&"first_look": {
			"pos": Vector3(2.388, 0.874, -7.688),
			"radius": 4.0,
			"delay": 0.5,
			"sets": [&"saw_waterpark_spot"],
			"dialog": [
				"...",
				"[wave amp=20 freq=5]i want to swim..[/wave]",
				{"event": &"set_flag", "args": [&"waterpark_felt_it"]},
			],
		},
	},
	
	&"stage_realistic_outside": {
		&"weird_event": {
			"pos": Vector3(16.0, 0, 0),
			"radius": 4.0,
			"delay": 0.5,
			"sets": [&"saw_weird_event"],
			"dialog": [
				{"event": &"lock_prompt", "args": [true]},
				"...",
				".......",
				"[shake rate=12 level=10]you don't belong to this place.[/shake]",
				{"event": &"run_weird_event", "args": []},
			],
		},
	},
	
	&"bedroom_after": {
		&"sorrow": {
			"pos": Vector3(-1.5, -0.8, 2.8),
			"radius": 4.0,
			"delay": 0.25,
			"sets": [&"saw_bedroomscene"],
			"requires": [&"saw_danger"],
			"dialog": [
				"sorry...",
				 {"event": &"travel", "args": [&"stage_bedroom", 1.0]}
			],
		},
	},
}

const ARRIVAL := {
	&"stage_snowy_street": {
		&"from_trip": {
			"requires": [&"trip_accepted:stage_snowy_street"],
			"delay": 1.0,
			"dialog": [
				"we're here...",
				"{place}...",
				"it is so cold but does this remind you of something..?"
			],
		},
	},
	
	&"bedroom_after": {
		&"from_trip": {
			"requires": [&"trip_accepted:bedroom_after"],
			"sets": [&"saw_bedroom_scene"],
			"delay": 0.1,
			"dialog": [
				{"event": &"lock_prompt", "args": [true]},
				"This place feels nostalgic to me...",
				"nia.. although you can not remember me, i want you to remember...",
				{"event": &"command", "args": [&"stand:1.0", &"stare:1.0", &"float:1.5"]},
				"[pulse freq=1.0 color=#ffffff40 ease=-2.0]who you are[/pulse]",
				"[pulse freq=1.0 color=#ffffff40 ease=-2.0]sorryy..[/pulse]",
				{"event": &"set_flag", "args": ["saw_danger"]},
				{"event": &"damage_her", "args": []},
				{"event": &"travel", "args": [&"stage_title_fog", 1.0]}
			],
		},
	},
	
	&"stage_here": {
		&"from_trip": {
			"requires": [&"trip_accepted:stage_here"],
			"delay": 1.0,
			"dialog": [
				"welcome to my comfort zone.",
			],
		},
	},
}

const SPECIAL := {
	&"stage_waterpark": {
		&"memories": {
			"pos": Vector3(2.388, 0.874, -7.688),
			"radius": 5.0,
			
			"conversations": [
				["...", "i remember this place."],
				["[wave amp=20 freq=5]do you hear it?[/wave]"],
				["do you want to hear a secret?",
					 {"choices": [
						{"label": "Yes", "then": ["...i like the sound of the water."]},
						{"label": "Not now", "then": ["...okay."]},
						{"label": "Ask about the water", "requires": [&"saw_waterpark_spot"], "then": ["it's deeper than it looks."]},
					 ]}],
			],
		},
	},
	
	&"hidden_park": {
		&"meet": {
			"pos": Vector3(-6.0, 2.1, 11.3),
			"radius": 5.0,
			"blocked_by": [&"trip_accepted:stage_here"],
			"steps": [
				{
					"id": &"offer",
					"repeat": true,
					"dialog": [
						"this place feels so comfy.",
						"can you see the cherry trees..?", 
						"they look so very pinky!",
						"hey nia..",
						"lets visit my special place..",
						"[wave amp=20 freq=5] you will love it! just howl!![/wave]",
						{
							"offer": &"howl",
							"accept": {"event": &"travel", "args": [&"stage_here", 1.0]},
						},
					],
				},
			],
		},
	},
	
	&"stage_snowy_street_after": {
		&"meet": {
			"pos": Vector3(79.036, -0.504, 55.975),
			"radius": 5.0,
			"blocked_by": [&"trip_accepted:bedroom_after"],
			"steps": [
				{
					"id": &"intro",
					"sets": [&"familiar_place"],
					"dialog": [
						"This is such a familiar place.",
						"I can barely remember myself...",
						"But rest assured, i was once there.",
					],
				},
				{
					"id": &"offer",
					"repeat": true,
					"dialog": [
						"nia..",
						"I want you to remember who you are and for that..",
						"[wave amp=20 freq=5] I want you to come with me [/wave]",
							 {"choices": [
								{"label": "Yes", "then": ["you will love this place.", {"event": &"travel", "args": [&"bedroom_after", 1.0]}]},
								{"label": "Not now", "then": ["...okay."]},
							 ]},
					],
				},
			],
		},
		&"memories": {
			"pos": Vector3(-0.945, 0.2, 25.065),
			"radius": 5.0,
			"blocked_by": [&"trip_accepted:stage_snowy_street"],
			"steps": [
				{
					"id": &"intro",
					"sets": [&"snowy_memories_seen"],
					"dialog": [
						"Heyyy"
					],
				},
				{
					"id": &"offer",
					"repeat": true,
					"dialog": [
						"...",
						"whatever happened to this place..",
						"remains in my memory.",
						"there is a place i want to visit",
						"[wave amp=20 freq=5]Howl[/wave] if you want to come with me.",
						{
							"offer": &"howl",
							"accept": {"event": &"travel", "args": [&"stage_snowy_street", 1.0]},
						},
					],
				},
			],
		},
	},
}

const AMBIENT_GENERIC := [
	["..."],
	["hm."],
	["[wave amp=20 freq=5]la la la[/wave]"],
	["i wonder what's over there."],
	["this feels so comfy."],
	["i'm curious.."],
	["there is something i want to see."]
]

const WEIRD_AMBIENT_STAGE := {
	&"stage_realistic_outside": [
		["[shake rate=5 level=10]look what you have done.[/shake]"],
		["there is no escape."],
	],
}

const AMBIENT_STAGE := {
	&"stage_realistic_outside": [
		["the grass is quiet today."],
		["the clouds are moving too fast."],
	],
	&"stage_waterpark": [
		["i can hear the water breathing."],
		["don't look at the water for too long."],
	],
	&"stage_snowy_street_after": [
		["lonely.."],
		["the sound of the wind is so loud.."],
	],
	&"stage_chess": [
		["Do you want to play a chess match with me?"],
		["You are a queen in this chess table."],
	]
}
const STAGE_LINES := {
	&"stage_realistic_outside": [
		["the wind is loud here."],
		["i don't like the sky today."],
	],
	&"stage_waterpark": [
		["the water looks wrong.", "...or maybe it looks right."],
		["hey nia..", "take a shower."],
		["can we stay here a bit more?"],
		["i want to swim."]
	],
}

const LINES := {
	&"interact": [
		["awoo?"],
		["...", "hi."],
		["[wave amp=20 freq=5]hello hello hello[/wave]"],
		["you came back."],
		["[shake rate=20 level=5]did you hear that?[/shake]", "no? ...never mind."],
		["[tornado radius=10.0 freq=1.0 connected=1]i was just standing here yapi.[/tornado].", "standing is nice."],
		["the floor is cold today."],
		["are you following me,", "or am i following you?"],
		["i'm scared."],
		["can you howl for me awooh"],
		["lets spend our days together in some area alone!"],
		["i feel lonely."],
		["i'm so lonely"],
		["[shake rate=20 level=5]i want to hug you[/shake]."],
		["you smell..", "fish."]
	],
	
	&"familiar": [
		["you keep talking to me."],
		["we should stay like this."],
		["you always look at me like that."],
		["is there something wrong?"],
		["i will stare at you."]
	],
}
