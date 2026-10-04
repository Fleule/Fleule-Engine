luaDebugMode = true

local modFolderName = "Custom Pause By Mega v2.2"

-- for select option
local selectTime = .25
local settingsSelectTime = .8

local closeTime = .7
local openTime = .4
--------------------------

local isCustomPaused = false

local selectedOption = 1
local OptionsSelect = 1
local soundBPM = 0

local SettingsChanged = false

local SettingsIsLoaded = false

local canEnter = false
local enterCooldown = 1

local textYOffset = 0
local textYOffsetTween = 75 -- how much the text moves when you select it (for tweening)
local offsetBetweenText = 150 -- how much space is between each text

local settingsTextYOffset = -75
local settingsOffsetBetweenText = 65

local TweenAnimationsForTexts = true -- DO NOT CHANGE

local settingsFont = "Settings.ttf"

local difficultyOffsetY = -120

local updateUrl = "https://raw.githubusercontent.com/Mega22223/custom-pause-ver/main/version.txt" -- if you want to change the mod, you can change the version.txt file to update the version, just make sure to update the version in the code too, and if you want to hide the update icon, just change the "hide_update_icon" setting to true

local currentVersion = "2.2"
local newVersion = ""

local isUpdateAvailable = false

local BPMTable = { -- <<< BPM TABLE (add your custom music here)
    ["None"] = 120,
    ["Breakfast (Pico)"] = 165,
    ["Breakfast"] = 160,
    ["Freaky Menu"] = 102,
    ["Tea time"] = 120,
    ["Stay Funky"] = 180,
    ["Menu (Indie Cross)"] = 117,
    ["Freeplay Random"] = 145,
    ["Breakfast (Pixel)"] = 160,
    ["Girlfriends Ringtone"] = 160
}

-- Pause settings

local Options = {
    ["Resume"] = {["CorrectPlace"] = 1,["Scale"] = {.8,.8},["OffsetX"] = 25,["OffsetXTween"] = 150,["OffsetYTween"] = 0},
    ["Restart"] = {["CorrectPlace"] = 2,["Scale"] = {.7,.7},["OffsetX"] = 15,["OffsetXTween"] = 150,["OffsetYTween"] = 0},
    ["Settings"] = {["CorrectPlace"] = 3,["Scale"] = {.7,.7},["OffsetX"] = 15,["OffsetXTween"] = 125,["OffsetYTween"] = 0},
    ["Difficulty"] = {["CorrectPlace"] = 4,["Scale"] = {.8,.8},["OffsetX"] = 5,["OffsetXTween"] = 90,["OffsetYTween"] = -10},
    ["ChartEditor"] = {["CorrectPlace"] = 5,["Scale"] = {.6,.6},["OffsetX"] = 0,["OffsetXTween"] = 175,["OffsetYTween"] = 0},
    ["Exit"] = {["CorrectPlace"] = 6,["Scale"] = {.8,.8},["OffsetX"] = 15,["OffsetXTween"] = 225,["OffsetYTween"] = -20},
}

local OptionsSlightlyModified = {
    ["Resume"] = {["CorrectPlace"] = 1,["Scale"] = {.9,.9},["OffsetX"] = 450,["OffsetXTween"] = 150,["OffsetYTween"] = 0},
    ["Restart"] = {["CorrectPlace"] = 2,["Scale"] = {.8,.8},["OffsetX"] = 450,["OffsetXTween"] = 150,["OffsetYTween"] = 0},
    ["Settings"] = {["CorrectPlace"] = 3,["Scale"] = {.8,.8},["OffsetX"] = 450,["OffsetXTween"] = 125,["OffsetYTween"] = 0},
    ["Difficulty"] = {["CorrectPlace"] = 4,["Scale"] = {.9,.9},["OffsetX"] = 450,["OffsetXTween"] = 90,["OffsetYTween"] = -10},
    ["ChartEditor"] = {["CorrectPlace"] = 5,["Scale"] = {.7,.7},["OffsetX"] = 450,["OffsetXTween"] = 175,["OffsetYTween"] = 0},
    ["Exit"] = {["CorrectPlace"] = 6,["Scale"] = {.9,.9},["OffsetX"] = 450,["OffsetXTween"] = 225,["OffsetYTween"] = -20},
}

--------------------------------

-- 1 settings text 2 description 3 order 4 hide checkmark (true/false)

local OptionsSettings = {
    ["Middlescroll"] = {"MIDDLESCROLL","If enabled, your notes get centered.",1,false},
    ["Downscroll"] = {"DOWNSCROLL","If enabled, notes go Down instead of Up, simple enough.",2,false},
    ["Ghost Tapping"] = {"GHOST TAPPING","If enabled, you won't get misses from pressing keys while there are no notes able to be hit.",3,false},
    ["Open Full Settings"] = {"OPEN FULL SETTINGS","Not satisfied with the mini version of the settings? Then check out the full version!",4,true},
    ["Exit"] = {"EXIT","Just exit. You can also exit by pressing backspace or escape on your keyboard.",5,true}
}

local SocialStock = {
    ["discord"] = 1, ["gamebanana"] = 2, ["x"] = 3
}

local SettingsOptionsYOffset = 75

local IsPaused = false
local InSettings = false
local InDifficulty = false

local canEnterDifficulty = false

local canSelectOption = false

local DifficultyCount = 0
local DifficultySelect = 1

local difficultyChanged = false

local canOpenSocialStock = true
local socialStockOpenned = false

function onPause()
    openCustomSubstate("Custom Pause", true)
    setPropertyFromClass('flixel.FlxG', 'mouse.visible', true)
    canEnter = true
    canSelectOption = true
    return Function_Stop
end

function onCustomSubstateCreate(name)
    if name == "Custom Pause" then openSubstate() end
end

local maxOptionSelect = 0
local maxOptionSelectSettings = 0

local difficultys = 0

function onCreate()
    if getModSetting("Style", modFolderName) == "Slightly modified" then
        Options = OptionsSlightlyModified
        offsetBetweenText = 175
        textYOffsetTween = 100
        textYOffset = 0
    end

    local songDifficulties = getPropertyFromClass("backend.Difficulty", "list")
    for _ in pairs(Options) do 
        maxOptionSelect = maxOptionSelect + 1
    end
    for _ in pairs(OptionsSettings) do
        maxOptionSelectSettings = maxOptionSelectSettings + 1
    end
    for _ in pairs(songDifficulties) do
        DifficultyCount = DifficultyCount + 1
    end
end

