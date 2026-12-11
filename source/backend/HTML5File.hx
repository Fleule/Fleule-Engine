package backend;

import haxe.io.Path;
import openfl.net.FileReference;
import openfl.utils.Assets;

/**
 * Browser-side subset of the desktop File API.
 *
 * Reads are limited to assets embedded in Project.xml. Writes initiated by
 * gameplay/editor actions are exported as browser downloads because a web
 * page cannot write to arbitrary paths on the user's computer.
 */
class HTML5File
{
	public static function getContent(path:String):String
	{
		if (path == null || path.length == 0 || !Assets.exists(path)) return null;
		return Assets.getText(path);
	}

	public static function saveContent(path:String, content:String):Void
	{
		if (path == null || content == null) return;

		// Autosaves are transient in the browser build; don't launch a download
		// every time the chart editor's automatic backup timer fires.
		if (path.replace("\\", "/").startsWith("backups/")) return;

		var filename:String = Path.withoutDirectory(path);
		var reference:FileReference = new FileReference();
		reference.save(content, filename);
	}
}
