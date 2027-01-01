package flixel.input.keyboard;

import massive.munit.Assert;

class FlxKeyTest extends FlxTest
{
	@Before
	function before() {}
	
	@Test
	function testNone():Void
	{
		Assert.isTrue(FlxG.keys.pressed.NONE);
	}
	
	@Test
	function testAny():Void
	{
		Assert.isFalse(FlxG.keys.pressed.ANY);
	}
	
	@Test
	function testLayoutKeys():Void
	{
		Assert.areEqual("ş", (0x1015F : FlxKey).toString());
		Assert.areEqual(0x1015F, (FlxKey.fromString("ş") : Int));
		Assert.isTrue(FlxG.keys.checkStatus(0x1015F, RELEASED));
	}
}
