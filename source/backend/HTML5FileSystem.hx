package backend;

import openfl.utils.Assets;

/**
 * Browser-side directory view over assets embedded by OpenFL.
 * HTML5 has no unrestricted filesystem access, so these methods never expose
 * arbitrary folders on the user's device.
 */
class HTML5FileSystem
{
	public static function exists(path:String):Bool
	{
		if (path == null || path.length == 0) return false;
		if (Assets.exists(path)) return true;
		return readDirectory(path).length > 0;
	}

	public static function readDirectory(path:String):Array<String>
	{
		var result:Array<String> = [];
		if (path == null || path.length == 0) return result;

		var prefix:String = path;
		if (!prefix.endsWith("/")) prefix += "/";

		for (asset in Assets.list())
		{
			if (!asset.startsWith(prefix)) continue;

			var child:String = asset.substr(prefix.length);
			if (child.length == 0) continue;

			var slash:Int = child.indexOf("/");
			if (slash >= 0) child = child.substr(0, slash);
			if (child.length > 0 && !result.contains(child)) result.push(child);
		}
		return result;
	}

	public static function isDirectory(path:String):Bool
	{
		return readDirectory(path).length > 0;
	}

	public static function createDirectory(path:String):Void
	{
		// Browser pages cannot create arbitrary directories.
	}

	public static function deleteFile(path:String):Void
	{
		// Embedded assets are read-only and browser files aren't exposed by path.
	}
}
