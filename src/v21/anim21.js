/* ===================== v21: animaciones (muertes, caminar, ataques y brazos en primera persona) ===================== */
/* curvas suaves */
function sm21(a,b,x){x=Math.max(0,Math.min(1,(x-a)/(b-a)));return x*x*(3-2*x)}
function eo21(x){x=Math.max(0,Math.min(1,x));return 1-(1-x)*(1-x)*(1-x)}
function lerp21(a,b,t){return a+(b-a)*t}

/* ---- muertes: se doblan las rodillas, caen de espaldas o de frente, rebotan y quedan con los brazos abiertos en el suelo.
   Nunca queda un brazo levantado: al final los brazos están apoyados en el piso, a los costados. ---- */
function deathPose21(d){const m=d.m;if(!m||!m.lL||!m.aL||!m.aR)return;
 if(d.fw==null){d.fw=Math.random()<.4;d.hs=Math.random()<.5?-1:1;if(!d.sp)d.sp=.8+Math.random()*.35;
  const ch=m.children&&m.children.length&&m.children[0].isGroup&&m.children[0].body?m.children[0]:null;d.sz=m.scale.y*(ch?ch.scale.y:1);
  d.ry0=m.rotation.y;d.az=.32+Math.random()*.35;d.bz=.32+Math.random()*.35;d.hd=(Math.random()-.5)*1.2}
 const t=d.t*d.sp,T1=11,T2=31,T3=50,dir=d.fw?1:-1;
 const kb=sm21(0,T1,t),fl=t<T1?0:Math.min(1,(t-T1)/(T2-T1)),fe=fl*fl,st=t<T2?0:Math.min(1,(t-T2)/(T3-T2)),ef=eo21(fl);
 const imp=Math.sin(Math.min(1,t/T1)*Math.PI)*(1-fl);
 /* cuerpo entero: cae acelerando (gravedad) y rebota un poco al tocar el suelo */
 let rx=dir*Math.PI/2*fe;if(t>=T2)rx=dir*(Math.PI/2-Math.sin(st*Math.PI)*(1-st)*.12);
 m.rotation.x=rx;m.rotation.z=d.hs*.16*fe;m.rotation.y=d.ry0+d.hs*.28*ef;
 m.position.y=(-.07*kb*(1-fl)+.14*fe+(t>=T2?Math.sin(st*Math.PI)*(1-st)*.05:0))*d.sz;
 /* torso y cabeza: latigazo del golpe y la cabeza queda girada hacia un lado */
 if(m.body){m.body.rotation.x=dir*.28*imp;m.body.rotation.y=d.hs*.12*fl;m.body.rotation.z=0;m.body.position.y=0}
 if(m.head){m.head.rotation.x=dir*.45*imp;m.head.rotation.y=d.hd*ef;m.head.rotation.z=0}
 /* piernas: rodillas que se doblan y luego quedan casi rectas, algo abiertas */
 const kn=.95*kb*(1-fl)+.22*fl;
 if(m.lLs)m.lLs.rotation.x=kn;if(m.lRs)m.lRs.rotation.x=kn*.8+.08*fl;
 m.lL.rotation.x=-.5*kb*(1-fl)-.04*fl;m.lR.rotation.x=-.36*kb*(1-fl)+.05*fl;m.lL.rotation.z=-.12*fl;m.lR.rotation.z=.12*fl;
 /* brazos: se sacuden con el golpe y terminan apoyados en el suelo, abiertos (rotación x nunca hacia el cielo) */
 const rest=d.fw?-.08:.1;
 m.aL.rotation.x=lerp21(-.32*imp-.12*kb,rest,ef);m.aR.rotation.x=lerp21(-.24*imp-.1*kb,rest,ef);
 m.aL.rotation.z=-(.12+imp*.45)*(1-fl)-d.az*ef;m.aR.rotation.z=(.12+imp*.45)*(1-fl)+d.bz*ef;m.aL.rotation.y=0;m.aR.rotation.y=0;
 if(m.aLf){m.aLf.rotation.x=lerp21(-.55*kb,d.fw?.04:-.12,ef);m.aLf.rotation.z=0}
 if(m.aRf){m.aRf.rotation.x=lerp21(-.45*kb,d.fw?.04:-.14,ef);m.aRf.rotation.z=0}
 if(m._wr)m._wr.rotation.set(0,0,0);
 /* golpe contra el suelo: polvo, ruido sordo y el charco de sangre se corre al torso */
 if(!d.thud&&t>=T2){d.thud=1;const ry=m.rotation.y,cx=m.position.x+dir*Math.sin(ry)*.75*d.sz,cz=m.position.z+dir*Math.cos(ry)*.75*d.sz;
  try{FX15.puff(cx,cz,PERF?4:9)}catch(e){}
  const dd=Math.hypot(cx-S.x,cz-S.z);if(dd<14){const v=Math.max(.05,1-dd/14);snd(48,.3,.1*v);burst(140,.8,.28,.6*v,'sfx','lowpass')}
  if(d.bl){d.bl.position.x=cx;d.bl.position.z=cz}}}
