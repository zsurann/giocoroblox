// Smalti del museo. Ingombri nello spazio del pulsante, dopo la posa.
import {TessellateModifier} from 'three/addons/modifiers/TessellateModifier.js'
import {Box3,Vector3,SphereGeometry,BufferGeometry,Float32BufferAttribute,ShapeUtils,Vector2} from 'three'
import {PI,cos,sin,node,add,around,box,cyl,torus,lathe,horn,octa,shape,extrude,star,paint,gem,GOLD,NIGHT,SILVER,tube,flat,metal} from './kit.mjs'

const H=PI/2, sides=[-1,1], W=paint('FFFAE6'), Y=paint('FFDC36'), O=paint('FF7816'),
  R=paint('FF2657'), P=paint('8C39FF'), B=paint('2755F6'), C=gem('22DCFF'),
  G=paint('48F554'), T=paint('00A96A'), D=paint('BF1148'), A=paint('A34A24')
const seq=(n,fn)=>Array.from({length:n},(_,i)=>fn(i))
const oval=(g,c,x,y,z,w,h=w,d=w,s=10,k=6,a=0)=>add(g,new SphereGeometry(1,s,k),c,x,y,z,0,0,a,w,h,d)
const disk=(g,c,x,y,z,r,d,s=20)=>add(g,cyl(r,r,d,s),c,x,y,z,H)
const block=(g,c,x,y,z,w,h,d,a=0)=>add(g,box(w,h,d),c,x,y,z,0,0,a)
const plate=(g,c,p,z,d,b=.025)=>add(g,extrude(shape(p),d,b),c,0,0,z)
const dot=(g,c,x,y,z,r)=>oval(g,c,x,y,z,r,r,r*.7,7,4)
const flash=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,.78,1.32,.57)
const badge=(g,c,x,y,z,r,a=0)=>add(g,star(r,.065,5,.54),c,x,y,z,0,0,a)
function slab(g,c,x,y,z,w,h,d,r=.1,b=.035){
  const p=seq(12,i=>{
    const a=Math.floor(i/3)*H, t=a+i%3*H/2
    return [Math.sign(cos(a+H/2))*(w/2-r)+(r-b)*cos(t),Math.sign(sin(a+H/2))*(h/2-r)+(r-b)*sin(t)]
  })
  return add(g,extrude(shape(p),d-2*b,b),c,x,y,z)
}
// Contorni sovrapposti, con normali continue fra i raccordi.
function shell(g,c,layers){
  const n=layers[0].length, end=(layers.length-1)*n, idx=[]
  for(let i=0;i<end;i++){
    const j=i%n===n-1?i+1-n:i+1
    idx.push(i,j,i+n,j,j+n,i+n)
  }
  for(const [a,b,d] of ShapeUtils.triangulateShape(layers[0].map(([x,y])=>new Vector2(x,y)),[]))
    idx.push(a,d,b,a+end,b+end,d+end)
  const m=new BufferGeometry()
  m.setAttribute('position',new Float32BufferAttribute(layers.flat(2),3))
  m.setIndex(idx); m.computeVertexNormals()
  return add(g,m,c)
}
function puff(g,c,p,levels){
  if(!ShapeUtils.isClockWise(p.map(([x,y])=>new Vector2(x,y))))
    return shell(g,c,levels.map(([s,z])=>p.map(([x,y])=>[x*s,y*s,z])))
  return puff(g,c,[...p].reverse(),levels)
}
function clock(g,x,y,z,r,trim=GOLD){
  const n=node(g,x,y,z,0,0,0,r)
  disk(n,NIGHT,0,0,-.132,1.04,.292,24)
  disk(n,trim,0,0,.04,1,.24,24)
  disk(n,W,0,0,.14,.8,.18,24)
  around(12,(a,i)=>block(n,i%3?trim:NIGHT,-sin(a)*.68,cos(a)*.68,.26,.075,i%3?.105:.18,.08,a))
  for(const [a,l] of [[.48,.61],[-1.06,.46]])
    block(n,NIGHT,-sin(a)*l/2,cos(a)*l/2,a>0?.29:.37,.145,l,.16,a)
  dot(n,trim,0,0,.453,.165)
}
function sand(g,c,x,y,z,s){
  const n=node(g,x,y,z,0,0,0,s)
  plate(n,c,[[-.55,.66],[.55,.66],[.5,.45],[.065,0],[.5,-.45],[.55,-.66],[-.55,-.66],[-.5,-.45],[-.065,0],[-.5,.45]],0,.1,.035)
  for(const i of sides)block(n,c,0,i*.75,.035,1.36,.18,.16)
}

