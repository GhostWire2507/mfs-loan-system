const API = '/api';

function el(tag, attrs, txt){ const e = document.createElement(tag); if(attrs) Object.assign(e, attrs); if(txt) e.textContent = txt; return e; }

function showLogin(){
  const view = document.getElementById('view'); view.innerHTML = '';
  const form = el('form', {});
  form.innerHTML = `\n    <div class="max-w-md bg-white p-6 rounded shadow">\n      <label class="block">Email<input name="email" class="mt-1 p-2 border"/></label>\n      <label class="block mt-2">Password<input type="password" name="password" class="mt-1 p-2 border"/></label>\n      <div class="mt-4"> <button class="px-4 py-2 bg-blue-600 text-white rounded">Login</button></div>\n    </div>`;
  form.onsubmit = async (e)=>{ e.preventDefault(); const fd = new FormData(form); const body = {email:fd.get('email'), password:fd.get('password')};
    const res = await fetch(API + '/login', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)});
    const j = await res.json(); if(j.status==='ok'){ localStorage.setItem('token', j.token); showDashboard(); } else alert(j.message || 'Login failed'); };
  view.appendChild(form);
}

async function showDashboard(){
  const view = document.getElementById('view'); view.innerHTML = '';
  const token = localStorage.getItem('token');
  if(!token) return showLogin();
  const res = await fetch(API + '/applications', {headers:{authorization:`Bearer ${token}`}});
  const j = await res.json();
  if(j.status!=='ok'){ showLogin(); return; }
  const list = el('div', {className:'space-y-4'});
  j.applications.forEach(a=>{ const card = el('div',{className:'p-4 bg-white rounded shadow'}); card.innerHTML = `<div class="flex justify-between"><div>${a.loan_amount} | ${a.decision}</div><div class="text-sm text-gray-500">score ${a.score}</div></div><div class="mt-2 text-sm text-gray-700">${a.explanation}</div>`; list.appendChild(card); });
  const newBtn = el('button', {className:'mt-4 px-3 py-2 bg-green-600 text-white rounded'}, 'New Application'); newBtn.onclick = showApplyForm;
  view.appendChild(list); view.appendChild(newBtn);
}

function showApplyForm(){
  const view = document.getElementById('view'); view.innerHTML = '';
  const form = el('form', {});
  form.innerHTML = `\n  <div class="max-w-md bg-white p-6 rounded shadow">\n    <label class="block">Loan amount<input name="loan_amount" class="mt-1 p-2 border"/></label>\n    <label class="block mt-2">Period months<input name="period_months" class="mt-1 p-2 border"/></label>\n    <label class="block mt-2">Income<input name="income" class="mt-1 p-2 border"/></label>\n    <label class="block mt-2">Expenses<input name="expenses" class="mt-1 p-2 border"/></label>\n    <label class="block mt-2">Debt<input name="debt" class="mt-1 p-2 border"/></label>\n    <label class="block mt-2">Credit score<input name="credit_score" class="mt-1 p-2 border"/></label>\n    <div class="mt-4"><button class="px-4 py-2 bg-blue-600 text-white rounded">Submit</button></div>\n  </div>`;
  form.onsubmit = async (e)=>{ e.preventDefault(); const fd = new FormData(form); const body = Object.fromEntries(fd.entries()); for(let k in body) body[k] = Number(body[k]) || body[k]; const token = localStorage.getItem('token');
    const res = await fetch(API + '/apply', {method:'POST', headers:{'Content-Type':'application/json','authorization':`Bearer ${token}`}, body:JSON.stringify(body)});
    const j = await res.json(); if(j.status==='ok'){ alert('Decision: '+j.decision); showDashboard(); } else alert(j.message || 'Apply failed'); };
  view.appendChild(form);
}

window.addEventListener('load', ()=>{ if(localStorage.getItem('token')) showDashboard(); else showLogin(); });
