package;

#if desktop
import Discord.DiscordClient;
#end
import editors.MasterEditorMenu;
import flixel.FlxCamera;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.transition.FlxTransitionableState;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.input.keyboard.FlxKey;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import haxescript.Hscript;
import lime.app.Application;

typedef MainMenuOffsets =
{
	offsets:Array<Array<Float>>,
}

/**
* State containing connections to other states, serving as a hub for the menus.
*/
class MainMenuState extends MusicBeatState
{
	public static var instance:MainMenuState;
	
	public static var curSelected:Int = 0;
	public static var seenTween:Bool = false;

	var menuItems:FlxTypedGroup<FlxSprite>;
	private var camGame:FlxCamera;

	var mousePressed:Bool = false;

	var curDifficulty:Int = -1;
	
	final optionShit:Array<String> = ['story_mode', 'freeplay', 'credits', 'options'];
	var camFollow:FlxObject;
	var camFollowPos:FlxObject;
	var debugKeys:Array<FlxKey>;

	var bg:FlxSprite;
	var logoText:FlxText;
	var stander:FlxSprite;

	public var hscript:Hscript;

	override function create()
	{
		FlxG.mouse.visible = true;

		WeekData.loadTheFirstEnabledMod();

		#if desktop
		DiscordClient.changePresence("On the Main Menu", null);
		#end
		
		debugKeys = ClientPrefs.keyBinds.get('debug_1').copy();

		camGame = new FlxCamera();

		FlxG.cameras.reset(camGame);
		FlxG.cameras.setDefaultDrawTarget(camGame, true);

		transIn = FlxTransitionableState.defaultTransIn;
		transOut = FlxTransitionableState.defaultTransOut;

		persistentUpdate = persistentDraw = true;

		instance = this;

		#if HSCRIPT_ALLOWED
		hscript = new Hscript(Paths.hscript('scripts/menus/MainMenu'));
		#end

		var JSON:MainMenuOffsets = Json.parse(Paths.getTextFromFile('data/mainmenu/offsets.json'));

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.WHITE);
		bg.scrollFactor.set(0, 0);
		bg.screenCenter();
		add(bg);

		stander = new FlxSprite(40, 0).loadGraphic(Paths.image('mainmenu/characters/' + getCharacter()));
		if(stander.height >= FlxG.height) stander.y = 40; else 	stander.y = FlxG.height - stander.height / 1.3;
		stander.scrollFactor.set(0, 0);
		add(stander);

		logoText = new FlxText(0, 50, 0, "Friday Night Funkin'\nVS\nJoey Nigro", 65);
		logoText.scrollFactor.set();
		logoText.setFormat(Paths.font("cartoons.ttf"), 65, FlxColor.RED, CENTER);
		logoText.x = FlxG.width - logoText.width - 25;
		add(logoText);

		camFollow = new FlxObject(0, 0, 1, 1);
		camFollowPos = new FlxObject(0, 0, 1, 1);
		add(camFollow);
		add(camFollowPos);

		menuItems = new FlxTypedGroup<FlxSprite>();
		add(menuItems);

		for (i in 0...optionShit.length)
		{
			var offset:Float = 108 - (Math.max(optionShit.length, 4) - 4) * 80;
			var menuItem:FlxSprite = new FlxSprite(0, (i * 140)  + offset);
			menuItem.frames = Paths.getSparrowAtlas('mainmenu/joey_' + optionShit[i]);
			menuItem.animation.addByPrefix('idle', optionShit[i] + " basic", 24);
			menuItem.animation.addByPrefix('selected', optionShit[i] + " white", 24);
			menuItem.animation.play('idle');
			menuItem.alpha = 0;
			menuItem.setGraphicSize(Std.int(menuItem.width * .5));
			menuItem.updateHitbox();
			if(seenTween) menuItem.alpha = 1;
			menuItem.ID = i;
			menuItem.x = logoText.x + logoText.width / 2 - menuItem.width / 2;
			menuItem.y = 300 + 100 * i + 1;
			menuItems.add(menuItem);
			var scr:Float = (optionShit.length - 4) * 0.135;
			if(optionShit.length < 6) scr = 0;
			menuItem.scrollFactor.set(0, 0);
			menuItem.updateHitbox();
		}

