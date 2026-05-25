package game.data.note;

// The main structural wrapper for your skin configurations
typedef NoteSkinConfig =
{
	var name:String;
	var scale:Float;
	var texturePath:String;
	var sustainPath:String;
	var type:String; // "grid" or "sparrow"
	var antialiasing:Bool;
	@:optional var gridData:GridData;
	@:optional var animations:AnimationData;
}

// Structures specifically for pixel/grid skins (Week 6)
typedef GridData =
{
	var strums:GridStrums;
	var notes:GridNotes;
}

typedef GridStrums =
{
	var gridSize:Array<Int>; // [width, height]
	var grey:Array<Array<Int>>;
	var press:Array<Array<Int>>;
	var confirm:Array<Array<Int>>;
}

typedef GridNotes =
{
	var gridSizeNotes:Array<Int>;
	var gridSizeHolds:Array<Int>;
	var arrow:Array<Array<Int>>;
	var hold:Array<Array<Int>>;
	var end:Array<Array<Int>>;
}

// Structures specifically for Sparrow Texture Atlas skins (Default)
typedef AnimationData =
{
	var strums:SparrowStrums;
	var notes:SparrowNotes;
}

typedef SparrowStrums =
{
	var grey:Array<String>;
	var press:Array<String>;
	var confirm:Array<String>;
}

typedef SparrowNotes =
{
	var arrow:Array<String>;
	var hold:Array<String>;
	var end:Array<String>;
}

class NoteSkin
{
	static var skinCache:Map<String, NoteSkinConfig> = [];

	public static function cacheskin(skinname:String = 'funkin')
	{
		if (skinCache.exists(skinname))
			return;
		final skinPath = Paths.getPath('images/noteSkins/$skinname.json');
		if (!OpenFlAssets.exists(skinPath))
			return;
		var json:NoteSkinConfig = haxe.Json.parse(OpenFlAssets.getText(skinPath));
		if (json.type == 'sparrow')
		{
			Paths.getSparrowAtlas(json.texturePath);
			Paths.getSparrowAtlas(json.sustainPath);
		}
		else
		{
			Paths.graphic(json.texturePath);
			Paths.graphic(json.sustainPath);
		}
		skinCache.set(skinname, json);
	}

	public static function getskin(name = 'funkin')
	{
		cacheskin(name);
		return skinCache.get(name) ?? skinCache.get('funkin');
	}
}
