const hero={x:100,y:0};
const labels=['COOL','WALL','LINK','GPU','CPU','RAM','NPU','POWER','DISK','CAP','SINK','CHIP'];
const colors=[blue,pink,gold,'#e574ff',pink,cyan,purple,gold,'#a9baff','#62ffd0',blue,rose];
const atlas=bake(2688,2688,()=>{
for(let i=0;i<12;i++){
 let site={...sites[[1,3,2,1,1,0,0,3,2,3,2,0][i]],col:colors[i],label:labels[i],x:0};
 hero.y=site.y;
 shop(site);let o=city.buildings.at(-1);
 for(let f=0;f<12;f++){
 t=f*.067;hero.x=f<8?90:56-8*(f-7);
 at(f*224+112,i*192+164,()=>{img(o.art,-o.w,-o.h);o.dynamic()})
 }
}
for(let j=0;j<2;j++)for(let f=0;f<8;f++){
 t=f*.28;at(f*48+24,2304+j*48+43,()=>{oval(0,0,10,3,'#05091aa8');person('ECHO',f<2?0:[1,0,-1][f%3],1,j===1)})
}
for(let i=0;i<4;i++){
 let c=[cyan,pink,purple,gold][i];
 caps(0,0,c);crate(0,0,c);lamp(0,0,c);
 city.buildings.slice(-3).forEach((o,j)=>at(i*128+64,2400+j*96+80,()=>img(o.art,-o.w,-o.h)));
}
for(let n=0;n<4;n++)at(544+n*496,2320,()=>{
 let col=[cyan,pink,purple,gold][n];
 r(0,0,480,336,'#101432');
 for(let i=0;i<10;i++)for(let j=0;j<8;j++){
 let x=i*48,y=j*42;
 box(x+1,y+1,46,40,pick(['#1a2044','#191e40','#171c3d']),3);
 r(x+4,y+1,39,1,'#2c3056');r(x+4,y+4,2,2,steel);
 for(let k=0;k<8;k++)r(x+rand(5,42),y+rand(6,36),rand(1,5),1,'#262d52')
 }
 for(let s of [-1,1])for(let u of [-1,1])at(240,168,()=>{
 for(let j=0;j<6;j++){let x=s*(118+j*7),y=u*(37+j*7);path([[x,0],[x,y],[x+s*18,y+u*18],[s*219,y+u*18]],steel,2);oval(s*219,y+u*18,3,2,ink)}
 trace([[s*240,u*139],[s*96,u*139],[s*68,u*111],[s*25,u*111]],u>0?col:blue);
 trace([[s*212,u*168],[s*212,u*111],[s*192,u*91],[s*192,0]],s<0?cyan:purple);
 path([[s*240,u*151],[s*88,u*151],[s*60,u*123],[s*30,u*123]],'#726188',2);
 grate(s*103-18,u*96,35);
 for(let j=0;j<4;j++){let x=s*(120+j*8);r(x,u*114,5,9,ink);r(x+1,u*114+1,3,5,'#aa7263');r(x+1,u*114+1,3,1,gold)}
 });
 plate(119,87,242,135);rail(121,98,238);
 for(let s of [-1,1]){for(let j=0;j<4;j++)trace([[240+s*(16+j*11),182],[240+s*(16+j*11),226],[240+s*(32+j*11),242]],j===1?col:'#59689c')}
 at(240,290,()=>{C.scale(.72,.72);pad()});
});
});
document.body.textContent=atlas.toDataURL();
