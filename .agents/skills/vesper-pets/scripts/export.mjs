import {make} from './vesper.mjs'
import {pieces} from './build.mjs'
import fs from 'node:fs'
const [pals,objects]=JSON.parse(fs.readFileSync('catalog.json'))
fs.mkdirSync('cache',{recursive:true})
for(const [i,p] of pals.entries()){
 const file='cache/'+p.id+'.json'
 if(process.argv[2]&&process.argv[2]!==p.id&&fs.existsSync(file))continue
 const list={}
 function emit(name,draw){
 const chunks=pieces(draw,1)
 if(!chunks.length||chunks.some(x=>x.triangles>20000))throw Error(name)
 list[name]=chunks.map(({tint,motions,geometry:g})=>[tint,motions,Array.from(g.attributes.position.array,x=>Math.round(x*10000)/10000),Array.from(g.index.array)])
 }
 emit('pal_'+p.id,g=>make(i,g))
 if(!list['pal_'+p.id].some(x=>x[0].includes('20183C')))throw Error('Eyes '+p.id)
 for(const id of objects){
 const [name,draw]=['viking','samurai','atlantis','neon','robot','mars','end'].includes(p.era)?(await import('./era_'+p.era+'.mjs'))[p.era][id]:(await import('./'+id+'.mjs'))[id][p.era]
 emit(id+'_'+p.era,draw)
 }
 fs.writeFileSync(file,JSON.stringify(list));console.log(p.id,Object.keys(list).length)
}
