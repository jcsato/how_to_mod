## Modding Battle Brothers

The first thing to realize about modding Battle Brothers is that you probably shouldn't. It's as near to perfect as any game in the genre gets and it's very tightly (and delicately) balanced. Small changes can ripple into big impacts on the gameplay, mostly to its detriment.

This guideline, of course, does not apply to *you*. Your ideas are all excellent and perfect, and so you need not heed the above warning. It's more a general statement, really.

With that out of the way, there are a few things to set up and a few concepts to learn.

Battle Brothers is written in a custom C++ engine, which we don't have access to - but the majority of the game's content & gameplay logic is actually implemented in a scripting language called Squirrel. We'll be writing our mods in Squirrel, and we need to get the base game's files as a starting point. To access the Squirrel code, you need to:
- Go to the game's data directory (usually something like `C:/Program Files (x86)/Steam/steamapps/common/Battle Brothers/data` or `C:/Program Files (x86)/GOG Galaxy/Games/Battle Brothers/data`)
- Copy the `data_001.dat` file
- Paste the file somewhere outside of the Battle Brothers folder. You might do something like `C:/Projects/Modding`, but put it wherever it makes sense to you.
  - We do this outside of the game folder so that none of changes we make while developing affect our actual install
- Rename the file to `data_001.zip` (i.e. change its extension from `.dat`) and unzip it

If you look in the `data_001/scripts` folder, you'll see a number of files with the `.cnut` extension. The "c" indicates that these are compiled. We can't work with compiled files directly.

