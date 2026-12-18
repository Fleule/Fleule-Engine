package backend;

class ModchartEditorDetector
{
    public static inline var TITLE_MARKER:String = 'LUA Modchart Editor v';
    public static inline var AUTHOR_MARKER:String = '.bakugo';
    public static inline var PSYCH_VERSION:String = '1.0.4';

    public static function isEditorSource(source:String):Bool
    {
        if(source == null) return false;
        return source.indexOf(TITLE_MARKER) >= 0
            && source.indexOf(AUTHOR_MARKER) >= 0;
    }

    public static function versionOverrideFor(source:String, compatEnabled:Bool):Null<String>
    {
        if(!compatEnabled || !isEditorSource(source)) return null;
        return PSYCH_VERSION;
    }
}