// Come in marks, la cornice viene applicata alla posa finita.
function icon(draw,rx=.13,ry=-.27,rz=0){
  return ['',g=>{
    const fit=node(g), n=node(fit,0,0,0,rx,ry,rz)
    draw(n)
    const b=new Box3().setFromObject(n,true)
    const size=b.getSize(new Vector3())
    fit.scale.setScalar(1.96/Math.max(size.x,size.y,size.z))
    n.position.copy(b.getCenter(new Vector3())).negate()
  }]
}
const spin=(g,c,p,s=18)=>add(g,lathe(p,s),c)
const band=(g,c,y,r,h,s=16)=>add(g,cyl(r,r,h,s),c,0,y)
const arc=(g,c,p,r,s=9,k=7)=>add(g,tube(p,r,s,k),c)
const shine=(g,p,r=.05)=>add(g,horn(p,u=>r*sin(PI*u)**.55,8,6),W)
function enamel(g,p,base,top,d=.3){
  puff(g,base,p,[[.87,-d],[1,-d*.61],[1,.05]])
  puff(g,top,p,[[.99,0],[.985,d*.56],[.9,d*.89],[.74,d]])
}
function nova(g,x,y,z,r,a=0){
  const n=node(g,x,y,z,0,0,a,r)
  const p=seq(20,i=>{
    const t=H+Math.floor(i/2)*PI/5+(i%2?.057:-.057),k=i%4<2?1:.55
    return [cos(t)*k,sin(t)*k]
  })
  enamel(n,p,O,Y,.36)
  flash(n,W,-.26,.14,.365,.16)
  dot(n,W,-.105,.31,.36,.064)
  badge(n,GOLD,0,0,-.36,.48)
}
function coin(g,x,y,z,r){
  const n=node(g,x,y,z,0,0,0,r)
  disk(n,O,0,0,-.065,1,.25)
  disk(n,Y,0,0,.055,.98,.19)
  disk(n,GOLD,0,0,.14,.8,.12)
  sand(n,Y,0,0,.24,.69)
  for(const i of sides)flash(n,W,i*.66,0,.202,.124)
}
function bow(g){
  for(const i of sides)
    add(g,torus(.29,.104,14,6),Y,i*.38,.15,i*.031,0,0,i*.51,1.32,.82,1.42)
  oval(g,GOLD,0,.09,.05,.25,.22,.206)
  flash(g,W,0,.11,.25,.134)
}
export const icons2={
 icon_shop:icon(g=>{
  slab(g,P,0,-.62,0,1.76,.71,1,.13)
  for(const y of [-.91,-.29])slab(g,GOLD,0,y,0,1.92,.14,1.12,.061)
  for(const i of sides){
    band(node(g,i*.76,0,.18),GOLD,.175,.085,.936,10)
    flash(g,Y,i*.61,-.6,.51,.106)
  }
  for(let j=-2;j<=2;j++){
    const n=node(g,j*.413,.796,0),c=j%2?W:R
    slab(node(n,0,0,0,.281),c,0,0,0,.403,.235,1.41,.071)
    slab(n,c,0,-.317,.626,.401,.391,.257,.167)
  }
  for(const i of sides){
    const n=node(g,i*.483,-.197,.099)
    band(n,GOLD,0,.181,.076,10)
    add(n,flat(lathe([[0,0],[.127,.041],[.145,.15],[0,.291]],6)),i>0?R:Y)
  }
  coin(g,0,-.528,.575,.449)
  badge(g,Y,0,-.6,-.5,.257)
 },-.15,-.157),
 icon_menu:icon(g=>{
  for(let j=-1;j<=1;j++){
    slab(g,B,0,j*.61,-.09,2,.464,.3,.229,.073)
    slab(g,C,0,j*.61,.066,1.99,.443,.27,.217,.077)
    slab(g,W,-.4,j*.61+.078,.205,.79,.071,.06,.034,.015)
    flash(g,Y,.713,j*.61,.205,.118)
  }
 },.16,-.34,.065),
 icon_pets:icon(g=>{
  for(const i of sides)for(const j of [0,1]){
    const x=i*(j?.797:.292),y=j?.232:.664,a=-i*(j?.48:.15)
    oval(g,P,x,y,-.081,.261,.365,.24,12,7,a)
    oval(g,R,x,y,.053,.25,.353,.246,12,7,a)
    oval(g,W,x-.065,y+.129,.26,.052,.083,.04,8,4,-.46)
  }
  const n=node(g,0,-.477,0)
  enamel(n,[[0,.536],[.206,.49],[.36,.331],[.66,.046],[.73,-.17],[.677,-.371],[.529,-.48],[.341,-.5],[0,-.403],[-.341,-.5],[-.529,-.48],[-.677,-.371],[-.73,-.17],[-.66,.046],[-.36,.331],[-.206,.49]],P,R)
  badge(n,Y,0,-.024,.309,.268,.14)
 },.08,-.24,-.16),
 icon_season:icon(g=>{
  slab(g,P,0,-.411,0,1.63,1.22,1.32,.15,.06)
  slab(g,NIGHT,0,.112,0,1.731,.169,1.398,.071)
  slab(g,R,0,.335,0,1.84,.369,1.48,.103,.06)
  for(const i of sides){
    slab(g,Y,0,-.41,i*.66,.37,1.207,.105,.048)
    slab(g,Y,0,.348,i*.735,.452,.359,.101,.046)
    flash(g,W,i*.584,-.56,.669,.116)
  }
  block(g,Y,0,.5,0,.394,.101,1.49)
  bow(node(g,0,.59,0,-.16,.21))
  disk(g,GOLD,0,-.266,.805,.493,.246)
  disk(g,NIGHT,0,-.266,.92,.41,.109)
  badge(g,Y,0,-.266,.992,.333)
 },.077,-.203),
 icon_train:icon(g=>{
  spin(g,C,[[0,-.86],[.56,-.86],[.53,-.54],[.14,-.045],[.14,.045],[.53,.54],[.56,.86],[0,.86]])
  for(const i of sides){
    const n=node(g,0,0,0,0,0,i>0?0:PI)
    spin(n,GOLD,[[0,.733],[.656,.733],[.71,.823],[.69,.965],[.57,1],[0,1]],16)
    band(n,NIGHT,.789,.696,.075)
    band(node(n,.586),GOLD,0,.073,1.56,10)
    const f=node(n,0,0,.111,.642)
    plate(f,Y,i>0?[[-.316,.718],[.316,.718],[.041,.032],[-.041,.032]]:[[-.316,.81],[.316,.81],[0,.357]],0,.105)
    if(i<0)block(f,Y,0,.247,.04,.073,.491,.096)
    flash(n,W,-.29,.57,.471,.107)
  }
  block(g,GOLD,.661,-.521,.098,.278,.139,.206)
  const a=node(g,.853,.011,.239)
  enamel(a,[[-.17,-.716],[.17,-.716],[.17,.113],[.448,.113],[.046,.751],[-.046,.751],[-.448,.113],[-.17,.113]],NIGHT,G,.161)
 },-.047,-.082),
 icon_bag:icon(g=>{
  spin(g,P,[[0,-1],[.64,-1],[.91,-.83],[.97,-.41],[.77,.16],[.687,.39],[.791,.482],[.688,.486],[.602,.236],[0,.19]])
  add(g,torus(.764,.107,20,7),GOLD,0,.481,0,H)
  band(g,NIGHT,.278,.779,.111)
  clock(g,0,-.39,.934,.513)
  for(const i of sides){
    const n=node(g,i*.355,.629,0,0,i*.37,-i*.43)
    disk(n,GOLD,0,0,0,.37,.17,14)
    badge(n,Y,0,0,.096,.267)
    flash(g,C,i*.61,-.385,.721,.163)
  }
  add(g,flat(lathe([[0,-.41],[.331,.055],[.198,.31],[0,.31]],6)),C,0,.689,.352,.27,0,.217)
  badge(g,Y,0,-.39,-.957,.306)
 },.052,-.103),
 icon_settings:icon(g=>{
  for(let i=-1;i<=1;i++){
    const y=i*.665,x=[-.22,.513,-.53][i+1],c=[C,Y,R][i+1]
    slab(g,NIGHT,0,y,0,2,.277,.263,.137,.06)
    slab(g,W,0,y,.119,1.93,.191,.136,.095)
    disk(g,NIGHT,x,y,.197,.341,.217,16)
    oval(g,c,x,y,.301,.318,.318,.189,14,7)
    oval(g,W,x-.082,y+.105,.464,.098,.048,.036,8,5,.46)
  }
 },.11,-.27),
 icon_lock:icon(g=>{
  arc(g,GOLD,[[-.552,0,0],[-.552,.51,0],[-.394,.921,0],[0,1.076,0],[.394,.921,0],[.552,.51,0],[.552,0,0]],.176,24,10)
  slab(g,GOLD,0,-.442,0,1.914,1.386,.86,.279,.124)
  slab(g,Y,0,-.39,.305,1.862,1.22,.46,.258,.103)
  disk(g,GOLD,0,-.396,.536,.505,.105,24)
  disk(g,NIGHT,0,-.287,.596,.217,.111)
  plate(g,NIGHT,[[-.085,-.376],[.085,-.376],[.157,-.733],[-.157,-.733]],.605,.145)
  flash(g,W,-.649,-.021,.537,.142)
  dot(g,W,-.711,-.241,.531,.053)
  badge(g,Y,0,-.415,-.443,.352)
 },.15,-.38,-.085),
 icon_check:icon(g=>{
  enamel(g,[[-1,.038],[-.739,.321],[-.625,.315],[-.272,-.029],[.672,.926],[.78,.935],[1.084,.658],[1.071,.554],[-.159,-.765],[-.29,-.803],[-.407,-.755],[-1,-.094]],T,G)
  shine(g,[[.016,.118,.299],[.273,.392,.283],[.536,.663,.246]],.044)
  flash(g,W,-.714,.066,.287,.102)
 },.14,-.32,-.061),
 icon_fire:icon(g=>{
  const p=[[0,-1],[.36,-.952],[.66,-.73],[.813,-.35],[.78,.038],[.573,.481],[.54,.186],[.391,.034],[.411,.458],[.25,.84],[-.194,1.274],[-.113,.828],[-.237,.51],[-.466,.235],[-.535,.056],[-.605,.214],[-.625,.439],[-.843,-.132],[-.827,-.508],[-.631,-.807],[-.362,-.961]]
  const curved=p.flatMap(([x,y],i)=>{
    const t=[4,8,10,15].includes(i)?.066:.215
    return sides.map(j=>{
      const [u,v]=p[(i+j+p.length)%p.length]
      return [x+t*(u-x),y+t*(v-y)]
    })
  })
  enamel(g,curved,D,R,.365)
  const a=node(g,0,-.215,.309,0,0,.048,.733)
  puff(a,O,curved,[[.86,-.25],[1,.055],[.89,.238],[.67,.304]])
  const b=node(g,0,-.561,.514)
  puff(b,Y,[[0,-.33],[.231,-.249],[.363,-.038],[.315,.261],[.094,.64],[.029,.328],[-.169,.091],[-.198,.331],[-.36,-.016],[-.244,-.255]],[[.86,-.189],[1,.03],[.774,.162],[.46,.204]])
  flash(b,W,-.047,-.03,.214,.112)
 },-.125,.039),
 icon_rocket:icon(g=>{
  spin(g,W,[[0,-.69],[.349,-.69],[.47,-.45],[.51,.156],[.439,.594],[.326,.793],[0,.81]],20)
  spin(g,R,[[0,.551],[.473,.551],[.421,.793],[.251,1.084],[.065,1.296],[0,1.309]])
  band(g,GOLD,.55,.48,.091)
  for(const i of sides){
    const n=node(g,0,0,0,0,i>0?0:PI)
    plate(n,R,[[.342,.105],[.626,-.033],[.813,-.322],[.86,-.86],[.746,-.792],[.364,-.549]],0,.221,.058)
    disk(n,NIGHT,0,.049,.453,.364,.146)
    disk(n,GOLD,0,.049,.538,.326,.102)
    oval(n,C,0,.049,.584,.263,.263,.109)
    dot(n,W,-.083,.14,.675,.066)
  }
  add(g,cyl(.301,.393,.291,16),NIGHT,0,-.72)
  band(g,GOLD,-.847,.414,.107)
  spin(g,O,[[0,-1.766],[.248,-1.091],[.287,-.88],[0,-.88]],12)
  oval(g,GOLD,0,-1.063,.172,.154,.315,.127)
 },-.112,.069,-.698),
 icon_gem:icon(g=>diamond(g),-.05,-.071,-.108),
 icon_star:icon(g=>nova(g,0,0,0,1,-.14),.139,-.344),
 icon_crown:icon(g=>crown(g),.139,.21,-.113),
 icon_power:icon(g=>{
  const skin=paint('FFB440'),shadow=paint('F36A27')
  const p=[[-.96,-.594],[-.95,-.194],[-.796,.542],[-.683,.81],[-.515,.96],[-.147,.921],[.014,.772],[.078,.488],[-.081,.357],[-.349,.41],[-.414,.224],[-.382,-.126],[-.213,.038],[.066,.161],[.381,.149],[.571,.022],[.78,.129],[.996,.073],[1.076,-.158],[1.067,-.61],[.913,-.78],[.472,-.903],[-.118,-.848],[-.61,-.849],[-.856,-.773]]
  enamel(g,p,shadow,skin,.351)
  oval(g,skin,.349,-.298,.241,.625,.492,.319,16,8,.126)
  oval(g,skin,-.619,-.219,.2,.276,.55,.208,12,7,-.079)
  const fist=node(g,-.384,.674,.185,0,0,-.202)
  for(let j=0;j<3;j++)slab(fist,skin,-.187+j*.198,.033,.117+j*.014,.228,.413-j*.032,.34,.1,.064)
  oval(fist,shadow,.174,-.148,.274,.249,.139,.093,10,5,.44)
  oval(fist,skin,.179,-.132,.318,.233,.116,.108,10,5,.44)
  const cuff=node(g,-.632,.266,.042,0,0,-.201)
  slab(cuff,B,0,0,0,.574,.23,.764,.1,.073)
  badge(cuff,Y,0,0,.383,.114)
  shine(g,[[-.087,-.185,.462],[.109,-.047,.498],[.387,.007,.492]])
 },-.035,.057),
 icon_bolt:icon(g=>{
  enamel(g,[[-.127,1.14],[.659,1.14],[.153,.273],[.734,.273],[.731,.168],[-.495,-1.231],[-.576,-1.184],[-.222,-.189],[-.738,-.189],[-.773,-.107]],O,Y,.257)
  plate(g,W,[[-.129,.961],[-.013,.961],[-.517,.072]],.256,.059,0)
  flash(g,W,.038,.071,.27,.122)
 },.12,-.34,-.081),
 icon_infinity:icon(g=>{
  const path=seq(32,i=>{
    const a=i*PI/16
    return [1.23*sin(a),.618*sin(2*a),.281*cos(a)]
  })
  add(g,tube(path,.257,64,12,true),GOLD)
  for(const i of sides){
    const n=node(g,0,0,0,0,0,i>0?0:PI)
    shine(n,[[-1.229,.062,.26],[-1.146,.436,.185],[-.945,.628,.078],[-.646,.546,.027]],.068)
    flash(n,Y,-1.219,-.202,.313,.138)
  }
 },.031,-.066,.139),
 icon_paradox:icon(g=>{
  for(const i of sides){
    const n=node(g,0,0,0,0,0,i>0?0:PI)
    const at=(s,t)=>[s*cos(t),s*sin(t)]
    const p=[...seq(15,k=>at(.96,.178+k*.156)),at(1.148,2.29),[-1.057,.021],[-.281,.366],...seq(15,k=>at(.585,2.362-k*.156))]
    plate(n,NIGHT,p,-.062,.17,.047)
    plate(n,i>0?C:R,p,.091,.13,.042)
    shine(n,seq(5,j=>[...at(.832,.419+j*.253),.194]))
    add(n,horn(seq(13,j=>[...at(.788-.064*j,.26-.312*j),-.157]),u=>.159*(1-u)+.018,18,7),P)
  }
  flash(g,Y,0,0,-.023,.214)
 },.14,-.272,-.178),
 icon_potion_cash:icon(g=>potion(g,true),-.056,-.035,-.181),
 icon_potion_luck:icon(g=>potion(g,false),-.056,-.035,.181),
 icon_world_luck:icon(g=>{
  oval(g,B,0,0,0,1,1,1,18,11)
  // I continenti seguono la curvatura del globo.
  for(const [x,y,sz,p] of [
    [-.81,.296,.67,[[-.5,.34],[-.12,.73],[.389,.729],[.44,.474],[.893,.377],[.55,.02],[.241,-.068],[.094,-.355],[-.206,-.182],[-.263,.041],[-.49,.07]]],
    [-.576,-.269,.65,[[-.247,.53],[.125,.466],[.281,.257],[.594,.054],[.217,-.294],[.068,-.83],[-.15,-.52],[-.154,-.172],[-.479,.125]]],
    [.783,.451,.762,[[-.912,.196],[-.5,.512],[.418,.51],[.86,.049],[.462,-.225],[.321,-.61],[-.027,-.178],[-.247,-.31],[-.39,.055],[-.84,-.062]]],
    [3,.1,1,[[-.67,.413],[0,.71],[.536,.226],[.21,-.134],[.053,-.676],[-.411,-.48],[-.33,-.029]]]
  ]){
    const n=node(g,0,0,0,-y,x)
    const m=plate(n,G,p.map(([a,b])=>[a*sz,b*sz]),0,.111,0)
    m.geometry=new TessellateModifier(.32,4).modify(m.geometry)
    const v=m.geometry.attributes.position
    for(let j=0;j<v.count;j++){
      const a=v.getX(j),b=v.getY(j)
      v.setZ(j,v.getZ(j)+Math.sqrt(1-a*a-b*b))
    }
    m.geometry.computeVertexNormals()
  }
  add(g,torus(1.131,.051,24,5),GOLD,0,0,0,1.27,0,0).rotation.order='ZXY'
  const n=node(g,.564,-.332,.819,.094,.126,-.212,.717)
  disk(n,T,0,0,-.173,.426,.319,14)
  clover(n)
  flash(g,W,-.872,.78,0,.169)
 },-.049,.086,.25),
 icon_trail:icon(g=>{
  for(const [i,c] of [P,C,G,Y,R].entries()){
    const k=i-2
    add(g,horn([[-1.667+.096*k,-.891+.129*k,0],[-1.052,-.597+.145*k,.066],[-.636,-.022+.155*k,.095],[-.071,.269+.171*k,.118],[.724,.227+.143*k,.129]],u=>.123*Math.min(1,u*4+.147),21,7),c)
  }
  const n=node(g,1.054,.197,.277,0,0,-.218)
  badge(n,P,0,0,-.072,.911)
  badge(n,Y,0,0,.105,.888)
  flash(n,W,-.193,.122,.242,.183)
  flash(g,W,-.988,.709,.12,.178)
  flash(g,Y,-.184,-.963,.12,.127)
 },.019,-.117,.272),
 icon_cash_1:icon(g=>{
  for(let j=0;j<3;j++){
    const n=node(g,0,0,j*.212,0,0,(j-1)*.09)
    slab(n,T,0,0,0,2,1.131,.199,.12)
    slab(n,G,0,0,.075,1.952,1.087,.137,.102)
    slab(n,T,0,0,.132,1.697,.868,.094,.132)
    slab(n,G,0,0,.18,1.573,.749,.055,.119,.022)
    for(const i of sides)disk(n,T,i*.583,0,.208,.117,.057,10)
  }
  slab(g,Y,0,0,.263,.457,1.287,.822,.086)
  coin(g,0,0,.681,.352)
 },.181,-.147,.243),
 icon_cash_2:icon(g=>{
  spin(g,G,[[0,-1],[.608,-1],[.887,-.867],[.987,-.541],[.921,-.13],[.701,.194],[.332,.534],[.32,.629],[0,.65]],20)
  for(let j=-1;j<=1;j++){
    const n=node(g,j*.226,.622,0,0,0,-j*.52)
    add(n,cyl(.243,.128,.479,10),j?T:G,0,.18)
    band(n,G,.411,.254,.094,10)
  }
  for(const y of [.493,.615])add(g,torus(.368,.094,16,6),GOLD,0,y,0,H)
  arc(g,GOLD,[[.237,.567,.295],[.509,.413,.377],[.631,.122,.559]],.061,6)
  oval(g,Y,.631,.122,.559,.091,.117,.092)
  disk(g,T,0,-.346,.886,.628,.261)
  coin(g,0,-.346,1.022,.554)
  for(const i of sides)flash(g,W,i*.724,-.315,.643,.138)
 },.005,-.074,-.113),
 icon_cash_3:icon(g=>{
  slab(g,P,0,-.047,0,1.88,1.682,1.26,.196,.094)
  slab(g,GOLD,0,-.047,.617,1.709,1.525,.218,.149)
  slab(g,NIGHT,0,-.047,.691,1.564,1.367,.163,.121)
  for(const i of sides){
    const n=node(g,.286+i*.302,.075,.991+i*.065,-.29,0,-i*.247)
    slab(n,G,0,0,0,.537,1.219,.313,.079)
    slab(n,Y,0,-.081,0,.579,.289,.367,.065)
    badge(n,NIGHT,0,.383,.149,.13)
    for(let j=0;j<(i===1?3:2);j++)
      band(node(g,.267+i*.309+j*.041,0,1.226),j%2?GOLD:Y,-.629+j*.154+i*.028,.368,.147,12)
  }
  const n=node(g,-.758,-.05,.751,0,-.985)
  slab(n,P,.721,0,0,1.521,1.557,.29,.151)
  disk(n,GOLD,.713,0,.152,.536,.185,16)
  disk(n,NIGHT,.713,0,.244,.411,.111,16)
  disk(n,GOLD,.713,0,.346,.196,.174,12)
  around(3,a=>block(n,GOLD,.713-.271*sin(a),.271*cos(a),.314,.119,.344,.126,a))
  for(const i of sides)band(node(g,-.768,0,.829),GOLD,i*.486,.138,.311,10)
  flash(g,Y,.805,.807,.73,.192)
 },.003,.347),
 icon_medal_1:icon(g=>medal(g,1),.135,-.223,.047),
 icon_medal_2:icon(g=>medal(g,2),.135,-.223,-.055),
 icon_medal_3:icon(g=>medal(g,3),.135,-.223,.082),
 icon_comet:icon(g=>{
  for(let i=-2;i<=2;i++){
    const k=i*.216,l=1.922-.409*Math.abs(i)
    add(g,horn([[k*.72,l,-.091],[k*1.217,l*.572,-.113],[k*1.094,.044,0],[k,-.613,0]],u=>.014+(.246-.03*Math.abs(i))*u**.73,12,8),i%2?C:i?B:W)
  }
  oval(g,B,0,-.584,0,.812,.823,.744,18,11)
  oval(g,C,0,-.678,.21,.697,.684,.661,16,9)
  oval(g,W,-.032,-.773,.491,.499,.493,.437,14,9)
  badge(g,Y,-.018,-.701,.894,.31,.163)
  flash(g,Y,-.711,.629,.193,.146)
  flash(g,W,.829,.314,.205,.179)
 },-.146,.164,-.738),
 icon_statue:icon(g=>{
  const stone=paint('9CB8EF'),shade=NIGHT
  slab(g,shade,0,-.861,0,1.723,.315,1.219,.132,.073)
  slab(g,stone,0,-.068,0,1.392,1.698,1.095,.226,.116)
  for(const i of sides){
    slab(g,stone,i*.711,-.012,.071,.303,.646,.619,.144,.078)
    oval(g,NIGHT,i*.359,.027,.538,.131,.2,.089)
    dot(g,W,i*.359-.034,.106,.617,.053)
    oval(g,R,i*.47,-.177,.541,.115,.062,.042,8,5)
    slab(node(g,i*.364,.288,.567,0,0,i*.124),shade,0,0,0,.661,.178,.248,.088)
  }
  slab(g,stone,0,.014,.622,.287,.61,.381,.117,.084)
  arc(g,NIGHT,[[-.285,-.356,.54],[0,-.486,.551],[.285,-.356,.54]],.052,10)
  slab(g,shade,0,.723,0,1.638,.449,1.327,.183,.087)
  slab(g,GOLD,0,.598,0,1.678,.173,1.359,.084)
  disk(g,GOLD,0,.639,.681,.257,.111,14)
  flash(g,C,0,.646,.738,.194)
  badge(g,GOLD,0,0,-.558,.299)
 },.042,-.21),
 icon_clock:icon(g=>{
  add(g,torus(.339,.082,20,7),GOLD,0,1.295)
  band(g,GOLD,1.016,.227,.277)
  band(g,NIGHT,1.119,.246,.081)
  clock(g,0,0,0,1)
  disk(g,GOLD,0,0,-.268,.867,.131)
  sand(g,NIGHT,0,0,-.377,.631)
  for(const i of sides)flash(g,C,i*.896,0,.174,.089)
 },.021,-.164,-.169),
 icon_vase:icon(g=>{
  spin(g,B,[[0,-1.169],[.47,-1.169],[.501,-1.046],[.286,-.881],[.506,-.671],[.738,-.264],[.774,.124],[.692,.364],[.354,.609],[.314,1.009],[.227,1.019],[.201,.636],[0,.441]],22)
  for(const i of sides){
    arc(g,GOLD,[[i*.31,.917,0],[i*.794,.86,0],[i*.964,.517,0],[i*.827,.157,0],[i*.679,.129,0]],.115,13)
    const n=node(g,0,0,0,0,i>0?0:PI)
    disk(n,GOLD,0,.039,.726,.358,.191,16)
    disk(n,NIGHT,0,.039,.812,.297,.113,16)
    sand(n,Y,0,.039,.888,.252)
  }
  spin(g,GOLD,[[.254,.924],[.455,.924],[.494,1.052],[.431,1.133],[.229,1.133],[.254,.924]],16)
  band(g,GOLD,-1.099,.536,.136)
  for(const y of [-.391,.439])add(g,torus(y<0?.689:.586,.076,20,6),GOLD,0,y,0,H)
  around(8,a=>flash(node(g,0,0,0,0,a),C,0,.026,.766,.178),PI/8)
 },.026,-.064,-.084),
 icon_train_car:icon(g=>{
  slab(g,NIGHT,0,-.46,0,2.394,.263,1.111,.097)
  slab(g,R,.574,.222,0,.975,1.253,.993,.107)
  slab(g,B,.58,.912,0,1.216,.211,1.21,.091)
  for(const i of sides){
    slab(g,C,.578,.431,i*.49,.591,.536,.114,.086)
    for(const [x,r] of [[.586,.436],[-.232,.31],[-.876,.31]]){
      disk(g,NIGHT,x,-.602,i*.566,r,.219,14)
      disk(g,R,x,-.602,i*.671,r*.812,.108,14)
      disk(g,GOLD,x,-.602,i*.742,r*.334,.091,10)
    }
    block(g,GOLD,-.146,-.601,i*.757,1.467,.086,.113)
  }
  const n=node(g,-.48,.012,0,0,-H)
  disk(n,B,0,0,0,.493,1.267,16)
  disk(n,GOLD,0,0,.599,.526,.144,16)
  disk(n,NIGHT,0,0,.687,.44,.122,16)
  badge(n,Y,0,0,.768,.311)
  band(node(g,-.781),R,.563,.224,.566,12)
  band(node(g,-.781),GOLD,.821,.32,.172,12)
  for(const [x,y,r] of [[-.656,1.018,.154],[-.392,1.196,.204],[-.046,1.301,.258]])
    oval(g,Y,x,y,0,r,r*.814,r,8,4)
 },.061,.912),
 icon_stop:icon(g=>{
  disk(g,D,0,0,-.064,1.036,.355,32)
  disk(g,W,0,0,.084,1,.231,32)
  disk(g,R,0,0,.175,.887,.186,32)
  slab(g,W,.049,-.181,.319,.865,.687,.199,.289,.071)
  slab(g,W,.041,-.503,.301,.522,.345,.185,.106)
  for(const [x,h,a] of [[-.303,.56,.106],[-.087,.689,.034],[.131,.636,-.039],[.353,.47,-.122]]){
    slab(node(g,x,.037,.322,0,0,a),W,0,h/2,x*.036,.172,h,.181,.085,.047)
  }
  slab(node(g,-.424,-.186,.326,0,0,.732),W,0,0,.018,.242,.644,.221,.115,.061)
  flash(g,GOLD,.041,-.161,.421,.124)
  disk(g,R,0,0,-.239,.831,.11)
 },.102,-.266,-.062),
 icon_sprout:icon(g=>{
  oval(g,A,0,-.779,0,.824,.299,.611,15,7)
  for(const i of sides){
    oval(g,A,i*.592,-.852,.113,.393,.204,.431)
    flash(g,Y,i*.488,-.759,.486,.095)
    const n=node(g,0,i*.163,i*.042,0,0,-i*.944,i>0?1:.871)
    const p=[[0,-.14],[.196,-.039],[.389,.283],[.372,.679],[.201,.954],[0,1.189],[-.201,.954],[-.372,.679],[-.389,.283],[-.196,-.039]]
    enamel(n,p,T,G,.227)
    add(n,horn([[0,-.053,.109],[0,.184,.213],[0,.647,.217],[0,.976,.159]],u=>.062*(1-u),8,6),Y)
    oval(n,W,-.204,.496,.218,.052,.148,.041,8,4)
  }
  arc(g,T,[[0,-.8,0],[.049,-.298,0],[-.036,.189,0],[.127,.343,0]],.1)
  flash(g,Y,-.383,.887,0,.157)
 },-.033,-.079),
 icon_target:icon(g=>{
  for(const [i,c] of [NIGHT,GOLD,R,W,R,W,R].entries())
    disk(g,c,0,0,i?i*.064:-.109,[1.074,1.049,.979,.774,.554,.349,.17][i],i?.139:.371,32)
  const n=node(g,0,0,.381,0,1.245,.719)
  n.rotation.order='ZYX'
  disk(n,NIGHT,0,0,.872,.079,1.752,9)
  for(const z of [.199,1.154,1.716])disk(n,GOLD,0,0,z,.107,.106,10)
  for(const i of sides)
    plate(node(n,0,0,1.439+i*.023,0,H,i>0?0:PI),C,[[.308,.03],[.036,.324],[-.471,.324],[-.247,.03]],0,.086,.04)
  badge(g,Y,0,0,-.296,.49)
 },-.013,.028),
 icon_vip:icon(g=>{
  diamond(node(g,0,-.556,0),true)
  crown(node(g,0,.688,0,0,0,-.126,.855))
  for(const i of sides)flash(g,W,i*1.027,.267,0,.127)
 },.035,-.04)
}

