package game.modding;

import sys.io.File;
import haxe.Json;
import sys.FileSystem;
import haxe.io.Path;

typedef ModVersion =
{
	var major:Int;
	var minor:Int;
	var patch:Int;
}

typedef ModDependency =
{
	var modID:String;
	var version:ModVersion;
}

typedef ModCredit =
{
	var name:String;
	var icon:String;
	var role:String;
	@:optional var socialURL_Link:String;
}

typedef ModMeta =
{
	var name:String;
	var saveDataName:String;
	var credits:Array<ModCredit>;
	@:optional var url:String;
	var dependencies:Array<ModDependency>;
}

typedef ModStore =
{
	var mod:ModMeta;
	var enabled:Bool;
	var folder:String;
}

class Mods
{
	public static var modstore:Array<ModStore>;

	public static function init(root:String = 'mods')
	{
		modstore = [];
		
	}

	public static function getActiveMods():Array<ModStore>
	{
		return modstore;
	}

	public static function isModActive(modstore:ModStore)
	{
		return false;
	}
}