function openSubstate(onlyTweens,canRunTimer)
    SettingsChanged = false
    isPaused = true
    selectedOption = 1
    OptionsSelect = 1
    local opponentIconName = getProperty('dad.healthIcon')

    -- Music

    if not onlyTweens then
        socialStockOpenned = false
        playSound("cancelMenu", 0.7)

        if getModSetting("Music_on_pause", modFolderName) ~= "None" then
            playSound("pauseMusic/" .. getModSetting("Music_on_pause", modFolderName), 0,"pauseMusic")
            soundFadeIn("pauseMusic", .5, 0, .4)
        end
        soundBPM = BPMTable[getModSetting("Music_on_pause", modFolderName)]

        -- bg

        makeLuaSprite("background","pauseMenu/Backgrounds/"..getModSetting("Pause_bg_color", modFolderName),-1750,-215)

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            scaleObject("background", 1.3, 1.3)
            setObjectCamera("background", "other")
            setProperty("background.angle", 15)
            addLuaSprite("background")
            setObjectOrder("background",  getObjectOrder("background") * 0)
            setProperty("background.alpha", 1)
        else
            scaleObject("background", 1, 1)
            setProperty("background.x",0)
            setProperty("background.y",0)
            setObjectCamera("background", "other")
            setProperty("background.angle", 0)
            addLuaSprite("background")
            setObjectOrder("background",  getObjectOrder("background") * 0)
            setProperty("background.alpha", 0)
        end

        -- black bg

        makeLuaSprite("black", "", 0, 0)
        makeGraphic("black", 1280, 720, "000000")
        setObjectCamera("black", "other")
        addLuaSprite("black", true)
        setObjectOrder("black", 0)
        setProperty("black.alpha", 0)

        -- black line for bg

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaSprite("blackLine", "", 0, 0)
            makeGraphic("blackLine", 30, 1280, "000000")
            setObjectCamera("blackLine", "other")
            addLuaSprite("blackLine", true)
            setObjectOrder("blackLine", 1)
            setProperty("blackLine.x", -125)
            setProperty("blackLine.y", -40)
            setProperty("blackLine.angle", 15)
            setObjectOrder("blackLine", 2)
        end

        -- Disk

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeAnimatedLuaSprite("Disk", "pauseMenu/Disk", 0, 0)
            addAnimationByPrefix("Disk", "Disk start", "disk", 24, true)

            setObjectCamera("Disk", "other")
            setProperty("Disk.alpha", 0)
            addLuaSprite("Disk", true)
            setObjectOrder("Disk", 4)
            scaleObject("Disk", 1.4, 1.4)

            setProperty("Disk.x", 540)
            setProperty("Disk.y", 360)
        else
            makeAnimatedLuaSprite("Disk", "pauseMenu/Disk", 0, 0)
            addAnimationByPrefix("Disk", "Disk start", "disk", 24, true)

            setObjectCamera("Disk", "other")
            setProperty("Disk.alpha", 0)
            addLuaSprite("Disk", true)
            setObjectOrder("Disk", 4)
            scaleObject("Disk", 1.4, 1.4)

            setProperty("Disk.x", -5)
            setProperty("Disk.y", 650)
        end

        -- icon
        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaSprite("OpponentIcon", "icons/icon-" .. opponentIconName, 100, 100)
            loadGraphic("OpponentIcon", "icons/icon-" .. opponentIconName, 150, 150)
            setObjectCamera("OpponentIcon", "other")
            setObjectOrder("OpponentIcon",getObjectOrder("OpponentIcon") +  7)
            setProperty("OpponentIcon.x", 660)
            addLuaSprite("OpponentIcon", true)
            setProperty("OpponentIcon.y", 700)
        else
            makeLuaSprite("OpponentIcon", "icons/icon-" .. opponentIconName, 100, 100)
            loadGraphic("OpponentIcon", "icons/icon-" .. opponentIconName, 150, 150)
            setObjectCamera("OpponentIcon", "other")
            setObjectOrder("OpponentIcon", getObjectOrder("OpponentIcon") +  7)
            setProperty("OpponentIcon.x", 115)
            addLuaSprite("OpponentIcon", true)
            setProperty("OpponentIcon.y", 700)
        end

        -- white line for bg

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaSprite("whiteLine", "", 0, 0)
            makeGraphic("whiteLine", 30, 1280, "FFFFFF")
            setObjectCamera("whiteLine", "other")
            addLuaSprite("whiteLine", true)
            setObjectOrder("whiteLine", 1)
            setProperty("whiteLine.x", -100)

            setProperty("whiteLine.y", -40)
            setProperty("whiteLine.angle", 15)
            setObjectOrder("whiteLine", 2)
        else
            makeLuaSprite("whiteLine", "", 0, 0)
            makeGraphic("whiteLine", 1280, 5, "FFFFFF")
            setObjectCamera("whiteLine", "other")
            addLuaSprite("whiteLine", true)
            setObjectOrder("whiteLine", 6)

            setProperty("whiteLine.y", 250)
            setProperty("whiteLine.x", -237)
            setProperty("whiteLine.angle", 90)
            setObjectOrder("whiteLine", 2)

            setProperty("whiteLine.alpha",0)
        end

        -- black line for Song Text
        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaSprite("blackLineSong", "", 0, 0)
            makeGraphic("blackLineSong", 1280, 80, "000000")
            setObjectCamera("blackLineSong", "other")
            addLuaSprite("blackLineSong", true)
            setObjectOrder("blackLineSong", 1)
            setProperty("blackLineSong.x", 0)
            setProperty("blackLineSong.y", 510)
            setProperty("blackLineSong.alpha", 0)
            setObjectOrder("blackLineSong", 1)
        else
            makeLuaSprite("blackLineSong", "", 0, 0)
            makeGraphic("blackLineSong", 400, 720, "000000")
            setObjectCamera("blackLineSong", "other")
            addLuaSprite("blackLineSong", true)
            setObjectOrder("blackLineSong", 1)
            setProperty("blackLineSong.alpha", 0)
            setObjectOrder("blackLineSong", 2)

            makeLuaSprite("blackBgUp", "", 0, 0)
            makeGraphic("blackBgUp", 400, 120, "08122e")
            setObjectCamera("blackBgUp", "other")
            addLuaSprite("blackBgUp", true)
            setObjectOrder("blackBgUp", 1)
            setProperty("blackBgUp.alpha", 0)
            setObjectOrder("blackBgUp", 4)
        end

        -- Title song text

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaText("TitleSongText", songName, 400, 0, 150)
            setTextSize("TitleSongText", 25)
            setObjectCamera("TitleSongText", "other")
            setProperty("TitleSongText.alpha", 0)
            setProperty("TitleSongText.y", 400)
            setProperty("TitleSongText.x", 830)
            addLuaText("TitleSongText", true)
            setObjectOrder("TitleSongText", 2)
        else
            makeLuaText("TitleSongText", songName, 400, 0, 150)
            setTextSize("TitleSongText", 25)
            setObjectCamera("TitleSongText", "other")
            setProperty("TitleSongText.alpha", 0)
            setProperty("TitleSongText.y", 0)
            setProperty("TitleSongText.x", 0)
            addLuaText("TitleSongText", true)
            setObjectOrder("TitleSongText", 5)
            setTextFont("TitleSongText", settingsFont)
        end

        -- Difficuilty text

        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            makeLuaText("DifficultyTextUp", "Difficulty: " .. difficultyName, 400, 0, 150)
            setTextSize("DifficultyTextUp", 25)
            setProperty("DifficultyTextUp.x", 800)
            setObjectCamera("DifficultyTextUp", "other")
            setProperty("DifficultyTextUp.alpha", 0)
            setProperty("DifficultyTextUp.y", 80)
            addLuaText("DifficultyTextUp", true)
            setObjectOrder("DifficultyTextUp", 2)
        else
            makeLuaText("DifficultyTextUp", "Difficulty: " .. difficultyName, 400, 0, 150)
            setTextSize("DifficultyTextUp", 30)
            setProperty("DifficultyTextUp.x", 70)
            setObjectCamera("DifficultyTextUp", "other")
            setProperty("DifficultyTextUp.alpha", 0)
            setProperty("DifficultyTextUp.y", 80)
            addLuaText("DifficultyTextUp", true)
            setObjectOrder("DifficultyTextUp", 5)
            setTextFont("DifficultyTextUp", settingsFont)
        end

        --check update button

        if not getModSetting("hide_update_icon", modFolderName) then
            makeAnimatedLuaSprite("checkUpdate", "pauseMenu/checkUpdate", 1225, 600)
            addAnimationByPrefix("checkUpdate", "update", "update", 24, true)

            setObjectCamera("checkUpdate", "other")
            setProperty("checkUpdate.alpha", 0)
            addLuaSprite("checkUpdate", true)
            setObjectOrder("checkUpdate", getObjectOrder("checkUpdate") + 9999)
            scaleObject("checkUpdate", .4, .4)
        end
        -- social stock

        if not getModSetting("hide_social_stock_icon", modFolderName) then
            makeAnimatedLuaSprite("socialStock", "pauseMenu/SocialStock/open", 1020, 820)
            addAnimationByPrefix("socialStock", "open", "open", 24, true)

            addLuaSprite("socialStock", true)
            setObjectCamera("socialStock", "other")
            setProperty("socialStock.alpha", 0)
            setObjectOrder("socialStock", getObjectOrder("socialStock") + 9999)
            scaleObject("socialStock", .8, .8)
        end

        if getModSetting("Style", modFolderName) == "Slightly modified" then
            makeLuaSprite("mainTextBg", "")
            makeGraphic("mainTextBg", 1280, 140, "FFFFFF")
            setObjectCamera("mainTextBg", "other")
            addLuaSprite("mainTextBg")
            setObjectOrder("mainTextBg", 4)
            setProperty("mainTextBg.x", 0)
            setProperty("mainTextBg.y", 0)
            setProperty("mainTextBg.alpha", 0)
            setObjectOrder("mainTextBg", 1)
        end

        if getModSetting("Style", modFolderName) == "Slightly modified" then
            makeLuaSprite("bgTiles", "pauseMenu/bgTiles", 0, 0)
            addLuaSprite("bgTiles")
            setObjectCamera("bgTiles", "other")
            setObjectOrder("bgTiles",2)
            setProperty("bgTiles.alpha", 0)
            scaleObject("bgTiles", .7, .7)
            setProperty("bgTiles.x", -1470)

            makeLuaSprite("bgTiles2", "pauseMenu/bgTiles", 0, 0)
            addLuaSprite("bgTiles2")
            setObjectCamera("bgTiles2", "other")
            setObjectOrder("bgTiles2",2)
            setProperty("bgTiles2.alpha", 0)
            scaleObject("bgTiles2", .7, .7)

            doTweenX("bgTilesTween", "bgTiles", 0, 10, "linear")
            doTweenX("bgTiles2Tween", "bgTiles2", 1470, 10, "linear")
        end

        --------------------
    end
     -- omg new system

    for Option,number in pairs(Options) do
        if number["OffsetX"] == nil then
            number["OffsetX"] = 15
        end

        if not onlyTweens then
            if getModSetting("Style",modFolderName) == "Slightly modified" then
                makeAnimatedLuaSprite(Option.."Text","pauseMenu/Styles/New/"..Option,-100,0)
            else
                makeAnimatedLuaSprite(Option.."Text","pauseMenu/Styles/"..getModSetting("Style",modFolderName).."/"..Option,-100,0)
            end
        end
        addAnimationByPrefix(Option.."Text",Option.." Select",Option.." Select",24,true)
        addAnimationByPrefix(Option.."Text",Option.." Unselect",Option.." Unselect",24,true)

        if getModSetting("Style",modFolderName) ~= "Slightly modified" then
            setProperty(Option.."Text.y",-400)
            setProperty(Option.."Text.x", number["OffsetX"])
        else
            setProperty(Option.."Text.y",-500)
            setProperty(Option.."Text.x",500)
        end
        setProperty(Option.."Text.alpha",0)


        if number["Scale"] ~= nil then
            scaleObject(Option.."Text",number["Scale"][1],number["Scale"][2])
        else
            scaleObject(Option.."Text",.6,.6)
        end

        setObjectCamera(Option.."Text","other")

        insertToCustomSubstate(Option.."Text")
        setObjectOrder(Option.."Text",getObjectOrder(Option.."Text") + 5)

        doTweenAlpha(Option.."TextAlphaOn",Option.."Text",1,1,"circOut")

        if number == 1 then
            playAnim(Option.."Text",Option.." Select",true)
        else
            playAnim(Option.."Text",Option.." Unselect",true)
        end
    end

    insertToCustomSubstate("PauseMenuText")
    insertToCustomSubstate("OpponentIcon")
    insertToCustomSubstate("background")
    insertToCustomSubstate("black")
    insertToCustomSubstate("blackLine")
    insertToCustomSubstate("whiteLine")
    insertToCustomSubstate("checkUpdate")
    insertToCustomSubstate("socialStock")

    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        insertToCustomSubstate("bgTiles")
        insertToCustomSubstate("bgTiles2")
        insertToCustomSubstate("mainTextBg")
    end

    -- tweens

    if not getModSetting("hide_social_stock_icon", modFolderName) then
        doTweenY("socialStockYOpen","socialStock",620,0.4,"circOut")
        doTweenAlpha("socialStockAlphaIn", "socialStock", 1, 0.4, "sineIn")
    end

    if not getModSetting("hide_update_icon", modFolderName) then
        doTweenX("checkUpdateXIn","checkUpdate",1125,0.4,"circOut")
        doTweenAlpha("checkUpdateAlphaIn", "checkUpdate", 1, 0.4, "sineIn")
    end

    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenAlpha("DiskAlphaIn", "Disk", 1, openTime, "sineIn")
        doTweenY("DiskYTween", "Disk", 360, openTime, "backOut")
        doTweenAlpha("blackAlphaIn", "black", .4, openTime, "sineIn")
    else
        doTweenAlpha("DiskAlphaIn", "Disk", 1, openTime, "sineIn")
        doTweenY("DiskYTween", "Disk", 300, openTime, "backOut")
        doTweenAlpha("blackAlphaIn", "black", .4, openTime, "sineIn")    
    end

    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenX("blackLineX", "blackLine", 490, openTime, "circOut")
        doTweenX("whiteLineX", "whiteLine", 505, openTime, "circOut")
    else
        doTweenAlpha("whiteLineAplhaIn","whiteLine",.8,openTime,"sineIn")
    end


    if getModSetting("Style",modFolderName) ~= "Slightly modified" then
        doTweenX("bgIn", "background", -1100, openTime, "circOut")
        doTweenY("bgInY","background", -230, openTime, "circOut")
    end

    doTweenAlpha("OpponentIconIn", "OpponentIcon", 1, openTime, "sineIn")

    -- doTweenX("OpponentXIn", "OpponentIcon", 890, 0.4, "circOut")
    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenY("OpponentYIn", "OpponentIcon", 485, openTime, "circOut")
    else
        doTweenY("OpponentYIn", "OpponentIcon", 425, openTime, "backOut")
    end

    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenAlpha("DifficultyTextUpAlphaIn", "DifficultyTextUp", 1, openTime, "sineIn")
        doTweenX("DifficultyTextUpXIn", "DifficultyTextUp", 920, openTime, "circOut")
        doTweenY("DifficultyTextUpYIn", "DifficultyTextUp", 20, openTime, "circOut")
    else
        doTweenAlpha("DifficultyTextUpAlphaIn", "DifficultyTextUp", 1, openTime, "sineIn")
        doTweenX("DifficultyTextUpXIn", "DifficultyTextUp", 0, openTime, "circOut")
        doTweenY("DifficultyTextUpYIn", "DifficultyTextUp", 20, openTime, "circOut")
    end
    
    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenAlpha("TitleSongTextAlphaIn", "TitleSongText", 1, openTime, "sineIn")
        doTweenY("TitleSongTextYIn", "TitleSongText", 540, openTime, "circOut")
    else
        doTweenAlpha("TitleSongTextAlphaIn", "TitleSongText", 1, openTime, "sineIn")
        doTweenY("TitleSongTextYIn", "TitleSongText", 65, openTime, "circOut")       
    end

    if getModSetting("Style", modFolderName) == "Slightly modified" then
        doTweenAlpha("bgTilesAlphaIn", "bgTiles", .2, openTime, "sineIn")
        doTweenAlpha("bgTiles2AlphaIn", "bgTiles2", .2, openTime, "sineIn")

        doTweenAlpha("mainTextBgAlphaIn","mainTextBg",.8,openTime,"sineIn")
    end

    doTweenAlpha("blackLineSongAlphaOut", "blackLineSong", 1, openTime, "sineIn")
    if getModSetting("Style",modFolderName) == "Slightly modified" then
        doTweenAlpha("blackBgUpAlphaIn","blackBgUp",1,openTime,"sineIn")
    end

    local beatDuration = 60 / soundBPM

    if not canRunTimer or canRunTimer == nil then
        runTimer("beatTimer", beatDuration, 0)
    end

    TweenAnimationsForTexts = getModSetting("Pause_text_anims", modFolderName)

    SelectOption(selectedOption,openTime)