function crown(g){
  // Fascia curva, punte e castoni sullo stesso raggio.
  const pts=seq(60,i=>{
    const t=i*PI/30, h=i%10
    return [sin(t),cos(t),.112+.669*(1-Math.min(h,10-h)/5)**2]
  })
  const layers=[[.722,-.61],[.844,-.61],[.881,-.523],[.956,0],[.907,.042],[.801,0],[.722,-.61]]
  const v=[],idx=[]
  for(const [j,[r,y]] of layers.entries())pts.forEach(([x,z,h],i)=>{
    const k=j*60+i,l=j*60+(i+1)%60
    v.push(x*r,j>=3&&j<=5?h+y:y,z*r)
    if(j)idx.push(k-60,l-60,k,k,l-60,l)
  })
  const m=new BufferGeometry()
  m.setAttribute('position',new Float32BufferAttribute(v,3))
  m.setIndex(idx);m.computeVertexNormals()
  add(g,m,Y)
  band(g,R,-.427,.908,.242,24)
  for(const y of [-.584,-.284])band(g,GOLD,y,.944,.106,24)
  around(6,a=>{
    const n=node(g,0,0,0,0,a)
    oval(n,GOLD,0,.769,.886,.147,.147,.147,9,5)
    flash(n,GOLD,0,.057,.939,.266)
    flash(n,C,0,.071,1.009,.195)
    flash(n,W,-.047,.145,1.096,.052)
  })
}
function diamond(g,royal=false){
  const colors=royal?[P,C,R,W]:[C,gem('7DFAFF'),B,gem('1986FF')]
  const parts=colors.map(()=>[])
  const tri=(c,...p)=>parts[c].push(...p.flat())
  const ring=(r,y,t)=>seq(10,i=>[sin(i*PI/5+t)*r,y,cos(i*PI/5+t)*r])
  const a=ring(1.102,.206,PI/10),b=ring(.658,.671,0),d=ring(1.089,.112,PI/10)
  for(let i=0;i<10;i++){
    const j=(i+1)%10
    tri(i%2?1:0,b[i],a[i],b[j])
    tri(i%2?0:3,a[i],a[j],b[j])
    tri(1,b[i],b[j],[0,.692,0])
    tri(2,d[i],d[j],a[i])
    tri(2,a[i],d[j],a[j])
    tri(i%2?0:3,d[i],[0,-.96,0],d[j])
  }
  parts.forEach((p,i)=>{
    const m=new BufferGeometry()
    m.setAttribute('position',new Float32BufferAttribute(p,3))
    m.computeVertexNormals()
    add(g,m,colors[i])
  })
  flash(g,W,-.483,.397,.72,.227)
  dot(g,W,-.271,.507,.714,.069)
}
function clover(g){
  arc(g,T,[[0,0,0],[.047,-.51,0],[.361,-.897,0]],.079,6)
  around(4,a=>{
    const n=node(g,0,0,0,0,0,a+PI/4)
    enamel(n,[[-.035,.075],[-.362,.434],[-.402,.628],[-.328,.775],[-.153,.801],[0,.684],[.153,.801],[.328,.775],[.402,.628],[.362,.434],[.035,.075]],T,G,.154)
    plate(n,W,[[0,.119],[-.045,.317],[0,.524],[.045,.317]],.153,.064,0)
  })
  dot(g,Y,0,0,.164,.171)
}
function potion(g,cash){
  const c=cash?G:P,trim=T
  spin(g,c,[[0,-1],[.507,-1],[.753,-.804],[.911,-.44],[.887,-.079],[.71,.229],[.352,.465],[.352,.741],[0,.741]],20)
  band(g,trim,.541,.396,.134)
  spin(g,GOLD,[[0,.591],[.464,.591],[.512,.683],[.492,.848],[.443,.889],[0,.889]],16)
  add(g,cyl(.366,.319,.316,12),cash?O:GOLD,0,.973)
  band(g,Y,1.098,.372,.077,12)
  shine(g,[[-.701,-.169,.541],[-.585,.058,.556],[-.387,.195,.612]],.073)
  dot(g,W,-.747,-.348,.516,.069)
  disk(g,trim,0,-.347,.831,.599,.201)
  if(cash)coin(g,0,-.347,.942,.529)
  else clover(node(g,0,-.289,.963,0,0,.018,.668))
  for(const i of sides)flash(g,Y,i*.687,-.679,.446,.124)
}
function medal(g,k){
  const bronze=metal('FF8939'),rim=[GOLD,SILVER,bronze][k-1],ribbon=[R,B,P][k-1]
  for(const i of sides){
    const n=node(g,i*.337,.855,-.015+i*.021,0,0,-i*.43)
    slab(n,ribbon,0,0,0,.486,1.023,.138,.067)
    block(n,W,0,.006,.064,.12,.986,.079)
  }
  slab(g,rim,0,.546,.061,.732,.221,.396,.093)
  const n=node(g,0,-.317,.164)
  const p=k===1?seq(32,i=>[cos(i*PI/16),sin(i*PI/16)]):
    k===2?seq(6,i=>[cos(i*PI/3),sin(i*PI/3)]):
    [[-.899,.797],[.899,.797],[.836,-.218],[.651,-.593],[0,-1.052],[-.651,-.593],[-.836,-.218]]
  plate(n,rim,p,0,.243,.076)
  plate(node(n,0,0,0,0,0,0,.838),NIGHT,p,.201,.103,.042)
  if(k===1){
    badge(n,Y,0,0,.304,.619)
    flash(n,W,-.138,.137,.406,.105)
    around(10,a=>dot(n,Y,.932*sin(a),.932*cos(a),.193,.059))
  }else if(k===2){
    for(const i of sides)badge(n,SILVER,i*.339,0,.336,.287,i*-.126)
    for(const i of sides)flash(n,C,0,i*.462,.281,.131)
  }else{
    for(const i of sides)badge(n,bronze,i*.337,.242,.341,.269,i*-.145)
    badge(n,bronze,0,-.306,.34,.318)
  }
  badge(n,ribbon,0,0,-.211,.426)
}

