-- UltraSpanish: UI translations only; no scanning or inventory collection.
-- No patches of textures, other mods, or native loader code.
local Engine={}
local HOOKS={
 {'TMPro.TMP_Text','set_text',1,'System.String','setter'},
 {'UnityEngine.UI.Text','set_text',1,'System.String','setter'},
 {'TMPro.TMP_Text','SetText',2,'System.String,System.Boolean','setter'},
 {'TMPro.TextMeshProUGUI','OnEnable',0,'','onenable'},
 {'TMPro.TextMeshPro','OnEnable',0,'','onenable'},
 {'UnityEngine.UI.Text','OnEnable',0,'','onenable'},
}
-- La fuente del juego no tiene las vocales acentuadas ni la Ñ: el texto queda en
-- blanco. Se sustituyen por su letra base (solo en la interfaz).
local CHARS={
 ['Á']='A',['É']='E',['Í']='I',['Ó']='O',['Ú']='U',['Ü']='U',['Ñ']='N',
 ['á']='a',['é']='e',['í']='i',['ó']='o',['ú']='u',['ü']='u',['ñ']='n',
 ['¿']='',['¡']='',
}
local function ascii(s) return (s:gsub('[\194-\244][\128-\191]+',function(c)return CHARS[c] or c end)) end
local function utf8_but_not_ascii(s) return s:find('[\128-\255]')~=nil end
local function limit_string(s,n) return tostring(s or ''):gsub('[\r\n]+',' '):sub(1,n or 180)end
-- Nombres de rango del medidor de estilo (se traducen letra por letra para
-- conservar el color y el tamano de la primera letra).
local RANKS={destructive='Destructivo',chaotic='Caotico',anarchic='Anarquico',supreme='Supremo',ssadistic='SSadistico'}
local CAPS={'FIRST','SECOND','THIRD','FOURTH','FIFTH','SIXTH','SEVENTH','EIGHTH','NINTH','TENTH','ACT I CLIMAX'}
local function nrm(s)
 s=s:gsub('\226\128\153',"'"):gsub('\226\128\152',"'"):gsub('%s+',' '):lower()
 return (s:gsub('^ ',''):gsub(' $',''))
end
-- Clave alfanumerica: sin mayusculas, espacios, saltos de linea ni signos (para terminales y textos con otro formato).
local function al(s) return (s:lower():gsub('[^%w]','')) end

function Engine.new(api,base_dir,dictionary,logger,opt)
 opt=opt or{}
 local S={api=api,dict=dictionary or{},log=logger or function()end,
   enabled=true,hooks={},errors={},classes={},safe_ascii=opt.safe_ascii==true,
   capture=opt.capture==true,seen={},seen_n=0,base=base_dir}
 for k,v in pairs(S.dict)do if type(v)~='string'or type(k)~='string' then S.dict[k]=nil end end
