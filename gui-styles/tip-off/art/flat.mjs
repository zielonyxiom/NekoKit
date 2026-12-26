// node flat.mjs [out dir]   draws the flat art with Chrome: plates to stretch, icons, patterns to repeat
// Everything is white and grey on nothing, so ImageColor3 can give it any color.
import p from '../../preview/node_modules/puppeteer-core/lib/puppeteer/puppeteer-core.js';import fs from 'fs'
const out=process.argv[2]||'../images',INK='#080b1f'
// the tones of an icon: 1 light, 2 its shade, 3 darker, 4 what is inside, 0 a hole
const T={0:INK,1:'url(#t1)',2:'url(#t2)',3:'#7f8fc4',4:'#36437a'}
const poly=a=>'M'+a.map(q=>q.join(' ')).join('L')+'Z'
const star=(n,R,r,cx=50,cy=50,o=0)=>poly([...Array(n*2)].map((_,i)=>{const a=i*Math.PI/n-Math.PI/2+o,k=i%2?r:R;return[(cx+Math.cos(a)*k).toFixed(1),(cy+Math.sin(a)*k).toFixed(1)]}))
const circ=(x,y,r)=>`M${x-r} ${y}a${r} ${r} 0 1 0 ${2*r} 0a${r} ${r} 0 1 0 ${-2*r} 0Z`
const rect=(x,y,w,h,r=0)=>`M${x+r} ${y}H${x+w-r}Q${x+w} ${y} ${x+w} ${y+r}V${y+h-r}Q${x+w} ${y+h} ${x+w-r} ${y+h}H${x+r}Q${x} ${y+h} ${x} ${y+h-r}V${y+r}Q${x} ${y} ${x+r} ${y}Z`
// [shape, tone] is filled, [shape, tone, wide] is a line
const I={
Ball:[[circ(50,50,38),1],['M17 69A38 38 0 0 0 83 69A46 46 0 0 1 17 69Z',2],['M50 12V88M12 50H88M24 22C42 38 42 62 24 78M76 22C58 38 58 62 76 78',0,5]],
Aura:[['M50 6C56 22 74 26 76 46C80 42 81 36 80 31C92 46 92 90 50 92C8 90 8 46 20 31C19 36 20 42 24 46C26 26 44 22 50 6Z',2],['M50 34C54 46 66 50 66 66C66 80 58 86 50 86C42 86 34 80 34 66C34 50 46 46 50 34Z',1]],
Bag:[['M36 20C36 8 64 8 64 20',2,7],[rect(20,20,60,68,16),1],[rect(28,54,44,28,7),2],['M28 64H72',0,4],[rect(45,59,10,12,3),1],['M36 32H64',3,6]],
Play:[['M28 14Q22 10 22 19V81Q22 90 28 86L82 55Q88 50 82 45Z',1],['M22 60V81Q22 90 28 86L82 55Q86 52 85 49Q60 66 22 60Z',2]],
Cart:[['M8 18H22L34 62H76',1,8],['M26 28H90L80 56H34Z',1],['M31 45H84L80 56H34Z',2],['M45 28L48 56M60 28V56M75 28L71 56',0,4],[circ(40,78,8),1],[circ(70,78,8),1]],
Stats:[[rect(14,60,16,28,4),2],[rect(36,46,16,42,4),1],[rect(58,54,16,34,4),2],[rect(78,34,12,54,4),1],['M14 42L36 24L54 36L84 12',1,7],['M70 8H90V28Z',1]],
Gift:[['M50 28C30 28 24 8 36 8C46 8 50 20 50 28C50 20 54 8 64 8C76 8 70 28 50 28Z',2],[rect(16,42,68,46,6),1],['M16 70H84V82Q84 88 78 88H22Q16 88 16 82Z',2],[rect(10,28,80,18,5),1],['M50 28V88',4,12]],
Star:[[star(5,42,20,50,53),1],['M50 53L74.5 87L50 74L25.5 87L31 61Z',2]],
Spin:[['M12 28H88V42A9 9 0 0 0 88 60V74H12V60A9 9 0 0 0 12 42Z',1],['M12 62V74H88V62A9 9 0 0 1 82 60H18A9 9 0 0 1 12 62Z',2],['M66 30V72',4,4],[star(5,16,7,40,51),4]],
Trophy:[['M24 22H10C10 44 22 50 32 50M76 22H90C90 44 78 50 68 50',2,7],['M26 12H74V36C74 54 64 62 50 62C36 62 26 54 26 36Z',1],['M58 12H74V36C74 54 64 62 50 62C62 54 60 36 58 12Z',2],['M45 60H55V74H45Z',2],[rect(30,74,40,14,4),1]],
Laurel:[...[0,1,2,3,4,5].flatMap(i=>[-1,1].map(s=>{const a=(168-i*27)*Math.PI/180,x=50+s*Math.sin(a)*35,y=50-Math.cos(a)*37,t=(s*(168-i*27)-s*52)*1;return[`M${x.toFixed(1)} ${y.toFixed(1)}`+((r,u)=>{const f=(p,q)=>`${(p*Math.cos(r)-q*Math.sin(r)).toFixed(1)} ${(p*Math.sin(r)+q*Math.cos(r)).toFixed(1)}`;return`q${f(-9,-11)} ${f(0,-25)}q${f(9,14)} ${f(0,25)}Z`})(t*Math.PI/180),i%2?2:1]})),['M50 89C24 89 13 70 13 48M50 89C76 89 87 70 87 48',1,4]],
Cross:[['M24 24L76 76M76 24L24 76',1,17]],
Search:[['M62 62L84 84',2,14],[circ(42,42,28),1],[circ(42,42,17),4],['M32 38A12 12 0 0 1 44 30',1,5]],
Lock:[['M32 46V32C32 10 68 10 68 32V46',2,10],[rect(20,42,60,46,9),1],['M20 70H80V79Q80 88 71 88H29Q20 88 20 79Z',2],['M50 58V72',0,9]],
Unlock:[['M32 46V30C32 8 66 8 68 26',2,10],[rect(20,42,60,46,9),1],['M20 70H80V79Q80 88 71 88H29Q20 88 20 79Z',2],['M50 58V72',0,9]],
Gear:[[star(8,42,31),1],[circ(50,50,30),1],[circ(50,50,13),0]],
Face:[[circ(50,50,38),1],['M15 66A38 38 0 0 0 85 66A50 50 0 0 1 15 66Z',2],['M36 34V46M64 34V46',0,8],['M30 58C36 78 64 78 70 58Z',0]],
Goal:[[star(10,44,25),2],[star(10,32,19,50,50,.3),1],[circ(50,50,13),4],['M50 37V63M37 50H63',1,3]],
Card:[['M24 20L62 10L80 76L42 86Z',2],[rect(28,14,44,66,7),1],[star(5,16,7,50,42),4],['M38 68H62',3,5]],
Tag:[['M12 20H88V66H52L34 84V66H12Z',1],['M12 54H88V66H52L34 84V66H12Z',2],['M26 36H74M26 50H56',4,6]],
Jersey:[['M30 10H40C42 22 58 22 60 10H70L74 34C76 42 82 44 86 46V88H14V46C18 44 24 42 26 34Z',1],['M14 72H86V88H14Z',2],['M42 46H54V68M42 68H62',4,7]],
Boombox:[['M26 32V18H74V32',2,7],[rect(8,30,84,54,9),1],['M8 66H92V75Q92 84 83 84H17Q8 84 8 75Z',2],[circ(28,60,15),4],[circ(72,60,15),4],[circ(28,60,6),1],[circ(72,60,6),1],[rect(40,38,20,10,2),4]],
Crown:[['M12 28L32 48L50 16L68 48L88 28L80 76H20Z',1],['M18 64H82L80 76H20Z',2],[rect(20,78,60,10,3),1],[circ(50,60,7),4]],
Skip:[['M14 20V80L44 52V80L74 50L44 20V48Z',1],['M14 60V80L44 52V80L74 50L70 46Q46 62 14 60Z',2],[rect(76,20,12,60,3),1]],
Clock:[[circ(50,50,40),1],[circ(50,50,29),4],['M50 32V52L64 60',1,7]],
Shield:[['M50 8L84 20V46C84 68 70 84 50 92C30 84 16 68 16 46V20Z',1],['M50 8L84 20V46C84 68 70 84 50 92Z',2]],
Dunk:[[rect(22,64,56,8,4),1],['M28 72L36 92H64L72 72M44 72L48 92M56 72L52 92',2,4],[circ(50,34,24),1],['M50 10V58M26 34H74M34 16C46 28 46 40 34 52M66 16C54 28 54 40 66 52',0,4]],
Ankle:[[star(8,44,20),1],[star(8,27,13,50,50,.39),4],[star(4,13,5),1]],
Hand:[['M26 50V28A6 6 0 0 1 38 28V18A6 6 0 0 1 50 18V16A6 6 0 0 1 62 18V26A6 6 0 0 1 74 28V62C74 80 64 90 48 90C32 90 26 80 14 60C10 52 20 46 26 54Z',1],['M20 68C28 82 34 90 48 90C64 90 74 80 74 62V56C70 76 44 84 20 68Z',2],['M38 28V46M50 20V46M62 24V46',0,4]],
Hoop:[[rect(12,10,76,48,6),1],[rect(34,24,32,24,2),4],[rect(26,58,48,9,4),2],['M30 67L38 92H62L70 67M40 67L56 92M60 67L44 92',1,4]],
Left:[['M62 16L28 50L62 84',1,16]],Right:[['M38 16L72 50L38 84',1,16]],
Plus:[['M50 20V80M20 50H80',1,18]],
Question:[['M32 34C32 12 70 14 68 36C67 50 50 48 50 62',1,13],[circ(50,82,7.5),1]],
Mark:[['M41 14H59L55 60H45Z',1],[circ(50,79,9),1]],
Check:[['M18 52L42 76L84 26',1,17]],
Monitor:[[rect(10,16,80,52,7),1],[rect(18,24,64,36,2),4],['M50 68V80M30 84H70',1,8]],
Phone:[[rect(28,8,44,84,9),1],[rect(34,20,32,52,2),4],[circ(50,82,4),4]],
Pad:[['M28 28H72C90 28 96 76 84 78C74 80 70 64 62 64H38C30 64 26 80 16 78C4 76 10 28 28 28Z',1],['M30 38V54M22 46H38',4,6],[circ(66,42,5),4],[circ(76,50,5),4]],
Bolt:[['M58 6L18 56H44L38 94L82 40H54Z',1],['M54 40H82L38 94L44 56L62 54Z',2]],
Heart:[['M50 88C10 60 8 40 12 28C20 10 42 12 50 30C58 12 80 10 88 28C92 40 90 60 50 88Z',1],['M50 88C10 60 8 40 12 28C22 62 62 66 86 48C80 62 68 76 50 88Z',2]],
People:[[circ(30,32,13),2],[circ(70,32,13),2],['M8 78C8 50 50 50 50 78ZM50 78C50 50 92 50 92 78Z',2],[circ(50,38,16),1],['M22 90C22 54 78 54 78 90Z',1]],
Refresh:[['M80 50A30 30 0 1 1 70 28',1,11],['M58 34H84V8Z',1]],
Swap:[['M12 34H70M30 66H88',1,11],['M64 14L88 34L64 54ZM36 46L12 66L36 86Z',1]],
Film:[[rect(10,20,80,60,7),1],[rect(28,30,44,40,2),4],['M18 30V34M18 48V52M18 66V70M82 30V34M82 48V52M82 66V70',4,7],['M44 40L60 50L44 60Z',1]],
Comet:[['M60 40C40 40 20 56 6 92C32 80 52 72 66 56Z',3],['M58 34C40 36 30 50 20 78C42 68 56 62 70 52Z',2],[circ(66,34,24),1],['M44 44A24 24 0 0 0 88 44A30 30 0 0 1 44 44Z',2],[star(4,12,4,64,30),4]],
Arrow:[['M50 90L14 52H34V12H66V52H86Z',1],['M50 90L14 52H34L66 40V52H86Z',2]],
// styles
Spark:[['M50 4C53 36 64 47 96 50C64 53 53 64 50 96C47 64 36 53 4 50C36 47 47 36 50 4Z',1],['M50 34C52 44 56 48 66 50C56 52 52 56 50 66C48 56 44 52 34 50C44 48 48 44 50 34Z',4]],
Needle:[[circ(50,50,40),1],[circ(50,50,29),4],[circ(50,50,18),1],[circ(50,50,7),4],['M50 50L88 12',2,7],['M76 10V24H90L96 14L86 4Z',1]],
Volt:[['M30 8H70L58 38H82L34 94L44 56H20Z',1],['M58 38H82L34 94L44 56L60 52Z',2]],
Glider:[['M6 60C20 24 54 12 94 16C88 30 78 36 68 38C78 40 80 42 80 42C74 52 64 54 56 54C62 58 64 60 64 60C54 70 40 68 30 66C22 72 16 78 12 88C8 80 5 70 6 60Z',1],['M12 88C8 80 5 70 6 60C20 48 44 40 68 38C78 40 80 42 80 42C74 52 64 54 56 54C62 58 64 60 64 60C54 70 40 68 30 66C22 72 16 78 12 88Z',2]],
Magnet:[['M16 14H38V50C38 66 62 66 62 50V14H84V50C84 98 16 98 16 50Z',1],[rect(16,14,22,18),4],[rect(62,14,22,18),4]],
Mirage:[['M60 14C38 14 32 30 32 46V88L44 78L54 88L64 78L74 88V46C76 30 74 14 60 14Z',3],['M44 12C22 12 14 28 14 46V88L26 78L36 88L48 78L58 88V46C58 28 56 12 44 12Z',1],['M28 40V50M42 40V50',0,8]],
Captain:[[star(5,24,11,50,30),2],['M14 50L50 34L86 50V64L50 48L14 64ZM14 70L50 54L86 70V84L50 68L14 84Z',1]],
Flower:[...[0,1,2,3,4].map(i=>{const a=i*72*Math.PI/180-Math.PI/2;return[circ(+(50+Math.cos(a)*24).toFixed(1),+(50+Math.sin(a)*24).toFixed(1),18),i%2?2:1]}),[circ(50,50,13),4],[circ(50,50,6),1]],
Mouse:[[rect(26,8,48,84,24),1],['M26 42H74M50 8V42',0,5]],
Bell:[['M50 8C74 8 76 34 78 54L88 72H12L22 54C24 34 26 8 50 8Z',1],['M18 62H82L88 72H12Z',2],['M38 78C38 94 62 94 62 78Z',1]],
Medal:[['M26 6H44L56 40H40ZM74 6H56L44 40H60Z',2],[circ(50,62,28),1],[star(5,17,8,50,63),4]],
Sound:[['M8 36H28L52 14V86L28 64H8Z',1],['M66 34C76 44 76 56 66 66M78 20C96 38 96 62 78 80',2,8]],
}
Object.assign(I,{
Flake:[...[0,1,2,3,4,5].flatMap(i=>{const a=i*Math.PI/3,x=Math.sin(a),y=-Math.cos(a),q=(r,b)=>`${(50+Math.sin(a+b)*r).toFixed(1)} ${(50-Math.cos(a+b)*r).toFixed(1)}`;return[[`M50 50L${q(42,0)}M${q(24,0)}L${q(36,.42)}M${q(24,0)}L${q(36,-.42)}`,1,8]]})],
Wave:[['M6 64C6 30 30 10 56 12C82 14 92 40 78 54C66 64 50 52 60 40C40 36 42 74 94 70V88H6Z',1],['M6 78Q28 66 50 78T94 78V90H6Z',2]],
Eclipse:[[star(12,45,33),1],[circ(50,50,29),4],['M50 21A29 29 0 0 1 50 79A40 40 0 0 0 50 21Z',2]],
Sunrise:[[star(12,45,30,50,58),2],[circ(50,58,25),1],['M4 66H96V90H4Z',3],['M18 78H46M56 78H82',1,5]],
})
const grads=`<linearGradient id="t1" gradientUnits="userSpaceOnUse" x1="50" y1="6" x2="50" y2="94"><stop stop-color="#fff"/><stop offset="1" stop-color="#cfd8f4"/></linearGradient><linearGradient id="t2" gradientUnits="userSpaceOnUse" x1="50" y1="6" x2="50" y2="94"><stop stop-color="#c3cdf0"/><stop offset="1" stop-color="#94a3d8"/></linearGradient>`
const names=Object.keys(I),glyph=n=>{const a=I[n],W=11
 const d=(s,ink)=>s.map(([p,t,w])=>w?`<path d="${p}" fill="none" stroke="${ink?INK:T[t]}" stroke-width="${ink?w+W:w}"/>`:`<path d="${p}" fill="${ink?INK:T[t]}" stroke="${ink?INK:'none'}" stroke-width="${ink?W:0}"/>`).join('')
 return d(a.filter(q=>q[1]!=0),1)+d(a,0)}