To decompile these scripts, we need to use [Adam Milazzo's modkit](https://www.adammil.net/blog/v133_Battle_Brothers_mod_kit.html). _This is, effectively, cracking the game._ We do this under the good graces of Overhype Studios, who opted to not get in the way of the community modding the game as long as they don't use it access paid content without paying for it, or sell the mods they make.

Let's emphasize that real quick.

**DO NOT** do this to create paid mods or access content (e.g. DLCs) for which you haven't paid. It violates the good will of an indie studio that's been updating their game with free content for a decade, it's immoral, and frankly it's embarrassing.

Now that we're all operating with that shared understanding, let's decompile the game files.

---

### Decompiling

I'm assuming you're using a Windows system. With the help of WINE and some light bash scripting, you can also accomplish everything we're going to do on Linux systems, if that's more your speed.

The modkit is built on top of nutcracker, with a few fixes and tweaks of Adam's own. In the `bin/` directory you'll see a number of `dll`s, as well as a number of `exe`s and a few `bat` files. These `bat` files - Windows Batch scripts - are what we want, in particular `massdecompile.bat`. Open up Windows Powershell and navigate to the modkit's `bin/` directory. If you've never used Powershell before, this looks like typing `cd` - for Change Directory - and dragging and dropping the directory from Windows Explorer. You should end up with something like `cd C:\Projects\Modding\modkit\bin`, or `cd "C:\Projects\Battle Brothers Modding\modkit\bin"` if your directory name as spaces in it (the quotes are important).

Once you're there, point the massdecompile script at your compiled scripts and run it: `.\massdecompile.bat "C:\Projects\Modding\data_001\scripts"` (or wherever)

After this completes, you should now see a bunch of `.nut` versions of the scripts.

### Exploring the Code

Battle Brothers' code is quite optimized for _adding content_, which makes a lot of sense. The things you're most likely to care about are unit types (`entity/tactical/`), events (`events/`), items (`items/`), origins (`scenarios/world/`), and skills, perks, effects, traits, and everything under that umbrella (`skills/`). These are the areas we'll focus on.

Let's explore. Open up `skills/traits/player_character_trait.nut` - this is the trait that the starting Hedge Knight in the Lone Wolf origin always has. At the top of the file, we see syntax like `player_character_trait <- inherit("scripts/skills/traits/character_trait",  {...})`. This tells us the name of the class we're defining (`player_character_trait`) and the class it's inheriting logic from (`character_trait`), then the rest of the file is the unique logic of the class itself.

The majority of classes in bbros have an `m` table (for "Member", perchance?) which defines internal variables to that class. `player_character_trait` has none, so this is simply an empty table. Next, there's a `create` function that calls `create` on the super class (`character_trait`) and then sets other details, `getTooltip` which defines what tooltip to show when the trait is hovered in the UI, and finally `onUpdate` which applies the +10 Resolve bonus to the character's stats.

You'll note a lot of `this.` statements preceding various calls - these are put there by the decompiler and are unnecessary. I'll be ignoring them.

Let's move on to the Lone Wolf origin itself in `scenarios/world/lone_wolf_scenario.nut`. There's quite a bit more here, but you can see some the same shape with `inherit`, `m`, and `create`.

`create` defines the identifying information an origin needs: an internal ID (used e.g. to lock an event to a specific origin), a name, a description, the order in which it should appear in the origin list, and whether or not the character on the world map should have a specific, unchanging sprite.

`onSpawnAssets` defines details for the Lone Wolf himself - his character background (`setStartValuesEx( [ "hedge_knight_background" ] )`), his title, his levels, his equipment, and so on.

`onInit` is where the origin roster restriction of 12 bros is applied, and `onCombatFinished` has a special check to end the campaign if the Lone Wolf dies in combat.

I'm not getting into the specifics of each line, in part because these details are straightforward enough to understand as you read through the code yourself (what do you _think_ `World.Assets.m.Ammo = 0;` means?) - the point is to develop a high level sense of how the code is structured.

### Making our first mod

Let's start with a simple mod: upping the roster restriction on the Lone Wolf origin to 13. We'll tackle this in a few different ways, starting with the stupidest.

Make a new folder for your mod (`C:\Projects\Modding\less_lone_wolf_mod\`). Within that, we're going to mirror the folder structure in the base game, so make a `scripts` folder, and inside that a `scenarios` folder, and inside that a `world` folder. Copy the `lone_wolf_scenario.nut` file into that folder. You should now have a structure like this:

```
less_lone_wolf/
  scripts/
    scenarios/
      world/
        lone_wolf_scenario.nut
```

Open up `lone_wolf_scenario.nut` and change `onInit` to read like this:
```js
function onInit() {
    World.Assets.m.BrothersMax = 13;
}
```

Now copy the `scripts` folder and paste it into your game's data directory, which should now look something like:
```
gfx/
scripts/
data_001.dat
<some more data files>
```

Start the game and begin a new Lone Wolf origin campaign - you should see the roster is restricted to 13 bros now rather than 12.

How does this work? The game loads files in the `data/` directory, including the `.dat` files. Because our file has the same name *and path* as the base game scenario, the game looks at both files and loads ours because it's newer.

There are a couple flaws to this approach, but the first one we'll address is the structure. We can't distribute the mod as is - in part because it's primarily Overhype's code, not ours, and distributing it starts to enter an unnecessary moral gray zone - but more importantly if all our files live in a loose `scripts/` folder we can't distinguish between them. If you decide to remove a mod later, you'd have to hunt down the individual script files related to that change, which is deeply inconvenient. Likewise, if we forget some of the mods we've added, we won't know where to look for them.

Instead, we'll package our mod into a zip. Go back to the `less_lone_wolf_mod` folder, right click on `scripts/`, and select "Send To -> Compressed (zipped) folder". This gives us a `scripts.zip` file - rename it to `less_lone_wolf_mod.zip`. If you inspect or extract it again, you should see that it has `scripts/` as the top level directory still.

Remove `scripts/` from your data directory and cut-and-paste `less_lone_wolf_mod.zip` in. It should now look like this:
```
gfx/
data_001.dat
<some other data files>
less_lone_wolf_mod.zip
```

This will still work in game exactly as before, but now you can easily identify and manage the mod in your data directory. Note that you don't need to (and shouldn't!) _unzip_ the mod - like with the `.dat` files, the game will handle unpacking.

### Making our first mod less bad

The other flaw to our approach above is that we're "overwriting" the Lone Wolf origin entirely. Again, the game is comparing the file it already has to the version in our mod, picking our mod because it's newer, and replacing the file it already has entirely. There are two resulting problems:
1. When the game has an update, its version of the file will be newer, and now _it_ will overwrite our mod!
2. If another mod wants to make a change to `lone_wolf_scenario.nut`, only one mod will work - the game picks one version that overwrites all the others.

There's a solution to both these problems: [modding script hooks](https://www.nexusmods.com/battlebrothers/mods/42).

Hooks, among other things, allow us to change only certain parts of files, and to change them in a way that allows other mods to also make their own changes.

Battle Brothers has two hooking libraries - "modding script hooks" and "modern hooks". You can have both of these installed at once. I use modding script hooks (henceforth "modhooks") for a few reasons I'll refrain from getting into; if you prefer, you can accomplish everything below using modern hooks and its syntax.

At a high level, the way this works is that you install modhooks in your game's data directory like any other mod. It then makes hooking functions available for other mods to use.

Go back to `less_lone_wolf_mod` and delete the `scenarios` directory. Make a new directory `!mods_preload` (including the `!`) and inside that make a new file, `mod_less_lone_wolf.nut`. It should look like this:
```
less_lone_wolf_mod/
  scripts/
    !mods_preload/
      mod_less_lone_wolf.nut
```

Open up the `mod_less_lone_wolf.nut` file - we're going to remake our change using modhooks:

```js
::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
  ::mods_override(lws, "onInit", function() {
    World.Assets.m.BrothersMax = 13;
  });
});
```

Save and install this mod the same way you did before. It should look like this:
```
gfx/
data_001.dat
<some more data files>
less_lone_wolf_mod.zip
mod_hooks_v20.1.zip
```

If you start a new Lone Wolf campaign in game, you should see the same increased roster limit. Let's break down how this works.

`mods_hookExactClass` is a modhook that basically says "we're making changes to the following class". We give it the path to the thing we want to hook - "scenarios/world/lone_wolf_scenario" (no `scripts/` prefix, for reasons known only to Adam) - and then define a function that takes in that class as an argument `lws`.

`::mods_override` will overwrite a member (in this case the `onInit` function) on a given class with a value we provide.

So basically this is saying "hook the Lone Wolf origin and overwrite its 'onInit' function to set BrothersMax to 13".

This is better than our previous implementation in that it's:
- Much more durable to base game updates
- Allows other mods to make their own changes to other parts of `lone_wolf_scenario`

Let's test that second assertion out. Go ahead and make a new mod (`C:/Projects/Modding/lone_hedgeheg_mod/`) and set up the same preload structure:
```
lone_hedgeheg_mod/
  scripts/
    !mods_preload/
      !mod_lone_hedgeheg.nut
