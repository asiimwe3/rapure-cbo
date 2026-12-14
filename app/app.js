// DERYCODE RA-PURE · frontend, demo mode. No server writes until Supabase is connected.
const ROLES=["Super Administrator","CBO Executive Director","Chairperson","Secretary","Treasurer","Accountant","Project Coordinator","Field Officer","Monitoring and Evaluation Officer","Agricultural Officer","Renewable Energy Officer","General Staff","Farmer or Member","Donor or Development Partner"];
const PERMS={"Super Administrator":["*"],"CBO Executive Director":["dashboard","org","members","farmers","beneficiaries","agriculture","energy","projects","donors","finance","training","me","governance","hr","documents","marketplace","reports","users","settings","audit"],"Chairperson":["dashboard","org","members","projects","governance","me","reports"],"Secretary":["dashboard","org","members","governance","documents","reports"],"Treasurer":["dashboard","finance","donors","reports","audit"],"Accountant":["dashboard","finance","donors","reports"],"Project Coordinator":["dashboard","projects","donors","beneficiaries","me","reports"],"Field Officer":["dashboard","members","farmers","beneficiaries","agriculture","training","me"],"Monitoring and Evaluation Officer":["dashboard","me","projects","beneficiaries","reports"],"Agricultural Officer":["dashboard","farmers","agriculture","training","marketplace"],"Renewable Energy Officer":["dashboard","energy","projects"],"General Staff":["dashboard","documents"],"Farmer or Member":["dashboard","marketplace"],"Donor or Development Partner":["dashboard","projects","donors","reports","me"]};
const MENU=[["dashboard","Dashboard"],["org","Organisation"],["members","Membership"],["farmers","Farmers"],["beneficiaries","Beneficiaries"],["agriculture","Regenerative agriculture"],["energy","Renewable energy"],["projects","Projects"],["donors","Donors and grants"],["finance","Finance"],["training","Training"],["me","Monitoring and evaluation"],["governance","Governance"],["hr","Human resources"],["documents","Documents"],["marketplace","Marketplace"],["reports","Reports"],["users","Users and roles"],["settings","Settings"],["audit","Audit log"]];
const MODULES={
 members:{title:"Membership",cols:[["member_no","Member no"],["full_name","Name"],["sex","Sex"],["phone","Phone"],["category","Category"],["joined_on","Joined"],["status","Status"]]},
 farmers:{title:"Farmers",cols:[["farmer_no","Farmer no"],["full_name","Name"],["village","Village"],["farm_size_acres","Acres"],["status","Status"]]},
 beneficiaries:{title:"Beneficiaries",cols:[["beneficiary_no","Beneficiary no"],["full_name","Name"],["programme","Programme"],["vulnerability","Vulnerability"],["status","Status"]]},
 agriculture:{title:"Regenerative agriculture",cols:[["farmer","Farmer"],["activity","Activity"],["crop","Crop"],["recorded_on","Date"],["status","Status"]]},
 energy:{title:"Renewable energy",cols:[["asset_no","Asset no"],["kind","Type"],["capacity_kw","Capacity kW"],["cost","Cost"],["status","Status"]]},
 projects:{title:"Projects",cols:[["code","Code"],["name","Project"],["category","Category"],["budget","Budget"],["progress_pct","Progress %"],["status","Status"]]},
 donors:{title:"Donors and grants",cols:[["name","Donor or grant"],["kind","Type"],["amount","Amount"],["status","Status"]]},
 finance:{title:"Finance",cols:[["txn_no","Txn no"],["kind","Type"],["amount","Amount"],["method","Method"],["txn_date","Date"],["status","Status"]]},
 training:{title:"Training",cols:[["title","Programme"],["trainer","Trainer"],["starts_on","Starts"],["participants_target","Target"],["status","Status"]]},
 me:{title:"Monitoring and evaluation",cols:[["name","Indicator"],["module","Module"],["baseline","Baseline"],["target","Target"],["actual","Actual"],["unit","Unit"]]},
 governance:{title:"Governance",cols:[["title","Meeting"],["kind","Type"],["scheduled_for","Scheduled"],["venue","Venue"],["status","Status"]]},
 hr:{title:"Human resources",cols:[["name","Staff"],["role","Role"],["department","Department"],["status","Status"]]},
 documents:{title:"Documents",cols:[["title","Document"],["category","Category"],["uploaded_by","Uploaded by"],["uploaded_on","Date"]]},
 marketplace:{title:"Marketplace",cols:[["product","Produce"],["farmer","Farmer"],["quantity","Qty"],["price","Price"],["status","Status"]]},
 users:{title:"Users and roles",cols:[["email","Email"],["role","Role"],["active","Active"]]},
 settings:{title:"Settings",cols:[["key","Setting"],["value","Value"]]},
 audit:{title:"Audit log",cols:[["who","Who"],["action","Action"],["table","Table"],["at","When"]]}
};
const N=(p,i)=>`DEMO-${p}-${String(i).padStart(3,"0")}`;
const D=(n)=>{const d=new Date();d.setDate(d.getDate()-n);return d.toISOString().slice(0,10)};
function seed(){
 const o={};
 o.members=Array.from({length:50},(_,i)=>({member_no:N("M",i+1),full_name:"DEMO Member "+(i+1),sex:i%2?"Male":"Female",phone:"0700"+String(100000+i),category:i%5?"Ordinary":"Life",joined_on:D(i*9+3),status:"Active"}));
 o.farmers=Array.from({length:30},(_,i)=>({farmer_no:N("F",i+1),full_name:"DEMO Farmer "+(i+1),village:"Village "+(1+i%12),farm_size_acres:1+i%7,status:"Active"}));
 o.beneficiaries=Array.from({length:100},(_,i)=>({beneficiary_no:N("B",i+1),full_name:"DEMO Beneficiary "+(i+1),programme:"Regenerative agriculture",vulnerability:i%4?"Low income household":"Female headed household",status:"Active"}));
 o.agriculture=Array.from({length:24},(_,i)=>({farmer:"DEMO Farmer "+(1+i%30),activity:["Composting","Mulching","Crop rotation","Agroforestry"][i%4],crop:["Maize","Beans","Coffee","Banana"][i%4],recorded_on:D(i*5+2),status:"Verified"}));
 o.energy=Array.from({length:6},(_,i)=>({asset_no:N("R",i+1),kind:i%2?"Solar drying":"Solar irrigation",capacity_kw:2+i,cost:"4,500,000",status:"Working"}));
 o.projects=[...Array.from({length:5},(_,i)=>({code:N("P",i+1),name:"DEMO Agricultural Project "+(i+1),category:"Agriculture",budget:(40+i*5)+",000,000",progress_pct:20+i*10,status:i<3?"Active":"Planned"})),...Array.from({length:3},(_,i)=>({code:N("E",i+1),name:"DEMO Renewable Energy Project "+(i+1),category:"Energy",budget:(30+i*4)+",000,000",progress_pct:35+i*15,status:"Active"}))];
 o.donors=[...Array.from({length:3},(_,i)=>({name:"DEMO Donor "+(i+1),kind:"Donor",amount:"25,000,000",status:"Approved"})),{name:"DEMO Grant 1",kind:"Grant",amount:"25,000,000",status:"Approved"}];
 o.finance=Array.from({length:40},(_,i)=>({txn_no:N("TXN",i+1),kind:i%3?"Expenditure":"Income",amount:(500000+i*25000).toLocaleString(),method:"Bank",txn_date:D(i+1),status:"Posted"}));
 o.training=Array.from({length:5},(_,i)=>({title:"DEMO Training "+(i+1),trainer:"DEMO Trainer",starts_on:D(i*20+10),participants_target:25,status:"Completed"}));
 o.me=[{name:"DEMO households adopting compost",module:"Agriculture",baseline:10,target:200,actual:84,unit:"households"},{name:"DEMO solar systems installed",module:"Energy",baseline:0,target:30,actual:6,unit:"systems"}];
 o.governance=Array.from({length:3},(_,i)=>({title:"DEMO Board Meeting "+(i+1),kind:"Board",scheduled_for:D(-14*(i+1)),venue:"Kyenjojo office",status:"Scheduled"}));
 o.hr=[{name:"DEMO Executive Director",role:"CBO Executive Director",department:"Management",status:"Active"},{name:"DEMO Field Officer",role:"Field Officer",department:"Programmes",status:"Active"},{name:"DEMO Accountant",role:"Accountant",department:"Finance",status:"Active"}];
 o.documents=[{title:"DEMO Constitution",category:"Governance",uploaded_by:"DEMO Secretary",uploaded_on:D(120)},{title:"DEMO Grant Agreement",category:"Grants",uploaded_by:"DEMO Director",uploaded_on:D(80)}];
 o.marketplace=[{product:"DEMO Maize 100kg",farmer:"DEMO Farmer 3",quantity:12,price:"180,000",status:"Listed"},{product:"DEMO Beans 100kg",farmer:"DEMO Farmer 7",quantity:8,price:"260,000",status:"Listed"}];
 o.users=ROLES.map((r,i)=>({email:"demo"+(i+1)+"@rapure.example",role:r,active:"Yes"}));
 o.settings=[{key:"Organisation",value:"DEMO · RA-PURE Community Based Organisation"},{key:"District",value:"Kyenjojo"},{key:"Currency",value:"UGX"},{key:"Data mode",value:"DEMO DATA"}];
 o.audit=[{who:"demo1@rapure.example",action:"Signed in",table:"profiles",at:D(0)},{who:"demo6@rapure.example",action:"Posted transaction",table:"financial_transactions",at:D(1)}];
 return o;
}
let DB=JSON.parse(localStorage.getItem("rapure.demo.v1")||"null")||seed();
const save=()=>localStorage.setItem("rapure.demo.v1",JSON.stringify(DB));
let role=localStorage.getItem("rapure.role")||"Super Administrator";
const can=(k)=>{const p=PERMS[role]||[];return p.includes("*")||p.includes(k)};
const esc=(s)=>String(s??"").replace(/[&<>"]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;"}[c]));
const $=(id)=>document.getElementById(id);
let view="dashboard", q="";
function money(n){const v=Number(String(n).replace(/[^0-9.-]/g,""));return isNaN(v)?n:"UGX "+v.toLocaleString()}
function kpis(){
 const inc=DB.finance.filter(t=>t.kind==="Income").reduce((a,t)=>a+Number(String(t.amount).replace(/\D/g,"")),0);
 const exp=DB.finance.filter(t=>t.kind==="Expenditure").reduce((a,t)=>a+Number(String(t.amount).replace(/\D/g,"")),0);
 return [["Members",DB.members.length],["Farmers",DB.farmers.length],["Beneficiaries",DB.beneficiaries.length],["Active projects",DB.projects.filter(p=>p.status==="Active").length],["Funding recorded",money(inc)],["Expenditure",money(exp)],["Trainings",DB.training.length],["Energy installs",DB.energy.length]];
}
function dashboard(){
 const k=kpis().map(([a,b])=>`<div class="stat"><span>${esc(a)}</span><strong>${esc(b)}</strong></div>`).join("");
 const byCat={};DB.projects.forEach(p=>{byCat[p.category]=(byCat[p.category]||0)+1});
 const max=Math.max(...Object.values(byCat),1);
 const bars=Object.entries(byCat).map(([c,n])=>`<div class="barrow"><span>${esc(c)}</span><div class="track"><div class="fill" style="width:${Math.round(n/max*100)}%"></div></div><b>${n}</b></div>`).join("");
 const recent=DB.finance.slice(0,6).map(t=>`<tr><td>${esc(t.txn_no)}</td><td>${esc(t.kind)}</td><td class="num">${esc(t.amount)}</td><td>${esc(t.txn_date)}</td></tr>`).join("");
 return `<div class="kpis">${k}</div>
 <div class="two">
  <div class="card"><h2>Projects by category</h2>${bars||'<p class="muted">No projects yet.</p>'}</div>
  <div class="card"><h2>Recent transactions</h2><div class="tw"><table><thead><tr><th>Ref</th><th>Type</th><th class="num">Amount</th><th>Date</th></tr></thead><tbody>${recent}</tbody></table></div></div>
 </div>`;
}
function table(k){
 const m=MODULES[k];const rows=(DB[k]||[]).filter(r=>!q||Object.values(r).join(" ").toLowerCase().includes(q.toLowerCase()));
 const head=m.cols.map(c=>`<th>${esc(c[1])}</th>`).join("");
 const body=rows.slice(0,200).map(r=>`<tr>${m.cols.map(c=>`<td${/amount|budget|cost|price|acres|progress|target|actual|baseline|capacity/i.test(c[0])?' class="num"':''}>${esc(r[c[0]]??"")}</td>`).join("")}</tr>`).join("")||`<tr><td colspan="${m.cols.length}" class="muted">No records.</td></tr>`;
 return `<div class="card"><div class="head"><h2>${esc(m.title)}</h2>
  <div class="tools"><input id="q" placeholder="Search" value="${esc(q)}"><button class="ghost" data-act="add">Add record</button><button class="ghost" data-act="csv">Export CSV</button></div></div>
  <div class="tw"><table><thead><tr>${head}</tr></thead><tbody>${body}</tbody></table></div>
  <p class="muted small">${rows.length} record${rows.length===1?"":"s"} · demonstration data</p></div>`;
}
function reports(){
 const rows=[["Membership","Members",DB.members.length],["Farmers","Farmers",DB.farmers.length],["Beneficiaries","Beneficiaries",DB.beneficiaries.length],["Projects","Projects",DB.projects.length],["Finance","Transactions",DB.finance.length],["Training","Programmes",DB.training.length],["Governance","Meetings",DB.governance.length]];
 return `<div class="card"><h2>Reports</h2><p class="muted small">Generated from the current records. PDF and Excel export arrive with the server build.</p>
 <div class="tw"><table><thead><tr><th>Report</th><th>Source</th><th class="num">Records</th><th></th></tr></thead><tbody>
 ${rows.map(([a,b,c])=>`<tr><td>${a}</td><td>${b}</td><td class="num">${c}</td><td><button class="mini" data-act="csv" data-key="${a.toLowerCase()}">CSV</button></td></tr>`).join("")}
 </tbody></table></div></div>`;
}
function render(){
 const items=MENU.filter(([k])=>can(k));
 $("nav").innerHTML=items.map(([k,t])=>`<a href="#${k}" class="${view===k?"on":""}">${t}</a>`).join("");
 $("role").value=role;
 let html="";
 if(view==="dashboard")html=dashboard();
 else if(view==="reports")html=reports();
 else if(MODULES[view])html=table(view);
 else html=`<div class="card"><h2>${esc((MENU.find(m=>m[0]===view)||["","Module"])[1])}</h2><p class="muted">This module arrives in its build stage.</p></div>`;
 $("main").innerHTML=html;
 $("crumb").textContent=(MENU.find(m=>m[0]===view)||["","Dashboard"])[1];
}
function go(){view=(location.hash||"#dashboard").slice(1);q="";if(!can(view))view="dashboard";render()}
function csv(k){
 const key=k||view;const m=MODULES[key];if(!m)return;
 const rows=(DB[key]||[]);
 const head=m.cols.map(c=>c[1]).join(",");
 const body=rows.map(r=>m.cols.map(c=>`"${String(r[c[0]]??"").replace(/"/g,'""')}"`).join(",")).join("\n");
 const blob=new Blob([head+"\n"+body],{type:"text/csv"});
 const a=document.createElement("a");a.href=URL.createObjectURL(blob);a.download=`rapure-${key}-demo.csv`;a.click();
}
document.addEventListener("click",(e)=>{
 const b=e.target.closest("[data-act]");if(!b)return;
 if(b.dataset.act==="csv")csv(b.dataset.key);
 if(b.dataset.act==="add"){
   const m=MODULES[view];const rec={};
   m.cols.forEach(c=>{const v=prompt(c[1]+" (DEMO)","");if(v!==null)rec[c[0]]=v});
   if(Object.keys(rec).length){DB[view]=DB[view]||[];DB[view].unshift(rec);save();render()}
 }
});
document.addEventListener("input",(e)=>{if(e.target.id==="q"){q=e.target.value;const v=view;render();$("q").focus();$("q").value=q;view=v}});
$("role").addEventListener("change",(e)=>{role=e.target.value;localStorage.setItem("rapure.role",role);if(!can(view))view="dashboard";location.hash="#"+view;render()});
$("theme").addEventListener("click",()=>document.body.classList.toggle("dark"));
$("enter").addEventListener("click",()=>{$("login").hidden=true;$("app").hidden=false;go()});
addEventListener("hashchange",go);
