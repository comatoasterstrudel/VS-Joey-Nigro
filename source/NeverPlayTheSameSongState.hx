package;

import flixel.*;
import flixel.system.FlxSound;
import flixel.util.FlxTimer;
import openfl.Assets;

class NeverPlayTheSameSongState extends MusicBeatState
{
	
	var mural:FlxSprite = new FlxSprite();
	
	override function create() 
	{
        new FlxTimer().start(4, function(tmr:FlxTimer){
            var spriteCum:FlxSprite = new FlxSprite().loadGraphic(Paths.image('uncanny', 'joey'));
            spriteCum.setGraphicSize(Std.int(FlxG.width));
            spriteCum.updateHitbox();
            spriteCum.screenCenter();
            add(spriteCum); 
			var fart:FlxSound = new FlxSound().loadEmbedded(Paths.sound('uncanny', 'joey'));
            fart.play();
            new FlxTimer().start(1, function(tmr:FlxTimer){
                
                Sys.exit(0);
            });
        });
    }
}