const own={Rookie:'Star',Sniper:'Needle',Racer:'Bolt',Wall:'Shield',Sky:'Glider',Hook:'Magnet',Ghost:'Mirage',Coach:'Captain',Blaze:'Aura',Frost:'Flake',Thunder:'Volt',Bloom:'Flower',Tide:'Wave',Stardust:'Spark',Eclipse:'Eclipse',Sunrise:'Sunrise'}
const power=Object.entries(own),icon=names.filter(n=>!['Needle','Volt','Glider','Magnet','Mirage','Captain','Flower','Flake','Wave','Eclipse','Sunrise'].includes(n))
const sheet=(list,row,cell)=>`<defs>${grads}</defs>`+list.map((n,i)=>`<svg x="${i%row*cell+3}" y="${(i/row|0)*cell+3}" width="${cell-6}" height="${cell-6}" viewBox="-6 -6 112 112" stroke-linejoin="round" stroke-linecap="round">${glyph(n)}</svg>`).join('')
// ---- plates, one and a half times as big as in the game. Two corners are cut: top right and bottom left.
const S=256,B=240 // a cell, and the plate in it
const cut=(a,r,c,dx=0,dy=0)=>{const x=a+dx,y=a+dy,w=B-2*a,h=B-2*a,k=Math.max(c-a*.586,3),q=Math.max(r-a*.5,2) // a: how far inside
 return `M${x+q} ${y}H${x+w-k}L${x+w} ${y+k}V${y+h-q}Q${x+w} ${y+h} ${x+w-q} ${y+h}H${x+k}L${x} ${y+h-k}V${y+q}Q${x} ${y} ${x+q} ${y}Z`}
