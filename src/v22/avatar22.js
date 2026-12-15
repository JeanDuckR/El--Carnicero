/* ===================== v22: compañeros en línea: agacharse de verdad y ataques fluidos =====================
   Antes el avatar se aplastaba (scale.y .78) al agacharse y al atacar solo levantaba el brazo con el arma tiesa.
   Ahora: rodillas dobladas, cadera baja y torso inclinado, con transición suave; el arma va en una muñeca que se
   mueve al caminar y se atrasa al girar; ataques con carga, golpe y seguimiento según el arma (cuchilla, machete y
   espada: tajo diagonal que alterna de lado; mazo: golpe por arriba a dos manos; pistola y escopeta: apuntar a dos
   manos y retroceso al disparar). No cambia lo que viaja por la red: usa c, a, s y w de los mensajes 'p'. */
const AV22={H:{cuchilla:.64,machete:.9,mazo:.62,pistola:.72,escopeta:.56,espada:.5}};
/* el arma cuelga de una muñeca (pivote en el puño), con el mango en la mano */
const _saw22=setAvWep;setAvWep=function(g,w){if(g.wk==w)return;
 if(g.wm&&g.wr22&&g.wm.parent===g.wr22){g.wr22.remove(g.wm);g.aRf.add(g.wm)}
 _saw22(g,w);
 if(g.wm&&g.wm.parent===g.aRf){if(!g.wr22){g.wr22=new THREE.Group();g.wr22.position.set(0,-.29,.02);g.aRf.add(g.wr22)}
  g.aRf.remove(g.wm);g.wm.position.y+=AV22.H[w]||.6;g.wm.position.z-=.02;g.wr22.add(g.wm)}};
/* al disparar un compañero: apunta un rato y patea el arma */
const _nps22a=netPeerState;netPeerState=function(m){const p=NET.P.get(m.i),s0=p?p.s:null;_nps22a(m);if(p&&p.av&&s0!=null&&m.s>s0){p.av._sh22=14;p.av._aim22=100}};
function avPose22(p){const av=p.av,b=av&&av.body;if(!b||!av.lL||!av.aRf||!av.aLf)return;
 av.scale.y=1;
 if(p.down){av._cr22=0;av.lL.position.y=av.lR.position.y=.72;b.position.z=0;if(av.head)av.head.rotation.x=0;return}
 const w=p.w||'cuchilla',W=PW[w]||{},gun=w=='pistola'||w=='escopeta',wr=av.wr22,ph=av.ph||0,t=S.t*.165+ph,s=Math.sin(t),mv=av._wk||0;
 const c=av._cr22=(av._cr22||0)+((p.c?1:0)-(av._cr22||0))*.16;
 /* ataque nuevo: alterna el lado del tajo */
 const k=av._atk||0;if(k>(av._ak22||0))av._sd22=-(av._sd22||-1);av._ak22=k;const sd=av._sd22||1;
 let aRx,aRz,aRf,aLx,aLz,aLf,wx,wz=0,by=0,bx=0;
 if(gun){const aim=(av._aim22=Math.max(0,(av._aim22||0)-1))>0?1:0,kick=Math.max(0,(av._sh22=Math.max(0,(av._sh22||0)-1))-8)/6;
  av._am22=(av._am22||0)+(aim-(av._am22||0))*.2;const a=av._am22;
  aRx=-.7-.68*a+s*.04*mv*(1-a)-kick*.35;aRz=.04;aRf=-.5+.42*a+kick*.1;wx=-.25+.15*a-kick*.45;
  if(w=='escopeta'){aLx=-.75-.6*a;aLz=.28;aLf=-.55+.15*a}else{aLx=-.7-.55*a;aLz=.45;aLf=-.6-.1*a}bx=-kick*.08}
 else if(w=='mazo'){const pp=k>0?1-k/20:1,up=sm21(0,.5,pp)*(1-sm21(.5,.66,pp)),dn=sm21(.5,.66,pp)*(1-sm21(.8,1,pp));
  aRx=-.5+s*.05*mv-2.4*up-.5*dn;aRz=-.12-.1*up;aRf=-.75+.35*up+.45*dn;aLx=aRx-.05;aLz=.32+.1*up;aLf=aRf-.1;wx=-1.25+1.0*up+1.35*dn;by=0;bx=-.2*up+.45*dn}
 else{const pp=k>0?1-k/20:1,up=sm21(0,.3,pp)*(1-sm21(.3,.48,pp)),dn=sm21(.3,.48,pp)*(1-sm21(.66,1,pp)),sw=s*mv;
  /* de guardia: brazo adelante y la hoja apuntando adelante y un poco arriba; se mece al caminar */
  aRx=-.45+sw*.12;aRz=.06;aRf=-.75-Math.max(0,-s)*.12*mv;aLx=-sw*.45;aLz=-.08;aLf=-.2-Math.max(0,s)*.4*mv;wx=-.9+sw*.12;wz=0;
  if(sd>0){aRx+=(-2.25+.45)*up+(-.7+.45)*dn;aRz+=-.75*up+.5*dn;aRf+=(-1.0+.75)*up+(-.2+.75)*dn;wx+=1.3*up+.75*dn;wz+=-.3*dn;by=.5*up-.55*dn;bx=-.1*up+.22*dn}
  else{aRx+=(-1.6+.45)*up+(-1.15+.45)*dn;aRz+=.6*up-.65*dn;aRf+=(-1.35+.75)*up+(-.25+.75)*dn;wx+=.9*up+.6*dn;wz+=.5*up-.4*dn;by=-.45*up+.55*dn;bx=-.05*up+.18*dn}
  aLx+=(-.6)*up+.25*dn;aLz+=.3*up;aLf+=-.5*up}
 /* la hoja se atrasa al girar */
 let dy=(p.yaw||0)-(av._py22==null?p.yaw||0:av._py22);dy=Math.atan2(Math.sin(dy),Math.cos(dy));av._py22=p.yaw||0;av._lg22=(av._lg22||0)*.8+dy*.2;wz+=Math.max(-.4,Math.min(.4,av._lg22*4));
 /* agachado: brazos un poco más adelante */
 aRx-=.55*c;aLx-=.6*c;aLf-=.4*c;
 av.aR.rotation.x=aRx;av.aR.rotation.z=aRz;av.aRf.rotation.x=aRf;av.aL.rotation.x=aLx;av.aL.rotation.z=aLz;av.aLf.rotation.x=aLf;
 if(wr){wr.rotation.x=wx;wr.rotation.z=wz}
 b.rotation.y+=by;
 /* agacharse: rodillas, cadera y torso (el torso gira sobre la cadera, que baja) */
 const d=.33*c,th=1.05*c,bx0=b.rotation.x,bt=bx0+bx+.38*c,ks=1-.35*c;
 av.lL.rotation.x=av.lL.rotation.x*ks-th;av.lR.rotation.x=av.lR.rotation.x*ks-th;av.lLs.rotation.x+=2*c;av.lRs.rotation.x+=2*c;av.lL.position.y=av.lR.position.y=.72-d;
 b.rotation.x=bt;b.position.y+=-d+.72*(Math.cos(bx0)-Math.cos(bt));b.position.z=.72*(Math.sin(bx0)-Math.sin(bt));
 if(av.head)av.head.rotation.x=-(.38*c+bx)*.8}
const _nau22=netAvUpd;netAvUpd=function(){_nau22();for(const p of NET.P.values()){if(!p.av||!p.av.visible)continue;try{avPose22(p)}catch(e){console.warn(e)}}};
