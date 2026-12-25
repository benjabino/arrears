class_name Words
const ORDER := ["moon", "sea", "doors", "red", "names", "face", "night"]
const ITEM := {
	moon = {n = "THE MOON", w = "Parked above First & Last National. Eleven payments behind.", c = "Climb the filing drawers on the front of the bank, or find a way into the lobby and take the pneumatic tube. The chain on the roof does the rest.", d = "Things are lighter now. So are you.", at = Vector3(0, 60, -86)},
	sea = {n = "THE SEA", w = "Held at the harbour by a single plug. Members only.", c = "The plug is on top of the lighthouse. There's a bridge, but also a wire from the car park roof, a wire from the windmill, and a perfectly good sea to swim in.", d = "The harbour has emptied. There was a street under it.", at = Vector3(0, 20, 90)},
	doors = {n = "EVERY DOOR", w = "Property of the Ministry of Thresholds, third floor.", c = "Knock at the front with a code. Or take the drains under the harbour, the rope up the north wall, or the soft spot in the roof.", d = "No door in the city will ever close again.", at = Vector3(93, 18, 0)},
	red = {n = "THE COLOUR RED", w = "Kept warm in a greenhouse on top of Rooms On Rooms.", c = "Climb the houses, one roof at a time. Red awnings will throw you. There's also a window-washer's lift round the back.", d = "Red tape holds nothing back now. Red bridges hold nothing up.", at = Vector3(86, 52, -86)},
	names = {n = "EVERYBODY'S NAME", w = "Filed at the Census, on the last shelf.", c = "One long ramp, four guards. The tram passes a window halfway up. There's a rope round the back, and the roof has no middle.", d = "Nobody can say who you are. The guards have stopped trying.", at = Vector3(-86, 35, 0)},
	face = {n = "THE MAYOR'S FACE", w = "In use. He won't notice at first.", c = "It's inside his head. Go in by the tongue, or by the ear, where they're restoring his hearing. The top of his skull is badly cracked.", d = "The posters have gone blind. So has he.", at = Vector3(-86, 38, -86)},
	night = {n = "THE NIGHT", w = "In cold storage at the Odeon. The Odeon is on the drowned street.", c = "You can't reach it while there's a sea on top of it.", d = "It is noon. It will stay noon. The night shift has gone home and the flowers have opened.", at = Vector3(41, -20, 93)}}
const UP := [
	["glide", "BROAD PALM", "Glide more than twice as long.", 30], ["jump", "SPRUNG KNUCKLES", "Every jump goes higher.", 45],
	["velvet", "VELVET LINING", "Guards notice you half as fast.", 60], ["lead", "LEAD THUMB", "Slams hit everything nearby, much wider.", 80]]