/* la pose vieja de los muertos (con un brazo hacia arriba) ya no corre: este bucle la reemplaza */
const _anim2_21=anim2;anim2=function(){const dd=S.dead;S.dead=null;try{_anim2_21()}finally{S.dead=dd}
 for(const d of dd||[]){d.t++;if(d.bl)d.bl.scale.setScalar(Math.min(.01+d.t/200,1));if(!d.done21){deathPose21(d);if(d.t*(d.sp||1)>70)d.done21=1}}
 for(const e of S.en){const m=e.m;if(!m)continue;m._et=e.t;if(!(e.atk>0)&&m._wr){const r=m._wr.rotation;r.x*=.8;r.z*=.8;if(Math.abs(r.x)+Math.abs(r.z)<.01)r.set(0,0,0)}}};

/* ---- caminar: arranque y frenado suaves, cadera que se balancea, torso que gira, codos, inclinación al correr y respiración quieto.
   Al perseguir ya no estiran los brazos como zombis: se ponen en guardia con su arma. ---- */
const _walk21=walkAnim;walkAnim=function(o,mvg,run,fwd){
 if(!o.body||!o.lLs||!o.aLf){_walk21(o,mvg,run,fwd);return}
 const ph=o.ph||0,w=o._wk=(o._wk==null?0:o._wk)+((mvg?1:0)-(o._wk||0))*.14,sp=run?1.45:1,t=S.t*.165*sp+ph,s=Math.sin(t),c=Math.cos(t),A=(run?.72:.5)*w,br=Math.sin(S.t*.045+ph);
 o.lL.rotation.x=s*A;o.lR.rotation.x=-s*A;o.lL.rotation.z=0;o.lR.rotation.z=0;
 o.lLs.rotation.x=.05+Math.max(0,-c)*(run?1.15:.8)*w;o.lRs.rotation.x=.05+Math.max(0,c)*(run?1.15:.8)*w;
 o.body.position.y=w*Math.abs(c)*(run?.05:.03)+(1-w)*br*.008;
 o.body.rotation.x=(run?.13:.035)*w+(fwd?.07:0);o.body.rotation.y=-s*(run?.12:.08)*w;o.body.rotation.z=c*.03*w;
 if(o.head){o.head.rotation.y=s*.06*w+(1-w)*Math.sin(S.t*.012+ph*3)*.22;o.head.rotation.z=-c*.02*w}
 o.aL.rotation.z=-.05-.05*(1-w);o.aR.rotation.z=.05+.05*(1-w);
 if(fwd){const tp=o._et,W=WP[tp]||{};
  if(W.ranged){o.aR.rotation.x=-.8+s*.05*w;o.aRf.rotation.x=-.55;o.aL.rotation.x=-.65;o.aLf.rotation.x=-.95;o.aL.rotation.z=.3}
  else if(tp=='mazo'){o.aR.rotation.x=-.45+s*.06*w;o.aL.rotation.x=-.55+s*.06*w;o.aRf.rotation.x=o.aLf.rotation.x=-.85;o.aL.rotation.z=.25;o.aR.rotation.z=-.1}
  else if(tp=='basic'){o.aR.rotation.x=-.75-s*.08*w;o.aL.rotation.x=-.8+s*.08*w;o.aRf.rotation.x=-1.65;o.aLf.rotation.x=-1.7}
  else{o.aR.rotation.x=-.85-s*.07*w;o.aRf.rotation.x=-1.05;o.aL.rotation.x=-.55+s*.1*w;o.aLf.rotation.x=-1.15}}
 else{const g=run?1.35:1;o.aL.rotation.x=-s*.55*w*g+(1-w)*br*.03;o.aR.rotation.x=s*.55*w*g-(1-w)*br*.03;
  o.aLf.rotation.x=-.16-Math.max(0,s)*.5*w*g;o.aRf.rotation.x=-.16-Math.max(0,-s)*.5*w*g}};

/* ---- ataques de los enemigos: carga, golpe y seguimiento, con giro de torso y de muñeca ---- */
/* el arma cuelga de un pivote en la mano (muñeca) para poder girarla sin despegarla */
function wrist21(m){if(m._wr!==undefined)return m._wr;m._wr=null;if(!m.aRf)return null;const w=m.aRf.children.find(c=>c.isGroup||c.isMesh);if(!w)return null;
 const p=new THREE.Group();p.position.set(0,-.27,.02);m.aRf.remove(w);w.position.y+=.27;w.position.z-=.02;p.add(w);m.aRf.add(p);m._wr=p;return p}
