import * as K from './kit.mjs';
const {PI,sin,cos,abs,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,cut,crystal,star,paint,glow,GOLD,IVORY,SILVER,SNOW,CYAN,SUN,LAVA,PINK,RED,TURQ,NIGHT,ICE}=K;
const ink=paint('17152F'), plum=paint('662043'), pink=paint('FF649D'), sea=paint('055172'), wood=paint('652F23'), mint=glow('73FFDA'), sides=[-1,1];
const oval=(g,c,x,y,z,w,h=w,l=w,a=0,n=9)=>add(g,ball(1,n),c,x,y,z,0,0,a,w,h,l);
const disk=(g,c,y,r,h,b=r,n=24)=>add(g,cyl(r,b,h,n),c,0,y,0);
const rim=(g,c,y,r,t=.045,n=24)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const plate=(p,t=.08,b=.01)=>extrude(shape(p),t,b);
const line=(g,c,p,r,n=8,k=6)=>add(g,typeof r==='number'?tube(p,r,n,k):horn(p,r,n,k),c);
const jewel=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,.72,1.22,.72);
function key(g,x,y,c=GOLD,s=1,z=0){
  const h=move(g,'spin','x',.14,0,x,y,z);
  add(h,cyl(.075*s,.075*s,.48*s,8),c,.18*s,0,0,0,0,PI/2);
  for(const d of sides)add(h,torus(.155*s,.049*s,10,4),c,.49*s,.166*s*d,0);
}
function notes(g,c,list){
  const h=move(g,'bob','y',.085,.62);
  for(const [x,y,z,s=1,a=-.18] of list){
    const p=node(h,x,y,z,0,0,a,s);
    oval(p,c,0,0,0,.14,.095,.08,.4,7);
    add(p,plate([[.065,0],[.065,.49],[.33,.39],[.34,.25],[.14,.34],[.14,0]],.055,0),c);
    jewel(p,c,-.18,.29,0,.062);
  }
}
function eyes(g,x,y,z,r,c=ink,w=IVORY,turn=.4){
  for(const d of sides){
    const e=node(g,x*d,y,z,0,d*turn,0,r);
    oval(e,c,0,0,0,.84,1,.48,0,10); oval(e,w,-.21,.34,.41,.26,.29,.12,0,7);oval(e,w,.25,-.29,.4,.115,.115,.09,0,6);
  }
}
function crown(g,y,r,c=GOLD,j=SUN){
  const h=node(g,0,y,0,0,0,0,r);
  disk(h,c,.12,1,.24,.92,12);
  around(6,a=>{const p=node(h,0,0,0,0,a);add(p,cone(.52,.86,4),c,0,.6,1,.25);jewel(p,j,0,1,1.11,.135)});
}
function keys(g,y,z,n=13,w=.165){
  for(let i=0;i<n;i++){
    const x=(i-(n-1)/2)*w;
    add(g,box(w-.012,.15,.4),IVORY,x,y,z);
    if(i<n-1&&![2,6].includes(i%7))add(g,box(w*.52,.12,.245),ink,x+w/2,y+.09,z-.07);
  }
}
function dancer(g,dress,hair,skin,trim,royal=false){
  line(g,skin,[[0,.06,0],[0,.52,0],[.025,.98,0]],u=>.05+.062*u,5);
  line(g,skin,[[0,.91,0],[.51,.63,0],[.14,.38,.04]],.072,6);
  for(const [x,y] of [[0,.14],[.18,.4]])oval(g,dress,x,y,.04,.074,.16,.085,-x*4,6);
  add(g,lathe([[.04,.72],[.7,.82],[.79,.89],[.46,1.05],[.18,1.16],[.145,1.33],[.25,1.58],[0,1.63]],16),dress);
  around(10,a=>{const p=node(g,0,0,0,0,a);add(p,plate([[-.23,0],[0,-.13],[.23,0],[0,.49]],.04,0),trim,0,.928,.722,-1.024)});
  if(royal){
    for(const d of sides)line(g,skin,[[d*.172,1.52,0],[d*.468,1.372,.113],[d*.766,1.586,.226],[d*.852,1.802,.303]],.066,8);
    add(g,lathe([[.23,.38],[.651,.481],[.691,.567],[.62,.758],[.184,1.17]],16),dress);
    rim(g,trim,.51,.668,.038,16);
    around(10,a=>jewel(g,CYAN,.644*sin(a),.683,.644*cos(a),.074));
  }else for(const d of sides)line(g,skin,[[d*.18,1.52,0],[d*.645,1.94,.02],[d*.489,2.41,0],[d*.058,2.67,0]],u=>.075-.03*u,8,5);
  oval(g,skin,0,1.93,.025,.389,.405,.378,0,11);
  oval(g,hair,0,2.07,-.073,.427,.396,.424,0,10);
  for(const d of sides)oval(g,royal?hair:ink,.155*d,1.93,.372,.041,.077,.038,0,6);
  if(royal){
    oval(g,hair,0,1.68,-.32,.44,.62,.25);crown(g,2.32,.29,trim,CYAN);
    for(const d of sides){oval(g,dress,d*.23,1.84,.315,.07,.039,.032);jewel(g,trim,d*.39,1.81,.1,.098)}
    rim(g,trim,1.16,.19,.045,12);jewel(g,CYAN,0,1.53,.218,.115);
  }else {
    oval(g,hair,0,2.43,-.14,.18,.19,.18,0,7);
    for(const d of sides)add(g,cyl(.1,.023,.156,6),pink,d*.073,2.334,.225,0,0,-d*1.28);
    jewel(g,trim,0,1.54,.233,.086);
  }
}
export const musicbox={
  base:['Music Box',g=>{
    disk(g,plum,.08,1.24,.16,1.15,16);
    for(const y of [.13,.81])disk(g,GOLD,y,y<.2?1.31:1.45,.15,undefined,16);
    disk(g,plum,.46,1.36,.56,1.26,16);disk(g,IVORY,.92,1.32,.11,1.39,16);
    around(12,(a,i)=>{if(i!==0&&i!==3)jewel(g,GOLD,sin(a)*1.307,.46,cos(a)*1.307,.173)});
    add(g,plate([[0,-.335],[-.366,.058],[-.27,.298],[0,.21],[.27,.298],[.366,.058]],.12,.027),GOLD,0,.49,1.366);
    add(g,plate([[0,-.29],[-.32,.046],[-.23,.24],[0,.16],[.23,.24],[.32,.046]],.14,.03),PINK,0,.49,1.429);
    key(g,1.29,.49);
    const h=move(g,'spin','y',.16,0,0,.99,0);
    disk(h,pink,0,.87,.1,.95,16);around(10,a=>jewel(h,IVORY,.742*sin(a),.048,.742*cos(a),.057));
    dancer(h,pink,plum,paint('FFD3AA'),IVORY);
  }],
  grandpa:['Jazzy Tux',g=>{
    for(const d of sides)for(const e of sides)oval(g,GOLD,1.18*d,.17,.86*e,.19,.17,.19);
    for(const [y,w,h,l,c] of [[.31,3.05,.18,2.38,wood],[.45,2.93,.11,2.26,GOLD],[.77,2.8,.6,2.14,wood],[1.1,3,.13,2.32,GOLD],[1.21,3.09,.12,2.41,wood]])add(g,box(w,h,l),c,0,y);
    add(g,box(2.35,.45,.1),ink,0,.78,1.06);keys(g,.7,1.22);
    for(const d of sides){add(g,box(.13,.59,2.2),GOLD,d*1.29,.77);add(g,K.gear(.28,9,.06),GOLD,1.4*d,.76,0,0,PI/2)}
    key(g,1.41,.77);
    oval(g,GOLD,-.695,2.767,-1.1,.181);
    line(g,GOLD,[[-1,1.24,-.82],[-1,2.01,-.93],[-.72,2.39,-1.18],[-.69,2.79,-1.1]],.145);
    const bell=node(g,-.69,2.75,-1.1,.97,-.4,.38);
    add(bell,lathe([[.14,0],[.22,.42],[.47,.79],[.92,1.08],[1.13,1.15],[1.06,1.19],[.44,.84],[.16,.49],[0,.47]],24),GOLD);
    rim(bell,GOLD,1.16,1.106,.067);
    disk(bell,wood,.62,.23,.035);
    around(12,a=>line(node(bell,0,0,0,0,a),SUN,[[0,.73,.32],[0,.93,.571],[0,1.12,.92],[0,1.19,1.1]],.023,5,4));
    disk(bell,SUN,.622,.199,.058,undefined,14);
    const rec=move(g,'spin','y',.32,0,0,1.31,.15);
    disk(rec,ink,0,1,.105);rim(rec,GOLD,.05,.91,.023);disk(rec,GOLD,.067,.52,.05);
    for(const x of [-1.08,-.39,.39,1.08])jewel(g,GOLD,x,.767,-1.079,.082);
    for(const x of [-.787,0,.787])add(g,star(.188,.065,4),GOLD,x,.776,-1.08);
    const h=move(g,'swing','z',.13,.8,.16,1.42,.28);
    for(const d of sides){oval(h,GOLD,.22*d,.065,.12,.18,.095,.24);oval(h,ink,d*.55,.73,0,.17,.44,.14,-d*1.06)}
    oval(h,ink,0,.57,0,.49,.57,.4);oval(h,IVORY,0,.54,.14,.414,.49,.31);
    oval(h,ink,0,1.16,0,.574,.51,.49,0,14);
    for(const d of sides)oval(h,IVORY,.187*d,1.14,.275,.323,.341,.247);
    eyes(h,.217,1.17,.511,.115); add(h,cone(.14,.23,7),GOLD,0,1.06,.584,PI/2);
    for(const d of sides)add(h,cyl(.147,.05,.225,7),RED,d*.116,.782,.417,0,0,-d*PI/2);
    const hat=node(h,.08,1.57,0,0,0,-.21);
    disk(hat,ink,0,.525,.085);disk(hat,ink,.26,.38,.49,.32);disk(hat,RED,.13,.36,.13);
    notes(g,SUN,[[1.01,2.75,.04,1.15],[1.28,2.21,.22,.68],[-1.24,1.91,.49,.82,.25]]);
  }],
  pirate:['Captain Octave',g=>{
    const c=paint('FF4857');
    for(const [y,w,h,l,t] of [[.1,2.84,.2,1.99,GOLD],[.56,2.74,.8,1.91,sea],[.98,2.96,.15,2.09,GOLD],[1.07,2.81,.09,1.96,wood]])add(g,box(w,h,l),t,0,y);
    for(const d of sides){
      add(g,box(.21,.74,1.99),GOLD,d*1.1,.56);
      for(const e of sides)for(const y of [.34,.75])jewel(g,sea,1.1*d,y,1.013*e,.072);
      for(let i=0;i<3;i++)add(g,cyl(.126,.126,.065,8),GOLD,d*(.44+i*.19),.45+.13*i,.97,PI/2);
    }
    key(g,1.37,.57);K.skull(g,.69,0,.535,1.012,IVORY,ink);
    const lid=node(g,0,1.08,-.89,-1.86);
    K.lid(lid,2.72,.84,wood,GOLD,[-1.05,1.05]);add(lid,box(2.53,.084,1.54),sea,0,-.02,.84);
    const seal=node(lid,0,.843,.84,-PI/2);
    add(seal,cyl(.428,.428,.111,16),GOLD,0,0,0,PI/2);add(seal,cyl(.351,.351,.14,16),sea,0,0,.027,PI/2);
    add(seal,star(.303,.067,8,.36),mint,0,0,.121);
    for(const d of sides)for(let j=0;j<3;j++)jewel(seal,GOLD,d*(.532+j*.162),0,0,.096-.014*j);
    disk(g,GOLD,1.16,.92,.18);
    around(18,(a,i)=>add(g,cyl(.193,.193,.078,8),i%4?GOLD:IVORY,1.17*sin(a),1.136+.031*(i%3),.788*cos(a),.134*i,0,.33));
    const h=node(g,0,1.26,.23);
    oval(h,c,0,.83,0,.8,.78,.72,0,15);
    eyes(h,.335,.813,.637,.204);oval(h,ink,0,.626,.688,.097,.109,.058);
    for(const d of sides){
      for(let i=0;i<3;i++){
        const p=node(h,0,0,0,0,d*(.39+i*1.01));
        line(p,c,[[0,.52,.28],[0,.28,.649],[0,.15,.97],[0,.28,1.12],[0,.4,1.035]],u=>.196-.14*u,9,7);
        for(let k=0;k<3;k++)oval(p,IVORY,d*.142,.277-.033*k,.645+k*.108,.045,.044,.054,0,6);
      }
      const arm=move(h,'swing','z',.133,.83,d*.53,.56,0,d);
      line(arm,c,[[0,0,0],[d*.46,.03,.14],[d*.68,.38,.19],[d*.54,.51,.24],[d*.42,.36,.26]],u=>.177-.095*u);
      line(arm,GOLD,[[d*.55,.28,.17],[d*.839,.88,.29],[d*.974,1.17,.33]],.044,3);
      add(arm,star(.151,.06),GOLD,d*.974,1.17,.33);
    }
    const hat=node(h,0,1.337,0,0,0,.116);
    disk(hat,c,0,.757,.17);
    const p=[[-1.12,.51],[-.68,.41],[-.38,.82],[0,.94],[.38,.82],[.68,.41],[1.12,.51],[.83,.036],[-.83,.036]];
    oval(hat,ink,0,.325,0,.86,.49,.68);
    for(const d of sides){
      add(hat,plate(p,.11,.038),ink,0,.01,d*.494,d*.27);
      line(hat,GOLD,p.slice(0,7).map(([x,y])=>[x,y+.034,d*(.56+y*.267)]),.05,16);
    }
    K.skull(hat,.52,0,.48,.724,IVORY,ink);
    notes(g,mint,[[-1.5,1.7,.677,.72],[1.418,1.798,.766,.678]]);
  }],
  castle:['Rosette Waltz',g=>{
    const berry=paint('B31654'),blue=paint('372078');
    disk(g,blue,.14,1.62,.28,1.73,8);disk(g,GOLD,.29,1.64,.09,1.65,8);
    disk(g,IVORY,.54,1.66,.43,1.56,8);disk(g,GOLD,.79,1.78,.14,1.78,8);disk(g,berry,.895,1.65,.1,1.7,8);
    around(8,a=>{const p=node(g,0,.551,0,0,a+PI/8);for(const d of [-1,0,1]){add(p,box(.23,.236,.09),blue,d*.37,0,1.494);jewel(p,d?pink:CYAN,d*.37,0,1.56,.089)}});
    key(g,1.56,.538,GOLD,.91);
    const rose=node(g,0,2.37,-1.12);
    add(rose,cyl(1.288,1.288,.18,24),blue,0,0,0,PI/2);
    add(rose,torus(1.289,.078,28,6),GOLD);
    around(12,(a,i)=>{
      const p=node(rose,0,0,0,0,0,a);
      add(p,plate([[0,.21],[-.189,.83],[0,1.178],[.189,.83]],.253,.022),i%2?pink:berry);
      jewel(p,CYAN,0,.862,.16,.108);jewel(p,CYAN,0,.862,-.16,.108);
      add(p,octa(.088),GOLD,0,1.37);
    });
    for(const d of sides){
      const p=node(g,d*1.238,.91,-.355);
      disk(p,IVORY,.905,.258,1.87,.319,10);
      for(const y of [.11,1.67,1.9])disk(p,GOLD,y,.365,.09,.351,10);
      around(5,a=>{const q=node(p,0,1.07,0,0,a);add(q,plate([[-.078,-.26],[.078,-.26],[.078,.19],[0,.29],[-.078,.19]],.067,0),blue,0,0,.27);jewel(q,CYAN,0,0,.319,.083)});
      add(p,lathe([[0,1.92],[.46,1.92],[.289,2.21],[.1,2.75],[0,3]],10),berry);jewel(p,GOLD,0,2.94,0,.141);
      add(p,plate([[0,0],[d*.55,-.12],[0,-.28]],.047,0),pink,0,2.88);
    }
    const h=move(g,'spin','y',.128,0,0,1.03,.284);
    disk(h,blue,0,.92,.17,.995);rim(h,GOLD,.079,.904);
    dancer(h,berry,blue,paint('FFBF92'),GOLD,true);
    notes(g,CYAN,[[-1.04,3.24,.749,.67],[.93,3.26,.759,.77]]);
  }],
  pharaoh:['Sun Pup Sonata',g=>{
    const azure=paint('1637A2');
    for(let i=0;i<3;i++){
      const h=node(g,0,i*.244,0,0,PI/4);disk(h,i===1?azure:GOLD,.116,2.04-i*.239,.232,2.181-i*.239,4);
      for(let j=-3;j<=3;j++)around(4,a=>jewel(node(g,0,i*.244,0,0,a),i===1?mint:azure,j*(.37-.049*i),.12,1.5-.169*i,.084));
    }
    key(g,1.32,.376);
    disk(g,ink,.81,1.072,.16,1.183);rim(g,GOLD,.91,1.028);
    const sun=node(g,0,2.647,-1.165);
    add(g,box(.381,1.136,.169),GOLD,0,1.215,-1.162);
    add(sun,star(.727,.071,8,.467),GOLD,0,0,-.113);
    add(sun,cut(.372,8),azure,0,0,-.227,-PI/2);
    jewel(sun,mint,0,0,-.444,.196);
    add(sun,cyl(.892,.892,.149,24),SUN,0,0,0,PI/2);add(sun,torus(.948,.077,28,6),GOLD);
    around(18,a=>jewel(node(sun,0,0,0,0,0,a),GOLD,0,1.076,0,.142));
    for(const d of sides){
      const w=node(g,d*.505,1.12,-.692);
      for(let i=0;i<7;i++){
        const p=node(w,0,0,i*.046,0,0,-d*(.373+i*.187)),l=2.26-i*.18;
        add(p,plate([[-.034,0],[-.101*l,l*.69],[0,l],[.101*l,l*.69],[.034,0]],.128,.014),[GOLD,TURQ,azure][i%3]);
        add(p,plate([[-.056,l*.483],[0,l*.72],[.056,l*.483]],.199,.008),i%3?GOLD:azure);
      }
    }
    for(const d of sides){
      line(g,GOLD,[[d*.43,.739,-.608],[d*.764,1.21,-.48],[d*1.031,1.37,-.392]],.117);
      add(g,cut(.19),azure,d*.836,1.265,-.348,PI/2);
    }
    const h=move(g,'swing','y',.381,.283,0,.936,.195);
    oval(h,ink,0,.655,0,.492,.702,.415);
    for(const d of sides){
      oval(h,ink,d*.418,.27,-.07,.232,.259,.36);oval(h,GOLD,d*.264,.129,.324,.193,.134,.269);
      disk(node(h,d*.256,0,.259),ink,.466,.136,.63,.152,9);
      const e=node(h,d*.42,1.978,0,0,0,-d*.292);
      add(e,plate([[-.29,-.119],[-.23,.579],[0,1.131],[.247,.48],[.267,-.165]],.22,.047),ink);
      add(e,plate([[-.164,.01],[0,.898],[.154,.053]],.09),GOLD,0,0,.168);
      const q=node(h,d*.635,1.405,-.216,0,0,d*.24);
      for(let i=0;i<7;i++)disk(q,i%2?GOLD:azure,i*.154-.614,.247,.157,.26,8);
    }
    disk(h,GOLD,.966,.575,.27,.438);disk(h,azure,.97,.554,.112,.51);jewel(h,mint,0,.942,.538,.158);
    oval(h,ink,0,1.625,0,.791,.685,.654,0,14);
    for(const d of sides){
      const e=node(h,d*.341,1.652,.588,0,d*.407,-d*.159);
      oval(e,GOLD,0,0,0,.192,.211,.071);oval(e,ink,0,0,.054,.146,.171,.065);
      oval(e,mint,-.052,.066,.107,.052);
    }
    oval(h,ink,0,1.416,.538,.314,.219,.315);oval(h,GOLD,0,1.485,.823,.121,.073,.066);
    disk(h,GOLD,2.026,.68,.117,.736);jewel(h,mint,0,2.059,.729,.205);
    notes(g,mint,[[-1.57,3.388,.15,.8],[1.388,3.434,.32,.7]]);
  }],
  ice:['Frostwing Lullaby',g=>{
    const blue=paint('3154C6'),aqua=paint('32BCEE');
    disk(g,blue,.154,1.493,.306,1.061,12);disk(g,SILVER,.356,1.537,.11,1.52,12);
    disk(g,aqua,.593,1.569,.391,1.412,12);rim(g,SNOW,.82,1.566,.093);
    disk(g,blue,.817,1.51,.126);key(g,1.463,.557,SILVER);
    around(24,(a,i)=>{
      const p=node(g,0,.83,0,0,a);
      add(p,crystal(.127,i%2?.392:.673,5),i%2?SNOW:ICE,0,0,1.578,PI);
      if(cos(a)<-.1)add(p,crystal(.239,1.04-.605*cos(a)+.537*(i%2)),i%2?blue:aqua,0,0,1.37,.324);
    });
    const h=move(g,'swing','y',.543,.217,0,.937,.317);
    disk(h,ICE,0,1.065,.098);rim(h,SNOW,.061,.908,.027);
    oval(h,SNOW,0,.528,-.083,.72,.527,.917,0,14);
    line(h,SNOW,[[0,.539,.185],[.19,.896,.46],[.397,1.53,.503],[.258,2.018,.46],[-.135,2.161,.49]],u=>.348-.193*sin(u*PI*.84),14,10);
    oval(h,SNOW,-.181,2.114,.532,.377,.314,.321,0,12);
    const head=node(h,-.181,2.114,.532,0,-.91);
    eyes(head,.183,.023,.241,.091,ink,SNOW);
    add(head,cone(.148,.414,8),GOLD,0,-.079,.448,1.813,0,0,1,1,.683);
    crown(head,.236,.203,GOLD,CYAN);
    const collar=node(h,.312,1.192,.497,0,0,-.371);
    rim(collar,GOLD,0,.218,.039,16);jewel(collar,CYAN,0,-.085,.239,.13);
    for(const d of sides)line(h,ICE,[[d*.362,.491,.488],[d*.716,.779,.241],[d*1.194,1.236,-.17]],u=>.129*(1-u**2),7);
    for(const d of sides){
      const w=node(h,d*.39,.427,0);
      for(let i=0;i<6;i++){
        const x=.646+i*.123,y=.398+.242*i,z=.23-.14*i;
        line(w,i===5?ICE:SNOW,[[0,0,z],[d*x*.927,y*.526,z-.171],[d*x,y,z-.34]],u=>.186*(1-u**3),6,6);
        oval(w,i%2?ICE:SNOW,d*(.247+.062*i),.226+.107*i,z+.034,.129,.357,.114,-d*.61,7);
      }
    }
    notes(g,CYAN,[[-1.46,3.466,0,.818],[.938,3.284,0,1.03]]);
  }],
  dino:['Bongo Hatchling',g=>{
    const leaf=paint('08724A'),lime=paint('90D82F'),orange=paint('FF8222');
    disk(g,leaf,.174,1.22,.348,1.36,12);rim(g,GOLD,.291,1.29,.052,16);
    add(g,lathe([[.951,.257],[1.312,.585],[1.46,1.04],[1.33,1.04],[.992,.676],[0,.65]],24),IVORY);
    disk(g,leaf,.924,1.35,.194);key(g,1.402,.788);
    around(12,(a,i)=>{
      const p=node(g,0,0,0,0,a);
      add(p,plate([[-.379,.989],[.379,.989],[.063,1.26+(i%3)*.112]],.129,0),IVORY,0,0,1.357,-.107);
      add(p,cut(.145,6),orange,0,.822,1.395,1.217);
      for(const f of K.petal(.847,.674,.24,.207))add(p,f,i%2?leaf:lime,0,.164,1.138,i%2?.711:1.086,.271);
    });
    const h=node(g,0,1.016,0);
    oval(h,lime,0,.589,-.136,.702,.733,.658);oval(h,IVORY,0,.514,.139,.51,.58,.526);
    const drum=node(h,0,.515,.824,.17);
    disk(drum,RED,0,.451,.501,.402,10);
    for(const y of [-.223,.221])disk(drum,GOLD,y,.481,.084,.481,10);
    disk(drum,IVORY,.274,.412,.046);
    around(10,a=>jewel(drum,SUN,.43*sin(a),0,.43*cos(a),.116));
    const head=node(h,0,1.532,-.064,.063,0,-.108);
    around(11,(a,i)=>{
      const p=node(head,0,.133,-.494,0,0,a);
      oval(p,orange,0,.842,0,.336,.387,.193,0,8);oval(p,SUN,0,.99,.144,.091,.126,.062,0,6);jewel(p,IVORY,0,.914,-.185,.121);
    });
    add(head,cyl(.941,.941,.26,14),leaf,0,.123,-.347,PI/2);
    oval(head,lime,0,.042,0,.878,.781,.692,0,14);
    eyes(head,.424,.116,.549,.231);
    oval(head,lime,0,-.203,.503,.624,.386,.479,0,12);
    add(head,cone(.134,.354,8),IVORY,0,.214,.804,.491);
    for(const d of sides){
      add(head,cone(.181,.689,8),IVORY,d*.389,.756,.399,.522,0,-d*.289);
      oval(head,leaf,d*.202,-.108,.944,.05,.074,.036,-d*.29,7);
      oval(head,orange,d*.541,-.169,.722,.103,.061,.045,0,7);
      const arm=move(h,'swing','x',.314,1.32,d*.535,.891,.27,d*PI/2);
      oval(arm,lime,d*.145,-.161,.173,.201,.226,.332);
      line(arm,wood,[[d*.212,-.22,.174],[0,0,.518],[-d*.33,.121,.705]],.046,4);
      oval(arm,wood,-d*.33,.121,.705,.12);
    }
    notes(g,SUN,[[-1.479,2.064,.533,.876],[1.286,2.166,.646,.797]]);
  }],
  lava:['Firebird Fanfare',g=>{
    const coal=paint('302037'),rust=paint('9B2439'),fire=paint('FF4322');
    disk(g,coal,.124,1.362,.248,1.532,10);disk(g,LAVA,.536,1.651,.682,1.185,10);
    around(10,(a,i)=>{
      const p=node(g,0,0,0,0,a+PI/10);
      add(p,plate([[-.323,-.337],[.312,-.337],[.369,.056],[.431,.33],[.125,.231],[-.094,.313],[-.413,.349]],.25,.016),coal,0,.567,1.343,.527);
      jewel(p,SUN,0,.568,1.508,.128);
    });
    disk(g,rust,.894,1.669,.149,1.681,10);disk(g,coal,.988,1.55,.097,1.6,10);
    key(g,1.461,.579);
    for(let i=-5;i<=5;i++){
      const p=node(g,i*.247,1,-1.082+.023*i*i,0,0,-i*.039),l=2.82-abs(i)*.323;
      disk(p,coal,l/2,.127,l,.127,8);
      for(const y of [.26,l-.278,l])disk(p,GOLD,y,.151,.087,.151,8);
      add(p,box(.098,.242,.048),LAVA,0,l-.463,.121);
      add(p,crystal(.104,.316,6),SUN,0,l);
    }
    const h=move(g,'swing','y',.299,.34,0,1.051,.218);
    disk(h,GOLD,.053,.834,.117,.951);disk(h,fire,.138,.74,.088);
    for(const d of sides){
      line(h,GOLD,[[d*.16,.636,0],[d*.193,.25,.018],[d*.214,.206,.277]],.087,5);
      const w=node(h,d*.288,1.18,0);
      for(let i=0;i<6;i++){
        const p=node(w,0,0,0,0,0,-d*(.536+.288*i)),l=2.122-i*.194;
        line(p,i%2?fire:LAVA,[[0,0,0],[d*.118,l*.569,0],[0,l,0]],u=>.181*sin(.376+u*2.76),8,6);
        line(p,i%2?LAVA:SUN,[[0,0,.052],[d*.113,l*.363,.145],[0,l*.721,.196]],u=>.122*sin(.494+u*2.64),6,5);
      }
    }
    line(h,fire,[[0,.529,-.267],[0,.942,.133],[0,1.534,.122],[0,1.925,0]],u=>.225+.284*sin(.379+u*PI),10,10);
    oval(h,GOLD,0,1.064,.521,.328,.436,.204);
    add(h,star(.246,.053,4),fire,0,1.083,.714);jewel(h,SUN,0,1.081,.76,.121);
    for(let i=-4;i<=4;i++){
      const p=node(g,0,1.056,0,0,i*.144);
      add(p,box(.206,.117,.411),IVORY,0,0,1.55);
      if(i<4&&![1,-3].includes(i))add(p,box(.089,.106,.248),coal,.102,.089,1.482);
    }
    oval(h,fire,0,1.951,0,.523,.489,.474,0,12);
    for(let i=-1;i<=1;i++)line(h,i?fire:LAVA,[[i*.146,2.216,0],[i*.298,2.659-.147*abs(i),-.142],[i*.467+.186,3.211-.324*abs(i),-.25]],u=>.133*(1-u**2),7);
    eyes(h,.223,1.979,.407,.129);
    add(h,cone(.167,.363,6),GOLD,0,1.823,.558,1.953);
    jewel(h,SUN,0,2.215,.427,.117);
    notes(g,SUN,[[-1.479,1.478,.709,.734],[1.177,1.386,.832,.724]]);
  }],
  space:['Moonbeam Purr',g=>{
    const violet=paint('662AC0'),lilac=paint('CA96FF');
    disk(g,NIGHT,.142,1.21,.284,1.388);rim(g,CYAN,.171,1.329);
    disk(g,violet,.457,1.669,.482,1.149);disk(g,NIGHT,.784,1.56,.216,1.68);
    rim(g,PINK,.693,1.663,.041);rim(g,CYAN,.876,1.555,.029);key(g,1.491,.528,SILVER);
    around(14,(a,i)=>{const p=node(g,0,.527,0,0,a);add(p,star(i%2?.112:.167,.07,4),i%2?CYAN:SILVER,0,0,1.5, .786)});
    const orbit=move(g,'spin','y',.113,0,0,.917,0);
    disk(g,violet,.917,1.349,.069);rim(g,SILVER,.966,1.161,.023);
    around(3,(a,i)=>{
      const p=node(orbit,0,.241,0,0,a);disk(node(p,0,0,1.181),SILVER,-.136,.044,.185,.044,6);oval(p,CYAN,0,0,1.181,.164);add(p,torus(.241,.031,14,4),SILVER,0,0,1.181,1.22,0,.39);
    });
    const h=move(g,'swing','z',.126,.317,0,2.444,0);
    disk(g,SILVER,1.019,.454,.151,.546);
    add(h,K.moon(1.339,.383),SUN,0,0,0,0,0,.496);
    for(const [x,y,r] of [[-.634,.735,.203],[-.962,.181,.111],[-.816,-.386,.157],[-.265,-.865,.219],[.42,-.966,.108]]){
      add(h,star(r,.071,4),violet,x,y,-.286);jewel(h,PINK,x,y,-.338,r*.38);
    }
    const cat=node(h,.124,-.512,.258,0,0,-.146);
    oval(cat,lilac,.206,-.049,0,.793,.528,.492,0,13);
    line(cat,violet,[[.727,-.217,.121],[1.059,.121,.043],[1.067,.632,-.03],[.805,.57,.047]],u=>.178-.103*u);
    const head=node(cat,-.441,.311,.17,0,.176,.289);
    for(const d of sides){
      add(head,cone(.303,.637,5),lilac,d*.394,.503,0,0,0,-d*.39);
      add(head,cone(.153,.347,5),PINK,d*.438,.552,.134,0,0,-d*.39);
      line(head,NIGHT,[[d*.117,.018,.499],[d*.258,-.065,.469],[d*.392,.059,.391]],.036,6);
      oval(head,PINK,d*.342,-.111,.413,.084,.04,.04);
      for(const j of [-1,1])line(head,NIGHT,[[d*.371,-.162,.354],[d*.55,-.169+j*.041,.33],[d*.722,-.18+j*.077,.298]],.015,3,4);
      oval(cat,lilac,-.406+d*.193,-.188,.466,.191,.152,.21);
    }
    oval(head,lilac,0,0,0,.626,.524,.509,0,14);
    add(head,star(.15,.061,4),SUN,0,.249,.464);
    add(head,octa(.061),NIGHT,0,-.095,.511);
    line(h,SUN,[[.093,1.316,0],[.321,1.109,0],[.458,.877,0]],.023,4);
    add(h,star(.244,.107),PINK,.458,.788,0);
    notes(g,CYAN,[[1.27,2.888,.069,.927],[-1.571,2.742,.317,.681]]);
  }]
};
