package substates;

import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import haxe.Http;
import haxe.Json;

import states.MainMenuState;

class OutdatedSubState extends MusicBeatSubstate
{
	var leftState:Bool = false;

	var bg:FlxSprite;
	var warnText:FlxText;

	var currentVersion:String;
	var latestVersion:String = null;

	override function create()
	{
		super.create();

		currentVersion = MainMenuState.psychEngineVersion;

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.scrollFactor.set();
		bg.alpha = 0.0;
		add(bg);

		warnText = new FlxText(0, 0, FlxG.width,
			'Checking for Fleule Engine updates...',
			32);
		warnText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, CENTER);
		warnText.scrollFactor.set();
		warnText.screenCenter(Y);
		warnText.alpha = 0.0;
		add(warnText);

		FlxTween.tween(bg, {alpha: 0.8}, 0.6, {ease: FlxEase.sineIn});
		FlxTween.tween(warnText, {alpha: 1.0}, 0.6, {ease: FlxEase.sineIn});

		checkForUpdates();
	}

	function checkForUpdates():Void
	{
		var http = new Http(
			"https://fleule.github.io/Fleule-Engine-Updates/version.json"
		);

		http.onData = function(data:String)
		{
			try
			{
				var info:Dynamic = Json.parse(data);
				latestVersion = Std.string(info.version).trim();

				trace("Fleule Engine - Current version: " + currentVersion);
				trace("Fleule Engine - Latest version: " + latestVersion);

				if(latestVersion != currentVersion)
				{
					showOutdatedWarning();
				}
				else
				{
					close();
				}
			}
			catch(e:Dynamic)
			{
				trace("Could not read Fleule Engine update information.");
				close();
			}
		};

		http.onError = function(error:String)
		{
			trace("Fleule Engine update check failed: " + error);
			close();
		};

		http.request();
	}

	function showOutdatedWarning():Void
	{
		warnText.text =
			'Sup bro, looks like you\'re running an outdated version of\n' +
			'Fleule Engine ($currentVersion)\n' +
			'-----------------------------------------------\n' +
			'Press ENTER to update to the latest version $latestVersion\n' +
			'Press ESCAPE to proceed anyway.\n' +
			'-----------------------------------------------\n' +
			'Thank you for using the Engine!';

		warnText.screenCenter(Y);
	}

	override function update(elapsed:Float)
	{
		if(!leftState && latestVersion != null)
		{
			if(controls.ACCEPT)
			{
				leftState = true;
				CoolUtil.browserLoad(
					"https://github.com/Fleule/Fleule-Engine/releases"
				);
			}
			else if(controls.BACK)
			{
				leftState = true;
			}

			if(leftState)
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));

				FlxTween.tween(bg, {alpha: 0.0}, 0.9, {
					ease: FlxEase.sineOut
				});

				FlxTween.tween(warnText, {alpha: 0}, 1, {
					ease: FlxEase.sineOut,
					onComplete: function(twn:FlxTween)
					{
						FlxG.state.persistentUpdate = true;
						close();
					}
				});
			}
		}

		super.update(elapsed);
	}
}