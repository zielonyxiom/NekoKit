// node flat.mjs [out dir]   draws the flat art with Chrome: neon frames to stretch, icons, patterns to repeat
// LOGO_FONT=path to Bangers-Regular.ttf from Google Fonts, for the letters of Mvp.png
// Almost everything is white, grey and black, so ImageColor3 can give it any color. Black stays black.
import p from '../../preview/node_modules/puppeteer-core/lib/puppeteer/puppeteer-core.js';import fs from 'fs'
const out=process.argv[2]||'../images',INK='#07060d'
// the tones of an icon: 1 light, 2 its shade, 3 darker, 4 what is inside, 0 a hole
const T={0:INK,1:'#fff',2:'#dedee8',3:'#a4a4b4',4:'#17131f'}
const poly=a=>'M'+a.map(q=>q.join(' ')).join('L')+'Z'
const star=(n,R,r,cx=50,cy=50,o=0)=>poly([...Array(n*2)].map((_,i)=>{const a=i*Math.PI/n-Math.PI/2+o,k=i%2?r:R;return[(cx+Math.cos(a)*k).toFixed(1),(cy+Math.sin(a)*k).toFixed(1)]}))
const circ=(x,y,r)=>`M${x-r} ${y}a${r} ${r} 0 1 0 ${2*r} 0a${r} ${r} 0 1 0 ${-2*r} 0Z`
const rect=(x,y,w,h,r=0)=>`M${x+r} ${y}H${x+w-r}Q${x+w} ${y} ${x+w} ${y+r}V${y+h-r}Q${x+w} ${y+h} ${x+w-r} ${y+h}H${x+r}Q${x} ${y+h} ${x} ${y+h-r}V${y+r}Q${x} ${y} ${x+r} ${y}Z`
// [shape, tone] is filled, [shape, tone, wide] is a line
const I={
Aura:[['M50 6C56 22 74 26 76 46C80 42 81 36 80 31C92 46 92 90 50 92C8 90 8 46 20 31C19 36 20 42 24 46C26 26 44 22 50 6Z',2],['M50 34C54 46 66 50 66 66C66 80 58 86 50 86C42 86 34 80 34 66C34 50 46 46 50 34Z',1]],
Bag:[['M36 20C36 8 64 8 64 20',2,7],[rect(20,20,60,68,16),1],[rect(28,54,44,28,7),2],['M28 64H72',0,4],[rect(45,59,10,12,3),1],['M36 32H64',3,6]],
Play:[['M28 14Q22 10 22 19V81Q22 90 28 86L82 55Q88 50 82 45Z',1],['M22 60V81Q22 90 28 86L82 55Q86 52 85 49Q60 66 22 60Z',2]],
Gift:[['M50 28C30 28 24 8 36 8C46 8 50 20 50 28C50 20 54 8 64 8C76 8 70 28 50 28Z',2],[rect(16,42,68,46,6),1],['M16 70H84V82Q84 88 78 88H22Q16 88 16 82Z',2],[rect(10,28,80,18,5),1],['M50 28V88',4,12]],
Star:[[star(5,42,20,50,53),1],['M50 53L74.5 87L50 74L25.5 87L31 61Z',2]],
Trophy:[['M24 22H10C10 44 22 50 32 50M76 22H90C90 44 78 50 68 50',2,7],['M26 12H74V36C74 54 64 62 50 62C36 62 26 54 26 36Z',1],['M58 12H74V36C74 54 64 62 50 62C62 54 60 36 58 12Z',2],['M45 60H55V74H45Z',2],[rect(30,74,40,14,4),1]],
Cross:[['M24 24L76 76M76 24L24 76',1,17]],
Search:[['M62 62L84 84',2,14],[circ(42,42,28),1],[circ(42,42,17),4],['M32 38A12 12 0 0 1 44 30',1,5]],
Lock:[['M32 46V32C32 10 68 10 68 32V46',2,10],[rect(20,42,60,46,9),1],['M20 70H80V79Q80 88 71 88H29Q20 88 20 79Z',2],['M50 58V72',0,9]],
Unlock:[['M32 46V30C32 8 66 8 68 26',2,10],[rect(20,42,60,46,9),1],['M20 70H80V79Q80 88 71 88H29Q20 88 20 79Z',2],['M50 58V72',0,9]],
Gear:[['M42.8 17.8L43.3 5.5L56.7 5.5L57.2 17.8L67.7 22.1L76.7 13.8L86.2 23.3L77.9 32.3L82.2 42.8L94.5 43.3L94.5 56.7L82.2 57.2L77.9 67.7L86.2 76.7L76.7 86.2L67.7 77.9L57.2 82.2L56.7 94.5L43.3 94.5L42.8 82.2L32.3 77.9L23.3 86.2L13.8 76.7L22.1 67.7L17.8 57.2L5.5 56.7L5.5 43.3L17.8 42.8L22.1 32.3L13.8 23.3L23.3 13.8L32.3 22.1Z',1],[circ(50,50,34),1],[circ(50,50,15),4]],
Crown:[['M12 28L32 48L50 16L68 48L88 28L80 76H20Z',1],['M18 64H82L80 76H20Z',2],[rect(20,78,60,10,3),1],[circ(50,60,7),4]],
Skip:[['M14 20V80L44 52V80L74 50L44 20V48Z',1],['M14 60V80L44 52V80L74 50L70 46Q46 62 14 60Z',2],[rect(76,20,12,60,3),1]],
Clock:[[circ(50,50,40),1],[circ(50,50,29),4],['M50 32V52L64 60',1,7]],
Shield:[['M50 8L84 20V46C84 68 70 84 50 92C30 84 16 68 16 46V20Z',1],['M50 8L84 20V46C84 68 70 84 50 92Z',2]],
Left:[['M62 16L28 50L62 84',1,16]],
Right:[['M38 16L72 50L38 84',1,16]],
Plus:[['M50 20V80M20 50H80',1,18]],
Question:[['M32 34C32 12 70 14 68 36C67 50 50 48 50 62',1,13],[circ(50,82,7.5),1]],
Check:[['M18 52L42 76L84 26',1,17]],
Bolt:[['M58 6L18 56H44L38 94L82 40H54Z',1],['M54 40H82L38 94L44 56L62 54Z',2]],
Heart:[['M50 88C10 60 8 40 12 28C20 10 42 12 50 30C58 12 80 10 88 28C92 40 90 60 50 88Z',1],['M50 88C10 60 8 40 12 28C22 62 62 66 86 48C80 62 68 76 50 88Z',2]],
People:[[circ(30,32,13),2],[circ(70,32,13),2],['M8 78C8 50 50 50 50 78ZM50 78C50 50 92 50 92 78Z',2],[circ(50,38,16),1],['M22 90C22 54 78 54 78 90Z',1]],
Refresh:[['M80 50A30 30 0 1 1 70 28',1,11],['M58 34H84V8Z',1]],
Mouse:[[rect(26,8,48,84,24),1],['M26 42H74M50 8V42',0,5]],
Medal:[['M26 6H44L56 40H40ZM74 6H56L44 40H60Z',2],[circ(50,62,28),1],[star(5,17,8,50,63),4]],
Sound:[['M8 36H28L52 14V86L28 64H8Z',1],['M66 34C76 44 76 56 66 66M78 20C96 38 96 62 78 80',2,8]],
Spark:[['M50 4C53 36 64 47 96 50C64 53 53 64 50 96C47 64 36 53 4 50C36 47 47 36 50 4Z',1],['M50 34C52 44 56 48 66 50C56 52 52 56 50 66C48 56 44 52 34 50C44 48 48 44 50 34Z',4]],
Film:[[rect(10,20,80,60,7),1],[rect(28,30,44,40,2),4],['M18 30V34M18 48V52M18 66V70M82 30V34M82 48V52M82 66V70',4,7],['M44 40L60 50L44 60Z',1]],
Bell:[['M50 8C74 8 76 34 78 54L88 72H12L22 54C24 34 26 8 50 8Z',1],['M18 62H82L88 72H12Z',2],['M38 78C38 94 62 94 62 78Z',1]],
Phone:[[rect(28,8,44,84,9),1],[rect(34,20,32,52,2),4],[circ(50,82,4),4]],
Flake:[...[0,1,2,3,4,5].flatMap(i=>{const a=i*Math.PI/3,x=Math.sin(a),y=-Math.cos(a),q=(r,b)=>`${(50+Math.sin(a+b)*r).toFixed(1)} ${(50-Math.cos(a+b)*r).toFixed(1)}`;return[[`M50 50L${q(42,0)}M${q(24,0)}L${q(36,.42)}M${q(24,0)}L${q(36,-.42)}`,1,8]]})],
Store:[['M16 14H84L94 40H6Z',1],['M6 40H94C94 56 74 56 72 42C70 56 52 56 50 42C48 56 30 56 28 42C26 56 6 56 6 40Z',2],['M14 58H86V88H14Z',1],[rect(24,64,22,24,2),4],[rect(54,64,24,14,2),4]],
Figure:[[circ(22,24,15),1],['M22 9V39M8 24H36M12 13C20 20 20 28 12 35M32 13C24 20 24 28 32 35',4,3],[circ(66,22,12),1],['M40 34L58 36L76 40L88 20L96 26L84 54L74 58L72 70L84 92H70L60 74L50 86L30 92L28 82L44 76L52 58L52 48L38 44Z',1]],
Emote:[[circ(52,18,11),1],['M22 26L34 36H64L78 24L86 32L68 48L66 62L80 76L74 92L62 88L66 80L52 68L38 74L34 92H22L26 66L40 58V48L30 46L14 34Z',1],['M8 60C4 68 4 76 8 84M92 52C97 58 98 64 96 72',1,5]],
Title:[[circ(38,26,18),1],['M6 88C6 50 40 46 56 56L52 70L66 88Z',1],['M62 56H78L96 74L80 92L62 74Z',1],[circ(71,65,4.5),4]],
Hi:[['M10 10H90Q96 10 96 16V66Q96 72 90 72H48L28 92V72H10Q4 72 4 66V16Q4 10 10 10Z',1],['M20 24V58M40 24V58M20 41H40M58 24V58M76 24V44',4,9],[circ(76,56,5.5),4]],
Sort:[['M50 8L88 46H66V66H34V46H12Z',1],[rect(34,72,32,8,1),1],[rect(34,85,32,8,1),1]],
Info:[[circ(50,50,40),1],[rect(44,44,12,30,2),4],[circ(50,30,7.5),4]],
Mail:[['M8 22H92V78H8Z',1],['M10 24L50 56L90 24',4,7]],
Burst:[[star(12,46,24),1],[circ(50,50,18),4],[star(4,16,6),1]],
Gem:[['M28 14H72L94 40L50 92L6 40Z',1],['M6 40H94L50 92Z',2],['M28 14L36 40L50 92L64 40L72 14M36 40L50 14L64 40',4,3.5]],
Coin:[[circ(50,50,42),2],[circ(50,50,33),1],['M56 24L32 54H47L42 76L68 45H53Z',4]],
Podium:[[rect(8,58,24,34,2),2],[rect(38,40,24,52,2),1],[rect(68,50,24,42,2),2],[star(5,18,8,50,20),1]],
Cards:[['M16 24L52 12L66 72L30 84Z',2],[rect(40,18,42,64,6),1],['M61 34L72 50L61 66L50 50Z',4]],
Arrow:[['M4 32H48V8L96 50L48 92V68H4L20 50Z',1]],
Flame:[['M50 4C58 24 82 32 82 60C82 80 68 94 50 94C32 94 18 80 18 60C18 48 26 40 30 28C36 36 38 40 40 46C48 36 52 22 50 4Z',1],['M50 50C56 62 64 66 64 76C64 86 58 90 50 90C42 90 36 86 36 76C36 66 46 62 50 50Z',4]],
Whistle:[['M10 34H62V22H78V34H92V50H72C76 78 28 92 22 62L10 50Z',1],[circ(47,62,10),4]],
Target:[[circ(50,50,42),1],[circ(50,50,31),4],[circ(50,50,20),1],[circ(50,50,9),4]],
Swords:[['M12 10L30 12L78 66L66 78L14 28ZM60 88L88 60L94 66L82 76L90 86L84 92L74 84L66 94Z',1],['M88 10L70 12L22 66L34 78L86 28ZM40 88L12 60L6 66L18 76L10 86L16 92L26 84L34 94Z',1]],
Pin:[['M50 6C76 6 88 26 80 48C74 64 58 80 50 94C42 80 26 64 20 48C12 26 24 6 50 6Z',1],[circ(50,38,13),4]],
BallVolley:[[circ(50,50,44),1],['M50 50C30 44 20 26 24 14M50 50C64 34 84 32 93 40M50 50C52 70 40 88 28 88M38 45C40 28 46 14 54 6M27 36C27 26 30 16 34 9M60 41C74 46 86 58 90 68M72 35C82 38 90 46 94 52M50 62C36 70 20 70 10 64M48 76C36 82 24 80 16 76',4,4.6]],
BallSoccer:[[circ(50,50,44),1],[poly([[50,33],[66,45],[60,64],[40,64],[34,45]]),4],['M50 33V16M66 45L83 39M60 64L71 79M40 64L29 79M34 45L17 39',4,4.6],['M36 9L50 17L64 9L50 5ZM93 35L83 39L82 55L94 54ZM76 86L71 79L56 84L62 94ZM24 86L29 79L44 84L38 94ZM7 35L17 39L18 55L6 54Z',4]],
BallBasket:[[circ(50,50,44),1],['M50 6V94M6 50H94M20 17C42 36 42 64 20 83M80 17C58 36 58 64 80 83',4,4.6]],
BallTennis:[[circ(50,50,44),1],['M20 17C46 34 46 66 20 83M80 17C54 34 54 66 80 83',4,5.5]],
BallGrid:[['M8 92C0 46 46 0 92 8C100 54 54 100 8 92Z',1],['M34 66L66 34M37 53L47 63M45 45L55 55M53 37L63 47',4,4.6],['M10 66C20 70 30 80 34 90M66 10C70 20 80 30 90 34',4,4.6]],
BallBase:[[circ(50,50,44),1],['M20 17C40 34 40 66 20 83M80 17C60 34 60 66 80 83',4,3.4],['M23 30L34 25M28 42L39 39M28 58L39 61M23 70L34 75M77 30L66 25M72 42L61 39M72 58L61 61M77 70L66 75',4,3.4]]
}
const names=Object.keys(I),glyph=n=>{const W=9,d=(s,ink)=>s.map(([p,t,w])=>w?`<path d="${p}" fill="none" stroke="${ink?INK:T[t]}" stroke-width="${ink?w+W:w}"/>`:`<path d="${p}" fill="${ink?INK:T[t]}" stroke="${ink?INK:'none'}" stroke-width="${ink?W:0}"/>`).join('')
 return d(I[n].filter(q=>q[1]&&q[1]!=4),1)+d(I[n],0)}