end

function closeSubstate(exitSoundOrRestart,forSettings)
    isPaused = false
    canSelectOption = false

    for Option,number in pairs(Options) do
        if getModSetting("Style", modFolderName) ~= "Slightly modified" then
            doTweenX(Option.."TextTweenXOut",Option.."Text",-650,closeTime,"backIn")
            doTweenAlpha(Option.."TextTweenAlphaOut",Option.."Text",0,closeTime,"backIn")
        else
            doTweenY(Option.."TextTweenXOut",Option.."Text",750,closeTime,"backIn")
            doTweenAlpha(Option.."TextTweenAlphaOut",Option.."Text",0,closeTime,"sineIn")
        end
    end

    if getModSetting("Style", modFolderName) ~= "Slightly modified" then
        doTweenX("blackLineX", "blackLine", -200, closeTime, "backIn")
        doTweenX("whiteLineX", "whiteLine", -185, closeTime, "backIn")
    else
        doTweenAlpha("whiteLineAplhaOut","whiteLine",0,closeTime,"sineIn")

        doTweenAlpha("bgTilesAlphaOut", "bgTiles", 0, closeTime, "sineIn")
        doTweenAlpha("bgTiles2AlphaOut", "bgTiles2", 0, closeTime, "sineIn")

        doTweenAlpha("mainTextBgAlphaOut", "mainTextBg", 0, closeTime, "sineIn")
        doTweenAlpha("DifficultyTextUpAlphaOut", "DifficultyTextUp", 0, closeTime, "sineIn")
        doTweenAlpha("blackBgUpAlphaOut","blackBgUp",0,closeTime,"sineIn")
    end

    doTweenY("OpponentYOut", "OpponentIcon",getProperty("OpponentIcon.y") + 350, closeTime, "backIn")
    doTweenY("DiskTween", "Disk", getProperty("Disk.y") + 350, closeTime, "backIn")

    doTweenAlpha("blackAlphaOut", "black", 0, closeTime, "sineIn")

    doTweenAlpha("OpponentIconAlphaOut", "OpponentIcon", 0, closeTime, "sineIn")
    doTweenAlpha("DiskAlphaOut", "Disk", 0, closeTime, "sineIn")

    doTweenAlpha("blackLineSongAlphaOut", "blackLineSong", 0, closeTime, "sineIn")

    doTweenX("bgOut", "background", -1750, closeTime, "backIn")
    doTweenY("bgOutY", "background", -215, closeTime, "backIn")

    doTweenAlpha("TitleSongTextAlphaOut", "TitleSongText", 0, closeTime, "sineIn")


    if not forSettings then
        setPropertyFromClass('flixel.FlxG', 'mouse.visible', false)
        soundFadeOut("pauseMusic", .4, 0)
        cancelTimer("beatTimer")
        runTimer("closeSubstate", closeTime)

        if not getModSetting("hide_social_stock_icon", modFolderName) then
            doTweenAlpha("socialStockAlphaOut", "socialStock", 0, closeTime, "sineIn")
        end
        if not getModSetting("hide_update_icon", modFolderName) then
            doTweenAlpha("checkUpdateAlphaOut", "checkUpdate", 0, closeTime, "sineIn")
        end
    end

    if socialStockOpenned then
        socialStockOpenned = false
        closeSocialStock()
    end
