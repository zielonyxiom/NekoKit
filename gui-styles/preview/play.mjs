// node play.mjs <out dir> "<steps>" [wide] [high]   runs a whole preset without Studio: every module, tween, click and clock
// steps, with ; between them: wait 2 | click Hud/Menu/HEROES | type Bag/Search/Input=egg | key B | lua <code, L is Live, F the folder> | shot name | monkey 200 | respawn
// monkey clicks every button it can see, again and again, and closes windows in between. Every error comes with its line.
// STYLE=pixel-keep, CALM=1 for reduced motion, TOUCH=1 for thumbs, NOTCH=47,47 for a phone with a notch left and right. Needs API-Dump.json (API=path), it is fetched when it is missing.
import {LuauState} from 'luau-web';import p from 'puppeteer-core';import fs from 'fs';import {execFileSync} from 'child_process'
const H0=new URL('.',import.meta.url).pathname,R=H0+'../'+(process.env.STYLE||'jelly-pop')+'/',r=f=>fs.readFileSync(f,'utf8')
const [,,out,steps,W=1861,H=1048]=process.argv;fs.mkdirSync(out,{recursive:true})
const dump=process.env.API||'/tmp/API-Dump.json'
if(!fs.existsSync(dump))execFileSync('curl',['-sfL','-o',dump,'https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json'])
const q=JSON.stringify,D=JSON.parse(r(dump)),lua=`{${D.Classes.map(c=>`[${q(c.Name)}]={s="${c.Superclass}",m={${c.Members.map(m=>`[${q(m.Name)}]="${m.MemberType}"`).join(',')}}}`).join(',')}}`
const enums=`{${D.Enums.map(e=>`[${q(e.Name)}]={${e.Items.map(i=>`[${q(i.Name)}]=true`).join(',')}}`).join(',')}}`
const files=fs.readdirSync(R+'src').filter(f=>f.endsWith('.luau')),name=f=>f.split('.')[0]
const FIX=s=>s.replace(/^--!strict/,'').replace(/export type/g,'type')
let src=r(H0+'shim.luau')+`\nlocal API,ENUMS,VIEW,CALM,TOUCH,NOTCH=${lua},${enums},{${+W},${+H}},${!!process.env.CALM},${!!process.env.TOUCH},{${process.env.NOTCH||"0,0"}}\n`+r(H0+'play.luau')
const lines=()=>src.split('\n').length,map=[]
for(const f of files){src+='\n';map.push([lines(),f]);src+=`LOAD["${name(f)}"]=function() ${FIX(r(R+'src/'+f))}\nend`}
src+=`\nlocal function shot(n) local o={} for _,g in F:GetChildren() do if g._c=="ScreenGui" then table.insert(o,q(g.Name)..":"..dump(g)) end end OUT("shot",n,"{"..table.concat(o,",").."}") end
local function go()
local Images=require("Images") for k in Images.Sheets do Images.Sheets[k]=k end
task.spawn(LOAD.Start) step(0.1) for _,c in gui:GetChildren() do if c._p.Name~="Flying" and c:FindFirstChildWhichIsA("ScreenGui") then F=c end end if not F then F=gui end L=require("Live")
`
for(const s of steps.split(';').map(s=>s.trim()).filter(Boolean)){const [,k,a='']=s.match(/^(\w+)\s*([\s\S]*)$/);src+={wait:()=>`step(${a||1})`,shot:()=>`shot(${q(a)})`,click:()=>`click(find(F,${q(a)})) step(0.1)`,lua:()=>`task.spawn(function() ${a} end) step(0.1)`,
 type:()=>{const i=a.indexOf('=');return `find(F,${q(a.slice(0,i))}).Text=${q(a.slice(i+1))} step(0.1)`},key:()=>`input.InputBegan:Fire({KeyCode=Enum.KeyCode.${a},UserInputType=Enum.UserInputType.Keyboard},false) step(0.1)`,
 respawn:()=>`for _,c in table.clone(gui:GetChildren()) do if c._p.ResetOnSpawn~=false then c:Destroy() end end step(0.1) if #F:GetChildren()<3 then fail("the screens are gone after a respawn") end`,
 monkey:()=>`do local many,hit={},0 for n=1,${a||200} do local all={} for _,g in F:GetChildren() do if g._c=="ScreenGui" and g.Enabled then for _,b in buttons(g) do table.insert(all,b) end end end
  table.sort(all,function(x,y) return (many[x:GetAttribute("Seen") or x] or 0)<(many[y:GetAttribute("Seen") or y] or 0) end)
  local b=all[1] if not b then step(1) continue end many[b]=(many[b] or 0)+1 hit+=1 WHO=b._p.Name.." in "..(b._p.Parent and b._p.Parent._p.Name or "?") click(b) step(if n%7==0 then 1.2 else 0.15) end OUT("say","monkey: "..hit.." clicks") end`}[k]()+'\n'}
src+=`end\nlocal co=coroutine.create(go) local ok,e=coroutine.resume(co) if not ok then fail(tostring(e).."\\n"..debug.traceback(co)) end OUT("say",#ERR.." errors, "..string.format("%.1f",NOW).." seconds played")`
src=src.replace('local MODS = {}','local MODS = {}\nlocal F,L,WHO')
const seen=new Map,shots=[],where=t=>t.replace(/\[string "play"\]:(\d+)|play:(\d+)/g,(_,a,b)=>{const n=+(a||b);let f=null;for(const [l,x] of map)if(l<=n)f=[l,x];return f?`${f[1]}:${n-f[0]+1}`:`play.luau+${n}`})
const st=await LuauState.createAsync({OUT:(k,a,b)=>{if(k=='shot')shots.push([a,JSON.parse(b)]);else if(k=='say')console.log(a);else{const t=where(a);seen.set(t,(seen.get(t)||0)+1)}}})
await st.loadstring(src,'play',true)()
for(const [t,n] of seen)console.log(`ERROR x${n}: ${t}`)
if(shots.length){const b=await p.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--no-sandbox','--allow-file-access-from-files']}),pg=await b.newPage()
pg.on('console',m=>console.log(m.text()));pg.on('pageerror',e=>console.log('ERR',e.message));await pg.setViewport({width:+W,height:+H});await pg.goto('file://'+H0+'page.html');await pg.evaluate((a,b,c)=>{window.IMG=a;window.SHEETS=b;window.WORLD=c},'file://'+R+'images/',fs.readdirSync(R+'images').map(f=>f.replace('.png','')),process.env.WORLD)
for(const [n,T] of shots){const on=Object.keys(T).filter(k=>T[k].p.Enabled!==false).sort((a,b)=>(T[a].p.DisplayOrder||0)-(T[b].p.DisplayOrder||0));await pg.evaluate((T,n,W,H)=>draw(T,n,[],W,H),T,on,+W,+H);await new Promise(r=>setTimeout(r,120));{await pg.evaluate(async(T,n,W,H)=>{await document.fonts.ready;await draw(T,n,[],W,H)},T,on,+W,+H)}await pg.screenshot({path:`${out}/${n}.png`})}
await b.close()}
process.exit(seen.size?1:0)
