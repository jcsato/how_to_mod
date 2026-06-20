## Modding Battle Brothers - Part 2

As look at your first mod, you recall those words of wisdom: "The first thing to realize about modding Battle Brothers is that you probably shouldn't." Indeed, you've increased the roster limit of the Lone Wolf origin, but what has this added? A minor modification to an already fun origin. Nothing *new* is there to entice players into using the mod, those who prefer the origin as is will avoid it, and the plurality of players that appreciate the game's challenge just dismiss it as a cheat.

These people, not being you, are of course buffoons - but you realize that your ambitions go much further than simply tweaking numbers. Your imagination is broad, in your mind lurks a latent artist who has but awaited a proper palette, and to whom Battle Brothers is but a canvas.

It's time to make an origin of your own.

### The Idea

The first thing to figure out in creating an origin is a *concept*. This might sound silly (or obvious), but so much of an origin comes down to its theming. The mechanics can be imperfect, the art mediocre, the writing adequate; but the *idea* must be sound. Bugs can be fixed, paragraphs rewritten, but the concept that players see and engage with and get excited and curious about can only be iterated upon so many times.

You reflect on the Lone Wolf origin and what you enjoy about it. You decide the idea of a more powerful - and more precious - unit, heavily equipped and highly skilled, speaks to you. The idea of a smaller roster, too, is appealing, giving your other bros more weight and character in the campaign.

On the flip side, you find the roster limit chafing and the late game juggling it requires tedious. You like the Squire event, but find the conditions for triggering it gamey and break the early game loop. You're annoyed that the icon on the world map has a full helm and the Lone Wolf himself starts with an open-faced bascinet.

This gives you the groundwork for your new concept. You'll still play with a powerful, knightly avatar. Rather than an intimidating, self-styled hedge knight, your character will be more a part of the normal world - a proper noble, but now thrust into the world of mercenary work to survive.

You want your character to have better equipment; to balance this, he'll start with bad, no, hostile relations to one of the noble houses. How did this happen? Ah, he'll be a bastard noble, exiled from his father's lands. The writer of Battle Brothers, Casey Hollingshead, has a book series set in the world of the game. You recall hearing that in one of the books there's a powerful character whose a noble bastard, and you take a mental note to read it later for references and followup ideas.

As above, you like the Lone Wolf squire but dislike the event mechanics. Your character will simply start with a squire in the party! He'll be your loyal attendant - perhaps a childhood friend who has followed you into exile, perhaps one of your father's retinue whom he sent with you as a sort of parting gift, feeling a pang of sympathy. You'll decide later.

You like the small party focus of the limited roster but not the mechanical impact late game. Instead of a hard limit on hires, you decide you'll encourage a smaller roster by making hiring itself more costly. New hires will be more expensive - let's say by 20%, that's a nice, easy to understand number. How to theme this? Hmm, well, you are an exiled heir on bad terms with a noble house. That invites a certain amount of risk that might put off potential hires, and so you find yourself having to sweeten the deal to get them to sign on.

You review and collect these in game terms:
- You start with a well-equipped noble bastard and a squire. If your bastard dies, the campaign ends.
- New recruits are 20% more expensive to hire.
- You start with bad relations to a noble house.

And with that, you have a concept. It needs a name. **Exiled Bastard** it is.

### Making the Idea a Reality

As you learned from your adventures in hooking last time, origins are called "scenarios" in code. Specifically, they live in `scripts/scenarios/world/`. You aren't hooking existing code this time - not yet - but you do want your mod to be part of the mod queue. You make the following structure:

```
exiled_bastard/
  scripts/
    !mods_preload/
      !mod_exiled_bastard.nut
    scenarios/
      world/
        exiled_bastard_scenario.nut
```

In `!mod_exiled_bastard.nut`:

```js
::mods_registerMod("exiled_bastard", 1.0, "Exiled Bastard Origin");

::mods_queue("exiled_bastard", null, function() {});
```

We'll come back to the queue later, when we have hooks to add. For now, we move on to `exiled_bastard_scenario.nut`, cribbing heavily from the Lone Wolf origin:

```js
exiled_bastard_scenario <- inherit("scripts/scenarios/world/starting_scenario", {
  m = {}

  function create() {
    m.ID            = "scenario.exiled_bastard";
    m.Name          = "Exiled Bastard";
    m.Description   = "";
    m.Difficulty    = 3;
    m.Order         = 105;
    m.IsFixedLook   = true;
  }
});
```

