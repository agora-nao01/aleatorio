-- UltraSpanish: translate known native captions without recording unknown ones.
local Module={}
local HOOKS={
  {'SubtitleController','DisplaySubtitle',3,
   'System.String,UnityEngine.AudioSource,System.Boolean','display'},
  {'SubtitleController','DisplaySubtitle',3,
   'System.String,System.Single,UnityEngine.GameObject','delayed'},
  {'Subtitle','OnEnable',0,'','subtitle-enable'},
}
-- La fuente del juego no tiene vocales acentuadas, Ñ, ¿ ni ¡: el subtitulo
-- quedaba en blanco. Se sustituyen por su letra base.
local CHARS={
 ['Á']='A',['É']='E',['Í']='I',['Ó']='O',['Ú']='U',['Ü']='U',['Ñ']='N',
 ['á']='a',['é']='e',['í']='i',['ó']='o',['ú']='u',['ü']='u',['ñ']='n',
 ['¿']='',['¡']='',
}
local function ascii(s) return (s:gsub('[\194-\244][\128-\191]+',function(c)return CHARS[c] or c end)) end
local function clean(s)
 return type(s)=='string' and s:match('^%s*(.-)%s*$') or nil
end
local function eligible(s)
 if type(s)~='string' or #s<2 or #s>2500 then return false end
 if not s:find('[%a\128-\255]') then return false end
 if not s:find('%S') then return false end
 return true
end
local function limit(s)
 return tostring(s or ''):gsub('[\r\n]',' '):sub(1,140)
end
local function normalize_source(s)
 if type(s)~='string' then return nil end
 return s:gsub('\r\n','\n')
end
local function safe_tags(source,target)
 -- No blind word-by-word replacement inside rich text: a mismatched tag
 -- can make the game's caption disappear entirely.
 local function tags(s)
  local a={}
  for t in s:gmatch('<[^<>]+>')do a[#a+1]=t end
  return table.concat(a,'|')
 end
 return tags(source)==tags(target)
end
function Module.new(api,base_dir,map,logger,opt)
 opt=opt or {}
 local S={api=api,base_dir=base_dir,map=map or{},logger=logger or function()end,
   hooks={},errors={}}
 function S:note(msg) self.logger('[UltraSpanish Subtitles v0.9] '..msg)end
 function S:translate(raw)
  if type(raw)~='string' then return nil end
  local res=self.map[raw]
  if not res then
   local trim=clean(raw)
   -- Only whitespace normalization; never blindly translate arbitrary
   -- English words inside dialogue or alter TMP rich-text markup.
   local normalized=normalize_source(trim)
   local collapsed=normalized and normalized:gsub('[ \t]+',' ') or nil
   local found=self.map[trim] or self.map[normalized] or self.map[collapsed]
   if not found and collapsed then
    if not self.lower then
     self.lower={}
     for k,v in pairs(self.map) do
      if type(k)=='string' and type(v)=='string' then
       local lk=k:gsub('[ \t]+',' '):gsub('\226\128\153',"'"):lower()
       if self.lower[lk]==nil then self.lower[lk]=v end
      end
     end
    end
    found=self.lower[(collapsed:gsub('\226\128\153',"'"):lower())]
   end
   if type(found)=='string' and found~='' then
    local pre=raw:match('^%s*') or ''
    local post=raw:match('%s*$') or ''
    res=pre..found..post
   end
  end
  if type(res)~='string' or res=='' then return nil end
  res=ascii(res)
  -- Si el original viene todo en mayusculas, la traduccion tambien.
  if not raw:gsub('<[^<>]*>',''):find('%l') then
   res=res:gsub('([^<>]*)(<?[^<>]*>?)',function(txt,tag)return txt:upper()..tag end)
  end
  if res==raw or #res>3000 then return nil end
  if not safe_tags(raw,res) then
   if not self.tag_warned then
    self.tag_warned=true
    self:note('rich-text safety: subtitle has unmatched tags, leaving it unchanged')
   end
   return nil
  end
  return res
 end
 function S:apply(raw)
  if type(raw)~='string' then return nil end
  if not eligible(raw) then return nil end
  local res=self:translate(raw)
  if not res and opt.capture and not self.seen_sub then self.seen_sub={} end
  if not res and opt.capture and not self.seen_sub[raw] and not self.map[raw] and not self.map[clean(raw) or ''] then
   self.seen_sub[raw]=true
   local shown=raw:gsub('\r','\\r'):gsub('\n','\\n')
   pcall(self.logger,'[UltraSpanish SUBTITULO PENDIENTE] '..shown)
  end
  return res
 end
 function S:class(name)
  if type(self.api.class)~='function' then return nil end
  local ok,c=pcall(self.api.class,name)
  if ok then return c end
 end
 function S:subtitle_text(instance)
  local success,value=pcall(function()return instance.uiText end)
  if success and value then return value end
  local typ=self:class('TMPro.TMP_Text')
  if not typ then return nil end
  local ok,text=pcall(function()return instance:GetComponentInChildren(typ)end)
  if ok then return text end
 end
 function S:hook_one(h)
  if type(self.api.hook)~='function' then return false,'IL2CPP hook unavailable' end
  local klass=self:class(h[1])
  if not klass then return false,'class not found' end
  local kind=h[5]
  local pre,post
  local key=h[1]..'.'..h[2]..'/'..h[3]..' ['..kind..']'
  if kind=='subtitle-enable' then
   -- Before OnEnable the subtitle's TMP text may be blank or still contain
   -- the previous line. Read AFTER Unity initializes it.
   post=function(instance)
    local text=self:subtitle_text(instance)
    if not text then return end
    local ok,raw=pcall(function()return text.text end)
    if not ok then return end
    local translated=self:apply(raw)
    if translated then pcall(function()text.text=translated end)end
   end
  else
   pre=function(instance,raw,...)
    local translated=self:apply(raw)
    if translated then return 'args',{[1]=translated} end
   end
  end
  local ok,id,err=pcall(self.api.hook,klass,h[2],h[3],pre,post,h[4])
  if not ok then return false,limit(id) end
  if type(id)~='number' then return false,limit(err or 'hook id not returned') end
  self.hooks[#self.hooks+1]={id=id,name=h[1]..'.'..h[2]..' '..h[4]}
  return true
 end
 function S:install()
  for _,h in ipairs(HOOKS)do
   local ok,err=self:hook_one(h)
   if not ok then
    self.errors[#self.errors+1]=h[1]..'.'..h[2]..' ('..h[4]..'): '..err
   end
  end
  local n=0
  for original,spanish in pairs(self.map)do
   n=n+1
  end
  self:note('native subtitle hooks='..#self.hooks..'/'..#HOOKS..' known_lines='..n)
  for _,e in ipairs(self.errors)do self:note('HOOK MISS '..e)end
 end
 return S
end
return Module