const sheet=(list,row,cell)=>list.map((n,i)=>`<svg x="${i%row*cell+3}" y="${(i/row|0)*cell+3}" width="${cell-6}" height="${cell-6}" viewBox="-6 -6 112 112" stroke-linejoin="round" stroke-linecap="round">${glyph(n)}</svg>`).join('')
// ---- frames that stretch. 256 big, the middle 56 pixels stretch. 24 pixels around are for the glow.
const round=(P,r)=>P.map((q,i)=>{const a=P[(i+P.length-1)%P.length],b=P[(i+1)%P.length],u=o=>{const L=Math.hypot(o[0]-q[0],o[1]-q[1]);return[q[0]+(o[0]-q[0])*r/L,q[1]+(o[1]-q[1])*r/L].map(x=>x.toFixed(1)).join(' ')};return(i?'L':'M')+u(a)+'Q'+q.join(' ')+' '+u(b)}).join('')+'Z'
const G=24,sq=(i,r)=>rect(G+i,G+i,256-2*G-2*i,256-2*G-2*i,r),SL=26
const sl=(i,r)=>round([[G+SL+i*.9,G+i],[256-G-i*1.1,G+i],[256-G-SL-i*.9,256-G-i],[G+i*1.1,256-G-i]],r)
const tl=(i,r)=>round([[G+9+i*.98,G+i],[256-G-i*1.02,G+i],[256-G-9-i*.98,256-G-i],[G+i*1.02,256-G-i]],r)
const halo=d=>`<path d="${d}" fill="#fff" stroke="#fff" stroke-width="9" filter="url(#g)"/><path d="${d}" fill="none" stroke="#fff" stroke-width="6" opacity=".55"/>`
const dots=(id,x0,y0,x1,y1,step,big,fade)=>{let s='';for(let y=y0,k=0;y<y1;y+=step/2,k++)for(let x=x0+(k%2)*step/2;x<x1;x+=step){const r=big*fade(x,y);if(r>.4)s+=`<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${r.toFixed(1)}"/>`}return`<g clip-path="url(#${id})">${s}</g>`}
const lg=(id,a,b,x=0)=>`<linearGradient id="${id}" x1="0" y1="0" x2="${x}" y2="${x?0:1}"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`
const clip=(id,d)=>`<clipPath id="${id}"><path d="${d}"/></clipPath>`
const hatch=(id,c,o)=>`<g clip-path="url(#${id})" fill="${c}" opacity="${o}">${[0,1,2,3,4].map(i=>`<path d="M${196+i*17-26} 240L${196+i*17+34} 16h${8-i}L${204+i*17-26-i} 240Z"/>`).join('')}</g>`
const P={
// a black tile that leans a little: light outside, a black band, a neon line with light inside, dots at the bottom
Tile:`<defs>${clip('t1',tl(17,17))}${lg('t2','#070509','#141418')}</defs>${halo(tl(0,34))}<path d="${tl(0,34)}" fill="${INK}"/><path d="${tl(1.5,33)}" fill="none" stroke="#fff" stroke-width="3" opacity=".6"/><path d="${tl(13,21)}" fill="url(#t2)"/><g fill="#6a6a74">${dots('t1',34,118,236,240,22,9,(x,y)=>(y-104)/120)}</g><g clip-path="url(#t1)"><path d="${tl(13,21)}" fill="none" stroke="#fff" stroke-width="22" filter="url(#g)" opacity=".62"/></g><path d="${tl(15,20)}" fill="none" stroke="#fff" stroke-width="7"/>`,
// the same, full of its color
Glow:`<path d="${sq(8,26)}" fill="#fff" filter="url(#g2)"/>`,
Slant:`<defs>${clip('s1',sl(9,14))}${lg('s2','#a4a4b0','#fdfdff')}</defs>${halo(sl(0,20))}<path d="${sl(0,20)}" fill="${INK}"/><path d="${sl(5,17)}" fill="#fff"/><path d="${sl(12,12)}" fill="url(#s2)"/>${hatch('s1','#fff',.55)}<path d="${sl(12,12)}" fill="none" stroke="#6c6c78" stroke-width="2.5" opacity=".6"/>`,
SlantDark:`<defs>${clip('d1',sl(9,14))}${lg('d2','#040308','#17171c')}</defs>${halo(sl(0,20))}<path d="${sl(0,20)}" fill="${INK}"/><path d="${sl(7,16)}" fill="url(#d2)"/><g clip-path="url(#d1)"><path d="${sl(8,16)}" fill="none" stroke="#fff" stroke-width="20" filter="url(#g)" opacity=".5"/></g>${hatch('d1','#8c8c98',.6)}<path d="${sl(8,16)}" fill="none" stroke="#fff" stroke-width="8"/>`,
// a window: black, a thin line inside, light around it
Window:`${halo(sq(0,30))}<path d="${sq(0,30)}" fill="#0b0b0e"/><path d="${sq(12,20)}" fill="none" stroke="#fff" stroke-width="4"/>`,
Card:`<path d="${rect(0,0,256,256,40)}" fill="#fff"/>`,
Line:`<path d="${rect(4,4,248,248,36)}" fill="none" stroke="#fff" stroke-width="8"/>`,
Row:`<defs>${lg('r1','#fff','#c4c4ce')}</defs><path d="${rect(0,6,256,250,40)}" fill="#3c3c44"/><path d="${rect(0,0,256,246,40)}" fill="url(#r1)"/>`,
Pill:`<path d="${rect(0,0,256,256,128)}" fill="#fff"/>`,
PillLine:`<path d="${rect(9,9,238,238,119)}" fill="none" stroke="#fff" stroke-width="18"/>`,
// a tab that sticks to the left side of a window
Tab:`<defs>${lg('b1','#fff','#a8a8b8')}<clipPath id="b2"><path d="M50 14H256V242H50Q14 242 14 206V50Q14 14 50 14Z"/></clipPath></defs><path d="M46 0H256V256H46Q0 256 0 210V46Q0 0 46 0Z" fill="${INK}"/><path d="M50 14H256V242H50Q14 242 14 206V50Q14 14 50 14Z" fill="url(#b1)"/><path clip-path="url(#b2)" d="M0 150Q110 120 150 0H256V256H0Z" fill="#000" opacity=".13"/>`,
Key:`<path d="${rect(6,6,244,244,34)}" fill="#17161c"/><path d="${rect(16,16,224,206,26)}" fill="#fff"/><path d="M16 196V206Q16 238 48 238H208Q240 238 240 206V196Q240 222 214 222H42Q16 222 16 196Z" fill="#a9a9b4"/>`,
// neon on its left side, fading to the right
Odds:`<defs>${lg('o1','#fff','#fff" stop-opacity=".22',1)}${clip('o2',sq(8,22))}</defs><path d="${sq(0,30)}" fill="none" stroke="url(#o1)" stroke-width="15" filter="url(#g)"/><path d="${sq(0,28)}" fill="#080a13"/><g clip-path="url(#o2)"><path d="${sq(8,22)}" fill="none" stroke="url(#o1)" stroke-width="26" filter="url(#g)" opacity=".6"/></g><path d="${sq(7,22)}" fill="none" stroke="url(#o1)" stroke-width="8"/>`,
Shade:`<defs>${lg('sh','#fff','#fff" stop-opacity="0')}</defs><rect width="256" height="256" fill="url(#sh)"/>`,
Edge:`<defs>${lg('e1','#fff','#7a7a88')}</defs><path d="${rect(3,3,250,250,37)}" fill="none" stroke="url(#e1)" stroke-width="6"/>`,
SlantLine:`<path d="${sl(4,18)}" fill="none" stroke="#fff" stroke-width="10"/>`,
}
const plates=Object.keys(P)
// ---- shapes that never stretch
const C4=(k,w=1)=>`M128 ${128-k}C${128+6*w} ${128-k*.3} ${128+k*.3} ${128-6*w} ${128+k} 128C${128+k*.3} ${128+6*w} ${128+6*w} ${128+k*.3} 128 ${128+k}C${128-6*w} ${128+k*.3} ${128-k*.3} ${128+6*w} ${128-k} 128C${128-k*.3} ${128-6*w} ${128-6*w} ${128-k*.3} 128 ${128-k}Z`
const F={
Spikes:`<path d="M176 256C120 256 92 214 100 176C70 170 34 164 4 150C40 150 70 144 98 130C92 88 84 46 70 4C100 40 122 70 140 92C176 80 220 90 256 130V256Z" fill="${INK}"/>`,
Shine:`<path d="${C4(122,1.6)}" fill="#fff" filter="url(#g)" opacity=".7"/><path d="${C4(116,1.6)}" fill="#fff"/>`,
Soft:`<defs><radialGradient id="q1"><stop stop-color="#fff"/><stop offset=".35" stop-color="#fff" stop-opacity=".55"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs><circle cx="128" cy="128" r="127" fill="url(#q1)"/>`,
Dot:`<circle cx="128" cy="128" r="125" fill="#fff"/>`,
Ring:`<circle cx="128" cy="128" r="114" fill="none" stroke="#fff" stroke-width="16"/>`,
Badge:`<circle cx="128" cy="128" r="122" fill="#0a0810"/><path d="M106 44H152L142 152H116Z" fill="#fff"/><circle cx="129" cy="190" r="20" fill="#fff"/>`,
Burst:`<path transform="translate(128 128) scale(1.26) translate(-50 -50)" d="${star(16,98,66,50,50)}" fill="#fff"/><path transform="translate(128 128) scale(1.0) translate(-50 -50)" d="${star(16,98,64,50,50,.1)}" fill="#dcdce6"/>`,
Aim:`<circle cx="128" cy="128" r="104" fill="none" stroke="#fff" stroke-width="17"/><path d="M128 6V52M128 204V250M6 128H52M204 128H250" stroke="#fff" stroke-width="17"/><path d="M96 122V100C96 66 160 66 160 100V122" fill="none" stroke="#fff" stroke-width="16"/><path d="${rect(82,116,92,66,12)}" fill="none" stroke="#fff" stroke-width="16"/><path d="M128 140V160" stroke="#fff" stroke-width="13" stroke-linecap="round"/>`,
Click:`<path d="M128 14C64 14 44 54 44 104V160C44 212 80 244 128 244S212 212 212 160V104C212 54 192 14 128 14Z" fill="#fff" stroke="#17161c" stroke-width="13"/><path d="M121 21C70 24 51 58 50 108H121Z" fill="#ff2d3d"/><path d="M128 20V110M48 110H208" stroke="#17161c" stroke-width="10"/>`,
Four:`<g fill="#fff"><path d="M128 14L170 56L128 98L86 56ZM128 158L170 200L128 242L86 200ZM56 86L98 128L56 170L14 128ZM200 86L242 128L200 170L158 128Z"/></g>`,
Cross:`<path d="M62 40L128 100L194 40L222 66L160 128L222 190L194 216L128 156L62 216L34 190L96 128L34 66Z" fill="${INK}"/>`,
Zap:`<path d="M4 252L30 150L46 186L88 96L92 160L150 104L136 176L206 150L176 204L252 206L190 252Z" fill="#fff"/>`,
Chevron:`<path d="M14 30H150L242 128L150 226H14L98 128Z" fill="#fff"/>`,
Loader:`<defs>${lg('l1','#fff','#fff" stop-opacity="0',1)}</defs><path d="M128 24A104 104 0 1 1 26 150" fill="none" stroke="url(#l1)" stroke-width="28" stroke-linecap="round"/>`,
// a black star with light around it, for the corners of the big button
Nova:`<path d="${C4(104,2.2)}" fill="#fff" stroke="#fff" stroke-width="12" stroke-linejoin="round" filter="url(#g)"/><path d="${C4(104,2.2)}" fill="${INK}" stroke="#fff" stroke-width="6" stroke-linejoin="round"/>`,
Confetti:`<rect x="20" y="86" width="216" height="84" rx="16" fill="#fff"/>`,
}
const flats=Object.keys(F)
// ---- wide things, 512 x 128 each
const half=(id,x0,x1,dir)=>dots(id,x0,4,x1,128,17,8.4,(x)=>{const t=(x-x0)/(x1-x0);return Math.max(0,dir>0?1.05-t:t+.05)})
const W={
Home:`<defs>${lg('w1','#fff','#b9b9c4')}<clipPath id="wa"><path d="M0 0H512V128H0Z"/></clipPath></defs><path d="M120 0H432Q470 40 512 118H120Z" fill="url(#w1)"/><g fill="#dcdce4" transform="translate(140 0) scale(-1 1)">${half('wb',6,140,1)}</g>`,
Away:`<path d="M392 0H80Q42 40 0 118H392Z" fill="#0c0b11"/><g fill="#0c0b11" transform="translate(372 0)">${half('wb',6,140,1)}</g>`,
Score:`<path d="M0 0H512Q478 12 462 62T396 122H116Q66 122 50 62T0 0Z" fill="#0d0f1a"/><path d="M50 62Q66 122 116 122H396Q446 122 462 62" fill="none" stroke="#fff" stroke-width="3" opacity=".25"/>`,
Sticker:`<path d="M10 26L502 6L506 100L6 120Z" fill="${INK}"/><path d="M18 34L494 15L497 92L15 111Z" fill="#fff"/>`,
Stroke:`<path d="M0 64L90 22L470 14L512 30L440 60L500 84L402 108L120 116L30 92L70 78Z" fill="#fff"/>`,
Streak:`<defs>${lg('k1','#fff" stop-opacity="0','#fff',1)}</defs><path d="M0 64L470 20L512 64L470 108Z" fill="url(#k1)"/>`,
}
const wides=Object.keys(W)
// ---- patterns: they repeat without a seam
const BLUR=`<defs><filter id="g" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="8"/></filter><filter id="g2" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="13"/></filter></defs>`
const cell=(o,l,n,w,h,x,y)=>l.map((k,i)=>`<svg x="${i%n*w+x}" y="${(i/n|0)*h+y}" width="${w-2*x}" height="${h-2*y}" viewBox="0 0 ${w==512?512:256} ${h==128?128:256}">${o[k]}</svg>`).join('')
const face='data:font/ttf;base64,'+fs.readFileSync(process.env.LOGO_FONT||'Bangers-Regular.ttf').toString('base64')
const page={
 Icons1:[1024,1024,sheet(names.slice(0,36),6,170)],Icons2:[1024,1024,sheet(names.slice(36),6,170)],
 Plates:[1024,1024,BLUR+cell(P,plates,4,256,256,0,0)],
 Shapes:[1024,1024,BLUR+cell(F,flats,4,256,256,4,4)],
 Wide:[1024,512,BLUR+cell(W,wides,2,512,128,2,2)],
 // the long title of a window: it ends in a curve, with a lighter wave and dots in it
 Banner:[1024,64,`<defs><clipPath id="c1"><path d="M0 0H1024Q960 60 850 64H0Z"/></clipPath>${lg('c2','#fff','#d2d2dc')}</defs><path d="M0 0H1024Q960 60 850 64H0Z" fill="url(#c2)"/><path clip-path="url(#c1)" d="M690 0Q770 58 860 64H1024V0Z" fill="#fff"/><path clip-path="url(#c1)" d="M690 0Q770 58 860 64H0V0Z" fill="#000" opacity=".1"/><g fill="#000" opacity=".12">${dots('c1',560,4,1010,64,13,4.6,(x)=>Math.max(0,1-Math.abs(x-790)/230))}</g>`],
 Dots:[256,256,[...Array(64)].map((_,i)=>{const x=i%8*32+(i>>3)%2*16+8,y=(i>>3)*32+16;return`<circle cx="${x}" cy="${y}" r="9.5" fill="#fff"/><circle cx="${x-256}" cy="${y}" r="9.5" fill="#fff"/>`}).join('')],
 Net:[512,512,`<g fill="none" stroke="#fff" stroke-width="7">${[-1,0,1,2,3,4,5].map(k=>`<path d="M${k*128-64} -20C${k*128+10} 120 ${k*128-40} 170 ${k*128+64-64} 256S${k*128+10-0} 392 ${k*128-64+0} 532"/><path d="M-20 ${k*128-64}C120 ${k*128-10} 170 ${k*128-90} 256 ${k*128-64}S392 ${k*128-30} 532 ${k*128-64}"/>`).join('')}</g>`],
 Checks:[256,256,[...Array(8)].map((_,i)=>`<rect x="${i%4*64}" y="${(i>>2)*128+(i%2)*64}" width="64" height="64" fill="#fff"/>`).join('')],
 Rays:[1024,1024,[...Array(26)].map((_,i)=>{const a=i*Math.PI/13+(i*7919%13)/60,w=.04+(i*104729%17)/230;return`<path d="M512 512L${512+Math.cos(a-w)*760} ${512+Math.sin(a-w)*760}L${512+Math.cos(a+w)*760} ${512+Math.sin(a+w)*760}Z" fill="url(#r)"/>`}).join('')+`<defs><radialGradient id="r" gradientUnits="userSpaceOnUse" cx="512" cy="512" r="512"><stop offset=".12" stop-color="#fff" stop-opacity="0"/><stop offset=".45" stop-color="#fff" stop-opacity=".8"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>`],
 // the words of the best player, in full color
 Mvp:[768,512,`<style>@font-face{font-family:Logo;src:url(${face})}</style><defs>${lg('m1','#fff6a8','#ff8a00')}<clipPath id="m2"><path d="M0 150H768V512H0Z"/></clipPath></defs><path d="M384 4L440 150L640 60L560 220L764 250L580 330L640 470L450 400L392 508L330 400L120 486L190 330L4 280L196 220L120 70L320 150Z" fill="${INK}"/><path d="M384 40L428 172L600 98L532 230L716 256L548 326L598 440L444 380L392 470L340 380L160 452L222 326L52 280L226 226L160 104L332 172Z" fill="#6a35ff"/><g transform="rotate(-7 384 270) skewX(-6) translate(28 0)" font-family="Logo" font-size="330" text-anchor="middle" stroke-linejoin="round"><text x="392" y="396" fill="#3a1408" stroke="${INK}" stroke-width="46">MVP</text><text x="384" y="384" fill="#8a3a00" stroke="#8a3a00" stroke-width="18">MVP</text><text x="384" y="380" fill="url(#m1)" stroke="#fff3b0" stroke-width="5">MVP</text></g>`],
}
fs.mkdirSync(out,{recursive:true})
const b=await p.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--no-sandbox']}),g=await b.newPage()
for(const [n,[w,h,s]] of Object.entries(page)){await g.setViewport({width:w,height:h});await g.setContent(`<style>*{margin:0}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">${s}</svg>`);if(n=='Mvp'){await g.evaluate(()=>document.fonts.load('50px Logo'));await new Promise(r=>setTimeout(r,200))}await g.screenshot({path:`${out}/${n}.png`,omitBackground:true})}
await b.close()
for(const [n,l] of [['Icons',names],['Plates',plates],['Shapes',flats],['Wide',wides]])console.log(n,l.length,l.join(' '))