```

And then in `!mod_lone_hedgeheg.nut`:

```js
::mods_hookNewObject("scenarios/world/lone_wolf_scenario", function(lws) {
  ::mods_addField(lws, "lone_wolf_scenario", "Name", "Lone Hedgeheg");
});
```

`::mods_hookNewObject` is another modhook. `hookExactClass` lets us change the _definition_ of a class's logic - if we used that here, we would change the name of the scenario, then `create` would run and change it right back. Instead we use `hookNewObject`, which hooks a _just-created_ instance of a class, and modify its fields. In general, use `hookExactClass` and save `hookNewObject` for when you need to modify something that's normally set in `create`. (You can also accomplish those modifications with `hookExactClass` by redefining `create`, but don't worry about it too much; the important thing to understand here is how and when the different hooks operate.)

`::mods_addField` is a special kind of override that specifically looks at the `m` table of a given class. You give it the object to operate on, that object's class name, the name of the `m` field you want to overwrite, and the value.

So basically this is saying "hook the Lone Wolf origin and change its `m.Name` to 'Lone Hedgeheg'".

Install that so you data directory now looks like this:
```
gfx/
data_001.dat
<some more data files>
lone_hedgeheg_mod.zip
less_lone_wolf_mod.zip
mod_hooks_v20.1.zip
```

And now you should see both changes in game, even though both modify `lone_wolf_scenario`.

### Making our first mod MORE less bad

Now we have a new problem. Someone else got a good idea machine and said "the Lone Wolf should get the movement speed buff that the Poachers origin has, for some reason". They make a mod that looks like this:

```js
// mod_speed_wolf.nut
::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
  ::mods_override(lws, "onInit", function() {
    if (World.State.getPlayer() != null)
      World.State.getPlayer().m.BaseMovementSpeed = 111;
  });
});
```

Shock! Horror! Dismay! This will overwrite the changes `less_lone_wolf_mod` makes because both mods are simply `::mods_override`-ing `onInit`. How do we make these compatible?

What we're going to do isn't any special kind of hook; instead we're going to simply use _technique_ to write our mod in a more harmonious way:

```js
::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
  local originalOnInit = ::mods_getMember(lws, "onInit");

  ::mods_override(lws, "onInit", function() {
    originalOnInit();

    World.Assets.m.BrothersMax = 13;
  });
});
```

What we're doing here is storing the original version of `onInit` in a local variable (`originalOnInit`), and then calling that function in our override. This means that whatever was in `onInit` before - even if it was modded code - will still run, and _then_ we'll apply our change.

This is a good practice to get into, and you should use this technique to make your changes in a composable way whenever possible.

Ok, cool, so you make this change, load up your game with this and `mod_speed_wolf` installed, and SHOCK! HORROR! DISMAY! Your change isn't there! You're forced to suffer in a world of only 12 bros! How could this be?

Well, the `mod_speed_wolf` is still overwriting `onInit`, and because it's lexically last (i.e. the "s" in "speed" comes after the "l" in "less"), the game loaded its mod files last. Its `onInit` override is overriding the game's `onInit`. . .and yours!

And here we get into the true difficult part of modding: other people!

(And their mods.)

### Dealing with other mods

You manage to track down the author of `mod_speed_wolf` and politely ask them to update their mod so it hooks `lone_wolf_scenario` in a more compatible way. They tell you that sounds like a lot of work, and to go away, and also they hate you.

Congratulations - you're a real modder now! Hyperbole aside, you cannot control the actions and code of other modders; you must work with them, or around them.

You make a second attempt to convince them. As a show of good faith, and because they seemed to balk at the legwork of the change, you provide the code they'd need:

```js
// mod_speed_wolf.nut
::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
  local onInit = ::mods_getMember(lws, "onInit");

  ::mods_override(lws, "onInit", function() {
    onInit();

    if (World.State.getPlayer() != null)
      World.State.getPlayer().m.BaseMovementSpeed = 111;
  });
});
```

This seems to go over better and they say they'll consider it. They make an update to their mod a few days later, and you inspect the code to see if they made the change.

Shock! Horror! Dismay! They did not! Instead, they've added this garble:

```js
::mods_registerMod("mod_speed_wolf", 1.0, "Speed Wolf, the only Lone Wolf mod you should ever install");

