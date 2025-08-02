package editors;

class EditorMusic {
    //lmao
    public function new() {
        shuffleMusic();
    }

    public function shuffleMusic() {
        function funnyLocalThing() {
            switch (FlxG.random.int(0, 1))
            {
                case 0:
                    FlxG.sound.playMusic(Paths.music('the-color-song', 'shared'), 0.5);
                    Conductor.changeBPM(143);
                case 1:
                    FlxG.sound.playMusic(Paths.music('ten-in-the-bed', 'shared'), 0.5);
                    Conductor.changeBPM(108);
            }
            FlxG.sound.music.fadeIn(1, 0, 0.5);
            FlxG.sound.music.onComplete = shuffleMusic;
        }
        funnyLocalThing();
    }

    public function reset() {
        FlxG.sound.music.onComplete = null;
    }
}