end

function SelectOption(SelectedNumber,time)
    if time == nil then
        time = selectTime
    end
    for Option,number in pairs(Options) do
        if number["CorrectPlace"] == SelectedNumber then
            if getProperty(Option.."Text.animation.curAnim.name") ~= Option.." Select" then
                playAnim(Option.."Text",Option.." Select",true)
            end

            if number["OffsetXTween"] ~= nil then
                number["OffsetXTween"] = number["OffsetXTween"] 
            else
                number["OffsetXTween"] = 100
            end

            if number["OffsetYTween"] ~= nil then
                number["OffsetYTween"] = number["OffsetYTween"]
            else
                number["OffsetYTween"] = 0
            end
            if getModSetting("Pause_text_anims",modFolderName) == true then
                doTweenX(Option.."TextTweenXIn",Option.."Text",number["OffsetX"] + number["OffsetXTween"] ,time,"quintOut")
            end

            if getModSetting("Scale_text_anims",modFolderName) then
                doTweenX(Option.."TextScaleXIn",Option.."Text.scale",number["Scale"][1] + .1,time,"quintOut")
                doTweenY(Option.."TextScalaeYIn",Option.."Text.scale",number["Scale"][2] + .1,time,"quintOut")
            end

            if getModSetting("Style", modFolderName) == "Slightly modified" then
                doTweenY("mainTextBgTweenIn","mainTextBg",offsetBetweenText * number["CorrectPlace"] - textYOffset - number["OffsetYTween"] - textYOffsetTween * SelectedNumber - 12,.3,"quintOut")
            end

            doTweenY(Option.."TextTweenYIn",Option.."Text",offsetBetweenText * number["CorrectPlace"] - textYOffset - number["OffsetYTween"] - textYOffsetTween * SelectedNumber,time,"quintOut")
        else
            if getProperty(Option.."Text.animation.curAnim.name") ~= Option.." Unselect" then
                playAnim(Option.."Text",Option.." Unselect",true)
            end

            if getModSetting("Scale_text_anims",modFolderName) then
                if getModSetting("Style", modFolderName) ~= "Slightly modified" then
                    doTweenX(Option.."TextScalaeYIn",Option.."Text.scale",number["Scale"][1] - .1,time,"quintOut")
                    doTweenY(Option.."TextScaleXIn",Option.."Text.scale",number["Scale"][2] - .1,time,"quintOut")
                else
                    doTweenX(Option.."TextScalaeYIn",Option.."Text.scale",number["Scale"][1] - .15,time,"quintOut")
                    doTweenY(Option.."TextScaleXIn",Option.."Text.scale",number["Scale"][2] - .15,time,"quintOut")
                end
            end

            doTweenY(Option.."TextTweenYIn",Option.."Text",offsetBetweenText * number["CorrectPlace"] - textYOffset - number["OffsetYTween"] - textYOffsetTween * SelectedNumber,time,"quintOut")
            if getModSetting("Pause_text_anims",modFolderName) == true then
                doTweenX(Option.."TextTweenXIn",Option.."Text",number["OffsetX"],time,"quintOut")
            end
        end
    end
end

function SettingsSelectOptions(number)
    if SettingsIsLoaded then
        for SettingsOption,Config in pairs(OptionsSettings) do
            if number == Config[3] then
                setProperty(SettingsOption..".alpha",1)
                setTextString(SettingsOption,"< "..Config[1].." >")
                if Config[4] then
                    setProperty("checkmark.alpha",0)
                elseif not Config[4] then
                    setProperty("checkmark.alpha",1)
                end
                setTextString("descriptionText",Config[2])

                if downscroll then
                    playAnim("checkmark", "enabled", true)
                else
                    playAnim("checkmark", "disabled", true)
                end
                if number == OptionsSettings["Ghost Tapping"][3] then if ghostTapping then playAnim("checkmark", "enabled", true) else playAnim("checkmark", "disabled", true) end end
                if number == OptionsSettings["Downscroll"][3] then if downscroll then playAnim("checkmark", "enabled", true) else playAnim("checkmark", "disabled", true) end end
                if number == OptionsSettings["Middlescroll"][3] then if middlescroll then playAnim("checkmark", "enabled", true) else playAnim("checkmark", "disabled", true) end end
            else
                setProperty(SettingsOption..".alpha",.75)
                setTextString(SettingsOption,Config[1])
            end
        end
    end
end

function selectDifficulty(number)
    local songDifficulties = getPropertyFromClass('backend.Difficulty', 'list')

    for numberDf, df in pairs(songDifficulties) do
        if difficultyName ~= "Erect" and difficultyName ~= "Nightmare" then
            if numberDf == number then
                setProperty(df..".alpha",1)
            else
                setProperty(df..".alpha",0)
            end
        else
            if number == 1 then
                setProperty("Erect"..".alpha",1)
                setProperty("Nightmare"..".alpha",0)
            elseif number == 2 then
                setProperty("Erect"..".alpha",0)
                setProperty("Nightmare"..".alpha",1)
            end
        end
    end
end

function buttonCheck(buttonName)
    if getMouseX('camHUD') > getProperty(buttonName..".x") and 
    getMouseX('camHUD') < getProperty(buttonName..".x") + getProperty(buttonName..".width") and 
    getMouseY('camHUD') > getProperty(buttonName..".y") and 
    getMouseY('camHUD') < getProperty(buttonName..".y") + getProperty(buttonName..".height") and mousePressed("left") then
        return true
    end
end

