/* v25e: HUD nuevo (todo es capa encima, no cambia el HUD viejo).
   - Brújula arriba al centro (N E S O con la dirección en grados; el norte es hacia donde sube el mapa, z negativa).
   - Viñeta roja que late cuando queda poca vida (< 35 %), más fuerte cuanto menos.
   - Flechas rojas en el borde de la pantalla hacia los enemigos que te persiguen y están cerca (hasta 4, < 14 m).
   - Se oculta con menús, notas, mapa, cinemáticas y sustos. Cada 2 cuadros, sin asignaciones por cuadro. */
const HX25={el:null,c:null,v:null,ar:[],n:0,tk:'',cs:'',vs:''};
function hx25Make(){if(HX25.el)return;const st=document.createElement('style');
 st.textContent='#hx25{position:fixed;inset:0;pointer-events:none;z-index:6;display:none}#hx25 .cmp{position:absolute;left:50%;top:calc(8px + env(safe-area-inset-top,0px));transform:translateX(-50%);width:min(300px,46vw);height:22px;overflow:hidden;font:700 13px Georgia,serif;color:#e8d8c8;text-shadow:0 0 4px #000;-webkit-mask-image:linear-gradient(90deg,transparent,#000 22%,#000 78%,transparent);mask-image:linear-gradient(90deg,transparent,#000 22%,#000 78%,transparent)}#hx25 .cmp i{position:absolute;top:0;font-style:normal;transform:translateX(-50%);white-space:nowrap}#hx25 .cmp b{position:absolute;left:50%;bottom:0;width:2px;height:6px;margin-left:-1px;background:#d44}#hx25 .vg{position:absolute;inset:0;opacity:0;background:radial-gradient(ellipse at center,transparent 45%,rgba(150,0,0,.55) 100%)}#hx25 .ar{position:absolute;left:0;top:0;width:0;height:0;border-left:9px solid transparent;border-right:9px solid transparent;border-bottom:16px solid #e33;filter:drop-shadow(0 0 4px #000);opacity:0}';
 document.head.appendChild(st);const d=document.createElement('div');d.id='hx25';
 let h='<div class="vg"></div><div class="cmp">';const L=[['N',0],['NE',45],['E',90],['SE',135],['S',180],['SO',225],['O',270],['NO',315]];for(const[t,a]of L)h+='<i data-a="'+a+'">'+t+'</i>';h+='<b></b></div>';for(let i=0;i<4;i++)h+='<div class="ar"></div>';d.innerHTML=h;document.body.appendChild(d);
 HX25.el=d;HX25.v=d.querySelector('.vg');HX25.c=[...d.querySelectorAll('.cmp i')];HX25.ar=[...d.querySelectorAll('.ar')]}
function hx25Update(){if(!S)return;hx25Make();const E=HX25.el,on=S.st=='play'&&!paused&&!uiOpen&&!mapOpen&&!(typeof CN21!='undefined'&&CN21.on)&&!(typeof CUT!='undefined'&&CUT.on)&&!(typeof SCR21!='undefined'&&SCR21.on)&&!menuOn20();
 if(!on){if(HX25.vs!=='0'){E.style.display='none';HX25.vs='0'}return}if(HX25.vs!=='1'){E.style.display='block';HX25.vs='1'}
 /* brújula: rumbo en grados desde el norte, hacia la derecha */
 const hd=(((-yaw*180/Math.PI)%360)+360)%360,W=(HX25.w&&HX25.iw==innerWidth)?HX25.w:(HX25.iw=innerWidth,HX25.w=HX25.el.querySelector('.cmp').clientWidth||240),pxd=W/110;
 for(const i of HX25.c){let a=+i.dataset.a-hd;if(a>180)a-=360;if(a<-180)a+=360;i.style.left=(W/2+a*pxd)+'px';i.style.opacity=Math.abs(a)>58?0:1}
 /* viñeta de poca vida */
 const f=S.hp/S.mhp;if(f<.35&&S.hp>0&&!S.down){const p=.5+.5*Math.sin(performance.now()/(f<.18?170:330));HX25.v.style.opacity=((.35-f)/.35*.9*(.55+.45*p)).toFixed(2)}else if(HX25.v.style.opacity!='0')HX25.v.style.opacity=0;
 /* flechas hacia enemigos que te persiguen */
 let k=0;const W2=innerWidth,H2=innerHeight,cx=W2/2,cy=H2/2,R=Math.min(W2,H2)*.36,A=HX25.ar,sx=-Math.sin(yaw),sz=-Math.cos(yaw);
 if(S.en&&S.en.length&&k<4){let best=[];for(const e of S.en){if(!(e.hp>0)||e.hid21||!(e.al>0)&&!(e.atk>0))continue;const dx=e.x-S.x,dz=e.z-S.z,d2=dx*dx+dz*dz;if(d2>196||d2<9)continue;best.push([d2,dx,dz])}
  best.sort((a,b)=>a[0]-b[0]);for(let j=0;j<best.length&&k<4;j++){const[d2,dx,dz]=best[j],d=Math.sqrt(d2),fw=(dx*sx+dz*sz)/d;if(fw>.93)continue;      /* justo enfrente ya se ve */
   const rg=(dx*(-sz)+dz*sx)/d;   /* derecha de la pantalla */
   const ang=Math.atan2(rg,fw),px=cx+Math.sin(ang)*R,py=cy-Math.cos(ang)*R*.8,a=A[k++];a.style.transform='translate('+px.toFixed(0)+'px,'+py.toFixed(0)+'px) translate(-9px,-8px) rotate('+(ang*180/Math.PI).toFixed(0)+'deg)';a.style.opacity=(.35+.65*Math.max(0,1-d/14)).toFixed(2)}}
 for(;k<4;k++)if(A[k].style.opacity!='0')A[k].style.opacity=0}
{const _h25=hud;hud=function(){_h25();if((HX25.n=(HX25.n+1)&1)==0)try{hx25Update()}catch(e){if(!HX25.err){HX25.err=1;console.warn('hud25',e)}}}}