::mods_queue("mod_speed_wolf", null, function() {
  ::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
    ::mods_override(lws, "onInit", function() {
      if (World.State.getPlayer() != null)
        World.State.getPlayer().m.BaseMovementSpeed = 111;
    });
  });
});
```

`::mods_registerMod` is from modhooks and allows you to register a mod to be queued. Mod "queuing" is a process by which you can affect mod load order intentionally. You give it an id (`"mod_speed_wolf"`), a version (`1.0`), and a human readable name, preferably one that doesn't diminish others' mods as this one does.

`::mods_queue` is what performs that actual queuing (duh). You give it the id of the mod you want to queue, matching what's in `registerMod` (`mod_speed_wolf`), an optional set of dependencies, and a function that performs the actual mod code. In this case, the author provided `null` for dependencies, meaning they don't intend for it to queue before or after any other mod.

Seeing as how you're not getting anywhere trying to work _with_ this other mod author, you decide to work _around_ them. Two can play at the queuing game:

```js
::mods_registerMod("mod_less_lone_wolf", 1.0, "Less Lone Wolf");

::mods_queue("mod_less_lone_wolf", ">mod_speed_wolf", function() {
  ::mods_hookExactClass("scenarios/world/lone_wolf_scenario", function(lws) {
    local originalOnInit = ::mods_getMember(lws, "onInit");

    ::mods_override(lws, "onInit", function() {
      originalOnInit();

      World.Assets.m.BrothersMax = 13;
    });
  });
});
```

`">mod_speed_wolf"` says "this mod doesn't require the Speed Wolf mod, but if it's present, make sure to load this mod after it". This means that now when both mods are present, first mod_speed_wolf will load and overwrite `onInit` - then mod_less_lone_wolf will load, call whatever `onInit` was before (Speed Wolf's version), and then apply its own logic.

Mod queuing is a powerful tool. More than working around uncooperative modders, it's most useful for doing things like adding patches that require multiple different mods, or resolving issues that can't simply be addressed by loading in a different order.

### Making our first mod EVEN MORE less bad

As a creator, you have an inherent responsibility to your mod users - but much, much, much more importantly, to yourself - to make sure your works are correct, complete, and refined.

As such, you rightly look upon `less_lone_wolf_mod` in DISGUST because IT IS TRASH. The origin is now limited to 13 bros, but its description still lists the limit as 12! This is an outrage! It's unplayable!

It's also just sloppy and makes it seem like the game is bugged, rather than modified. Any change you make should feel harmonious with the game around it - otherwise you engender a feeling that something in the game is _off_, and players will hold onto that feeling.

Fortunately for us, this is an easy enough fix. We have the power. Open up `mod_less_lone_wolf.nut` again:

```js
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
```

This uses some built-in Squirrel string functions - `find` and `slice` to modify `m.Description`. (You can find the language documentation for these and more [here](http://www.squirrel-lang.org/squirreldoc/reference/index.html), if you're so inclined.)

You could also replace the string wholesale, rather than finding the specific reference to "12 men", but this approach lets us be more compatible with other mods that, say, add another condition to the origin description. If Speed Wolf wanted to note that you move faster on the origin screen, it could.

In any case, you've done everything you can to make your mod robust, durable to updates, and as compatible as it can be. You can take a moment to bask in your excellence. Great work!
