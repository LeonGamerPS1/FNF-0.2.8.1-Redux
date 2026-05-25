package game.objects.note;

import ui.PreferencesMenu;
import game.data.note.NoteSkin;
import flixel.addons.effects.FlxSkewedSprite;

class NoteObject extends FlxSkewedSprite
{
	public var data:Int = 0;
	public var time:Float = 0;
	public var hit:Bool = false;
	public var canBeHit:Bool = false;
	public var prevNote:NoteObject;
	public var length:Float = 0;

	public function new(data:Int = 0, prevNote:NoteObject, skin:String = 'funkin',isSustainNote:Bool = false)
	{
		super();
		this.data = data;
		this.isSustainNote = isSustainNote;
		this.prevNote = prevNote;

		load(skin);
	}

	function load(skin:String = 'funkin')
	{
		final skin = NoteSkin.getskin(skin);
		scale.set(skin.scale, skin.scale);
		antialiasing = skin.antialiasing;
		switch (skin.type)
		{
			case 'sparrow':
				frames = Paths.getSparrowAtlas(skin.texturePath);
				animation.addByPrefix('arrow', skin.animations.notes.arrow[data], 24);
				animation.addByPrefix('hold', skin.animations.notes.hold[data], 24, false);
				animation.addByPrefix('end', skin.animations.notes.end[data], 24, false);
		}
		if (prevNote != null && isSustainNote)
		{
			playAnim('end');
			updateHitbox();

			if (prevNote.isSustainNote)
			{
				prevNote.playAnim('hold');
				prevNote.updateHitbox();
			}
		}
		updateHitbox();
		playAnim('arrow');
	}

	public function playAnim(anim:String = '', force:Bool = true)
	{
		animation.play(anim, force);
		centerOffsets();
		centerOrigin();
		if(isSustainNote)
			offset.y = origin.y = 0;
	}

	var earlyHitMult:Float = 0.5;
	var lateHitMult = 1;
	var isSustainNote:Bool = false;

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		canBeHit = time
			+ (Conductor.safeZoneOffset * earlyHitMult) <= Conductor.songPosition
				&& time >= Conductor.songPosition - (Conductor.safeZoneOffset * lateHitMult);
	}

	public function getDistance(speed:Float) {
		return (time - Conductor.songPosition) * 0.45 * speed * (PreferencesMenu.getPref('downscroll') ? -1 : 1);
	}
}
