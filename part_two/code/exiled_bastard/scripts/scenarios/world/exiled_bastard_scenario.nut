exiled_bastard_scenario <- inherit("scripts/scenarios/world/starting_scenario", {
	m = {}

	function create() {
		m.ID			= "scenario.exiled_bastard";
		m.Name			= "Exiled Bastard";
		m.Description	= "[p=c][img]gfx/ui/events/event_143.png[/img][/p][p]The bastard son of a noble, you grew up surrounded by knights and court intrigues. But when your father grows paranoid over your claim to the throne, you're forced into exile. Will the world of mercenary work prove equally cutthroat?\n\n[color=#bcad8c]Exiled Bastard:[/color] You start with a well-equipped noble bastard and a squire. If your bastard dies, the campaign ends.\n[color=#bcad8c]Tarnished Name:[/color] New recruits are 20% more expensive to hire.\n[color=#bcad8c]Claim to the Throne:[/color] Start with hostile relations to a noble house.[/p]";
		m.Difficulty	= 3;
		m.Order			= 105;
		m.IsFixedLook	= true;
	}

	function isValid() {
	return Const.DLC.Wildmen;
	}

	function onSpawnAssets() {
		local roster = World.getPlayerRoster();

		for (local i = 0; i < 2; i = ++i) {
			local bro;
			bro = roster.create("scripts/entity/tactical/player");
			bro.m.HireTime = Time.getVirtualTimeF();
		}

		local bros = roster.getAll();

		bros[0].setStartValuesEx([ "bastard_background" ]);
		bros[0].getBackground().m.RawDescription = "A bastard growing up in noble courts, you had easy access to knights who would train you in the ways of combat - and who would just as soon stab you in the back. Now that you're on your own, the skills you learned will serve you well. For once, though, you find yourself concerned not just with survival, but with the success of a higher purpose. Your reputation as a mercenary, and by extension the company's reputation, feels worth fighting for in a way noble banners never did.";
		bros[0].getBackground().buildDescription(true);
		bros[0].setPlaceInFormation(4);

		bros[0].getSkills().removeByID("trait.survivor");
		bros[0].getSkills().removeByID("trait.greedy");
		bros[0].getSkills().removeByID("trait.loyal");
		bros[0].getSkills().removeByID("trait.disloyal");

		bros[0].getSkills().add(new("scripts/skills/traits/player_character_trait"));
		bros[0].getFlags().set("IsPlayerCharacter", true);
		bros[0].getSprite("miniboss").setBrush("bust_miniboss_lone_wolf");

		bros[0].m.PerkPoints = 3;
		bros[0].m.LevelUps = 3;
		bros[0].m.Level = 4;

		bros[0].m.Talents = []
		local talents = bros[0].getTalents();
		talents.resize(Const.Attributes.COUNT, 0);
		talents[Const.Attributes.Bravery] = 3;
		talents[Const.Attributes.MeleeSkill] = 1;
		talents[Const.Attributes.MeleeDefense] = 2;

		local items = bros[0].getItems();
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Body));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Head));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Mainhand));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Offhand));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Ammo));

		items.equip(new("scripts/items/weapons/shamshir"));
		items.equip(new("scripts/items/shields/wooden_shield_old"));
		items.equip(new("scripts/items/helmets/conic_helmet_with_closed_mail"));
		items.equip(new("scripts/items/armor/reinforced_mail_hauberk"));

		bros[1].setStartValuesEx([ "squire_background" ]);
		bros[1].getBackground().m.RawDescription = "Your constant companion since youth, %name% was in training as a squire when the two of you escaped into exile. The man's father surely paid for aiding you, but if anything that's just furthered his dedication to your cause. Having had enough punishment as reward for service, %name% is eager to carve a new path for himself as a mercenary. You wish more were like him.";
		bros[1].getBackground().buildDescription(true);
		bros[1].setPlaceInFormation(3);

		bros[1].getBaseProperties().DailyWage = 0;
		bros[1].getSkills().add(new("scripts/skills/traits/loyal_trait"));

		bros[1].m.PerkPoints = 1;
		bros[1].m.LevelUps = 1;
		bros[1].m.Level = 2;

		bros[1].m.Talents = [];
		talents = bros[1].getTalents();
		talents.resize(Const.Attributes.COUNT, 0);
		talents[Const.Attributes.Fatigue] = 3;
		talents[Const.Attributes.MeleeDefense] = 1;
		talents[Const.Attributes.RangedDefense] = 2;

		local items = bros[1].getItems();
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Body));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Head));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Mainhand));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Offhand));
		items.unequip(items.getItemAtSlot(Const.ItemSlot.Ammo));

		items.equip(new("scripts/items/weapons/hand_axe"));
		items.equip(new("scripts/items/shields/faction_heater_shield"));
		items.equip(new("scripts/items/helmets/nordic_helmet"));
		items.equip(new("scripts/items/armor/mail_shirt"));

		local food = new("scripts/items/supplies/bread_item");
		food.setAmount(Math.maxf(0.0, food.getAmount() - 6.0));
		World.Assets.getStash().add(food);

		food = new("scripts/items/supplies/smoked_ham_item");
		food.setAmount(Math.maxf(0.0, food.getAmount() - 9.0));
		World.Assets.getStash().add(food);

		food = new("scripts/items/supplies/wine_item");
		food.setAmount(Math.maxf(0.0, food.getAmount() - 11.0));
		World.Assets.getStash().add(food);

		World.Assets.m.Money = World.Assets.m.Money + 100;
	}

	function onSpawnPlayer() {
		local startingSettlement = null;
		for (local i = 0; i < World.EntityManager.getSettlements().len(); ++i) {
			startingSettlement = World.EntityManager.getSettlements()[i];

			if (startingSettlement.isMilitary() && startingSettlement.getSize() >= 2 && startingSettlement.getTile().SquareCoords.Y > (World.getMapSize().Y * 0.7))
				break;
		}

		local playerStartTile = startingSettlement.getTile();

		do {
			local x = Math.rand(Math.max(2, playerStartTile.SquareCoords.X - 7), Math.min(Const.World.Settings.SizeX - 2, playerStartTile.SquareCoords.X + 7));
			local y = Math.rand(Math.max(2, playerStartTile.SquareCoords.Y - 7), Math.min(Const.World.Settings.SizeY - 2, playerStartTile.SquareCoords.Y + 7));

			if (!World.isValidTileSquare(x, y))
				continue;

			local tile = World.getTileSquare(x, y);

			if (tile.Type == Const.World.TerrainType.Ocean || tile.Type == Const.World.TerrainType.Shore || || tile.Type == Const.World.TerrainType.Mountains tile.IsOccupied)
				continue;

			if (tile.getDistanceTo(playerStartTile) <= 4)
				continue;

			playerStartTile = tile;
			break;
		} while(1);

		local faction = startingSettlement.getFactionOfType(Const.FactionType.NobleHouse);
		faction.addPlayerRelation(-100, "You are a threat to the heir of the throne");

		local roster = World.getPlayerRoster().getAll();
		local shield = roster[1].getItems().getItemAtSlot(Const.ItemSlot.Offhand);
		shield.setFaction(faction.getBanner());
		shield.updateAppearance();

		World.State.m.Player = World.spawnEntity("scripts/entity/world/player_party", playerStartTile.Coords.X, playerStartTile.Coords.Y);
		World.Assets.updateLook(6);
		World.getCamera().setPos(World.State.m.Player.getPos());

		Time.scheduleEvent(TimeUnit.Real, 1000, function(_tag) {
			Music.setTrackList([ "music/noble_02.ogg" ], Const.Music.CrossFadeTime);
			World.Events.fire("event.exiled_bastard_scenario_intro");
		}, null);
	}

	function onInit() {
		World.Assets.m.HiringCostMult *= 1.2;
	}

	function onCombatFinished() {
		local roster = World.getPlayerRoster().getAll();
		foreach (bro in roster) {
			if (bro.getFlags().get("IsPlayerCharacter"))
				return true;
		}

		return false;
	}
});