function onCustomSubstateDestroy(name)
    if name == "Custom Pause" then
        for SettingsOption,Config in pairs(OptionsSettings) do
            if luaTextExists(SettingsOption) then
                removeLuaText(SettingsOption)
            end
        end
    end
end

function SelectDifficultyEffect(name)
    setProperty(name..".scale.x",1.1)
    setProperty(name..".scale.y",1.1)
    doTweenX(name.."EffectXReset",name..".scale",.7,.25,"circOut")
    doTweenY(name.."EffectYReset",name..".scale",.7,.25,"circOut")
end

local canEnterDifficulty = true

local canOpenUpdate = true
local canCloseUpdate = false

local canClickDownload = true

function onCustomSubstateUpdate(name, elapsed)
    if name == "Custom Pause" then

        local mouseX = getMouseX("camHUD")
        local mouseY = getMouseY("camHUD")

        local up = keyJustPressed("up") or keyboardJustPressed("W") or getPropertyFromClass('flixel.FlxG', 'mouse.wheel') > 0
        local down = keyJustPressed("down") or keyboardJustPressed("S") or getPropertyFromClass('flixel.FlxG', 'mouse.wheel') < 0

        local enter = keyJustPressed("accept")

        local back = keyJustPressed("back")

        local left = keyJustPressed("left") or keyboardJustPressed("A")
        local right = keyJustPressed("right") or keyboardJustPressed("D")

        if InDifficulty then
            if left and canEnterDifficulty or buttonCheck("enterL") and canEnterDifficulty then
                DifficultySelect = DifficultySelect - 1
                selectDifficulty(DifficultySelect)
                difficultyChanged = true
                SelectDifficultyEffect("enterL")
                canEnterDifficulty = false
                runTimer("DifficultyEnterCooldown",.25)

                playSound("scrollMenu")
            elseif right and canEnterDifficulty or buttonCheck("enterR") and canEnterDifficulty then
                DifficultySelect = DifficultySelect + 1
                selectDifficulty(DifficultySelect)
                difficultyChanged = true
                SelectDifficultyEffect("enterR")
                canEnterDifficulty = false
                runTimer("DifficultyEnterCooldown",.25)

                playSound("scrollMenu")
            elseif DifficultySelect < 1 then
                DifficultySelect = DifficultyCount
                selectDifficulty(DifficultySelect)
            elseif DifficultySelect > DifficultyCount then
                DifficultySelect = 1 
                selectDifficulty(DifficultySelect)
            end

            if enter or buttonCheck("difficultyConfirm") then
                if difficultyName ~= "Erect" and difficultyName ~= "Nightmare" then
                    loadSong(songName,DifficultySelect - 1)
                elseif difficultyName == "Erect" or difficultyName == "Nightmare" then
                    loadSong(songName,DifficultySelect + 2)
                elseif difficultyName == "Easy" or difficultyName == "Normal" or difficultyName == "Hard" then
                    loadSong(songName,DifficultySelect)
                else
                    loadSong(songName,DifficultySelect)
                end
                stopSound("pauseMusic")
                setPropertyFromClass('flixel.FlxG', 'mouse.visible', false)
            elseif back or buttonCheck("difficultyBack") then
                closeDifficulty()
                playSound("cancelMenu")
            end
        end

        if not inSettings then
            if selectedOption == Options["Resume"]["CorrectPlace"] and enter and canEnter or back and canEnter 
            or selectedOption == Options["Resume"]["CorrectPlace"] and buttonCheck("ResumeText") and canEnter or back and canEnter then

                playSound("cancelMenu")

                canEnter = false
                closeSubstate(false,false)
            elseif selectedOption == Options["Restart"]["CorrectPlace"] and enter and canEnter
            or selectedOption == Options["Restart"]["CorrectPlace"] and buttonCheck("RestartText") and canEnter or back and canEnter then
                setPropertyFromClass('flixel.FlxG', 'mouse.visible', false)
                stopSound("pauseMusic")
                canEnter = false
                restartSong()
            elseif selectedOption == Options["Settings"]["CorrectPlace"] and enter and canEnter
            or selectedOption == Options["Settings"]["CorrectPlace"] and buttonCheck("SettingsText") and canEnter or back and canEnter then

                playSound("confirmMenu")

                canEnter = false
                runTimer("enterCooldown",.5)

                openSettings()
            elseif selectedOption == Options["Difficulty"]["CorrectPlace"] and enter and canEnter
            or selectedOption == Options["Difficulty"]["CorrectPlace"] and buttonCheck("DifficultyText") and canEnter or back and canEnter then
                playSound("confirmMenu")

                openDifficulty()

            elseif selectedOption == Options["ChartEditor"]["CorrectPlace"] and enter and canEnter
            or selectedOption == Options["ChartEditor"]["CorrectPlace"] and buttonCheck("ChartEditorText") and canEnter or back and canEnter then
                canEnter = false

                runHaxeCode([[
                    import backend.MusicBeatState;
                    import states.editors.ChartingState;
                    MusicBeatState.switchState(new ChartingState());
                ]])

                playSound("confirmMenu")
                stopSound("pauseMusic")
            elseif selectedOption == Options["Exit"]["CorrectPlace"] and enter and canEnter
            or selectedOption == Options["Exit"]["CorrectPlace"] and buttonCheck("ExitText") and canEnter or back and canEnter then
                setPropertyFromClass('flixel.FlxG', 'mouse.visible', false)
                canEnter = false

                exitSong()
                playSound("confirmMenu")
                stopSound("pauseMusic")
            end

            for Option,number in pairs(Options) do
                if buttonCheck(Option.."Text") and canEnter then
                    if selectedOption ~= number["CorrectPlace"] then
                        selectedOption = number["CorrectPlace"]
                        playSound("scrollMenu")
                        if canSelectOption then
                            SelectOption(selectedOption)
                        end
                        canEnter = false
                        runTimer("enterCooldown",.15)
                    end
                end
            end

            if up and not InSettings and canEnter then
                playSound("scrollMenu", 0.7)
                selectedOption = selectedOption - 1

                if canSelectOption then
                    SelectOption(selectedOption)
                end
            elseif down and not InSettings and canEnter then
                playSound("scrollMenu", 0.7)
                selectedOption = selectedOption + 1

                if canSelectOption then
                    SelectOption(selectedOption)
                end

            elseif selectedOption < 1 then
                selectedOption = maxOptionSelect

                if canSelectOption then
                    SelectOption(selectedOption)
                end
            elseif selectedOption > maxOptionSelect then
                selectedOption = 1

                if canSelectOption then
                    SelectOption(selectedOption)
                end
            end
        end

        if inSettings then
            if up and canEnter then
                playSound("scrollMenu", 0.7)
                OptionsSelect = OptionsSelect - 1
                SettingsSelectOptions(OptionsSelect)
            elseif down and canEnter then
                playSound("scrollMenu", 0.7)
                OptionsSelect = OptionsSelect + 1
                SettingsSelectOptions(OptionsSelect)
            elseif OptionsSelect < 1 then
                OptionsSelect = maxOptionSelectSettings
                SettingsSelectOptions(OptionsSelect)
            elseif OptionsSelect > maxOptionSelectSettings then
                OptionsSelect = 1
                SettingsSelectOptions(OptionsSelect)
            end

            for SettingsOption,Config in pairs(OptionsSettings) do
                if buttonCheck(SettingsOption) then
                    if OptionsSelect ~= Config[3] and canEnter then
                        OptionsSelect = Config[3]
                        playSound("scrollMenu")
                        canEnter = false
                        runTimer("enterCooldown",.15)
                        SettingsSelectOptions(OptionsSelect)
                    end
                end
            end
        end

        if inSettings then
            if back and canEnter and inSettings or OptionsSelect == OptionsSettings["Exit"][3] and enter and canEnter
            or OptionsSelect == OptionsSettings["Exit"][3] and buttonCheck("Exit") and canEnter then
                if SettingsChanged then
                    stopSound("pauseMusic")
                    playSound("cancelMenu")
                    restartSong()
                    runHaxeCode([[
                        ClientPrefs.saveSettings(); 
                    ]])
                    canEnter = false
                else
                    closeSettings()
                    playSound("cancelMenu")
                    canEnter = false
                    runTimer("enterCooldown",.5)
                end
            elseif OptionsSelect == OptionsSettings["Open Full Settings"][3] and enter and canEnter
            or OptionsSelect == OptionsSettings["Open Full Settings"][3] and buttonCheck("Open Full Settings") and canEnter then
                runHaxeCode([[
                    ClientPrefs.saveSettings(); 
                ]])
                runHaxeCode([[
                    import backend.MusicBeatState;
                    import options.OptionsState;
                
                    MusicBeatState.switchState(new OptionsState());
                    if (ClientPrefs.data.pauseMusic != 'None') {
                        FlxG.sound.playMusic(Paths.music(Paths.formatToSongPath(ClientPrefs.data.pauseMusic)), 0);
                        FlxTween.tween(FlxG.sound.music, {volume: 1}, 0.8);
                    }
                    OptionsState.onPlayState = true;
                ]])
                setPropertyFromClass('flixel.FlxG', 'mouse.visible', false)
                playSound("confirmMenu")
                canEnter = false
                stopSound("pauseMusic")
            elseif OptionsSelect == OptionsSettings["Ghost Tapping"][3] and enter and canEnter
            or OptionsSelect == OptionsSettings["Ghost Tapping"][3] and buttonCheck("Ghost Tapping") and canEnter then
                playSound("confirmMenu")

                SettingsChanged = true

                if ghostTapping then
                    ghostTapping = false
                    playAnim("checkmark", "disabled", true)
                else
                    ghostTapping = true
                    playAnim("checkmark", "enabled", true)
                end

                setPropertyFromClass('backend.ClientPrefs', 'data.ghostTapping', ghostTapping)

                canEnter = false
                runTimer("enterCooldown",.4)
            elseif OptionsSelect == OptionsSettings["Downscroll"][3] and enter and canEnter
            or OptionsSelect == OptionsSettings["Downscroll"][3] and buttonCheck("Downscroll") and canEnter then
                playSound("confirmMenu")

                SettingsChanged = true

                if downscroll then
                    downscroll = false 
                    playAnim("checkmark", "disabled", true)
                else
                    downscroll = true
                    playAnim("checkmark", "enabled", true)
                end
                
                setPropertyFromClass('backend.ClientPrefs', 'data.downScroll', downscroll)

                canEnter = false
                runTimer("enterCooldown",.4)
            elseif OptionsSelect == OptionsSettings["Middlescroll"][3] and enter and canEnter
            or OptionsSelect == OptionsSettings["Middlescroll"][3] and buttonCheck("Middlescroll") and canEnter then
                playSound("confirmMenu")

                SettingsChanged = true

                if middlescroll then
                    middlescroll = false 
                    playAnim("checkmark", "disabled", true)
                else
                    middlescroll = true
                    playAnim("checkmark", "enabled", true)
                end
                
                setPropertyFromClass('backend.ClientPrefs', 'data.middleScroll', middlescroll)

                canEnter = false
                runTimer("enterCooldown",.4)
            end
        end
    end

    if not getModSetting("hide_update_icon",modFolderName) and buttonCheck("checkUpdate") and canOpenUpdate then
        openUpdate()
        if InDifficulty then
            closeDifficulty(false)
        end

        setProperty("checkUpdate.scale.x",.5)
        setProperty("checkUpdate.scale.y",.5)
        doTweenX("checkUpdateTweenXReset","checkUpdate.scale",.4,.2,"circOut")
        doTweenY("checkUpdateTweenYReset","checkUpdate.scale",.4,.2,"circOut")

    elseif not canOpenUpdate and luaSpriteExists("updateClose") and back and canCloseUpdate
    or not canOpenUpdate and luaSpriteExists("updateClose") and buttonCheck("updateClose") and canCloseUpdate then
        closeUpdate()
    elseif canClickDownload and isUpdateAvailable and buttonCheck("download") and canCloseUpdate then
        canClickDownload = false
        runHaxeCode[[
            FlxG.openURL("https://gamebanana.com/mods/654100");
        ]];
    end

    if not getModSetting("hide_social_stock_icon", modFolderName) and canOpenSocialStock then
        if buttonCheck("socialStock") then
            canOpenSocialStock = false
            runTimer("canOpenSocialStock",.3)
            setProperty("socialStock.scale.x",1.1)
            setProperty("socialStock.scale.y",1.1)
            doTweenX("socialStockTweenXReset","socialStock.scale",.8,.2,"circOut")
            doTweenY("socialStockTweenYReset","socialStock.scale",.8,.2,"circOut")
            if not socialStockOpenned then
                openSocialStock()
                socialStockOpenned = true
            else
                socialStockOpenned = false
                closeSocialStock()
            end
        end
    end
    if not getModSetting("hide_social_stock_icon", modFolderName) and socialStockOpenned then
        if buttonCheck("discordAnim") then
            runHaxeCode[[
                FlxG.openURL("https://discord.gg/w33ta4eRuz");
            ]];
        elseif buttonCheck("xAnim") then
            runHaxeCode[[
                FlxG.openURL("https://x.com/Megovichh");
            ]];
        elseif buttonCheck("gamebananaAnim") then
            runHaxeCode[[
                FlxG.openURL("https://gamebanana.com/members/3806066");
            ]];
        end
    end
