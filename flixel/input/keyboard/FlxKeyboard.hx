package flixel.input.keyboard;

#if FLX_KEYBOARD
import flixel.FlxG;
import flixel.input.FlxInput;
import flixel.system.replay.CodeValuePair;
import flixel.text.FlxInputText;
import openfl.events.KeyboardEvent;

/**
 * Keeps track of what keys are pressed and how with handy Bools or strings.
 * Normally accessed via `FlxG.keys`. Example: `FlxG.keys.justPressed.A`
 */
class FlxKeyboard extends FlxKeyManager<FlxKey, FlxKeyList>
{
	public function new()
	{
		super(FlxKeyList.new);
		
		#if html5
		preventDefaultKeys = [FlxKey.UP, FlxKey.DOWN, FlxKey.LEFT, FlxKey.RIGHT, FlxKey.SPACE, FlxKey.TAB];
		#end
		
		for (code in FlxKey.fromStringMap)
		{
			if (code != FlxKey.ANY && code != FlxKey.NONE)
			{
				var input = new FlxKeyInput(code);
				_keyListArray.push(input);
				_keyListMap.set(code, input);
			}
		}
	}
	
	override function onKeyUp(event:KeyboardEvent):Void
	{
		super.onKeyUp(event);
		
		// Debugger toggle
		#if FLX_DEBUG
		if (FlxG.game.debugger != null
			&& inKeyArray(FlxG.debugger.toggleKeys, event)
			&& enabled
			&& !FlxInputText.globalManager.isTyping)
		{
			FlxG.debugger.visible = !FlxG.debugger.visible;
		}
		#end
	}
	
	override function onKeyDown(event:KeyboardEvent):Void
	{
		super.onKeyDown(event);
		
		// Attempted to cancel the replay?
		#if FLX_RECORD
		if (FlxG.game.replaying
			&& !inKeyArray(FlxG.debugger.toggleKeys, event)
			&& inKeyArray(FlxG.vcr.cancelKeys, event)
			&& !FlxInputText.globalManager.isTyping)
		{
			FlxG.vcr.cancelReplay();
		}
		#end
	}
	
	/**
	 * Adds keys that only some keyboard layouts have when they are first needed.
	 */
	override function getKey(KeyCode:Int):FlxKeyInput
	{
		var key = super.getKey(KeyCode);
		if (key == null && FlxKey.isLayoutKey(KeyCode))
		{
			key = new FlxKeyInput(KeyCode);
			_keyListArray.push(key);
			_keyListMap.set(KeyCode, key);
		}
		return key;
	}
	
	/**
	 * If any keys are not "released",
	 * this function will return an array indicating
	 * which keys are pressed and what state they are in.
	 *
	 * @return	An array of key state data. Null if there is no data.
	 */
	@:allow(flixel.system.replay.FlxReplay)
	function record():Array<CodeValuePair>
	{
		var data:Array<CodeValuePair> = null;
		
		for (key in _keyListArray)
		{
			if (key == null || key.released)
			{
				continue;
			}
			
			if (data == null)
			{
				data = new Array<CodeValuePair>();
			}
			
			data.push(new CodeValuePair(key.ID, key.current));
		}
		
		return data;
	}
	
	/**
	 * Part of the keystroke recording system.
	 * Takes data about key presses and sets it into array.
	 *
	 * @param	Record	Array of data about key states.
	 */
	@:allow(flixel.system.replay.FlxReplay)
	function playback(record:Array<CodeValuePair>):Void
	{
		var i = 0;
		final len = record.length;
		
		while (i < len)
		{
			final keyRecord = record[i++];
			final key = getKey(keyRecord.code);
			key.current = keyRecord.value;
		}
	}
}

typedef FlxKeyInput = FlxInput<FlxKey>;
#end
