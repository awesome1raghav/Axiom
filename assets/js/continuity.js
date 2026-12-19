/* Section framing has no miniature bridge. Adjacent chapters share a full-size
   art lane; component transforms perform the principal storytelling motion. */
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
export function frameAt(t,frames,out){
  const x=clamp(t,0,frames.length-1),i=Math.min(frames.length-2,Math.floor(x));
  const f=x-i,u=f*f*(3-2*f);
  for(let k=0;k<4;k++)out[k]=frames[i][k]+(frames[i+1][k]-frames[i][k])*u;
  return out;
}
export function visibleFrame(rect,width,height,top){
  const margin=Math.min(24,width*.035),available=Math.max(100,height-top-16);
  const w=clamp(rect[2]-rect[0],Math.min(300,width-margin*2),width-margin*2);
  const h=clamp(rect[3]-rect[1],Math.min(height*.66,available),available);
  const x=clamp((rect[0]+rect[2]-w)/2,margin,width-margin-w),y=clamp((rect[1]+rect[3]-h)/2,top,height-16-h);
  return [x,y,x+w,y+h];
}
