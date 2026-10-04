function onCreate()
    -- Create Watermark
    makeLuaText('watermark', songName .. " - Fleule Engine v0.1.1-pre1", 0, 4.4, 690.5);
    setTextSize('watermark', 17);
    addLuaText('watermark');

    -- Reposition if Downscroll is on
    if downscroll then
        setProperty('watermark.y', 145)
    end
end