		FlxG.camera.follow(camFollowPos, null, 1);

		var versionShit2:FlxText = new FlxText(6, FlxG.height - #if !html5 64 #else 44 #end, 0, Main.denpaEngineVersion.formatted, 12);
		versionShit2.scrollFactor.set();
		versionShit2.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		versionShit2.active = false;
		add(versionShit2);
		var versionShit:FlxText = new FlxText(6, FlxG.height - #if !html5 44 #else 24 #end, 0, 'Friday Night Funkin${"'"} v${Application.current.meta.get('version')}', 12);
		versionShit.scrollFactor.set();
		versionShit.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		versionShit.active = false;
		add(versionShit);
		#if !html5
		var prompt:FlxText = new FlxText(6, FlxG.height - 24, 0, "Press RESET to Clear Save Data", 12);
		prompt.scrollFactor.set();
		prompt.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		prompt.active = false;
		add(prompt);
		#end

		changeItem();

		if(!seenTween){
		menuItems.forEach(function(spr:FlxSprite)
		{
			FlxTween.tween(spr, {alpha: 1}, 1.4, {
				ease: FlxEase.quadOut,
			});
		});
		seenTween = true;
		}

		hscript.call("onCreatePost", []);
		
		super.create();
	}

	var selectedSomethin:Bool = false;

	override function update(elapsed:Float)
	{
		hscript.call('onUpdate', [elapsed]);

		if (FlxG.sound.music != null) {
			if (FlxG.sound.music.volume < 0.8)
				FlxG.sound.music.volume += 0.5 * FlxG.elapsed;
	
			if (FlxG.sound.music != null)
				Conductor.songPosition = FlxG.sound.music.time;
		}

		var lerpVal:Float = CoolUtil.clamp(elapsed * 7.5, 0, 1);
		camFollowPos.setPosition(FlxMath.lerp(camFollowPos.x, camFollow.x, lerpVal), FlxMath.lerp(camFollowPos.y, camFollow.y, lerpVal));

		var mult:Float = FlxMath.lerp(1, bg.scale.x, CoolUtil.clamp(1 - (elapsed * 9), 0, 1));
		bg.scale.set(mult, mult);
		bg.updateHitbox();
		bg.offset.set();

		if (!selectedSomethin)
		{
			if(!selectedSomethin){
				if(FlxG.mouse.overlaps(stander) && FlxG.mouse.justReleased && thename == 'Coma'){
					selectedSomethin = true;
	
					PlayState.SONG = Song.loadFromJson('hookertoast', 'hookertoast');
	
					LoadingState.globeTrans = false;
					LoadingState.loadAndSwitchState(new PlayState());
				}

				mousePressed = false;
	
				var isTouch:Bool = false;
		
				menuItems.forEach(function(spr:FlxSprite)
				{
					if(FlxG.mouse.overlaps(spr) && !selectedSomethin){
						isTouch = true;
						if(curSelected != spr.ID){
							curSelected = spr.ID;
							changeItem();
							FlxG.sound.play(Paths.sound('scrollMenu'));
						}	
					}
					
					if(FlxG.mouse.overlaps(spr) && FlxG.mouse.justPressed){
						doTheThingHouston();
					}
				});
		
				if(!isTouch){
					changeItem();
					curSelected = -1;
				}
			}

			if (FlxG.keys.anyJustPressed(debugKeys))
			{
				selectedSomethin = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
			#if !html5
			if (controls.RESET)
			{
				FlxG.mouse.visible = true;
				openSubState(new Prompt('This will clear all save data.\n\nProceed?', 0, () -> {
					FlxG.save.erase();
					ClientPrefs.loadPrefs();
					ClientPrefs.keyBinds = ClientPrefs.defaultKeys.copy();
					trace ('erasing data');
					FlxG.sound.play(Paths.sound('invalidJSON'));
					var funnyText = new FlxText(12, FlxG.height - 24, 0, "Data Erased!");
					funnyText.scrollFactor.set();
					funnyText.screenCenter();
					funnyText.x = 5;
					funnyText.y = FlxG.height/2 - 64;
					funnyText.setFormat("VCR OSD Mono", 64, FlxColor.RED, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
					add(funnyText);
					FlxTween.tween(funnyText, {alpha: 0}, 0.6, {
						onComplete: function(tween:FlxTween)
						{
							funnyText.destroy();
						}
					});
					FlxG.mouse.visible = true;
				}, () -> FlxG.mouse.visible = true));
			}
			#end
		}

		hscript.call("onUpdatePost", [elapsed]);

		super.update(elapsed);
	}

	function doTheThingHouston()
	{
		hscript.call('onSelect', []);

		if (optionShit[curSelected] == 'donate')
		{
			CoolUtil.browserLoad('https://ninja-muffin24.itch.io/funkin');
		}
		else
		{
			selectedSomethin = true;
			FlxG.mouse.visible = false;
			FlxG.sound.play(Paths.sound('confirmMenu'));

			menuItems.forEach(function(spr:FlxSprite)
			{
				if (curSelected != spr.ID)
				{
					FlxTween.tween(spr, {alpha: 0}, 0.4, {
						ease: FlxEase.quadOut,
						onComplete: function(twn:FlxTween)
						{
							spr.kill();
						}
					});
				}
				else
				{
					FlxFlicker.flicker(spr, 1, 0.06, false, false, function(flick:FlxFlicker)
					{
						switch (optionShit[curSelected])
						{
							case 'story_mode': MusicBeatState.switchState(new StoryMenuState());
							case 'freeplay': MusicBeatState.switchState(new FreeplayState());
							case 'credits': MusicBeatState.switchState(new CreditsState());
							case 'options': MusicBeatState.switchState(new options.OptionsState());
							case 'patch': MusicBeatState.switchState(new PatchState());
							case 'soundtest': MusicBeatState.switchState(new SoundTestState());
						}
					});
				}
			});
		}
	}

	function changeItem(huh:Int = 0)
	{
		hscript.call('onChangeItem', [huh]);

		curSelected += huh;

		menuItems.forEach(function(spr:FlxSprite)
		{
			spr.animation.play('idle');
			spr.updateHitbox();

			if (spr.ID == curSelected && curSelected != -1)
			{
				spr.animation.play('selected');
				var add:Float = 0;
				if(menuItems.length > 4) {
					add = menuItems.length * 8;
				}
				camFollow.setPosition(spr.getGraphicMidpoint().x, spr.getGraphicMidpoint().y - add);
				spr.centerOffsets();
			}
		});
	}

	override function beatHit() {
		super.beatHit();

		hscript.call('onBeatHit', [curBeat]);
	}

	override function destroy(){
		super.destroy();
		instance = null;
	}

	public static var seenJoey:Bool = false;
	var names:Array<String> = ['Joey', 'Josephine', 'Uncanny', 'Charlotte', 'Coma', 'Tristan', 'Dracula', 'Patty', 'Robin', 'Pig', 'Samantha', 'Timmy', 'Trudy', 'Guy', 'Zombie', 'Medusa', 'Eric', 'Russell', 'Miss_Fox', 'Derrick', 'Toni', 'Douglas', 'Bob'];
	var thename:String = '';

	inline function getCharacter():String{
		var name:String = 'Joey';

		if(seenJoey) name = names[FlxG.random.int(0,names.length - 1)];

		seenJoey = true;

		thename = name;
		
		return name;
	}
}