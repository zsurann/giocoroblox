import * as THREE from 'three';
import * as K from './kit.mjs';

// Un corpo chiuso teso fra anelli di punti: scafi, rocce, montagne, animali
function loft(rings, smooth = false) {
  const k = rings[0].length, p = rings.flat(), at = [], mid = r => r.reduce((a, q) => a.map((v, i) => v + q[i] / k), [0, 0, 0]);
  for (let i = 0; i < rings.length - 1; i++) for (let j = 0; j < k; j++) { const a = i * k + j, b = i * k + (j + 1) % k; at.push(a, b, a + k, b, b + k, a + k); }
  p.push(mid(rings[0]), mid(rings.at(-1))); const last = (rings.length - 1) * k; for (let j = 0; j < k; j++) at.push(p.length - 2, (j + 1) % k, j, p.length - 1, last + j, last + (j + 1) % k);
  let volume = 0; for (let i = 0; i < at.length; i += 3) { const [a, b, c] = [p[at[i]], p[at[i + 1]], p[at[i + 2]]]; volume += a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]); }
  if (volume < 0) for (let i = 0; i < at.length; i += 3) [at[i], at[i + 1]] = [at[i + 1], at[i]];
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(p.flat(), 3)); g.setIndex(at); g.computeVertexNormals(); return smooth ? g : flat(g);
}
// Una roccia che sale: raggio e altezza lungo il profilo [[r, y], ...], con le facce spezzate
function crag(profile, seed, rough = .2, k = 9) {
  const r = seeded(seed * 97 + 13); return loft(profile.map(([R, y], i) => { const o = i % 2 / 2, up = i && i < profile.length - 1 ? .5 : 0; return Array.from({ length: k }, (_, j) => { const a = (j + o) / k * TAU, q = R * (1 - rough + r() * 2 * rough); return [cos(a) * q, y + (r() - .5) * up * R * rough, sin(a) * q]; }); }));
}
const mound = (g, color, w = 30, d = 17.5, h = 3, seed = 3) => add(g, crag([[.93, 0], [1, h * .35], [.94, h * .8], [.8, h]], seed, .05, 26), color, 0, 0, 0, 0, 0, 0, w * .96, 1, d * .96);
const curve = (n, f) => Array.from({ length: n + 1 }, (_, i) => f(i / n));
const lit = (g, w, h, x, y, z, frame, ry = 0, pane = SUN) => { const n = node(g, x, y, z, 0, ry); add(n, box(w, h, .3), pane); for (const d of [1, -1]) { add(n, box(.4, h + .8, .7), frame, d * (w / 2 + .1)); add(n, box(w + .9, .45, .8), frame, 0, d * (h / 2 + .1)); } add(n, box(.25, h+.04, .54), frame); add(n, box(w+.04, .25, .51), frame); return n; };

const { PI, TAU, sin, cos, abs, sqrt, add, node, move, around, ball, box, cyl, cone,
  torus, octa, lathe, tube, horn, extrude, shape, rock, flat, seeded, paint, metal,
  glow, GOLD, SUN, SNOW, WOOD, OAK, IVORY, TURQ, CYAN } = K;
const sides = [-1, 1];
const oval = (g, c, x, y, z, w, h, d, n = 8) =>
  add(g, ball(1, n), c, x, y, z, 0, 0, 0, w, h, d);
const bank = (g,c,x,z,w,d,h) => add(g,crag([[1,.6+x*.01],[.98,h-.8],[.9,h]],5,.055,18),c,x,0,z,0,0,0,w,1,d);

