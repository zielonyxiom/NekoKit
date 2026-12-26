// node shot.mjs <out dir> <screens> [wide] [high]   draws the Luau screens without Studio, for example: Shop,Hud&Backpack+show=Bag,Shop+scroll=360
// STYLE=night-harbor node shot.mjs ...   another preset than jelly-pop
// WORLD=Street.png shows this picture of images/ behind the screens
import {LuauState} from 'luau-web';import p from 'puppeteer-core';import fs from 'fs'
const H0=new URL('.',import.meta.url).pathname,R=H0+'../'+(process.env.STYLE||'jelly-pop')+'/',r=f=>fs.readFileSync(f,'utf8')
const [,,out,list,W=1859,H=1039]=process.argv
fs.mkdirSync(out,{recursive:true});let src=r(H0+'shim.luau');for(const m of ['Look','Images','Demo','Kit','Screens'])src+=`\nMODS["${m}"]=(function() ${r(R+'src/'+m+'.luau').replace(/^--!strict/,'').replace(/export type/g,'type')}\nend)()\n`
src+=`\nfor k in MODS.Images.Sheets do MODS.Images.Sheets[k]=k end local o={} for _,n in MODS.Screens.Order do table.insert(o,q(n)..":"..dump(MODS.Screens[n]())) end OUT("{"..table.concat(o,",").."}")`
let got;const st=await LuauState.createAsync({OUT:s=>{got=s}});await st.loadstring(src,'gui',true)()
const T=JSON.parse(got);
for(const m of fs.readdirSync(R+'src').map(f=>f.replace('.luau','')).filter(m=>!['Look','Images','Demo','Kit','Screens'].includes(m))){const L=await LuauState.createAsync({});L.loadstring(r(R+'src/'+m+'.luau'),m,true)}
const b=await p.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--no-sandbox','--allow-file-access-from-files']}),pg=await b.newPage()
pg.on('console',m=>console.log(m.text()));pg.on('pageerror',e=>console.log('ERR',e.message))
await pg.setViewport({width:+W,height:+H});await pg.goto('file://'+H0+'page.html');await pg.evaluate((a,b,c)=>{window.IMG=a;window.SHEETS=b;window.WORLD=c},'file://'+R+'images/',fs.readdirSync(R+'images').map(f=>f.replace('.png','')),process.env.WORLD)
for(const job of list.split(',')){const [names,...opt]=job.split('+');await pg.evaluate((T,n,o,W,H)=>draw(T,n,o,W,H),T,names.split('&'),opt,+W,+H);await pg.evaluate(()=>document.fonts.ready);await new Promise(r=>setTimeout(r,250));await pg.screenshot({path:`${out}/${job.replace(/[^\w]+/g,'_')}.png`})}
await b.close()
