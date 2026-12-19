// Offline smoke test. Run with Node, Playwright and installed Chromium.
// node smoke.cjs index.html [full|hints]
// Use CHROME_PATH for an existing Chromium browser. The full test watches the prologue and all transitions
// and uses the in-game navigation and investigation controls.
const { chromium } = require('playwright')
const { pathToFileURL } = require('node:url')
const { resolve } = require('node:path')
async function run() {
  const b = await chromium.launch({ executablePath:process.env.CHROME_PATH, args: ['--enable-unsafe-swiftshader'] })
  try {
    const p = await b.newPage({viewport:{width:1080,height:660}})
    const errors = []
    p.on('pageerror', e=>errors.push(e))
    await p.context().setOffline(true)
    await p.goto(pathToFileURL(resolve(process.argv[2] || 'index.html')).href)
    const suite=process.argv[3]==='hints'?hints:full
    await suite(p,()=>p.waitForTimeout(280),ms=>p.waitForTimeout(ms))
    if(errors.length)throw errors[0]
  } finally {
    await b.close()
  }
}
run().catch(error=>{console.error(error);process.exitCode=1})

async function full(p,shot,wait){
 let key=k=>p.keyboard.press(k),down=(k='e')=>p.keyboard.down(k),up=(k='e')=>p.keyboard.up(k),click=s=>p.locator(s).first().click({timeout:6500}),opt=i=>click('#options button:nth-child('+i+')')
 let ok=async(exp,name)=>{await p.waitForFunction(exp,null,{timeout:65000});console.log('PASS',name||exp)}
 let step=s=>ok('state==='+JSON.stringify(s),s)
 // Exercise the same buttons as players. Navigation moves the camera but never auto-solves a puzzle.
 let go=async k=>{await ok("nextSite()==='"+k+"'&&!paused",'objective '+k)
 if(!(await p.evaluate(k=>bestSite()===k,k)))await click('#route')
 await ok("!nav&&!autoLook&&bestSite()==='"+k+"'","walk "+k);await key('e')}
 let brief=async k=>{await ok("modal==='page'&&!!$('understand')",'brief '+k);await shot(k+'Brief');await click('#understand')}
 let slide=async f=>{let r=await p.locator('#timebar').boundingBox();await p.mouse.click(r.x+r.width*f,r.y+r.height/2);await wait(130)}
 let snap=async f=>{if(f!=null)await slide(f);await click('#capture')}
 let answer=async(a,b,ids)=>{for(let id of ids)await click('[data-photo="'+id+'"]');await p.selectOption('#part0',String(a));await p.selectOption('#part1',String(b));await click('#submitProof')}
 let next=async s=>{await step('confirmed');await step('rise');await step('wake');await step(s);await brief(s)}
 try{
 await p.evaluate(()=>{autoQ=.57;resize()});await ok("document.title.startsWith('昨日未烬')&&document.querySelector('h1').textContent==='昨日未烬'",'title');await click('#new');await step('duty');await wait(700);await shot('duty')
 await ok("!$('duty').hidden&&$('duty').innerText.includes('守陵人')&&!saved()",'untimed background before saving');await click('#beginDuty')
 await step('wake');await ok('!Dossier.notes.length&&!Dossier.verified.some(Boolean)&&Dossier.n===1','no advance knowledge');await shot('dutyWake')
 await step('opening');await ok("age>=2.2&&age<5&&!cinders.visible&&lamp.visible",'west sound first')
 await ok("age>=5.2&&age<7.95&&cinders.visible&&lamp.visible",'smoke before reaching');await shot("smoke")
 await ok("age>=8.4&&age<10.65&&line.includes('松手')",'gesture precedes comment');await shot('touch')
 await ok("age>=10.9&&lamp.visible&&age<12.3",'lamp in frame');await shot('lit')
 await ok("age>=13.75&&glass.visible&&line.includes('摔碎')",'shards then sound');await shot('crash')
 await step('kill');await step('rise');await step('wake');await ok('Dossier.n===2');await shot('return')

 await step('oil');await brief('oil');await shot('before');await key('h');await shot('guideOil');await key('h');await key('Space');await ok('playing&&shotTime<.8','replay');await key('Space');await ok('!playing','pause');await snap(.94);await ok("!modal&&count()===0");await slide(.5);await shot('oil');await click('#capture');await shot('choice');await opt(1);await ok("!modal&&state==='oil'");await click('#capture');await opt(2);await step('trial');await next('search');await shot('second')
 await go('loom');await opt(1);await step('cloth');await slide(.04);await shot('loom');await click('#capture');await step('motif');await click('[data-motif="1"]');await click('[data-motif="0"]');await step('thread');await down();await up();await ok('state==="thread"&&!grip','weaving retry');await down();await ok("grip?.hot");await up();await step('cloth');await shot('restored');await click('#other');await ok("!nav&&!autoLook&&bestSite()==='hem'",'walk to hem');await key('e');await opt(1)
 await step('gesture');await slide(.88);await key('q');await slide(.95);await click('#capture');await ok("!modal&&$('why').textContent.includes('落针时')");await key('q');await slide(.41);await key('q');await ok("shotTime===1");await shot("twins");await click('#capture');await opt(1);await ok("!modal&&Dossier.misses>0");await click('#capture');await opt(2);await next('search')
 await go('gate');await opt(1);await step('fall');await step('beam');await wait(440);await ok('seconds===45&&!beamStarted','clock waits for input');await key('q');await down();await down('w');await step('west');await up('w');await up()
 await p.evaluate(()=>{seconds=.15});await wait(750);await ok("state==='west'&&seconds===.15&&!$('meter').textContent",'unlimited inspection after beam');await shot('west')
 await go('window');await snap(.96);await ok('album(2).length===0','late picture rejected');await snap(.53);await click('#exitShot');await go('chip');await snap(.6);await ok('album(2).length===1','late trace rejected');await snap(.22);await key('r');await step('paper');await key('r');await step('track');await key('Tab');await shot('third');await answer(1,1,[]);await ok('bad.includes("第二项")','retry deduction');await answer(1,2,[]);await opt(1);await ok("state==='trial'&&trial==='bare'");await ok("modal==='page'");await opt(1);await ok('sealing');await slide(.6);await shot('seal');await click('#capture')
 await ok("state==='trial'&&trial==='late'");await ok("modal==='page'");await opt(1);await ok('sealing&&Math.abs(shotTime-.6)<.03','retry same moment');await click('#ticksSaved button[title^=地面]');await key('q')
 await ok("state==='trial'&&trial==='cover'");await next('identity')
 await go('steps');await opt(1);await go('book');await shot('ledger');await opt(1);await go('self');await opt(1);await snap(.05);await opt(2);await step('truth');await step('restore');await down();await ok('finalK===1');await up();await step('today');await brief('today')
 await go('archive');await shot('handoff');await opt(1);await step('protect');await go('guard');await step('tie');await down();await up();await ok("state==='tie'");await down();await ok("grip?.hot");await shot('tieComplete');await up();await step('tomorrow');await step('end');await shot('done')
 await ok('Dossier.hints.length===0&&solved()&&count()===5','zero hints, three cases, five frames')
 }catch(e){console.log(await p.evaluate(()=>JSON.stringify({state,modal,age,bad,caseN,selected,parts,trial,eye,nav:nav?.length,near:bestSite(),count:count()})));await shot('err');throw e}
}
async function hints(p,shot,wait){
 const click=s=>p.locator(s).first().click({timeout:7300}),key=k=>p.keyboard.press(k)
 const ok=async(exp,label)=>{await p.waitForFunction(exp,null,{timeout:9900});console.log('PASS',label)}
 await p.evaluate(()=>{autoQ=.57;resize();newRun();Dossier.n=2;openScene();save();fade=0});await click('#understand')
 await click('#menu');await click('#options button:nth-child(2)');await click('#options button');await key('h');await key('h')
 await ok("Dossier.hints.length===0&&!modal",'controls and help preview free')
 await click('#hint');await click('#takeHint');await click('#backHint');await p.evaluate(()=>{Dossier.verified[0]=true;Dossier.n=3;enter('search');save()})
 await key('Tab');await click('#bhint');await click('#takeHint');await click('#backHint')
 await ok("modal==='book'&&Dossier.hints.length===2",'help from board')
 await key('Tab');await p.evaluate(()=>{inspect('block')});await key('h');await click('#takeHint')
 await ok("Dossier.hints.length===3&&!$('takeHint')",'three hint cap')
 await key('Escape')
 await p.evaluate(()=>{inspect('gesture',.46);recordFrame();inspectionExit();Dossier.verified[1]=true;Dossier.read.push("gate");enter('fall');age=3.2;tick(.01);pinned=true;lift=.44;eye.z=-6.1;tick(.015)})
 await ok("state==='kill'&&reason.includes('梁下')",'early release')
 await p.evaluate(()=>{age=3.4;tick(.05);age=4.1;tick(.05);age=3.9;tick(.05)})
 await ok("Dossier.n===4&&Dossier.hints.length===3&&count()===1&&state==='search'",'rebirth keeps evidence and hints')
 await p.reload();await click('#cont');await ok("state==='search'",'offline continue');await key('h')
 await ok("!$('takeHint')&&Dossier.hints.length===3&&count()===1",'cannot earn fourth hint by reloading')
 await ok("$('hintbox').textContent.includes('免费指引')",'free help after limit');await key('Escape');await key('f');await ok("!!$('plan')",'floor plan');await key('Escape')
 await p.keyboard.down('s');await ok('eye.z>-.8','manual movement');await p.keyboard.up('s')
 await p.evaluate(()=>{closeAll();enter('search');inspect('block',0);snapshot()})
 await ok("!Dossier.wedge&&!modal",'smooth face gives no wedge')
 await p.evaluate(()=>{shotTime=.5;snapshot()})
 await ok("Dossier.wedge&&modal==='page'",'find wedge on reverse')
 await p.evaluate(()=>{closeAll();enter('fall');age=3.2;tick(.05)})
 await ok("state==='beam'&&pinned",'wedge holds door')
}
