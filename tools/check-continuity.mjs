import assert from 'node:assert/strict';
import {frameAt, visibleFrame} from '../assets/js/continuity.js';
import {poseWeights} from '../assets/js/choreography.js';

const frames=[[700,100,1380,836],[680,100,1380,832],[710,100,1380,836],[680,100,1380,800]];
const out=new Float64Array(4);
let samples=0;
for(let n=-100;n<=400;n++) {
  const t=n/100;
  frameAt(t,frames,out);
  assert.ok(out.every(Number.isFinite));
  assert.ok(out[2]-out[0]>=600 && out[3]-out[1]>=700, 'No miniature handover');
  const fitted=visibleFrame(out,1440,900,76);
  assert.ok(fitted[0]>=0 && fitted[1]>=76 && fitted[2]<=1440 && fitted[3]<=900);
  if(t>=0&&t<=3)for(let cap=0;cap<3;cap++) {
    const weights=poseWeights(t,cap,false,new Float32Array(6));
    assert.ok(Math.abs(weights.reduce((a,b)=>a+b,0)-1)<1e-6);
    assert.ok(weights.every(v=>v>=0&&v<=1));
  }
  samples++;
}
for(const t of [.5,1,1.5,2,2.5]) {
  const before=frameAt(t-1e-8,frames,new Float64Array(4));
  const after=frameAt(t+1e-8,frames,new Float64Array(4));
  assert.ok(before.every((v,i)=>Math.abs(v-after[i])<1e-4), `Continuous boundary ${t}`);
}
assert.deepEqual([...frameAt(-10,frames,out)],frames[0]);
assert.deepEqual([...frameAt(10,frames,out)],frames[3]);
console.log(`${samples} continuous frames passed; shared boundaries and endpoint clamping passed.`);