const WHO := {tray = "IN-TRAY", pensioner = "MRS. OBOL", doorman = "HODGE, DOORMAN", widow = "THE WIDOW FARTHING", kid = "PENNY", clerk = "CLERK, THIRD CLASS", census = "ENUMERATOR", tour = "TOUR GUIDE", banker = "MR. TILL", tenant = "TOP-FLOOR LODGER", gardener = "GARDENER", angler = "ANGLER", drowned = "A DROWNED MAN", fitter = "GLOVE FITTER", driver = "TRAM INSPECTOR", farmer = "INTEREST FARMER", scare = "SCARECROW (SALARIED)"}
static func who(id: String, g: Callable) -> String: return "- - -" if g.call("names") else WHO[id]
static func say(id: String, g: Callable, n: int, visits: int) -> Array: # n = how many things are gone
	match id:
		"tray":
			if n >= 7: return ["That's all seven. The city of Mortmain is now fully repossessed.", "There's one line left on the docket. It just says THE CITY.", "Two stamps are on the plaza. FORECLOSE closes the account. FORGIVE gives everything back.", "I'm a tray. I can't tell you which."]
			if visits == 0: return ["Good evening, Bailiff. You're the glove they sent.", "Mortmain is in arrears. Seven items, all beyond recovery. So: recover them.", "Whatever you take is gone for everybody. The city will have to manage. You will have to manage in it.", "Do them in any order. Tap DOCKET for the list, and pin one if you want an arrow.", "Jump three times running for height. Hold FIST and jump for distance. Press FIST in the air to slam.", "Press jump again in the air and hold it: you're a hand. Open up, and glide."]
			return ["%d down, %d to go. The city says it feels a draught." % [n, 7 - n], "If a guard stamps you, you lose ten coins and your dignity. Snap your fingers to send them somewhere else.", "A slam brings them running, so slam where you aren't going. Striped rope can be climbed. Wires can be ridden. Cracked things want slamming."]
		"pensioner":
			if g.call("moon"): return ["My knees have never felt better. The tide's in pieces, but my knees!"]
			if g.call("face"): return ["I voted for him, you know. I couldn't pick him out now."]
			return ["The bank's front door? 1929. It was a good year until it wasn't.", "They let me keep a chair on a roof. I can see it from here. I visit."]
		"doorman":
			if g.call("doors"): return ["Thirty-one years I opened that door.", "Now I just stand near where it was. The pay's the same."]
			return ["I used to do the door at the Ministry. The code was 4172. They'll never change it, there's a form.", "They keep the original up on the third floor. The door all the others are copied from."]
		"widow":
			if g.call("red"): return ["My late husband's favourite tie is grey now. It suits him."]
			return ["Everything red in this town is load-bearing, dear. The bridges. The tape. The Mayor's tongue.", "I wouldn't take it first. Then again, I wouldn't take it last."]
		"kid":
			if g.call("night"): return ["Bedtime got repossessed. BEST. BAILIFF. EVER."]
			if g.call("moon"): return ["Watch how high I can jump. Did you see? Watch again."]
			return ["If you jump off a wall you can jump off the NEXT wall. Everyone knows that.", "Slam, then jump right away. It goes super high. I'm not allowed."]
		"clerk":
			if g.call("doors"): return ["Oh good. A colleague. Are you here about the wind?"]
			return ["How did you get in? No, don't tell me, there's a form.", "The third floor has a skylight. It's cracked. We reported it to the Ministry of Skylights, who are us.", "The west balcony is sealed with red tape. Nothing gets through red tape."]
		"census":
			if g.call("names"): return ["I had a whole speech. It began with your name."]
			return ["Every name in Mortmain is on these shelves. Yours is under G, for Glove.", "The ramp goes all the way up. So do the guards. The gap in the middle goes all the way down."]
		"tour":
			if g.call("face"): return ["And on your left, a large smooth head. Any questions? No? Me too."]
			return ["Welcome to the Mayor! Please keep to the tongue.", "He was built at one-to-one scale with his opinion of himself.", "The scaffolding is for his ears. He hasn't heard a complaint since it went up."]
		"banker":
			if g.call("moon"): return ["The moon was collateral. For what? For the moon. It was a very elegant product."]
			return ["You can't come in without the code. You can't have the code without an account.", "Certainly don't climb the drawers. They open and close all day. We've lost track of what's in them.", "And the coal hole on the east side is sealed. With tape. It's official tape."]
		"tenant":
			if g.call("red"): return ["Something went out of the stew."]
			return ["We're twelve houses on one plot. Nice neighbours. Heavy, but nice.", "If you land on an awning it'll throw you. Red ones do that. It's in the lease."]
		"gardener":
			if g.call("red"): return ["They're just tomatoes now. Grey ones. I suppose they were always just tomatoes."]
			return ["This is the last of the red. All the other red is grown from cuttings.", "You're not going to eat it, are you? Oh. It's worse than that."]
		"angler":
			if g.call("sea"): return ["I've caught a street.", "The stairs are at the west end. Mind the fish, they're taking it badly."]
			return ["The sea's for members. You could swim across, I'd have to look the other way. I'll look the other way.", "There's a drain in the quay wall. Goes under the whole town. Comes up inside the Ministry, my cousin says."]
		"drowned": return ["Ah. It's stopped raining.", "We were in arrears first, you know. They didn't send a glove. They sent the sea.", "Whatever you're after is showing at the Odeon. There's a soft patch in the roof, over the good seats."]
		"driver":
			if g.call("night"): return ["The last tram was at midnight. So there isn't one. So they all still run."]
			return ["The tram doesn't stop. Stopping was cut in the spring.", "Climb a platform, wait, and step on like you mean it. It passes the Ministry balcony and a hole in the Census."]
		"farmer":
			if g.call("night"): return ["Sun's out for good. Look at my flowers! You could walk on them. People do."]
			return ["Interest. You plant a coin, you water it, and in ten years you owe me two.", "The windmill's top is tied to the lighthouse by a wire. Don't ask me what's holding up what."]
		"scare": return ["I'm not alive. I just do the hours.", "Stand in one of those vents. Go on. I would, if I had legs, or leave."]
	return ["..."]