const P={}
for(const [n,r,c,l,rim,f] of [['Big',9,50,6,7,0],['Mid',6,27,5,7,8],['Low',4,16,4.5,4.5,5]]){
 const i=l+rim,g=n+'g'
 // outline, a bright rim that gets darker below, a groove, and the body a little darker than the rim
 P[n+'Metal']=`<defs><linearGradient id="${g}" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff"/><stop offset=".25" stop-color="#e2e2ec"/><stop offset="1" stop-color="#8b8b9c"/></linearGradient></defs><path d="${cut(0,r,c)}" fill="${INK}"/><path d="${cut(l,r,c)}" fill="url(#${g})"/><path d="${cut(i,r,c)}" fill="#3e3e4e"/><path d="${cut(i+3,r,c)}" fill="#ececf4"/>`
 P[n+'Plate']=`<path d="${cut(0,r,c)}" fill="${INK}"/><path d="${cut(l,r,c)}" fill="#fff"/>`
 P[n+'Line']=`<path d="${cut(l/2+1,r,c)}" fill="none" stroke="#fff" stroke-width="${l+1}"/>`
 P[n+'Fill']=`<path d="${cut(0,r,c)}" fill="#fff"/>`
}
P.BigEdge=`<defs><linearGradient id="be" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#fff"/><stop offset=".5" stop-color="#8f8fa4"/><stop offset="1" stop-color="#fff"/></linearGradient></defs><path d="${cut(10,9,50)}" fill="none" stroke="url(#be)" stroke-width="4"/>`
P.MidEdge=`<path d="${cut(3,6,27)}" fill="none" stroke="url(#be)" stroke-width="5"/>`
P.Glow=`<path d="${cut(46,6,30)}" fill="#fff" filter="url(#b)"/>`
P.Shade=`<defs><linearGradient id="sh" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient></defs><rect width="${B}" height="${B}" fill="url(#sh)"/>`
const plates=Object.keys(P),at=(i,s)=>`<svg x="${i%4*S+8}" y="${(i/4|0)*S+8}" width="${B}" height="${B}">${s}</svg>`
// ---- shapes that never stretch
const hexa=(R,r)=>{const v=[...Array(6)].map((_,i)=>{const a=i*Math.PI/3-Math.PI/2;return[120+Math.cos(a)*R*.97,120+Math.sin(a)*R]});let d='';v.forEach((q,i)=>{const p=v[(i+5)%6],n=v[(i+1)%6],L=Math.hypot(p[0]-q[0],p[1]-q[1]),u=o=>[q[0]+(o[0]-q[0])*r/L,q[1]+(o[1]-q[1])*r/L].map(x=>x.toFixed(1)).join(' ');d+=(i?'L':'M')+u(p)+'Q'+q.map(x=>x.toFixed(1)).join(' ')+' '+u(n)});return d+'Z'}
const F={
Hex:`<defs><linearGradient id="h1" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff"/><stop offset=".45" stop-color="#c4c4d2"/><stop offset="1" stop-color="#6d6d80"/></linearGradient><linearGradient id="h2" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#8a8a9c"/><stop offset="1" stop-color="#2c2c3a"/></linearGradient><clipPath id="hc"><path d="${hexa(86,9)}"/></clipPath></defs><path d="${hexa(119,14)}" fill="${INK}"/><path d="${hexa(111,13)}" fill="url(#h1)"/><path d="${hexa(92,10)}" fill="#24242f"/><path d="${hexa(86,9)}" fill="url(#h2)"/><g clip-path="url(#hc)" fill="#fff"><path d="M20 180L150 10H190L60 180Z" opacity=".16"/><path d="M90 200L210 40H222L102 200Z" opacity=".16"/>${[...Array(40)].map((_,i)=>`<circle cx="${44+i%8*21+(i>>3)%2*10}" cy="${132+(i>>3)*17}" r="${2.5+(i>>3)*.9}" opacity=".13"/>`).join('')}</g>`,
HexGlow:`<path d="${hexa(84,12)}" fill="#fff" filter="url(#b)"/>`,
Dot:`<circle cx="120" cy="120" r="116" fill="#fff"/>`,
Ring:`<circle cx="120" cy="120" r="108" fill="none" stroke="#fff" stroke-width="14"/>`,
Soft:`<defs><radialGradient id="g"><stop stop-color="#fff"/><stop offset=".35" stop-color="#fff" stop-opacity=".55"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs><circle cx="120" cy="120" r="119" fill="url(#g)"/>`,
Shine:`<path d="M120 4C124 92 148 116 236 120C148 124 124 148 120 236C116 148 92 124 4 120C92 116 116 92 120 4Z" fill="#fff"/>`,
Tail:`<defs><linearGradient id="t"><stop stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient></defs><path d="M2 120L22 104H238V108L60 114L238 118V122L40 128L160 134V136H22Z" fill="url(#t)"/>`,
Badge:`<circle cx="120" cy="120" r="116" fill="${INK}"/><circle cx="120" cy="120" r="99" fill="#fff"/><path d="M106 48H134L129 138H111Z" fill="#fff" stroke="${INK}" stroke-width="0"/>`,
Loader:`<defs><linearGradient id="q" x1="0" x2="1"><stop stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient></defs><path d="M120 22A98 98 0 1 1 24 142" fill="none" stroke="url(#q)" stroke-width="28" stroke-linecap="round"/>`,
Banner:`<path d="M8 40H232L196 200H44Z" fill="${INK}"/><path d="M22 50H218L188 190H52Z" fill="#fff"/>`,
Half:`<path d="M0 0H240V240Z" fill="#fff"/>`,
Speed:`<path d="M0 120L240 104V136Z" fill="#fff"/>`,
Paint:`<path d="M6 92C40 60 70 96 104 74C150 44 190 70 234 52C222 90 236 110 214 134C230 160 190 168 160 164C120 186 80 158 52 178C40 150 20 160 28 130C10 126 22 104 6 92Z" fill="#fff"/><circle cx="26" cy="196" r="9" fill="#fff"/><circle cx="206" cy="190" r="13" fill="#fff"/><circle cx="60" cy="36" r="8" fill="#fff"/>`,
}
const flats=Object.keys(F)
// ---- patterns: they repeat without a seam
const ball=(x,y,r,a)=>`<g transform="translate(${x} ${y}) rotate(${a}) scale(${r/38}) translate(-50 -50)" fill="none" stroke="#fff" stroke-width="3.4"><path d="${circ(50,50,38)}M50 12V88M12 50H88M24 22C42 38 42 62 24 78M76 22C58 38 58 62 76 78"/></g>`
const wrap=(s,W)=>[-W,0,W].flatMap(x=>[-W,0,W].map(y=>`<g transform="translate(${x} ${y})">${s}</g>`)).join('')
const BLUR=`<defs><filter id="b" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="17"/></filter></defs>`
const page={
 Icons1:[1024,1024,sheet(icon.slice(0,36),6,170)],Icons2:[1024,1024,sheet(icon.slice(36),6,170)],Powers:[1024,1024,sheet(power.map(a=>a[1]),4,256)],
 Plates:[1024,1024,BLUR+plates.map((n,i)=>at(i,P[n])).join('')],
 Shapes:[1024,1024,BLUR+flats.map((n,i)=>at(i,F[n])).join('')],
 Balls:[512,512,wrap(ball(120,120,96,18)+ball(390,96,52,-25)+ball(300,320,70,40)+ball(70,400,48,-10)+ball(450,440,58,65),512)],
 Wheel:[512,512,`<path d="M14 6A492 492 0 0 1 506 498L262 498A248 248 0 0 0 14 250Z" fill="#fff"/>`],
 Dots:[256,256,[...Array(64)].map((_,i)=>`<circle cx="${i%8*32+(i>>3)%2*16+8}" cy="${(i>>3)*32+16}" r="8.5" fill="#fff"/><circle cx="${i%8*32+(i>>3)%2*16+8-256}" cy="${(i>>3)*32+16}" r="8.5" fill="#fff"/>`).join('')],
 Stripes:[256,256,[-1,0,1,2].map(k=>`<path d="M${k*256+30} 256L${k*256+158} 0H${k*256+222}L${k*256+94} 256ZM${k*256+118} 256L${k*256+246} 0H${k*256+262}L${k*256+134} 256Z" fill="#fff"/>`).join('')],
 Rays:[1024,1024,[...Array(28)].map((_,i)=>{const a=i*Math.PI/14+(i*7919%13)/60,w=.035+(i*104729%17)/230;return`<path d="M512 512L${512+Math.cos(a-w)*760} ${512+Math.sin(a-w)*760}L${512+Math.cos(a+w)*760} ${512+Math.sin(a+w)*760}Z" fill="url(#r)"/>`}).join('')+`<defs><radialGradient id="r" gradientUnits="userSpaceOnUse" cx="512" cy="512" r="512"><stop offset=".12" stop-color="#fff" stop-opacity="0"/><stop offset=".45" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>`],
}
fs.mkdirSync(out,{recursive:true})
const b=await p.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--no-sandbox']}),g=await b.newPage()
for(const [n,[w,h,s]] of Object.entries(page)){await g.setViewport({width:w,height:h});await g.setContent(`<style>*{margin:0}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">${s}</svg>`);await g.screenshot({path:`${out}/${n}.png`,omitBackground:true})}
await b.close()
for(const [n,l] of [['Icons',icon],['Powers',power.map(a=>a[0])],['Plates',plates],['Shapes',flats]])console.log(n,l.length,l.join(' '))