end

function checkVersion()
    local cmd = 'curl -sL ' .. updateUrl
    local handle = io.popen(cmd)
    local result = handle:read("*a")
    handle:close()

    if result ~= nil then
        local onlineVersion = result:gsub("%s+", "")

        newVersion = onlineVersion
    end
end

function openSocialStock()
    playSound("confirmMenu")
    makeLuaSprite("socialStockBg","")
    makeGraphic("socialStockBg",200,50,"000000")
    screenCenter("socialStockBg")
    setProperty("socialStockBg.alpha",.6)
    setObjectCamera("socialStockBg","other")
    setObjectOrder("socialStockBg",getObjectOrder("socialStockBg") + 9999)
    setProperty("socialStockBg.y",635)
    setProperty("socialStockBg.x",810)
    setProperty("socialStockBg.scale.x",0)
    doTweenX("socialStockbgOpen","socialStockBg.scale",1,.3,"circOut")

    for social, number in pairs(SocialStock) do
        makeAnimatedLuaSprite(social.."Anim","pauseMenu/SocialStock/"..social)
        addAnimationByPrefix(social.."Anim",social,social,24,true)
        addLuaSprite(social.."Anim")
        setProperty(social.."Anim.x",950)
        setProperty(social.."Anim.y",640)
        scaleObject(social.."Anim",.3,.3)
        setObjectOrder(social.."Anim",getObjectOrder("socialStockBg") + 10000)
        setObjectCamera(social.."Anim","other")
        setProperty(social.."Anim.alpha",0)

        setProperty(social.."Anim.x",getProperty(social.."Anim.x") + 50 * (-number) + 50)

        doTweenAlpha(social.."AnimAlphaIn",social.."Anim",1,.3,"circOut")
    end
end

function closeSocialStock()
    playSound("cancelMenu")
    doTweenX("socialStockbgOpen","socialStockBg.scale",0,.3,"circOut")
    for social, number in pairs(SocialStock) do
        doTweenAlpha(social.."AnimAlphaOut",social.."Anim",0,.3,"circOut")
        runTimer("removeSocialStock", .3)
    end
end

