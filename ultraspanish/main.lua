-- UltraSpanish: only UI and native subtitle translations.
local function module(name)
 return assert(loadfile(MOD_DIR..'/'..name..'.lua','t',_ENV))()
end
-- true: registra en el log cada texto sin traducir (una vez). Pon false cuando termines de capturar.
local CAPTURE_PENDING=false
local words=module('translations')
local captions=module('subtitles_es')
local subtitle=module('subtitle_engine').new(il2cpp,MOD_DIR,captions,log,{capture=CAPTURE_PENDING})
-- The normal TMP setter also sees subtitle text when a specific hook is not
-- present on a different Android game build. Share only exact translations.
for original,spanish in pairs(captions) do
 -- Avoid translating short fragments such as AND/HERE in unrelated menus.
 -- The native SubtitleController hook owns all caption translations.
 if #original>=11 and original:find('%s') then words[original]=spanish end
end
local ui=module('engine').new(il2cpp,MOD_DIR,words,log,{safe_ascii=true,capture=CAPTURE_PENDING})
function on_start()
 ui:startup()
 subtitle:install()
end
-- No frame loop: translation happens only when game text changes.