-- Las claves capturadas escriben el salto de linea como \n literal (2 caracteres),
-- pero el juego usa saltos reales: se agregan las dos versiones.
 do
  local extra={}
  for k,v in pairs(S.dict) do
   if k:find('\\',1,true) then
    local k2=k:gsub('\\r','\r'):gsub('\\n','\n')
    if k2~=k and S.dict[k2]==nil then extra[k2]=(v:gsub('\\r','\r'):gsub('\\n','\n')) end
   end
  end
  for k,v in pairs(extra) do S.dict[k]=v end
 end
 -- Frases largas: tambien se buscan sin importar etiquetas, saltos de linea ni
 -- espacios. Los marcadores <1>..</1> del valor toman el color de la N-esima
 -- etiqueta <color> del texto original.
 S.plainmap={}
 S.alnum={}
 do
  for k,v in pairs(S.dict) do
   if #k>=15 and #v<=1500 and not k:find('<',1,true) and not k:find('\\',1,true) then
    local a=al(k)
    if #a>=12 and S.alnum[a]==nil then S.alnum[a]=v end
   end
  end
  local strip={}
  for k,v in pairs(S.dict) do
   if #k>=25 and #v<=1200 and not k:find('<',1,true) and not k:find('\\',1,true) then
    S.plainmap[nrm(k)]=v
    if v:find('<%d>') then strip[k]=(v:gsub('</?%d>','')) end
   end
  end
  for k,v in pairs(strip) do S.dict[k]=v end
 end
 function S:note(s)self.log('[UltraSpanish v0.5] '..s)end
 function S:class(name)
  if self.classes[name]~=nil then return self.classes[name]or nil end
  local ok,c=pcall(self.api.class,name)
  self.classes[name]=(ok and c)or false
  return self.classes[name]or nil
 end
 function S:segments(core)
  -- Textos largos: varias líneas y/o etiquetas <color>. Se traduce cada
  -- línea o fragmento que coincida con el diccionario (comillas curvas y
  -- espacios múltiples se normalizan solo para buscar).
  local function norm(s)
   s=s:gsub('\226\128\153',"'"):gsub('\226\128\152',"'")
   s=s:gsub('%s+',' ')
   return s
  end
  local function seg(piece)
   local lead,body,trail=piece:match('^(%s*)(.-)(%s*)$')
   if not body or body=='' then return nil end
   local bullet=''
   local b,rest=body:match('^([%-%+]%s+)(.+)$')
   if b then bullet=b;body=rest end
   local t=self.dict[body] or self.dict[norm(body)]
   if type(t)=='string' and t~='' then return lead..bullet..t..trail end
   -- Lineas repetidas de los Testamentos ("FAILURE AFTER FAILURE AFTER ...").
   local flat=body:gsub('%s+',' ')
   local nf=select(2,flat:gsub('FAILURE',''))
   if nf>=2 and flat==(('FAILURE AFTER '):rep(nf-1)..'FAILURE') then
    return lead..bullet..(('FRACASO TRAS '):rep(nf-1)..'FRACASO')..trail
   end
   local na=select(2,flat:gsub('AGAIN',''))
   if na>=2 and flat==(('AGAIN AND '):rep(na-1)..'AGAIN') then
    return lead..bullet..(('OTRA VEZ Y '):rep(na-1)..'OTRA VEZ')..trail
   end
   -- Lineas del medidor de estilo con contador: "MULTIKILL x4", "+BEAM X2".
   local xb,xx,xc=body:match('^(.-)%s+([xX])(%d+)$')
   if xb and #xb>=3 and type(self.dict[xb])=='string' and self.dict[xb]~='' then
    return lead..bullet..self.dict[xb]..' '..xx..xc..trail
   end
   local o,inner,c=body:match('^(%[%s*)(.-)(%s*%])$')
   if o and type(self.dict[inner])=='string' then return lead..bullet..o..self.dict[inner]..c..trail end
   return nil
  end
  local hit=false
  local rebuilt=core:gsub('[^\r\n<>]+',function(piece)
   local r=seg(piece)
   if r then hit=true return r end
  end)
  local out=hit and rebuilt or core
  -- Respaldo: frases largas dentro de cualquier estructura de texto.
  if #out>=40 then
   if not self.longkeys then
    local list={}
    for k,v in pairs(self.dict) do
     if #k>=30 and k:find(' ',1,true) and type(v)=='string' and v~='' then list[#list+1]=k end
    end
    table.sort(list,function(a,b)return #a>#b end)
    self.longkeys=list
   end
   local n=out:gsub('\r',''):gsub('\226\128\153',"'"):gsub('\226\128\152',"'")
   n=n:gsub('[ \t]+',' '):gsub('\194\160',' ')
   local changed=false
   for _,k in ipairs(self.longkeys) do
    local a,b=n:find(k,1,true)
    while a do
     n=n:sub(1,a-1)..self.dict[k]..n:sub(b+1)
     changed=true
     a,b=n:find(k,a+#self.dict[k],true)
    end
   end
   if changed then return n end
  end
  if hit then return rebuilt end
  return nil
 end
 function S:extra_rules(core)
  if type(core)~='string' or core=='' or #core>1500 then return nil end
  local plain=core:gsub('<[^<>]*>','')
  local tr=RANKS[plain:lower()]
  if tr then
   if plain==plain:upper() then tr=tr:upper() end
   local parts={}
   local i=1
   while i<=#core do
    local a,b=core:find('<[^<>]*>',i)
    if a==i then
     parts[#parts+1]={tag=core:sub(a,b)}
     i=b+1
    else
     local e=(a or (#core+1))-1
     parts[#parts+1]={text=core:sub(i,e)}
     i=e+1
    end
   end
   local lastt=0
   for idx,p in ipairs(parts) do
    if p.text then lastt=idx end
   end
   local pos=1
   local out={}
   for idx,p in ipairs(parts) do
    if p.tag then
     out[#out+1]=p.tag
    else
     local seg
     if idx==lastt then seg=tr:sub(pos) else seg=tr:sub(pos,pos+#p.text-1) end
     pos=pos+#p.text
     out[#out+1]=seg
    end
   end
   return table.concat(out)
  end
  local ch,cap=plain:match('^%s*(%a[%a ]-)%s*///%s*(.-)%s*$')
  if ch then
   local chd=self.dict[ch:upper()]
   if type(chd)=='string' and chd~='' then
    local cpu=cap:gsub('\226\150\136',''):upper()
    if cpu=='' then return chd..' /// ' end
    local capd=self.dict[cpu]
    if type(capd)=='string' and capd~='' then return chd..' /// '..capd end
    for _,full in ipairs(CAPS) do
     local es=self.dict[full]
     if type(es)=='string' and #cpu<#full and full:sub(1,#cpu)==cpu then
      local n=math.max(1,math.floor(#es*#cpu/#full+0.5))
      return chd..' /// '..es:sub(1,n)
     end
    end
   end
  end
  do
   local val=(#plain>=25 and self.plainmap[nrm(plain)]) or nil
   if not val then
    local a=al(plain)
    if #a>=12 then val=self.alnum[a] end
   end
   if val then
    if val:find('<%d>') then
     local opens={}
     for o in core:gmatch('<color=[^>]*>') do opens[#opens+1]=o end
     return (val:gsub('<(/?)(%d)>',function(sl,n)
      local o=opens[tonumber(n)]
      if not o then return '' end
      if sl=='/' then return '</color>' end
      return o
     end))
    elseif core==plain or not (core:gsub('</?color[^>]*>',''):gsub('</?size[^>]*>',''):gsub('</?[bi]>','')):find('<',1,true) then
     return val
    end
   end
  end
  -- Contadores: "HEADSHOT COMBO x5", "+BEAM X2", "DISTANCE: 3.2", "SIZE: 1".
  if core==plain then
   local base,xn,cn=core:match('^(.-)%s+([xX])(%d+)$')
   if base and #base>=3 then
    local pre,b2=base:match('^([%+%-]%s*)(.+)$')
    local t=self.dict[base] or (b2 and self.dict[b2] and (pre..self.dict[b2]))
    if type(t)=='string' and t~='' then return t..' '..xn..cn end
   end
   local lab,num=core:match('^(%u+):%s*([%d%.,]+)$')
   if lab and (lab=='DISTANCE' or lab=='SIZE') and type(self.dict[lab])=='string' then
    return self.dict[lab]..': '..num
   end
  end
  local nm,cnt=core:match('^([^<>]-)%s*(%(%d+%))$')
  if nm and nm~='' then
   local t=self.dict[nm]
   if type(t)=='string' and t~='' then return t..' '..cnt end
  end
  return nil
 end
 -- Emparejamiento por prefijo: textos que el juego va armando poco a poco
 -- (dialogos de Gabriel, etc.) con pausas "▼" convertidas en espacios.
 local function pcanon(s)
  s=s:gsub('<[^>]*>','')
  s=s:gsub('\226\128\152',"'"):gsub('\226\128\153',"'")
  s=s:gsub('\226\128\156','"'):gsub('\226\128\157','"')
  s=s:gsub('\226\150\188',' ')
  s=s:gsub('[}]','')
  s=s:gsub('[ \t\r]+',' '):gsub(' ?\n ?','\n')
  s=s:gsub('^%s+',''):gsub('%s+$','')
  return s
 end
 function S:build_prefix_index()
  local idx={}
  for k,v in pairs(self.dict) do
   if type(k)=='string' and type(v)=='string' and #k>=40 and #k<=6000
    and not k:find('<',1,true) and not v:find('<',1,true) then
    local kc=pcanon(k)
    if #kc>=30 then
     local b=kc:sub(1,6)
     local l=idx[b]
     if not l then l={};idx[b]=l end
     l[#l+1]={kc=kc,v=v}
    end
   end
  end
  self.pidx=idx
 end
 function S:prefix_match(text)
  if #text<8 or #text>6000 or text:find('<',1,true) then return nil end
  if not self.pidx then self:build_prefix_index() end
  local ic=pcanon(text)
  if #ic<6 then return nil end
  local list=self.pidx[ic:sub(1,6)]
  if not list then return nil end
  local best
  for i=1,#list do
   local e=list[i]
   if #e.kc>=#ic and e.kc:sub(1,#ic)==ic then
    if not best or #e.kc<#best.kc then best=e end
   end
  end
  if not best then return nil end
  local v=best.v
  if self.safe_ascii then v=ascii(v) end
  local es=pcanon(v)
  local paused=text:find('\226\150\188%s*$')~=nil
  local n
  if paused then
   local sc=0
   for _ in ic:gmatch('[%.%?!]"?') do sc=sc+1 end
   local cnt=0
   for _,b in es:gmatch('()[%.%?!]"?()') do
    cnt=cnt+1
    if cnt==sc then n=b-1;break end
   end
   if not n then n=#es end
  else
   n=math.floor(#es*#ic/#best.kc+0.5)
  end
  if n>#es then n=#es end
  while n>0 and n<#es and es:byte(n+1)>=128 and es:byte(n+1)<192 do n=n-1 end
  if n<1 then return nil end
  local out=es:sub(1,n)
  if paused then out=out..' \226\150\188' end
  return out
 end
 -- Terminales con tipeo progresivo: "TEXTO<mark=#808080>X</mark><alpha=#00>resto".
 -- Se reconstruye el texto completo, se traduce y se vuelve a cortar en la
 -- misma proporcion de caracteres visibles.
 function S:typed(original)
  local a,b=original:find('<alpha=#%x+>')
  if not a then return nil end
  local head=original:sub(1,a-1)
  local atag=original:sub(a,b)
  local tail=original:sub(b+1)
  if tail:find('<',1,true) then return nil end
  local pre,mo,mt=head:match('^(.-)(<mark=[^>]+>)(.-)</mark>$')
  local visible
  if pre then visible=pre..mt else visible=head;mo=nil end
  if visible:find('<',1,true) then return nil end
  local full=visible..tail
  if #full<3 then return nil end
  local es=self:raw_translation(full)
  if type(es)~='string' or es=='' then return nil end
  if self.safe_ascii then es=ascii(es) end
  local n=math.floor(#es*#visible/#full+0.5)
  if n<0 then n=0 end
  if n>#es then n=#es end
  while n>0 and n<#es and es:byte(n+1)>=128 and es:byte(n+1)<192 do n=n-1 end
  if mo and n>0 and es:byte(n)<128 then
   return es:sub(1,n-1)..mo..es:sub(n,n)..'</mark>'..atag..es:sub(n+1)
  end
  return es:sub(1,n)..atag..es:sub(n+1)
 end
 function S:raw_translation(original)
  if type(original)~='string' then return nil end
  if original:find('<alpha=#',1,true) then
   local okt,tt=pcall(self.typed,self,original)
   if okt and type(tt)=='string' and tt~='' then return tt end
  end
  local t=self.dict[original]
  if type(t)=='string' and t~='' and t~=original then return t end
  local prefix,core,suffix=original:match('^(%s*)(.-)(%s*)$')
  if not core or core=='' then return nil end
  t=self.dict[core]
  if type(t)=='string'and t~=''and t~=core then return prefix..t..suffix end
  local okx,extra=pcall(self.extra_rules,self,core)
  if okx and type(extra)=='string' and extra~='' and extra~=core then return prefix..extra..suffix end
  -- TMP wrappers: keep rich text tags and original decorators unchanged.
  local tag,content=core:match('^(<mark=[^>]+>)(.-)$')
  if tag and self.dict[content]then return prefix..tag..self.dict[content]..suffix end
  local pre,inner,post=core:match('^(%-%-%s*)(.-)(%s*%-%-)$')
  if pre and self.dict[inner]then return prefix..pre..self.dict[inner]..post..suffix end
  pre,inner,post=core:match('^(%(%s*)(.-)(%s*%))$')
  if pre and self.dict[inner]then return prefix..pre..self.dict[inner]..post..suffix end
  pre,inner=core:match('^(.-)(%s+<color=[^>]+>.-</color>)$')
  if pre and self.dict[pre] then return prefix..self.dict[pre]..inner..suffix end
  inner=core:match('^([A-Za-z ]+):$')
  if inner and self.dict[inner]then return prefix..self.dict[inner]..':'..suffix end
  local label,number,layer=core:match('^(LAYER)%s+(%d+):%s+(.+)$')
  if number and layer and self.dict[layer]then
   local lc=self.dict['LAYER'] or'CAPA'
   local ln=self.dict[layer]
   return prefix..lc..' '..number..': '..ln..suffix
  end
  -- Native level cards add a number and dash to the known authored title.
  -- Preserve codes, separators, and any unknown titles unmodified.
  -- The game's coloured text may contain just one label. Translate only
  -- complete labels, never words inside a narrative paragraph.
  local opening,coloured,closing=core:match('^(<color=[^>]+>)(.-)(</color>)$')
  if opening and self.dict[coloured] then
   return prefix..opening..self.dict[coloured]..closing..suffix
  end
  -- In bestiary entries only replace short marked field headings.
  -- Never translate the description body by individual-word substitution.
  local changed=false
  local labelled=core:gsub('(<color=[^>]+>)([A-Za-z]+:)(</color>)',function(open,label,close)
   local bare=label:sub(1,-2)
   if bare=='TYPE' or bare=='DATA' or bare=='STRATEGY' then
    local target=self.dict[bare]
    if target then changed=true;return open..target..':'..close end
   end
   return open..label..close
  end)
  if changed then return prefix..(self:segments(labelled) or labelled)..suffix end
  -- Chapter opening lines have two separate localisable labels.
  local chapter,caption=core:match('^([A-Z][A-Z ]-)%s*///%s*(.+)$')
  if chapter and self.dict[chapter] and self.dict[caption] then
   return prefix..self.dict[chapter]..' /// '..self.dict[caption]..suffix
  end
  -- Chapter cards and save slots preserve their exact level codes.
  local code,title,diff=core:match('^([%w]+%-%w+:%s*)(.-)%s+%(([%w ]+)%)$')
  if code and self.dict[title] and self.dict[diff] then
   return prefix..code..self.dict[title]..' ('..self.dict[diff]..')'..suffix
  end
  code,title=core:match('^([%w]+%-%w+:%s*)(.+)$')
  if code and self.dict[title]then return prefix..code..self.dict[title]..suffix end
  local num=core:match('^SPEED:%s*([%d.,]+%s*[uU]/[sS])$')
  if num then return prefix..'VELOCIDAD: '..num..suffix end
  local okp,pm=pcall(self.prefix_match,self,core)
  if okp and type(pm)=='string' and pm~='' then return prefix..pm..suffix end
  local multi=self:segments(core)
  if multi then return prefix..multi..suffix end
  return nil
 end
 function S:lookup(text)
  local translated=self:raw_translation(text)
  if not translated then return nil end
  if self.safe_ascii and utf8_but_not_ascii(translated)then
   translated=ascii(translated)
  end
  if translated==text or #translated>4096 then return nil end
  if text and #text<200 and #translated>#text*3+16 then return nil end
  return translated
 end
  function S:capture_miss(original)
  if not self.capture or type(original)~='string' then return end
  if self.seen[original] then return end
  local core=original:match('^%s*(.-)%s*$')
  if self.dict[original] or (core and self.dict[core]) then return end
  if original:find('\226\150\136',1,true) then return end
  if not self.outset then
   self.outset={}
   for _,v in pairs(self.dict) do
    if type(v)=='string' then self.outset[v]=true;self.outset[ascii(v)]=true end
   end
  end
  if self.outset[original] or self.outset[core or ''] then return end
  local letters=select(2,(original:gsub('<[^>]*>','')):gsub('%a',''))
  if letters<3 or #original>8000 then return end
  -- Textos largos (bestiario, terminales, dialogos) van a un archivo aparte
  -- para que el ruido del HUD no los desplace ni agote el limite.
  local long=letters>=25
  if long then
   if (self.seen_long or 0)>=20000 then return end
   self.seen_long=(self.seen_long or 0)+1
  else
   if self.seen_n>=4000 then return end
   self.seen_n=self.seen_n+1
  end
  self.seen[original]=true
  do
   local a=al((original:gsub('<[^>]*>','')))
   self.seen_al=self.seen_al or{}
   if self.seen_al[a] then return end
   self.seen_al[a]=true
  end
  local shown=original:gsub('\r','\\r'):gsub('\n','\\n')
  pcall(self.log,'[UltraSpanish PENDIENTE] '..shown)
  pcall(function()
   local f=io.open(self.base..(long and '/pendientes_largos.txt' or '/pendientes.txt'),'a')
   if f then f:write(shown,'\n') f:close() end
  end)
 end
 function S:translate(obj,original,source,allow_write)
  if not self.enabled or type(original)~='string' then return nil end
  local t=self:lookup(original)
  if not t then self:capture_miss(original) return nil end
  if allow_write and obj then
   local ok,err=pcall(function()obj.text=t end)
   if not ok and not self.write_warned then
    self.write_warned=true;self:note('Text write failed: '..limit_string(err))
   end
  end
  return t
 end
 function S:hook_one(info)
  local cname,method,argc,signature,mode=table.unpack(info)
  local c=self:class(cname)
  if not c or type(self.api.hook)~='function' then return false,'class/hook unavailable' end
  local label=cname..'.'..method..'/'..argc
  local pre,post
  if mode=='setter'then
   pre=function(instance,value)
    if type(value)~='string' then return end
    local t=self:translate(nil,value,label,false)
    if t then return'args',{[1]=t} end
   end
  else
   -- Read AFTER native OnEnable runs; prevents taking precedence over the
   -- game's own activation scripts, which caused disappearing text in v0.1.
   post=function(instance)
    if not instance then return end
    local ok,value=pcall(function()return instance.text end)
    if not ok or type(value)~='string'then return end
    self:translate(instance,value,label,true)
   end
  end
  local ok,id,err=pcall(self.api.hook,c,method,argc,pre,post,signature~=''and signature or nil)
  if not ok then return false,limit_string(id)end
  if type(id)~='number' then return false,limit_string(err or'no hook id')end
  self.hooks[#self.hooks+1]={id=id,label=label}
  return true
 end
 function S:install_hooks()
  local seenids={};local registered=0
  for _,info in ipairs(HOOKS)do
   local ok,msg=self:hook_one(info)
   if ok then
    local entry=self.hooks[#self.hooks]
    if not seenids[entry.id]then seenids[entry.id]=true;registered=registered+1 end
   else
    self.errors[#self.errors+1]=info[1]..'.'..info[2]..'/'..info[3]..' '..msg
   end
  end
  self:note('hook targets installed='..#self.hooks..' unique='..registered..' / '..#HOOKS)
  for _,e in ipairs(self.errors)do self:note('HOOK MISS '..e)end
 end
 function S:startup()
  self:install_hooks()
 end
 return S
end
return Engine