const _atkAnim21=atkAnim;atkAnim=function(e,m){
 if(!m.body||!m.aRf||!m.aLf){_atkAnim21(e,m);return}
 const t=e.t,W=WP[t]||{},wr=wrist21(m),k=e.atk;
 if(W.ranged){/* apuntar con las dos manos y retroceso del disparo */
  const r=Math.max(0,k/14),kick=r>.7?(r-.7)/.3:0;
  m.aR.rotation.x=-1.45-kick*.5;m.aR.rotation.z=.05;m.aRf.rotation.x=-.12+kick*.1;
  m.aL.rotation.x=-1.25-kick*.3;m.aL.rotation.z=.35;m.aLf.rotation.x=-.55;
  m.body.rotation.x=-kick*.12;m.body.rotation.y=.12;if(m.head)m.head.rotation.x=-kick*.15;if(wr)wr.rotation.x=-kick*.5;return}
 const p=1-k/20;
 if(t=='mazo'){/* mazo a dos manos: lo sube, lo deja caer con todo el cuerpo y rebota */
  const up=sm21(0,.5,p)*(1-sm21(.5,.68,p)),dn=sm21(.5,.68,p)*(1-sm21(.8,1,p));
  m.aR.rotation.x=m.aL.rotation.x=-.5-2.5*up+.6*dn;m.aR.rotation.z=-.15*up;m.aL.rotation.z=.15*up;
  m.aRf.rotation.x=m.aLf.rotation.x=-.5*up-.15;m.body.rotation.x=-.2*up+.45*dn;m.body.rotation.y=0;if(wr)wr.rotation.x=.6*up-.7*dn;return}
 if(t=='cuchillo'||t=='navaja'||t=='escritor'){/* puñalada: retrae el brazo, estoca y gira la muñeca */
  const bk=sm21(0,.35,p)*(1-sm21(.35,.5,p)),th=sm21(.35,.5,p)*(1-sm21(.65,1,p));
  m.aR.rotation.x=-1.0-.2*bk-.55*th;m.aR.rotation.z=.15*bk-.1*th;m.aRf.rotation.x=-1.55*bk-.05*th-(1-bk-th)*.6;
  m.aL.rotation.x=-.7;m.aLf.rotation.x=-1.1;m.body.rotation.y=.35*bk-.3*th;m.body.rotation.x=.18*th;
  if(wr){wr.rotation.x=.5*bk-.35*th;wr.rotation.z=.6*th}return}
 if(t=='basic'){/* puñetazos alternados con la otra mano en guardia */
  const L=e.pp,A=L?m.aL:m.aR,Af=L?m.aLf:m.aRf,B=L?m.aR:m.aL,Bf=L?m.aRf:m.aLf,sd=L?-1:1;
  const bk=sm21(0,.3,p)*(1-sm21(.3,.45,p)),th=sm21(.3,.45,p)*(1-sm21(.6,1,p));
  A.rotation.x=-.9-.2*bk-.7*th;Af.rotation.x=-1.6*(1-th)-.05*th;A.rotation.z=0;B.rotation.x=-.85;Bf.rotation.x=-1.7;B.rotation.z=0;
  m.body.rotation.y=sd*(.3*bk-.35*th);m.body.rotation.x=.12*th;return}
 if(t=='lider'){/* culatazo horizontal con la escopeta: todo el torso gira */
  const bk=sm21(0,.42,p)*(1-sm21(.42,.6,p)),sw=sm21(.42,.6,p)*(1-sm21(.75,1,p));
  m.aR.rotation.x=-1.25-.3*bk;m.aR.rotation.z=-.7*bk+.6*sw;m.aRf.rotation.x=-.9+.6*sw;
  m.aL.rotation.x=-1.2-.2*bk;m.aL.rotation.z=.5*bk-.3*sw;m.aLf.rotation.x=-1.0;
  m.body.rotation.y=.65*bk-.75*sw;m.body.rotation.x=.08*bk+.15*sw;if(wr){wr.rotation.x=.3*bk-.4*sw;wr.rotation.z=-.5*sw}return}
 /* garrote, capataz y cerdos de traje: golpe diagonal desde arriba */
 const up=sm21(0,.45,p)*(1-sm21(.45,.62,p)),dn=sm21(.45,.62,p)*(1-sm21(.78,1,p));
 m.aR.rotation.x=-.4-2.25*up+.5*dn;m.aR.rotation.z=-.85*up+.35*dn;m.aRf.rotation.x=-.9*up-.25-.3*dn;
 m.aL.rotation.x=-.6+.2*up;m.aL.rotation.z=.3*up;m.aLf.rotation.x=-1.0;
 m.body.rotation.y=.4*up-.45*dn;m.body.rotation.x=-.12*up+.3*dn;if(wr){wr.rotation.x=.8*up-.9*dn;wr.rotation.z=-.3*dn}};