function openDifficulty()
    if difficultys ~= 1 then
        difficultyChanged = false
        DifficultySelect = 1
        canEnter = false
        runTimer("InDifficulty",.5)

        local songDifficulties = getPropertyFromClass('backend.Difficulty', 'list')

        -- difficulty bg

        makeLuaSprite("dfBg","")
        makeGraphic("dfBg",600,100,"000000")
        setProperty("dfBg.alpha",.6)
        setObjectOrder("dfBg",getObjectOrder("dfBg") + 40)
        setObjectCamera("dfBg","other")
        screenCenter("dfBg","x")
        setProperty("dfBg.y",185 + difficultyOffsetY)
        insertToCustomSubstate("dfBg")

        --enter left

        makeAnimatedLuaSprite("enterL","pauseMenu/Select/Select",320,170 + difficultyOffsetY)
        addAnimationByPrefix("enterL","idle","idle",24,true)
        scaleObject("enterL",.7,.7)
        insertToCustomSubstate("enterL")

        --enter right

        makeAnimatedLuaSprite("enterR","pauseMenu/Select/Select",850,170 + difficultyOffsetY)
        setProperty('enterR.angle',-180)
        addAnimationByPrefix("enterR","idle","idle",24,true)
        scaleObject("enterR",.7,.7)
        insertToCustomSubstate("enterR")

        --back text

        makeLuaText("difficultyBack","BACK",400)
        setTextSize("difficultyBack",50)
        setProperty("difficultyBack.y",350 + difficultyOffsetY)
        setTextFont("difficultyBack",settingsFont)
        setObjectCamera("difficultyBack","other")
        setObjectOrder("difficultyBack",getObjectOrder("difficultyBack") + 25)
        screenCenter("difficultyBack","x")
        insertToCustomSubstate("difficultyBack")

        --confirm text

        makeLuaText("difficultyConfirm","CONFIRM",400)
        setTextSize("difficultyConfirm",50)
        setProperty("difficultyConfirm.y",300 + difficultyOffsetY)
        setTextFont("difficultyConfirm",settingsFont)
        setObjectCamera("difficultyConfirm","other")
        setObjectOrder("difficultyConfirm",getObjectOrder("difficultyConfirm") + 25)
        screenCenter("difficultyConfirm","x")
        insertToCustomSubstate("difficultyConfirm")

        for _, df in pairs(songDifficulties) do
            if difficultyName ~= "Erect" and difficultyName ~= "Nightmare" then
                makeLuaSprite(df,"menudifficulties/"..df)

                setObjectOrder(df,getObjectOrder(df) + 50)
                setObjectCamera(df,"other")
                screenCenter(df,"x")
                setProperty(df..".y",200 + difficultyOffsetY)
                insertToCustomSubstate(df)

                if luaSpriteExists("Erect") then
                    removeLuaSprite("Erect")
                    removeLuaSprite("Nightmare")
                end

                DifficultyCount = #songDifficulties

                if difficultyName == "Easy" or difficultyName == "Normal" or difficultyName == "Hard" then
                    if df ~= "Nightmare" and df ~= "Erect" then
                        DifficultyCount = #songDifficulties
                    elseif df == "Nightmare" or df == "Erect" then
                        DifficultyCount = #songDifficulties - 2
                    end
                end
            else
                makeLuaSprite("Nightmare","menudifficulties/nightmarePause")

                setObjectOrder("Nightmare",getObjectOrder("Nightmare") + 50)
                setObjectCamera("Nightmare","other")
                screenCenter("Nightmare","x")
                setProperty("Nightmare"..".y",200 + difficultyOffsetY)
                insertToCustomSubstate("Nightmare")

                makeLuaSprite("Erect","menudifficulties/erect")

                setObjectOrder("Erect",getObjectOrder("Erect") + 50)
                setObjectCamera("Erect","other")
                screenCenter("Erect","x")
                setProperty("Erect"..".y",200 + difficultyOffsetY)
                insertToCustomSubstate("Erect")

                DifficultyCount = 2
            end
        end
        selectDifficulty(DifficultySelect)
    else
        makeLuaText("errorD","THE SONG HAS ONLY ONE DIFFICULTY!",500)
        setTextSize("errorD",40)
        setTextFont("errorD",settingsFont)
        setObjectCamera("errorD","other")
        setObjectOrder("errorD",getObjectOrder("errorD") + 25)
        screenCenter("errorD")
        insertToCustomSubstate("errorD")
        canEnter = false
        runTimer("deleteErrorTextDifficulty",1)
    end
end

function closeDifficulty(enterTimer)
    InDifficulty = false
    if enterTimer then
        runTimer("enterCooldown",.5)
    elseif enterTimer == nil then
        runTimer("enterCooldown",.5)
    end

    local songDifficulties = getPropertyFromClass('backend.Difficulty', 'list')

    for _, df in pairs(songDifficulties) do
        removeLuaSprite(df)
    end
    removeLuaSprite("dfBg")
    removeLuaSprite("enterL")
    removeLuaSprite("enterR")
    removeLuaSprite("difficultyBack")
    removeLuaSprite("difficultyConfirm")
end

function openUpdate()
    canEnter = false
    canOpenUpdate = false

    runTimer("canCloseUpdate",.5)
    playSound("confirmMenu")

    makeLuaSprite("updateBg","")
    makeGraphic("updateBg",600,200,"000000")
    screenCenter("updateBg")
    setProperty("updateBg.alpha",.6)
    setObjectCamera("updateBg","other")
    setObjectOrder("updateBg",getObjectOrder("updateBg") + 9999)

    makeLuaSprite("updateClose","")
    makeGraphic("updateClose",50,25,"ff0000")
    setProperty("updateClose.x",890)
    setProperty("updateClose.y",260)
    setProperty("updateClose.alpha",.6)
    setObjectCamera("updateClose","other")
    setObjectOrder("updateClose",getObjectOrder("updateBg") + 9999)

    makeLuaText("updateText","Checking for update...",500)
    addLuaText("updateText")
    setObjectCamera("updateText","other")
    setTextSize("updateText",20)
    screenCenter("updateText","x")
    setObjectOrder("updateText",getObjectOrder("updateText") + 10000)
    setProperty("updateText.y",290)

    makeLuaText("closeText","X",0,890,260)
    addLuaText("closeText")
    setTextWidth("closeText",50)
    setTextHeight("closeText",25)
    setObjectCamera("closeText","other")
    setTextSize("closeText",20)
    setObjectOrder("closeText",getObjectOrder("closeText") + 10000)

    makeAnimatedLuaSprite("loadingAnim","pauseMenu/loading",0,0)
    addLuaSprite("loadingAnim")
    addAnimationByPrefix("loadingAnim","Loading","loading",24,true)
    setObjectCamera("loadingAnim","other")
    setProperty("loadingAnim.alpha",.8)
    scaleObject("loadingAnim",.35,.35)
    screenCenter("loadingAnim")
    setObjectOrder("loadingAnim",getObjectOrder("loadingAnim") + 10000)

    runTimer("updateTextChange",1)
end

function closeUpdate()
    canCloseUpdate = false
    isUpdateAvailable = false
    runTimer("enterCooldown",.5)
    runTimer("updateCooldown",.5)
    playSound("cancelMenu")

    removeLuaSprite("closeText")
    removeLuaSprite("updateBg")
    removeLuaSprite("updateClose")
    removeLuaSprite("loadingAnim")
    removeLuaText("downloadText")
    removeLuaSprite("download")
    removeLuaText("updateText")
end

