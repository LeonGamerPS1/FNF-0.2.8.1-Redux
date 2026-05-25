package game.objects.note;

import flixel.util.FlxSort;
import flixel.math.FlxRect;
import Section.SwagSection;

class Strumline extends FlxGroup
{
	var strums:Array<Strum> = [];
	var SY = 50.0;
	var sX = 100.0;

	public function new(keys:Int = 4, skin:String = 'funkin', sx = 100.0, sY:Float = 50)
	{
		super();
		this.SY = sY;
		this.sX = sx;
		genStrums(keys, skin);
        notes = new FlxTypedGroup<NoteObject>();
        add(notes);
	}

	function genStrums(keys:Int = 4, skin:String = 'funkin')
	{
		while (strums.length > 0)
			popNukeStrum();
		var lel = sX;
		for (i in 0...keys)
		{
			var strum:Strum = new Strum(i, skin);
			strum.x = lel;
			strum.y = SY;
			strums.push(strum);
			add(strum);
			lel += strum.width;
		}
	}

	function popNukeStrum()
	{
		var strum = strums.pop();
		strum.destroy();
		remove(strum, true);
		strum = null;
	}

	var unspawnedNotes:Array<NoteObject> = [];

	public var speed:Float = 1;
	public var isBot:Bool = false;

	// 0 - time  1 - lane (0123,4567 on oppsec, and 4567,0123 respectively) 2 -  hold length
	public function makeNotes(sections:Array<SwagSection>, isPlayer:Bool = false)
	{
		isBot = isPlayer;
		for (section in sections)
		{
			for (noteData in section.sectionNotes)
			{
				var dir:Int = Math.floor(noteData[1] % 4);
				var wasGoodHit = section.mustHitSection;
				if (noteData[1] > 3)
					wasGoodHit = !wasGoodHit;
				if (!wasGoodHit)
					continue;
				var note:NoteObject = new NoteObject(dir, getLastGeneratedNote(), strums[dir % strums.length].lastSkin);
				note.time = noteData[0];
				note.length = noteData[2] is Float ? noteData[2] : 0;
				unspawnedNotes.push(note);

				if (note.length > 0)
				{
					for (shi in 0...Math.floor(note.length / Conductor.stepCrochet))
					{
						var sustain:NoteObject = new NoteObject(dir, getLastGeneratedNote(), strums[dir % strums.length].lastSkin);
						sustain.time = noteData[0] + Conductor.stepCrochet * shi + Conductor.stepCrochet / speed;
						sustain.length = noteData[2] is Float ? noteData[2] : 0;
						unspawnedNotes.push(sustain);
					}
				}
			}
		}
		unspawnedNotes.sort((e, ee) ->
		{
			return Math.floor(e.time - ee.time);
		});
	}

	public function getLastGeneratedNote()
	{
		return unspawnedNotes[unspawnedNotes.length - 1];
	}

	public var notes:FlxTypedGroup<NoteObject>;

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (unspawnedNotes.length > 0)
		{
			var note:NoteObject = unspawnedNotes[0];
			if (note.time <= Conductor.songPosition + 2000 / speed)
			{
				unspawnedNotes.remove(note);
				note.x = strums[note.data].x;
				note.y = strums[note.data].y + ((note.time - Conductor.songPosition) * 0.45 * speed);
				notes.add(note);
				notes.sort(sortNotesByTimeHelper, FlxSort.DESCENDING);
			}
		}
		notes.forEachAlive((note:NoteObject) ->
		{
			var strum = strums[note.data];
			note.x = strum.x;
			note.y = strum.y + note.getDistance(speed);

			if (isBot && Math.abs(note.getDistance(speed)) < 0)
				hitNote(note);
		});
	}

	public function hitNote(note:NoteObject)
	{
        var strum = strums[note.data];
        strum.playAnim('confirm');
        if(isBot)
            strum.r = 0.15;
		note.hit = true;
		removeNote(note);
	}

	public function removeNote(note:NoteObject)
	{
		notes.remove(note, true);
		note.destroy();
	}

	static function recycleClipRect(sprite:FlxSprite, i:Int = 0, i2:Int = 0, f:Float = 0, f2:Float = 0)
	{
		var rect = sprite.clipRect ?? new FlxRect(i, i2, f, f2);
		rect.set(i, i2, f, f2);
		rect.round();
		return rect;
	}

	inline public static function sortNotesByTimeHelper(Order:Int, Obj1:NoteObject, Obj2:NoteObject)
		return FlxSort.byValues(Order, Obj1.time, Obj2.time);
}