/* ---- primera persona: muñeca que gira el arma, carga + golpe + seguimiento, y el brazo izquierdo que acompaña ---- */
function flip21(g){if(g.index){const a=g.index.array;for(let i=0;i<a.length;i+=3){const t=a[i+1];a[i+1]=a[i+2];a[i+2]=t}g.index.needsUpdate=true;return g}
 for(const k in g.attributes){const at=g.attributes[k],n=at.itemSize,a=at.array;for(let i=0;i+2<at.count;i+=3)for(let j=0;j<n;j++){const p=(i+1)*n+j,q=(i+2)*n+j,t=a[p];a[p]=a[q];a[q]=t}at.needsUpdate=true}return g}
const FP21=(()=>{const P=new THREE.Vector3(0,-.16,.03),wr=new THREE.Group();wr.position.copy(P);
 const armM=cleaver.children.find(m=>m.isMesh&&m.material&&m.material.map===CLOTH16);
 cleaver.children.slice().forEach(m=>{if(m===armM||(m.isMesh&&m.material===HM))return;cleaver.remove(m);m.position.sub(P);wr.add(m)});
 cleaver.add(wr);let la=null;
 if(armM){const g=flip21(armM.geometry.clone().scale(-1,1,1));la=new THREE.Group();const lm=new THREE.Mesh(g,armM.material);lm.position.set(-.02,-.21,.05);lm.rotation.x=1.15;la.add(lm);la.visible=false;cam.add(la)}
 return{wr,la,P,k:0}})();
function fp21(){if(!cleaver.visible)return;const W=PW[S.wep]||PW.cuchilla,sa=Math.sin(S.atk/20*Math.PI),side=S.combo?-1:1;
 /* se quita el golpe viejo (un solo giro) y se pone el nuevo */
 cleaver.position.x+=sa*.1;cleaver.position.y+=sa*.05;cleaver.position.z+=sa*.12;cleaver.rotation.y+=sa*.3*side;
 /* las armas de fuego ya tienen su giro puesto por v8frame (retroceso): ese no se toca */
 if(!W.gun){cleaver.rotation.x+=sa*1.9;cleaver.rotation.z-=sa*(S.combo?-.7:.5)}
 let wx=0,wz=0;const att=!W.gun&&S.atk>0;
 if(att){const p=1-S.atk/20,heavy=S.wep=='mazo',sw=S.wep=='espada'?1.25:1,a1=heavy?.38:.24,a2=heavy?.58:.46;
  const a=sm21(0,a1,p)*(1-sm21(a1,a2,p)),b=sm21(a1,a2,p)*(1-sm21(.62,1,p));
  if(heavy){/* mazo: arriba y abajo con todo el peso */
   cleaver.position.y+=.16*a-.12*b;cleaver.position.z+=.06*a-.2*b;cleaver.position.x+=-.05*a-.05*b;
   cleaver.rotation.x+=.9*a-2.0*b;cleaver.rotation.z+=.15*a;wx=.5*a-.6*b}
  else{/* tajo en diagonal; el siguiente golpe va al revés */
   cleaver.position.x+=(.1*a-.32*b)*side*sw;cleaver.position.y+=.1*a-.1*b;cleaver.position.z+=.05*a-.2*b;
   cleaver.rotation.x+=.55*a-1.75*b;cleaver.rotation.y+=(-.35*a+.75*b)*side*sw;cleaver.rotation.z+=(-.5*a+.9*b)*side;
   wx=.75*a-.65*b;wz=(.25*a-.45*b)*side}}
 else if(W.gun&&S.rec>0)wx=-S.rec*.35;
 else wx=Math.sin(performance.now()*.0018)*.012;
 FP21.wr.rotation.set(wx,0,wz);
 /* brazo izquierdo: sube para equilibrar el golpe y vuelve a bajar */
 const la=FP21.la;if(la){const want=att?1:0;FP21.k+=(want-FP21.k)*(want?.3:.1);const k=FP21.k;la.visible=k>.02;
  if(la.visible){const p=S.atk>0?1-S.atk/20:1,b=sm21(.2,.5,p)*(1-sm21(.7,1,p));
   la.position.set(-.38-.06*b*side,-.66+.42*k+.07*b,-.62+.1*b);la.rotation.set(.1-.5*b,.2*b*side,.25+.2*b)}}}
/* cada cuadro, después de que el juego base y v8frame ubican el arma */
const _v11f21a=v11frame;v11frame=function(){_v11f21a();try{fp21()}catch(e){console.warn(e)}};