function openSettings()
    inSettings = true
    closeSubstate(false,true)

    SettingsIsLoaded = true

    --halftone for settings
    if not luaSpriteExists("bg") then
        makeLuaSprite("halftoneSettings","pauseMenu/halftoneBg")
        makeLuaSprite("foregroundSettings","pauseMenu/Options")
        makeAnimatedLuaSprite("checkmark","pauseMenu/Checkmark")
        makeLuaSprite("descriptionBg","")
        makeLuaText("descriptionText","description",600)
        makeLuaSprite("bg","pauseMenu/Backgrounds/"..getModSetting("Pause_bg_color",modFolderName), 0, 0)
    end

    screenCenter("halftoneSettings","x")
    scaleObject("halftoneSettings",1,1)
    setProperty("halftoneSettings.y",550)
    setProperty("halftoneSettings.alpha",0)
    setObjectCamera("halftoneSettings","other")
    setObjectOrder("halftoneSettings",getObjectOrder("halftoneSettings") + 2)
    insertToCustomSubstate("halftoneSettings")

    --Foreground for settings
    
    setObjectCamera("foregroundSettings","other")
    setObjectOrder("foregroundSettings",getObjectOrder("foregroundSettings") + 25)
    setProperty("foregroundSettings.alpha",0)
    insertToCustomSubstate("foregroundSettings")

    -- checkmark

    addAnimationByPrefix("checkmark","enabled","Checkmark",0,false)
    addAnimationByPrefix("checkmark","disabled","Checkmark cancel",0,false)
    scaleObject("checkmark",.4,.4)
    screenCenter("checkmark","x")
    setProperty("checkmark.y",650)
    setObjectCamera("checkmark","other")
    setObjectOrder("checkmark",getObjectOrder("checkmark") + 31)
    insertToCustomSubstate("checkmark")

    --description bg

    makeGraphic("descriptionBg",600,30,"000000")
    screenCenter("descriptionBg","x")
    setProperty("descriptionBg.y",800)
    setObjectCamera("descriptionBg","other")
    setProperty("descriptionBg.alpha",0)
    setObjectOrder("descriptionBg",getObjectOrder("descriptionBg") + 10)
    insertToCustomSubstate("descriptionBg")

    --description text
    setProperty("descriptionText.y",500)
    setTextSize("descriptionText",15)
    setObjectOrder("descriptionText",getObjectOrder("descriptionText") + 11)
    setObjectCamera("descriptionText","other")
    screenCenter("descriptionText","x")
    setProperty("descriptionText.alpha",0)
    setTextAlignment("descriptionText","center")
    insertToCustomSubstate("descriptionText")


    -- bg
    setProperty("bg.alpha",0)
    
    setObjectOrder("bg",getObjectOrder("bg") + 1)
    setObjectCamera("bg","other")

    screenCenter("bg")
    insertToCustomSubstate("bg")

    doTweenAlpha("bgAlphaIn","bg",1,.5,"circOut")
    doTweenAlpha("foregroundSettingsAlphaIn","foregroundSettings",1,.5,"circOut")
    doTweenAlpha("halftoneSettingsAlphaIn","halftoneSettings",1,.5,"circOut")
    doTweenAlpha("descriptionBgAlphaIn","descriptionBg",.6,.5,"circOut")
    doTweenAlpha("descriptionTextAlphaIn","descriptionText",1,.5,"circOut")

    doTweenY("descriptionBgXIn","descriptionBg",500,.5,"circOut")

    for SettingsOption,Config in pairs(OptionsSettings) do
        if not luaTextExists(SettingsOption) then
            makeLuaText(SettingsOption,Config[1],1280,0)
        end

        setProperty(SettingsOption..".y",-400)
        setProperty(SettingsOption..".alpha",1)

        screenCenter(SettingsOption,"x")

        setTextFont(SettingsOption,settingsFont)

        setTextSize(SettingsOption,50)

        setObjectCamera(SettingsOption,"other")
        setObjectOrder(SettingsOption,getObjectOrder(SettingsOption) + 30)

        doTweenY(SettingsOption.."TextYIn",SettingsOption,settingsOffsetBetweenText  * Config[3] - settingsTextYOffset ,settingsSelectTime,"circOut")

        insertToCustomSubstate(SettingsOption)
    end

    SettingsSelectOptions(OptionsSelect)

    canEnter = false
    runTimer("enterCooldown",.5)
    if not getModSetting("hide_update_icon",modFolderName) then
        setObjectOrder("checkUpdate", getObjectOrder("checkUpdate") + 9999)
    end
    if not getModSetting("hide_social_stock_icon", modFolderName) then
        setObjectOrder("socialStock", getObjectOrder("socialStock") + 9999)
    end
end

function closeSettings()
    for SettingsOption,Config in pairs(OptionsSettings) do
        doTweenY(SettingsOption.."TextYOut",SettingsOption,-200,settingsSelectTime,"circOut")
        runTimer("settingsEffectEnd",settingsSelectTime)
    end
    doTweenAlpha("bgAlphaOut","bg",0,.5,"circOut")
    doTweenAlpha("foregroundSettingsAlphaOut","foregroundSettings",0,.5,"circOut")
    doTweenAlpha("halftoneSettingsAlphaOut","halftoneSettings",0,.5,"circOut")
    doTweenAlpha("descriptionTextAlphaOut","descriptionText",0,.5,"circOut")
    setProperty("checkmark.alpha",0)
    setProperty("descriptionBg.alpha",0)

    runTimer("settingsEnd")
    
    canSelectOption = true
    SettingsIsLoaded = false
    inSettings = false
    openSubstate(true)
end

function onSoundFinished(tag)
    if tag == "pauseMusic" then
        if getModSetting("Music_on_pause", modFolderName) ~= "None" then
            playSound("pauseMusic/" .. getModSetting("Music_on_pause", modFolderName), 0,"pauseMusic")
            soundFadeIn("pauseMusic", .5, 0, .4)
        end
        soundBPM = BPMTable[getModSetting("Music_on_pause", modFolderName)]
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == "beatTimer" then
        if isPaused then            
            setProperty('OpponentIcon.scale.x', 1)
            setProperty('OpponentIcon.scale.y', 1)
            doTweenX('OpponentIconResetX', 'OpponentIcon.scale', .6, 0.2,'circOut')
            doTweenY('OpponentIconResetY', 'OpponentIcon.scale', .6, 0.2,'circOut')
        end
        if SettingsIsLoaded then
            setProperty('foregroundSettings.scale.y', 1.015)
            doTweenY('foregroundSettingsResetY', 'foregroundSettings.scale', 1, 0.4,'circOut')
        end
    end

    if tag == "enterCooldown" then
        canEnter = true
    end

    if tag == "settingsEffectEnd" then
        for SettingsOption,Config in pairs(OptionsSettings) do
            if luaTextExists(SettinsOption) then
                removeLuaText(SettingsOption)
            end
        end
    end

    if tag == "enterCooldown" then
        canEnter = true
    end

    if tag == "closeSubstate" then
        closeCustomSubstate("Custom Pause")
        stopSound("pauseMusic")

        if luaSpriteExists("halftoneSettings") then
            removeLuaSprite("halftoneSettings")
            removeLuaSprite("foregroundSettings")
            removeLuaSprite("checkmark")
            removeLuaSprite("descriptionBg")
            removeLuaSprite("descriptionText")
            removeLuaSprite("bg")
        end
    end
    if tag == "DifficultyEnterCooldown" then     
        canEnterDifficulty = true
    end
    if tag == 'InDifficulty' then
        InDifficulty = true
    end
    if tag == "deleteErrorTextDifficulty" then
        removeLuaSprite("errorD")
        canEnter = true
    end
    if tag == "updateCooldown" then
        canOpenUpdate = true
    end

    if tag == "canCloseUpdate" then
        canCloseUpdate = true
    end

    if tag == "updateTextChange" then
        checkVersion()
        if luaSpriteExists("loadingAnim") then
            if newVersion ~= "" then
                if tonumber(newVersion) > tonumber(currentVersion) and newVersion ~= currentVersion  then
                    playSound("confirmUpdate",50)
                    setTextString("updateText","New version found: "..newVersion)
                    setTextColor("updateText","00ff00")
                    removeLuaSprite("loadingAnim")

                    makeLuaSprite("download","")
                    makeGraphic("download",200,50)
                    setObjectCamera("download","other")
                    setProperty("download.alpha",.6)
                    setObjectOrder("download",getObjectOrder("updateText") + 10001)
                    screenCenter("download")

                    makeLuaText("downloadText","DOWNLOAD",0,0)
                    setObjectCamera("downloadText","other")
                    setTextSize("downloadText",25)
                    screenCenter("downloadText")
                    setObjectOrder("downloadText",getObjectOrder("download") + 10002)

                    isUpdateAvailable = true
                else
                    setTextString("updateText","You have the latest version!")
                    setTextColor("updateText","00ff00")
                end
            else
                setTextString("updateText","Failed to check for update, please try again later.")
                setTextColor("updateText","ff0000")
            end
        end
    end
    if tag == "canOpenSocialStock" then
        canOpenSocialStock = true
    end
    if tag == "removeSocialStock" then
        for social, number in pairs(SocialStock) do
            removeLuaSprite(social.."Anim")
        end
    end
end

function onTweenCompleted(tag, vars)
    if tag == "bgTilesTween" then
        setProperty("bgTiles.x", -1470)
        setProperty("bgTiles2.x", 0)
        doTweenX("bgTilesTween", "bgTiles", 0, 10, "linear")
        doTweenX("bgTiles2Tween", "bgTiles2", 1470, 10, "linear")
    end
end