`ID`, `Name`, and `Description` are self-explanatory (we'll come back to fill in description later). `Difficulty` is for indicating to the player how hard an origin is, 3 being the hardest. We use it because we're planning on roughly matching Lone Wolf. `Order` is used to order origins in the menu list. Lone Wolf is at 110, so 105 should be pretty close underneath it. `IsFixedLook` prevents the world map figure changing as the company accomplishes certain ambitions (e.g. reaching 'Professional' renown).

Next, every origin needs to define `onSpawnAssets`, which sets up the bros and starting resources, and `onSpawnPlayer`, which places the player on the map and fires the origin intro event.

```js
  function onSpawnAssets() {
    // Save a reference to the character roster for convenience
    local roster = World.getPlayerRoster();

    // Initialize each starting bro - 2 of them - by creating an instance of the 'player' script as a starting point
    for (local i = 0; i < 2; i = ++i) {
      local bro;
      bro = roster.create("scripts/entity/tactical/player");
      bro.m.HireTime = Time.getVirtualTimeF();
    }

    // get a list of the bros you just created
    local bros = roster.getAll();

    // Set up our first bro - the exiled bastard himself
    // setStartValuesEx takes an array of possible background *script names*
    // It will automatically prepend `scripts/skills/backgrounds/` to whatever we enter
    bros[0].setStartValuesEx([ "bastard_background" ]);
    bros[0].getBackground().m.RawDescription = "Blank for now.";
    bros[0].getBackground().buildDescription(true);
    bros[0].setPlaceInFormation(4);

    // Remove traits that don't make any sense, as Lone Wolf does
    // 'Survivor' won't apply because the bro is supposed to end the campaign if he falls, not suffer a permanent injury
    // As a player character, he won't pay himself daily wages, so 'Greedy' wouldn't make sense or do anything
    // Likewise as his own employer, he can't really be 'Loyal' or 'Disloyal' to himself
    bros[0].getSkills().removeByID("trait.survivor");
    bros[0].getSkills().removeByID("trait.greedy");
    bros[0].getSkills().removeByID("trait.loyal");
    bros[0].getSkills().removeByID("trait.disloyal");

    // Add the 'Avatar' trait
    bros[0].getSkills().add(new("scripts/skills/traits/player_character_trait"));
    // Set the internal "this is the player character flag" - this drives a few things elsewhere
    bros[0].getFlags().set("IsPlayerCharacter", true);
    bros[0].getSprite("miniboss").setBrush("bust_miniboss_lone_wolf");

    // Like the Lone Wolf, start our exile at level 4 and give him the appropriate perk points to spend
    bros[0].m.PerkPoints = 3;
    bros[0].m.LevelUps = 3;
    bros[0].m.Level = 4;

    // Set talents
    bros[0].m.Talents = [];
    local talents = bros[0].getTalents();
    talents.resize(Const.Attributes.COUNT, 0);
    talents[Const.Attributes.Bravery] = 2;
    talents[Const.Attributes.MeleeSkill] = 2;
    talents[Const.Attributes.MeleeDefense] = 2;
  }
```

You pause for a moment to reflect on the balance of your character. You've given him 2 talent stars in each of Resolve (annoyingly, referred to as `Bravery` in these kinds of code contexts), Melee Skill, and Melee Defense. These are all the most important stats for a frontliner, so you're setting up a very strong character by giving him consistent stat growths in these, while avoiding the embarrassing power fantasy that would be 3 stars in each.

And yet, you can't help but find this distribution _boring_. You ponder the statblock of the Bastard background. They have good Melee Skill, but a wild range of Melee Defense and poor Resolve, and are otherwise totally average. This statblock isn't a great fit for a precious, highly powerful unit in the way the Hedge Knight background is for Lone Wolf. You decide that you should really make a custom background for the bro and make a note to do that later, but for now adjust your talent stars to better cover the weaknesses of the background you have for the time being and move on to equipment.

```js
    // Pick a more interesting spread that focuses more on Bastard's low Resolve
    bros[0].m.Talents = []
    local talents = bros[0].getTalents();
    talents.resize(Const.Attributes.COUNT, 0);
    talents[Const.Attributes.Bravery] = 3;
    talents[Const.Attributes.MeleeSkill] = 1;
    talents[Const.Attributes.MeleeDefense] = 2;

    local items = bros[0].getItems();

    // Unequip (which in this context just fully trashes) any gear with which our Bastard spawned
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Body));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Head));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Mainhand));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Offhand));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Ammo));

    items.equip(new("scripts/items/weapons/arming_sword"));
    items.equip(new("scripts/items/shields/heater_shield"));
    items.equip(new("scripts/items/helmets/full_helm"));
    items.equip(new("scripts/items/armor/scale_armor"));
```

You'll revisit the exact equipment later - you want something a little more flavorful, and the bro won't have the Fatigue necessary to wear all that armor effectively - but for now this is directionally what you want. Still a knightly figure in armor with a sword. Now for his squire.

```js
    bros[1].setStartValuesEx([ "squire_background" ]);
    bros[1].getBackground().m.RawDescription = "Blank for now.";
    bros[1].getBackground().buildDescription(true);
    bros[1].setPlaceInFormation(3);

    // Start him off with a level
    bros[1].m.PerkPoints = 1;
    bros[1].m.LevelUps = 1;
    bros[1].m.Level = 2;

    bros[1].m.Talents = [];
    talents = bros[1].getTalents();
    talents.resize(Const.Attributes.COUNT, 0);
    talents[Const.Attributes.Fatigue] = 3;
    talents[Const.Attributes.MeleeDefense] = 1;
    talents[Const.Attributes.RangedDefense] = 2;

    items = bros[1].getItems();
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Body));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Head));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Mainhand));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Offhand));
    items.unequip(items.getItemAtSlot(Const.ItemSlot.Ammo));

    items.equip(new("scripts/items/weapons/pike"));
    items.equip(new("scripts/items/helmets/kettle_hat"));
    items.equip(new("scripts/items/armor/padded_leather"));
```

You don't spend too long on the Squire's equipment. You don't have a great sense for how to characterize him yet. His talent stars suggest he could be a good tank, but his equipment makes him out to be a backliner. You're clearly encouraging some kind of support role, but not a focused one. No matter, let's keep moving. The last thing to do in `onSpawnAssets` is give starting food and set money, ammo, etc. This is a good moment to pause and develop your theming more. Mechanically, these choices don't matter much; any starting Renown will become quickly dwarfed as players complete ambition, any starting food swiftly consumed, initial crowns rapidly converted to much needed flesh and blood and gear and medicine and so on.

Under what circumstances is your character exiled? Did he escape under cover of night, taking only what he could carry with him? Did he raid the larder on his way out? Would he have a large sum of personal savings? You ponder the answer to these questions, and the backstory starts to fall in place. Living under his father's care for years, your bastard trained and learned the ways of the warrior, and of the court (as best he could). But now as an adult, and newly with a legitimate heir born to the lady of the house, his father has come to view the bastard as a threat. Sensing the danger, a loyal steward sneaks him out at night, gifting him what gear and supplies he could muster. His son, the bastard's childhood friend and an aspiring squire, doesn't think twice about going with him.

This will do. In turn, it gives you a clearer picture of the kind of equipment you want your wandering protagonist and his companion to wield.

```js
    // Rather than the traditional straight sword, the Bastard's weapon will be a Shamshir from the South;
    // a gift from the steward who urges him to flee these lands
    items.equip(new("scripts/items/weapons/shamshir"));
    // Rather than an end-game Heater Shield, he'll wear a round shield, withered by age, on his back
    items.equip(new("scripts/items/shields/wooden_shield_old"));
    // The classic Full Helm likewise leaves no real room for gear progression later, and more to the point represents
    // the look of the Noble Houses. The Bastard is an outcast, a part of the nobles but set apart from them, too.
    // This functional, high end helmet gives him great gear to start and a more unique look.
    items.equip(new("scripts/items/helmets/conic_helmet_with_closed_mail"));
    // The Reinforced Mail Hauberk is a little lighter, a little less good, and looks a little more functional for a
    // traveling warrior than the shiny Scale Armor you picked before.
    items.equip(new("scripts/items/armor/reinforced_mail_hauberk"));

    // <...>

    // The Bastard's childhood friend is with him through thick and thin and doesn't need to be paid
    bros[1].getBaseProperties().DailyWage = 0;
    bros[1].getSkills().add(new("scripts/skills/traits/loyal_trait"));

    // A Handaxe feels like a functional weapon, not too brutish, not too fancy
    items.equip(new("scripts/items/weapons/hand_axe"));
    // The Squire, you decide, would have a good sturdy shield from the noble house - you'll set the paint later
    items.equip(new("scripts/items/shields/faction_heater_shield"));
    // Not nearly as heavy or durable as the Bastard's armor, but solidly mid-game to give players a reliable unit
    items.equip(new("scripts/items/helmets/nordic_helmet"));
    items.equip(new("scripts/items/armor/mail_shirt"));

    // <...>

    // You decide you like the idea of the raided larder from earlier. You'll start with an array of fancy - but
    // partial - provisions
    local food = new("scripts/items/supplies/bread_item");
    food.setAmount(Math.maxf(0.0, food.getAmount() - 6.0));
    World.Assets.getStash().add(food);

    food = new("scripts/items/supplies/smoked_ham_item");
    food.setAmount(Math.maxf(0.0, food.getAmount() - 9.0));
    World.Assets.getStash().add(food);

    food = new("scripts/items/supplies/wine_item");
    food.setAmount(Math.maxf(0.0, food.getAmount() - 11.0));
    World.Assets.getStash().add(food);

    // Lastly, give a small amount of extra starting crowns - less than the "typical" origins but more than nothing
    World.Assets.m.Money = World.Assets.m.Money + 100;
```

We're finally done with `onSpawnAssets`. As a bunch of your bros' equipment depends on the Warriors of the North DLC, you add a quick guard under `create` to make sure the origin only shows up if that DLC is installed so players without it don't have a broken experience.

```js
  function isValid() {
    return Const.DLC.Wildmen;
  }
```

Now, on to `onSpawnPlayer`. You decide to use Deserters and Lone Wolf as a jumping off point. You want to start the player character near a noble military settlement - the keep of the now-hostile father the Bastard just escaped - and you want it to be in the Northern part of the map to keep with all the theming you added in your gear.

```js
  function onSpawnPlayer() {
    // Pick a northern military settlement
    local startingSettlement = null;
    for (local i = 0; i < World.EntityManager.getSettlements().len(); ++i) {
      // Assume the current settlement will satisfy our conditions; if not we'll just loop again
      startingSettlement = World.EntityManager.getSettlements()[i];

      // If we found a suitably northern keep or castle, stop looking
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

      if (tile.Type == Const.World.TerrainType.Ocean || tile.Type == Const.World.TerrainType.Shore || tile.Type == Const.World.TerrainType.Mountains || tile.IsOccupied)
        continue;

      if (tile.getDistanceTo(playerStartTile) <= 4)
        continue;

      playerStartTile = tile;
      break;
    } while(1); // Just keep looping infinitely until we find a tile we want.

    // Now, update relations
    local faction = startingSettlement.getFactionOfType(Const.FactionType.NobleHouse);
    faction.addPlayerRelation(-100, "You are a threat to the heir of the throne");

    // Don't forget to paint your squire's shield!
    local roster = World.getPlayerRoster().getAll();
    local shield = roster[1].getItems().getItemAtSlot(Const.ItemSlot.Offhand);
    shield.setFaction(faction.getBanner());
    shield.updateAppearance();

    World.State.m.Player = World.spawnEntity("scripts/entity/world/player_party", playerStartTile.Coords.X, playerStartTile.Coords.Y);
    // Use the Lone Wolf world map figure. . .for now
    World.Assets.updateLook(6);
    World.getCamera().setPos(World.State.m.Player.getPos());

    Time.scheduleEvent(TimeUnit.Real, 1000, function(_tag) {
      Music.setTrackList([ "music/noble_02.ogg" ], Const.Music.CrossFadeTime);

      // This event doesn't exist yet - you'll make it shortly
      World.Events.fire("event.exiled_bastard_scenario_intro");
    }, null);
  }
```

Two more things to do before we're done here. We need to make bros more expensive to hire, and we need to set up the logic that ends the campaign if our Bastard dies. Fortunately, both of these are quite straightforward.

```js
  function onInit() {
    World.Assets.m.HiringCostMult *= 1.2;
  }

  // Copy pasted from the Lone Wolf scenario; if we return `false` from this the campaign is over
  function onCombatFinished() {
    local roster = World.getPlayerRoster().getAll();
    foreach (bro in roster) {
      if (bro.getFlags().get("IsPlayerCharacter"))
        return true;
    }

    return false;
  }
```

### The Intro Event

You're almost done. There are just a handful of things left to do, and they're all about flavor. Most importantly, the intro event! This is how you'll establish context for players to help them understand the vision and conceit of the origin. Writing for a Battle Brothers mod is, in fact, very tricky! You must:
- Match the style and tone of the base game
- Communicate the functional information (in this case the scenario and circumstances of your Bastard)
- Communicate the themes and general "vibe" as best you can
- Be as brief as possible

These are all competing forces, and finding balance amongst them all is an art. You, nor I, nor indeed most people, will never be as good at this as Casey. That's ok. You'll try your best anyway.

Fortunately, many of the details have already been laid out for us:
- You start in the snowy north, the bastard son of a noble
- The noble sees you as a threat to his legitimate newborn heir
- Your companion is a squire, your childhood friend
- You were secreted away in the night by a loyal steward, who gifted you an exotic sword and told you to go South
- You are, by the end of the event, settled on becoming a mercenary

This is quite a bit of information to cover! You barely have the space to fit it all in before you've got a whole novel. But, constraints are good. It's ok. You'll try your best.

> For years, you lived in the snowy lands of North, the bastard son of %title% %father% von %noblehouse%. For whatever reason, he took a shine to you, allowing you to live in his court, to learn the ways of the warrior and the ruler from him and his knights.
> 
> As you grew older and your skills refined, however, the two of you grew distant. The birth of a legitimate heir broke what little bond remained. Aloofness quickly turned to paranoia. You were awoken in the middle of the night by %steward%, a kindly steward who had been like an uncle to you, and warned that the %title% had gone mad with suspicion, fearing that you would threaten your new half-brother's life, and his own.
> 
> Guided by %steward% through back halls and ill-tended passages, you grabbed whatever you could and made your escape. You found %squire%, %steward%'s son and your lifelong friend, waiting for you at the keep's exit. The steward handed you an exotic sword, a war trophy from the South, and bid the two of you escape towards those lands, away from the cold grasp of House %noblehouse%.
> 
> You study the strange shape of the blade and weigh the weapon in your hands. Though of unfamiliar form, you're no stranger to its function. Gripping the hilt tightly, you resolve that you'll become no refugee. You'll leave these lands behind, not to cower but for glory! There's work for sellswords the land over. You'll buy a name for yourself with crowns and blood, and no one, not even %father% von %noblehouse% himself, will stand in your way!

A little long, at ~1500 characters - closer to ~1000 would better match most vanilla scenarios - but it will do. Now to put it in code. Make a new file for it:

```
exiled_bastard/
  scripts/
    !mods_preload/
      !mod_exiled_bastard.nut
    events/
      events/
        scenario/
          exiled_bastard_intro_event.nut
    scenarios/
      world/
        exiled_bastard_scenario.nut
```

And then the implementation. You decide `event_143.png` is a nice "cover image" for your origin - a lone swordsman, round shield on his back, faced with the harsh, beautiful elements of the North expanding before him. It'll do. The event you wrote before has a number of variables (e.g. %noblehouse%) - you'll need to define those in `onPrepareVariables`, put newlines into the event text with `\n`, and wrap the whole thing in `{}` to parse them out. The result:

```js
exiled_bastard_intro_event <- inherit("scripts/events/event", {
  m = { }

  function create() {
    m.ID    = "event.exiled_bastard_scenario_intro";
    m.IsSpecial  = true;

    m.Screens.push({
      ID          = "A"
      Text        = "[img]gfx/ui/events/event_143.png[/img]{For years, you lived in the snowy lands of North, the bastard son of %title% %father% von %noblehouse%. For whatever reason, he took a shine to you, allowing you to live in his court, to learn the ways of the warrior and the ruler from him and his knights.\n\nAs you grew older and your skills refined, however, the two of you grew distant. The birth of a legitimate heir broke what little bond remained. Aloofness quickly turned to paranoia. You were awoken in the middle of the night by %steward%, a kindly steward who had been like an uncle to you, and warned that the %title% had gone mad with suspicion, fearing that you would threaten your new half-brother's life, and his own.\n\nGuided by %steward% through back halls and ill-tended passages, you grabbed whatever you could and made your escape. You found %squire%, %steward%'s son and your lifelong friend, waiting for you at the keep's exit. The steward handed you an exotic sword, a war trophy from the South, and bid the two of you escape towards those lands, away from the cold grasp of House %noblehouse%.\n\nYou study the strange shape of the blade and weigh the weapon in your hands. Though of unfamiliar form, you're no stranger to its function. Gripping the hilt tightly, you resolve that you'll become no refugee. You'll leave these lands behind, not to cower but for glory! There's work for sellswords the land over. You'll buy a name for yourself with crowns and blood, and no one, not even %father% von %noblehouse% himself, will stand in your way!}"
      Image       = ""
      Banner      = ""
      List        = []
      Characters  = []
      Options     = [
        {
          Text = "For fame and gold!",
          function getResult( _event ) { return 0; }
        }
      ]

      function start( _event ) {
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

  function onPrepareVariables( _vars ) {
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

```

You're not done yet; now that you've got the event in place, it's time to go back and fill out the origin description and bro backgrounds.

> The bastard son of a noble, you grew up surrounded by knights and court intrigues. But when your father grows paranoid over your claim to the throne, you're forced into exile. Will the world of mercenary work prove equally cutthroat?\n\n[color=#bcad8c]Exiled Bastard:[/color] You start with a well-equipped noble bastard and a squire. If your bastard dies, the campaign ends.\n[color=#bcad8c]Tarnished Name:[/color] New recruits are 20% more expensive to hire.\n[color=#bcad8c]Claim to the Throne:[/color] Start with hostile relations to a noble house.[/p]";

Good enough. Comparing it to your intro event, you realize the more expensive recruits condition wasn't really reflected in your intro event. This is probably fine, the logic is clear enough and it'd be hard to fit in, but you make a note of it anyway in case ideas to improve it strike later. For the bros:

> A bastard growing up in noble courts, you had easy access to knights who would train you in the ways of combat - and who would just as soon stab you in the back. Now that you're on your own, the skills you learned will serve you well. For once, though, you find yourself concerned not just with survival, but with the success of a higher purpose. Your reputation as a mercenary, and by extension the company's reputation, feels worth fighting for in a way noble banners never did.

> Your constant companion since youth, %name% was in training as a squire when the two of you escaped into exile. The man's father surely paid for aiding you, but if anything that's just furthered his dedication to your cause. Having had enough punishment as reward for service, %name% is eager to carve a new path for himself as a mercenary. You wish more were like him.

Putting it all together:

```js
// exiled_bastard/scripts/scenarios/world/exiled_bastard_scenario.nut
exiled_bastard_scenario <- inherit("scripts/scenarios/world/starting_scenario", {
  m = {}

  function create() {
    m.ID            = "scenario.exiled_bastard";
    m.Name          = "Exiled Bastard";
    m.Description   = "[p=c][img]gfx/ui/events/event_143.png[/img][/p][p]The bastard son of a noble, you grew up surrounded by knights and court intrigues. But when your father grows paranoid over your claim to the throne, you're forced into exile. Will the world of mercenary work prove equally cutthroat?\n\n[color=#bcad8c]Exiled Bastard:[/color] You start with a well-equipped noble bastard and a squire. If your bastard dies, the campaign ends.\n[color=#bcad8c]Tarnished Name:[/color] New recruits are 20% more expensive to hire.\n[color=#bcad8c]Claim to the Throne:[/color] Start with hostile relations to a noble house.[/p]";
    m.Difficulty    = 3;
    m.Order         = 105;
    m.IsFixedLook   = true;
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

    items = bros[1].getItems();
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

      if (tile.Type == Const.World.TerrainType.Ocean || tile.Type == Const.World.TerrainType.Shore || tile.Type == Const.World.TerrainType.Mountains || tile.IsOccupied)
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
```

Now you're getting somewhere. There are a handful of changes still on your list to make - more unique assets for the worldmap, balancing, perhaps some unique events for the origin, and so on - but the overall shape and tone is in place. You can run campaigns with it and decide how you like the theming and balance in practice, and refine from there.

Great work!

