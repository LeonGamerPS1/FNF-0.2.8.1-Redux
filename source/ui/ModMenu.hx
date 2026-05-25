package ui;

import ui.OptionsState.Page;
import openfl.display.BitmapData;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import game.modding.Mods;
import flixel.FlxG;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class ModMenu extends ui.OptionsState.Page
{
	var items:FlxTypedGroup<ModMenuItem>;

	var curSelected:Int = 0;

	public function new():Void
	{
		super();

		items = new FlxTypedGroup<ModMenuItem>();
		add(items);

		refreshModList();
		select();
	}

	function select(change:Int = 0)
	{
		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);

		curSelected += change;

		if (curSelected < 0)
			curSelected = items.length - 1;
		if (curSelected >= items.length)
			curSelected = 0;
		for (i in 0...items.members.length)
		{
			var item = items.members[i];
			item.targetY = i - curSelected;

			if (item.targetY == 0)
				item.alpha = 1;
			else
				item.alpha = 0.6;
		}
	}

	override function update(elapsed:Float)
	{
		if (FlxG.keys.justPressed.R)
			refreshModList();
		if (controls.UI_UP_P)
			select(-1);
		if (controls.UI_DOWN_P)
			select(1);
		if(controls.ACCEPT) {
			if(items.length == 0)
				return;
				FlxG.sound.play(Paths.sound('confirmMenu'), 0.4);
				items.members[curSelected].modEnabled = !items.members[curSelected].modEnabled;
		}
		super.update(elapsed);
	}

	inline static var MOD_PATH = "./mods";

	private function refreshModList():Void
	{
		Mods.init();
		for(item in items)
			item.destroy();
		items.clear();
		spawnItems();
		select();
	}

	var _lastItem = null;

	function spawnItems()
	{
		var i = 0;
		for (mod in Mods.modstore)
		{
			var item:ModMenuItem = new ModMenuItem(mod.folder, this);
			item.daMod = mod;
			item.y = (70 * i) + 30;
			item.modEnabled = item.daMod.enabled;
			item.targetY = i;
					@:privateAccess
			insert(0,item.box);
			items.add(item);
			i++;
		}
	
		if (items.length == 0)
		{
			_lastItem?.destroy();
			remove(_lastItem, true);
			var item:FlxText = new FlxText(0, 0, 'No mods Found \n(Press R to reload after adding or removing a mod)');
			_lastItem = item;
			item.borderSize = 1.2;
			item.borderQuality = 1;
			item.borderStyle = OUTLINE;
			item.size = 25;
			item.borderColor = 0xFF000000;
			item.font = Paths.font('vcr.ttf');
			item.screenCenter();
		
			add(item);
		}
	}
}

class ModMenuItem extends Alphabet
{
	public var modEnabled:Bool = false;
	public var daMod:ModStore;
	public var box:FlxSprite;
	public var icon:FlxSprite;

	public function new(str:String,page:Page)
	{
		super(0, 0, str, true);
		isMenuItem = true;
		box = new FlxSprite();
		box.makeGraphic(1,1,0x81000000);
		
		
		icon = new FlxSprite(0,0,BitmapData.fromFile('mods/$str/icon.png'));
		page.add(icon);
		icon.offset.set();
		icon.centerOrigin();
		g = page;


	}

	override function update(elapsed:Float)
	{
		if (modEnabled)
			alpha = 1;
		else
			alpha = 0.5;
		icon.x = x + 16 + width;
		icon.y = y + height / 2 - icon.height / 2;
		icon.alpha = alpha;
		box.setPosition(x - 6, y - 6 - icon.height / 2);
		box.setGraphicSize(width + 16 + icon.width + 6,height + 6 + icon.height / 2);
		box.updateHitbox();
		if (daMod.enabled != modEnabled)
		{
			Reflect.setField(FlxG.save.data, daMod.mod.saveDataName, modEnabled);
			daMod.enabled = modEnabled;
		}

		super.update(elapsed);
	}

	var g = null;
	override function destroy() {
		icon.graphic?.destroy();
		box.destroy();
		icon.destroy();
		g.remove(icon, true);
		g.remove(box, true);
		super.destroy();
	}
}