export const worlds = {
  era_viking: ['', g => {
    const red = paint('D92536'), fjord = paint('089DB9'), slate = paint('6078A0'),
      pine = paint('087969'), mint = glow('47FFAB');
    mound(g,fjord);
    bank(g,SNOW,-10,-2,18,14,5);
    for (const [x,z,r,h] of [[11,-9,8,25],[3,-9,7,30],[19,-6,6,16],[-4,-10,5,19]]) {
      add(g,crag([[r,1+x*.02],[r*1.1,8],[r*.86,h-5],[r*.76,h]],x+12,.12),slate,x,0,z);
      add(g,crag([[r*.83,h-1],[r*.92,h],[r*.7,h+1.2]],x+34,.08),SNOW,x,0,z);
    }
    const fall = [[-9,31.4],[-4,31.5],[-2,30],[-1,24],[1.3,3.3]];
    add(g,loft(fall.map(([z,y])=>[[-.5,y,z],[5.5,y,z],[5.5,y-1,z-2],[-.5,y-1,z-2]])),fjord);
    for (const x of [.1,2,4.8]) add(g,tube(fall.map(([z,y])=>[x,y+.13,z+.13]),.23,14,5),SNOW);
    for (let i=0;i<7;i++) oval(g,SNOW,i-.6,4.4,1+sin(i),1.4,1.6,1.5);
    for (const [x,y,z,h] of [[-24,3,-4,17],[-20,3,-9,22],[-23,3,4,12],[.1,30,-11,7],[6,30,-11,6],
      [12,25,-10,10],[19,16,-6,9],[25,2,-3,14],[24,2,3,9],[-6,18,-10,10]]) {
      const t=node(g,x,y,z,0,x,0,h);
      add(t,cyl(.05,.07,.45,6),WOOD,0,.18);
      for(let i=0;i<3;i++) {
        const r=.28-.054*i;
        add(t,cone(r,.46,8),pine,0,.435+i*.18);
        add(t,cone(r*.91,.43,8),SNOW,0,.5+i*.18);
      }
    }
    // Teste intagliate, con la mandibola separata e le corna all'indietro.
    const dragon=(n,x,y,z,a,s)=>{
      const h=node(n,x,y,z,0,a,0,s);
      add(h,extrude(shape([[-1,-.5],[.6,-.8],[1,1],[3,1.2],[3.5,2.5],[2.1,2.5],[.8,3.6],[-1,3],[-1.5,1]]),1.5,.12),GOLD);
      add(h,box(2.7,.5,1.3),GOLD,1.5,.45,0,0,0,-.12);
      for(const d of sides){
        add(h,horn([[0,3,d*.45],[-1.4,3.7,d*.8],[-2.3,5,d]],u=>.56*(1-u),6,5),IVORY);
        oval(h,WOOD,.45,2.55,d*.8,.58,.49,.19);
        oval(h,mint,.53,2.55,d*.95,.26,.25,.1);
      }
      for(let i=0;i<3;i++) add(h,cone(.7,2,5),red,-1.7,i*1.15,0,0,0,1);
    };
    const hall=node(g,-12,4,-2,0,-.17);
    add(hall,box(15,10,20),OAK,0,5);
    const ridge=z=>21+2*(z/11)**4;
    add(hall,loft(curve(12,u=>{
      const z=22*u-11;
      return curve(12,v=>[20*v-10,9+(ridge(z)-9)*(1-abs(2*v-1)**1.65),z]);
    })),red);
    add(hall,tube(curve(12,u=>[0,ridge(u*22-11),u*22-11]),.8,15,7),GOLD);
    for(const d of sides){
      dragon(hall,0,23,11*d,-PI/2+(d<0?PI:0)-.72,1.33);
      add(hall,box(1,1,22.6),GOLD,d*9.8,9);
      for(const z of [-8,-3,3,8]){
        add(hall,tube(curve(12,u=>[d*(.23+u*9.77),9+(ridge(z)-9)*(1-u**1.65),z]),.29,13,5),GOLD);
      }
      for(const z of [-9,-3,3,9]) add(hall,box(1,10.25,1),WOOD,7.6*d,5,z);
      for(const z of [-6,0,6]) lit(hall,3.3,4,7.6*d,5,z,WOOD,d*PI/2);
      const f=node(hall,0,0,10*d,0,d<0?PI:0);
      add(f,extrude(shape([[-8.8,8.85],[8.8,8.85],[0,21]]),.6,0),OAK,0,0,1.1);
      for(const j of sides){
        add(f,box(1.1,19,1.1+j*.05),WOOD,4.7*j,14,1.6,0,0,j*.69);
        lit(f,2.4,4,5.4*j,5,0,WOOD);
      }
      add(f,box(6,9.3,.9),WOOD,0,4.5);
      add(f,box(4.6,7,.6),red,0,4,.6);
      for(const y of [2,6]) add(f,box(5,.48,.4),GOLD,0,y,1);
      add(f,cyl(3,3,.8,16),GOLD,0,13,1.73,PI/2);
      add(f,cyl(2.45,2.45,.6,16),pine,0,13,2.2,PI/2);
      add(f,octa(1.9),SUN,0,13,2.6,0,0,0,.65,1,.4);
    }
    // Molo e drakkar
    const ship=node(g,11.6,4.8,9,0,.28);
    for(let i=-5;i<=5;i++) add(ship,box(1.88,1,8),OAK,i*1.93,-.54);
    for(const z of [-2.8,2.8]) add(ship,box(21,.85,1.1),WOOD,0,-1.32,z);
    for(const x of [-9,-3,3,9]) for(const z of [-3.8,3.8]) add(ship,cyl(.7,.8,4,7),WOOD,x,-1.4,z);
    const rim=t=>4+5*t**4, width=t=>3.3-3*t*t;
    add(ship,loft(curve(20,u=>{
      const t=2*u-1;
      return curve(10,v=>[12*t,rim(t)-4.3*(1-(2*v-1)**2)*(1-.8*t*t),width(t)*sin((v-.5)*PI)]);
    })),WOOD);
    for(const d of sides){
      add(ship,tube(curve(16,u=>[12*(2*u-1),rim(2*u-1),d*width(2*u-1)]),.36,20,6),GOLD);
      for(let i=-2;i<=2;i++){
        const x=i*3.1,z=d*width(x/12),y=rim(x/12)-.7;
        add(ship,cyl(1.5,1.5,.55,12),GOLD,x,y,z,PI/2);
        add(ship,cyl(1.22,1.22,.4,12),i%2?pine:red,x,y,z+d*.25,PI/2);
        oval(ship,GOLD,x,y,z+d*.46,.45,.45,.33);
      }
      add(ship,tube([[12*d,8,0],[12.5*d,10,0],[12*d,12,0]],.78,6,6),GOLD);
      dragon(ship,12*d,12,0,d>0?0:PI,1);
      add(ship,tube([[0,20,0],[d*10,6.3,0]],.14,1,4),OAK);
    }
    add(ship,cyl(.38,.6,20,9),WOOD,0,13);
    add(ship,cyl(.37,.37,18,8),OAK,0,19.6,.5,0,0,PI/2);
    for(let i=-3;i<=3;i++){
      add(ship,loft(curve(8,v=>{
        const edge=(d,b)=>{const x=i*2.2+d;return [x*(1+.12*v),19.7+(i%2?.06:0)-12*v+v*(1-(x/8)**2)*2,.53+sin(v*PI)*2.7+b+(i%2?.07:0)];};
        return [edge(-1.12,0),edge(1.12,0),edge(1.12,.35),edge(-1.12,.35)];
      })),i%2?red:IVORY);
    }
    add(move(ship,'swing','y',.35,.48,0,22),extrude(shape([[0,1],[7,0],[0,-1.6]]),.2,0),red);
    for(const [x,z,s] of [[-20,8,.98],[-4,11,.83],[23,5,.72]]){
      const n=node(g,x,2,z,0,.25,0,s);
      add(n,extrude(shape([[-2,0],[2,0],[1.8,8],[.4,10],[-1.8,8]]),3,.24),slate);
      for(const d of sides) for(const p of [[[0,3],[0,8],[1.25,6.6],[0,5.6]],[[-1.3,6],[0,4.5],[1.25,5.5]]])
        add(n,tube(p.map(([x,y])=>[x,y,d*(1.75+y*.01)]),.22,6,5),mint);
    }
    for(const x of [-18,-10]){
      add(g,cyl(.5,1,4.2,8),WOOD,x,5,10);
      add(g,cyl(1.55,.65,1.4,9),GOLD,x,7,10);
      add(g,horn([[x,7.15,10],[x+.3,9,10],[x-.4,11.7,10]],u=>1.25*sin(PI*u**.63),8,7),SUN);
    }
    for(const [y,p,c] of [[40,0,mint],[47,.8,CYAN]]){
      const v=move(g,'bob','y',1,.13,0,y,-6-11*p,p);
      add(v,horn(curve(16,u=>[56*u-28,sin(7*u+p)*1.05,sin(11*u+p)*5]),u=>sin(PI*u),38,8),c,0,0,0,0,0,0,1,3.6,.45);
    }
  }],

  era_samurai: ['', g => {
    const red=paint('E42723'), ink=metal('263053'), jade=paint('37B88A'), stone=paint('999AC3'),
      pink=paint('FF86B6'), light=paint('FFD1DE'), blue=paint('3488DB');
    mound(g,TURQ);
    bank(g,jade,-2,-3,25,13,4.6);
    bank(g,jade,16,6,10,6,4);
    const peak=node(g,9,2,-10,0,0,0);
    peak.scale.z=.45;
    add(peak,crag([[17,0],[12,12],[6.4,25],[3.6,35]],9,.045,18),blue);
    add(peak,loft([[7,24],[5.9,28],[3.8,35.6]].map(([r,y],i)=>curve(17,j=>{
      const a=j*17/18*TAU, k=i?0:sin(7*a);
      return [cos(a)*(r-k),y+2*k,sin(a)*(r-k)];
    }))),IVORY);
    // Castello a quattro falde, gronde continue agli spigoli
    const tower=node(g,-7,4,-4,0,.1);
    for(let i=0;i<4;i++){
      const r=11-i*.6;
      add(tower,box(2*r,2.1,1.55*r),stone,0,1+i*1.96);
    }
    const eave=(n,r,y,top)=>{
      const loop=(s,b,h)=>Array.from({length:32},(_,i)=>{
        const a=PI/2*Math.floor(i/8), t=i%8/4-1;
        return [s*(t*cos(a)+sin(a)),y+b+h*t**4,s*.8*(cos(a)-t*sin(a))];
      });
      add(n,loft([loop(r-.4,-.8,2.7),loop(r,0,2.7),loop(.78*r,.83,1.12),loop(.63*r,2.32,.55),loop(top?.9:.43*r,top?6:3.32,0)]),ink);
      add(n,loft([loop(r+.12,-.8,2.7),loop(r+.14,-.26,2.7)]),GOLD);
      for(const d of sides) for(const j of sides){
        oval(n,GOLD,d*r,y+2.7,j*r*.8,.59,.66,.59);
        add(n,tube([[d*r,y+2.7,j*r*.8],[d*r*.78,y+1.95,j*r*.624],[d*r*.63,y+2.87,j*r*.504],[d*r*.43,y+3.32,j*r*.344]],.23,7,5),GOLD);
      }
    };
    for(let i=0;i<4;i++){
      const r=9-i*1.55,y=8+i*7.4;
      add(tower,box(2*r,7.95,1.6*r),IVORY,0,y+3.7);
      for(let j=0;j<4;j++){
        const f=node(tower,0,y,0,0,j*PI/2), w=j%2?r*.8:r, z=j%2?r:r*.8;
        add(f,box(w*2+.6,.67+(j%2)*.06,.85),red,0,.3,z);
        add(f,box(w*2+.8,.55+(j%2)*.06,.9),red,0,5.3,z);
        for(const d of sides) {
          add(f,box(.76,5.5+(j%2)*.12,.71),red,d*(w-.34),2.8,z);
          lit(f,w*.51,2.6,d*w*.43,3.25,z,ink,0,GOLD);
        }
        add(f,box(.54,5,.62),red,0,2.9,z);
      }
      eave(tower,r+4,y+6,i===3);
    }
    add(tower,lathe([[1.3,41],[1.5,43],[.65,44],[.4,46],[0,49]],10),GOLD);
    for(let i=0;i<3;i++) add(tower,cyl(.88-i*.18,1.22-i*.2,.5,10),GOLD,0,44+i);
    // Ciliegio
    const tree=node(g,17.6,6,-.5);
    tree.scale.x=.82;
    const branches=[[[0,-3,0],[-2,7,0],[1,14,-2],[0,23,-1]], [[-2,6,0],[4,10,1],[8,17,0]],
      [[0,11,-1],[-6,15,2],[-8,18,3]],[[1,14,-1],[6,18,-4],[6,21,-5]],
      [[0,12,-1],[1,14,5],[0,19,6]],[[2,9,1],[7,11,4],[7,13,5]]];
    const rnd=seeded(654);
    for(const [i,p] of branches.entries()){
      add(tree,horn(p,u=>(i?1.42:2.4)*(1-u*.77),10,7),WOOD);
      const [x,y,z]=p.at(-1);
      for(let j=0;j<7;j++){
        const a=j*TAU/6,r=j===6?0:4;
        add(tree,rock(1),j%3?pink:light,x+cos(a)*r,y+rnd()*2+(j===6?2:0),z+sin(a)*r*.75,0,a,0,3.6,2.7,3.3);
      }
    }
    const petals=move(g,'bob','y',1.4,.26,16,13,5);
    for(let i=0;i<24;i++) add(petals,octa(.6),light,rnd()*18-9,rnd()*13-6,rnd()*10-4,0,i,i,1,.38,.7);
    // Torii e lanterne sospese
    const gate=node(g,11,3,10,0,.1);
    const lamps=move(gate,'swing','x',.21,.34,0,10.3);
    for(const d of sides){
      const x=d*5.7;
      add(gate,cyl(.84,1,15,12),red,x,7);
      add(gate,cyl(1.14,1.32,3.16,12),ink,x,1.4);
      for(const y of [3,13.6]) add(gate,cyl(1.08,1.08,.65,10),GOLD,x,y);
      const l=node(lamps,d*3.65);
      add(l,cyl(.12,.12,5,6),ink,0,-2);
      add(lamps,lathe([[0,-1],[.95,-1],[1.32,-1.7],[1.32,-3.1],[.94,-3.8],[0,-3.8]],12),SUN,d*3.65);
      for(const y of [-1,-3.8]) add(l,cyl(.9,.9,.37,10),ink,0,y);
    }
    add(gate,box(15,1,1.2),red,0,10.6);
    add(gate,box(1.25,4,1),red,0,12);
    for(const [y,h,w,c] of [[14,1.7,9,red],[15.25,.95,10,ink]]){
      add(gate,loft(curve(16,u=>{
        const x=2*u-1,b=y+1.9*x**4;
        return [[x*w,b-h/2,-h],[x*w,b+h/2,-h],[x*w,b+h/2,h],[x*w,b-h/2,h]];
      })),c);
    }
    const bridge=node(g,-6,2.9,11,0,-.09), arch=t=>4.2-3.4*t*t;
    add(bridge,loft(curve(18,u=>{
      const t=u*2-1,x=10*t,y=arch(t);
      return [[x,y,-2.3],[x,y,2.3],[x,y-1.4,2.3],[x,y-1.4,-2.3]];
    })),red);
    for(const d of sides){
      for(let i=-4;i<=4;i++){
        const x=i*2.5,y=arch(i/4);
        add(bridge,box(.6,3.3,.65),red,x,y+.85,d*2.2);
        oval(bridge,GOLD,x,y+2.6,d*2.2,.44,.49,.44);
      }
      for(const h of [.25,2]) add(bridge,tube(curve(12,u=>[20*u-10,arch(2*u-1)+h,d*2.2]),.33,14,6),h>1?red:ink);
    }
    for(const [x,z,a] of [[1,14,.2],[-6,15,-.16],[8,13,2.8]]){
      const fish=node(g,x,3,z,0,a);
      oval(fish,red,0,0,0,2,.6,.87);
      oval(fish,IVORY,.75,.32,0,.71,.45,.69);
      for(const d of sides) add(fish,octa(1),red,-1.95,.16,d*.39,0,d*.56,0,1.2,.28,.44);
    }
    // Cresta dell'onda
    const wave=node(g,-20,1,4,0,.45);
    for(const [x,z,s] of [[0,0,1.06],[3,3,.66]]){
      const w=node(wave,x,0,z,0,0,0,s);
      const p=[[-8,0],[-6,5],[-6,10],[-4,14],[0,16],[4,15],[7,12],[7,9],[4,11],[1,11],[-1,8],[0,5],[3,3],[10,0]];
      add(w,extrude(shape(p),4,.32),blue);
      add(w,tube([[-6,2,2.2],[-4,11,2.2],[1,13,2.2],[6,12,2.2]],.7,10,6),TURQ);
      for(let i=0;i<7;i++) oval(w,IVORY,i*1.6-3,15-(i-2)**2*.27,1,1.7,1.5,2);
      add(w,tube([[-5,12,2.2],[-1,15,2.4],[5,13,2.4],[6,10,2.4],[4.3,9.7,2.4]],.78,12,6),IVORY);
    }
  }],

  era_atlantis: ['', g => {
    const sea=paint('187CAD'), aqua=paint('12C7BA'), marble=paint('B7FFED'), gold=metal('FFCE63'),
      coral=paint('FA5671'), shell=paint('FFB3BE'), pearl=glow('FFF9CF'), violet=glow('E98AFF');
    mound(g,sea);
    bank(g,aqua,0,0,27,15,3.85);
    const palace=(x,z,s)=>{
      const n=node(g,x,3,z,0,0,0,s);
      for(const [r,y,h,c] of [[13,1.2,2,marble],[12,2.5,1,gold],[11,3.7,1.5,IVORY],
        [11,19,2,marble],[11.6,20.4,1,gold],[10,21.5,1.35,IVORY]])
        add(n,cyl(r,r+.15,h,22),c,0,y);
      add(n,cyl(5,6,15.6,16),sea,0,11);
      around(8,a=>{
        const col=node(n,9*sin(a),4,9*cos(a),0,a);
        add(col,cyl(.92,1.16,13.85,10),IVORY,0,7);
        for(const y of [1,13.4]) add(col,cyl(1.48,1.5,1.24,8),gold,0,y);
        add(col,octa(1),CYAN,0,7,-3.45,0,0,0,1.36,5,1);
      },PI/8);
      const dome=u=>[10*cos(u*PI/2),22+11*sin(u*PI/2)];
      add(n,lathe(curve(12,dome),32),aqua);
      around(8,a=>add(n,tube(curve(10,u=>{
        const [r,y]=dome(u*.984);
        return [r*sin(a),y,r*cos(a)];
      }),.34,10,5),gold));
      add(n,cyl(1.57,2,2,12),gold,0,33);
      add(n,octa(3.6),CYAN,0,36,0,0,0,0,.55,1,.55);
    };
    palace(-5,-5,1);
    palace(-19,-4,.55);
    // Il re e il tridente
    const king=node(g,15,3,-1,0,-.16);
    add(king,cyl(6,7,4.16,12),marble,0,2);
    add(king,cyl(6.3,6.3,1,12),gold,0,4);
    add(king,lathe([[0,4],[5.5,4],[3,12],[5,18],[4,20],[0,21]],14),aqua);
    for(const y of [5,12,19]) add(king,cyl(y===12?3.6:5.55,y===12?3.65:5.6,1.2,14),gold,0,y);
    oval(king,marble,0,23,0,4,4.9,3.7,14);
    oval(king,sea,0,23,-1.7,4.6,5.3,3.3,12);
    for(const d of sides){
      add(king,horn([[d*4,18,0],[d*6,14,1],[d*7,16+2*d,3]],u=>1.9-u*.55,9,8),marble);
      oval(king,marble,d*7,16+2*d,3,1.7,1.8,1.6);
      oval(king,sea,1.54*d,23,3.35,.56,.66,.38);
      add(king,box(2.35,.6,.8),gold,1.6*d,24,3.45,0,d*.25,d*.28);
      add(king,horn([[3.4*d,22,1],[2.7*d,20,3],[1.3*d,17,4]],u=>1.55*(1-u*.84),7,7),sea);
    }
    add(king,horn([[0,21,2.9],[0,19,4],[0,15,5]],u=>2.3*(1-u*.95),9,9),sea);
    for(const d of sides) add(king,horn([[0,21.9,3.7],[1.8*d,21.3,4],[3.4*d,22.1,3.3]],u=>.8*(1-u*.83),6,6),gold);
    add(king,octa(1),marble,0,22.3,3.7,0,0,0,.7,1.3,1);
    add(king,cyl(4.7,4.5,2,16),gold,0,26);
    around(8,a=>add(king,cone(1.56,5+cos(2*a),5),gold,4*sin(a),28.6,4*cos(a),0,a));
    add(king,octa(1.4),CYAN,0,26.7,4.6);
    const fork=node(king,7,0,3);
    add(fork,cyl(.58,.7,34,9),gold,0,17.5);
    add(fork,tube([[-4,32,0],[-3.7,28,0],[0,26,0],[3.7,28,0],[4,32,0]],.69,16,7),gold);
    for(const i of [-1,0,1]) add(fork,octa(1),gold,4*i,i?33:36,0,0,0,0,1.4,3.3,1.4);
    // Valve scanalate a ventaglio
    const clam=node(g,-7,4,7,0,.22);
    for(const [a,len] of [[-.26,13],[1.29,10]]){
      const v=node(clam,0,1,0,a);
      for(let i=-4;i<=4;i++){
        const rib=node(v,0,0,0,0,0,i*.265);
        oval(rib,i%2?shell:IVORY,0,len*.46,0,2.18,len*.55,1.44+.045*i,10);
      }
    }
    oval(clam,pearl,0,6.2,5.5,4.15,4.15,4.15,14);
    oval(clam,SNOW,1.15,8.05,8.86,.87,.92,.34);
    oval(clam,SNOW,2.35,7.25,8.65,.4,.43,.24);
    for(const [x,z,s] of [[-22,5,1.1],[6,10,.8],[22,6,.93],[11,-11,1],[-15,-10,.68]]){
      const c=node(g,x,2,z,0,x*.016,0,s);
      add(c,rock(3),marble,0,1.5);
      for(const d of sides){
        add(c,tube([[d*.35,1+d*.13,d*.24],[d*.7,5,d*.13],[d*3,7,0],[d*3,11+d,0]],.81,8,5),coral);
        add(c,tube([[d*3,8,0],[d*5,9,0],[d*5,11,0]],.6,6,5),coral);
        add(c,horn([[d,1,1],[d*2,5,2],[d,9,2],[d*1.6,13,1]],u=>1.1*sin(PI*u),9,5),aqua);
      }
    }
    for(const [x,y,z,s] of [[-22,31,1,1],[8,38,-5,.8]]){
      const j=move(g,'bob','y',1.25,.21,x,y,z,x);
      const n=node(j,0,0,0,0,0,x*.014,s);
      add(n,lathe([[0,0],[4.6,0],[4,2.4],[2.7,3.7],[0,4.4]],16),violet);
      around(6,a=>add(n,horn(curve(8,u=>[3*cos(a)+sin(u*8+a),-u*(7+cos(a)),3*sin(a)]),u=>.48-.36*u,9,5),CYAN));
    }
    const dolphin=node(g,-17,22,9,0,.24,0,.85);
    add(dolphin,horn([[-9,-4,0],[-5,0,0],[1,2,0],[5,1,0],[8,-1,0]],u=>.27+2.1*sin(PI*u)**1.6,18,9),sea);
    add(dolphin,horn([[-6,-.3,0],[-1,.1,0],[3,.02,0],[6,-.24,0]],u=>1.01*sin(PI*u),12,7),marble);
    add(dolphin,cone(1.7,4,6),sea,0,5,0,0,0,.5);
    for(const d of sides){
      add(dolphin,octa(1),sea,-9,-4,d*1.6,0,.4*d,0,1.5,.6,2.7);
      add(dolphin,octa(1),aqua,0,.6,2*d,0,.5*d,.45,2.7,.8,1);
      oval(dolphin,pearl,4.2,1.6,1.48*d,.46,.46,.46);
    }
    for(const [x,y,z] of [[-26,12,-2],[24,39,-4],[5,14,10],[-15,34,-4],[14,9,10]])
      for(let i=0;i<3;i++) add(g,torus(1.18-i*.27,.18,12,4),CYAN,x+sin(i*4)*1.8,y+i*2.8,z,0,.3);
  }]
};


