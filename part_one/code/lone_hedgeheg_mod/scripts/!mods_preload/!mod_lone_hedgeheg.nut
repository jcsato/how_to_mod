::mods_registerMod("mod_less_lone_wolf", 1.0, "Less Lone Wolf");

::mods_queue("mod_less_lone_wolf", ">mod_speed_wolf", function() {
	::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
		local create = ::mods_getMember(lws, "create");
		local onInit = ::mods_getMember(lws, "onInit");

		::mods_override(lws, "create", function() {
			create();

			// Find the index - the character position - of "12 men" in the origin description
			local indexOfRosterLimit = m.Description.find("12 men");

			// Reconstruct m.Description by replacing "12 men" with "13 men"
			m.Description = m.Description.slice(0, indexOfRosterLimit) + "13 men" + m.Description.slice(indexOfRosterLimit + "13 men".len());
		});

		::mods_override(lws, "onInit", function() {
			onInit();

			World.Assets.m.BrothersMax = 13;
		});
	});
});
