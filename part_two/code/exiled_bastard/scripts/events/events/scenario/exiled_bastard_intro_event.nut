exiled_bastard_intro_event <- inherit("scripts/events/event", {
	m = { }

	function create() {
		m.ID		= "event.exiled_bastard_scenario_intro";
		m.IsSpecial	= true;

		m.Screens.push({
			ID			= "A"
			Text		= "[img]gfx/ui/events/event_143.png[/img]{For years, you lived in the snowy lands of North, the bastard son of %title% %father% von %noblehouse%. For whatever reason, he took a shine to you, allowing you to live in his court, to learn the ways of the warrior and the ruler from him and his knights.\n\nAs you grew older and your skills refined, however, the two of you grew distant. The birth of a legitimate heir broke what little bond remained. Aloofness quickly turned to paranoia. You were awoken in the middle of the night by %steward%, a kindly steward who had been like an uncle to you, and warned that the %title% had gone mad with suspicion, fearing that you would threaten your new half-brother's life, and his own.\n\nGuided by %steward% through back halls and ill-tended passages, you grabbed whatever you could and made your escape. You found %squire%, %steward%'s son and your lifelong friend, waiting for you at the keep's exit. The steward handed you an exotic sword, a war trophy from the South, and bid the two of you escape towards those lands, away from the cold grasp of House %noblehouse%.\n\nYou study the strange shape of the blade and weigh the weapon in your hands. Though of unfamiliar form, you're no stranger to its function. Gripping the hilt tightly, you resolve that you'll become no refugee. You'll leave these lands behind, not to cower but for glory! There's work for sellswords the land over. You'll buy a name for yourself with crowns and blood, and no one, not even %father% von %noblehouse% himself, will stand in your way!}"
			Image		= ""
			Banner		= ""
			List		= []
			Characters	= []
			Options		= [
				{
					Text = "For fame and gold!",
					function getResult(_event) { return 0; }
				}
			]

			function start(_event) {
				Banner = "ui/banners/" + World.Assets.getBanner() + "s.png";
			}
		});
	}

	function onUpdateScore() {
		return;
	}

	function onPrepare() {
		m.Title = "Exiled Bastard";
	}

	function onPrepareVariables(_vars) {
		local brothers = World.getPlayerRoster().getAll();
		_vars.push([ "squire", brothers[1].getNameOnly() ]);
		_vars.push([ "steward", Const.Strings.CharacterNames[Math.rand(0, Const.Strings.CharacterNames.len() - 1)] ]);
		_vars.push([ "title", Const.Strings.NobleTitles[Math.rand(0, Const.Strings.NobleTitles.len() - 1)] ]);
		_vars.push([ "father", Const.Strings.CharacterNames[Math.rand(0, Const.Strings.CharacterNames.len() - 1)] ]);

		local settlements = World.EntityManager.getSettlements();
		local closest = null, distance = 9999;
		foreach (settlement in settlements) {
			local dist = settlement.getTile().getDistanceTo(World.State.getPlayer().getTile());
			if (dist < distance) {
				closest = settlement;
				distance = dist;
			}
		}

		local faction = closest.getFactionOfType(Const.FactionType.NobleHouse);
		_vars.push([ "noblehouse", faction.getNameOnly() ]);
	}

	function onClear() { }
});
