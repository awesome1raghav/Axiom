// Run with playwright-cli run-code --filename=tools/capture-stills.js
async page => {
  await page.route('http://127.0.0.1:5173/**',route=>route.continue());
  const results=[];
  for(const [size,width,height] of [['wide',1440,900],['compact',375,812]]) {
    await page.setViewportSize({width,height});
    await page.goto('http://127.0.0.1:5173/?capture');
    await page.waitForFunction(()=>!!window.__axiom);
    await page.evaluate(()=>document.fonts.ready);
    await page.waitForTimeout(1800);
    for(const [section,cap,name] of [[0,0,'composed'],[1,0,'open'],[2,0,'unify'],[2,1,'reason'],[2,2,'govern'],[3,0,'resolved']]) {
      if(section===2) await page.locator(`[data-cap="${cap}"]`).click();
      await page.evaluate(i=>{
        const s=document.querySelectorAll('main>.section')[i];
        const shelf=parseFloat(document.documentElement.style.getPropertyValue('--scene-shelf'))||0;
        scrollTo({top:s.offsetTop+s.offsetHeight/2-(innerHeight+shelf)/2,behavior:'instant'});
      },section);
      await page.waitForTimeout(1800);
      results.push(await page.evaluate(async ({name,size,section})=>{
        const slot=document.querySelectorAll('[data-slot]')[section].getBoundingClientRect();
        const view=window.__axiom.inspect().view;
        const rect=[0,0,slot.width||view[2]-view[0],slot.height||view[3]-view[1]];
        window.__axiom.setView(rect);
        const result=await fetch('http://127.0.0.1:5174/',{method:'POST',headers:{'Content-Type':'text/plain'},body:JSON.stringify({name:`${name}-${size}`,data:window.__axiom.capture(),rect,width:innerWidth})});
        return {name,size,status:result.status};
      },{name,size,section}));
    }
  }
  return results;
}
