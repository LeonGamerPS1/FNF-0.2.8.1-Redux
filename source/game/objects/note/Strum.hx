package game.objects.note;

import game.data.note.NoteSkin;
import flixel.addons.effects.FlxSkewedSprite;

class Strum extends FlxSkewedSprite
{
	public var data:Int = 0;
	public var lastSkin(default, null):String = "";
	public var r:Float = 0;

	public function new(data:Int = 0, skin:String = 'funkin')
	{
		super();
		this.data = data;

		load(skin);
	}

	function load(skin:String = 'funkin')
	{
		lastSkin = skin;
		final skin = NoteSkin.getskin(skin);
		switch (skin.type)
		{
			case 'sparrow':
				frames = Paths.getSparrowAtlas(skin.texturePath);
				scale.set(skin.scale, skin.scale);
				antialiasing = skin.antialiasing;

				animation.addByPrefix('grey', skin.animations.strums.grey[data], 24);
				animation.addByPrefix('confirm', skin.animations.strums.confirm[data], 24, false);
				animation.addByPrefix('press', skin.animations.strums.press[data], 24, false);
				updateHitbox();
				playAnim('grey');
		}
	}

	public function playAnim(anim:String = 'grey', force:Bool = true)
	{
		animation.play(anim, force);
		centerOffsets();
		centerOrigin();
	}

	override function update(e:Float)
	{
		if (r != 0)
		{
			r -= e;
			if (r < 0)
			{
				r = 0;
				playAnim('grey');
			}
		}
		super.update(e);
	}
}
