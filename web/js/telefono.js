// Il telefono del giocatore: entra nella stanza col QR code, vede le sue cose e decide da qui.
// Il tavolo resta sullo schermo grande (TV, iPad o computer): le regole le applica lui.
import { creaRete, RADICE, unisci } from './rete.js';

const VERSIONE = '__VERSIONE__';
const q = new URLSearchParams(location.search);
const app = document.getElementById('app');
const COLORI = ['#66ccfa', '#db241f', '#f2b81f', '#852ea8'];
const ICONE = {
  S: 'argento', P: 'provviste', J: 'diario', R: 'rinnova', D: 'piumeno', W: 'recupera', IC: 'infcarta', MI: 'sposta', ND: 'nuovodado',
  'I:a': 'inf_a', 'I:y': 'inf_y', 'I:b': 'inf_b', 'I:k': 'inf_k', 'X:y': 'inf_y', 'X:b': 'inf_b', 'X:k': 'inf_k',
  'C:t': 'c_abitante', 'Cf:t': 'c_abitante', 'C:l': 'c_terra', 'C:w': 'c_acqua', 'C:s': 'c_cielo', 'C:s-1': 'c_cielo', 'C:s=0': 'c_cielo', 'C:i': 'c_ispirazione',
  'C3:l': 'pesca3', 'C3:w': 'pesca3', 'U:y': 'u_terra', 'Uf:y': 'u_terra', 'U:b': 'u_acqua', 'Uf:b': 'u_acqua', 'U:k': 'u_cielo', 'Uf:k': 'u_cielo',
  'U:g': 'u_base', 'Uf:g': 'u_base', 'Uf:p': 'u_speciale', 'U:p': 'u_speciale', FIN: 'u_speciale',
};

let rete = null;
let uid = '';
let codice = (q.get('s') || '').toUpperCase().slice(0, 4);
let nome = '';
try { nome = localStorage.getItem('viandanti_nome') || ''; } catch (e) { /* ok */ }
let v = null;
let dentro = false;
let errore = '';
let inviata = -1;
let scheda = 'gioca';
let grande = '';

function el(tag, attr, figli) {
  const e = document.createElement(tag);
  for (const [k, x] of Object.entries(attr || {})) {
    if (x === undefined || x === null || x === false) continue;
    if (k === 'testo') e.textContent = x;
    else if (k === 'tocca') e.addEventListener('click', x);
    else if (k === 'classe') e.className = x;
    else e.setAttribute(k, x === true ? '' : x);
  }
  for (const f of figli || []) if (f) e.appendChild(f);
  return e;
}
const icona = (n, c) => el('img', { classe: c || 'ic', src: `img/icone/${n}.png`, alt: '' });
const ris = (ic, n) => el('span', { classe: 'ris' }, [el('img', { src: `img/icone/${ic}.png`, alt: '' }), document.createTextNode(String(n))]);
const imgCarta = (id) => `img/carte/${id}.webp`;
function dado(val, col) {
  const d = el('span', { classe: 'dado', testo: String(val) });
  d.style.background = col;
  d.style.color = ['#f2b81f', '#66ccfa'].includes(col) ? '#2b1c0f' : '#fff';
  return d;
}

// ---------------------------------------------------------------- rete
async function entra() {
  errore = '';
  try {
    if (!rete) { const r = creaRete(); uid = await r.init(); rete = r; }
    const h = await rete.get(`${RADICE}/${codice}/host`);
    if (!h) { errore = 'La stanza ' + codice + ' non esiste. Controlla il codice sulla TV.'; disegna(); return; }
    try { localStorage.setItem('viandanti_nome', nome); } catch (e) { /* ok */ }
    await rete.set(`${RADICE}/${codice}/seats/${uid}`, { uid, name: nome.trim().slice(0, 16) || 'Viandante', volto: 0 });
    dentro = true;
    try { if ('wakeLock' in navigator) await navigator.wakeLock.request('screen'); } catch (e) { /* ok */ }
    rete.on(`${RADICE}/${codice}/game`, (x) => {
      const j = unisci(x);
      if (!j) return;
      try { v = JSON.parse(j); } catch (e) { return; }
      disegna();
    });
    disegna();
  } catch (e) {
    errore = 'Non riesco a collegarmi: ' + (e?.message || e);
    disegna();
  }
}
function manda(k, p) {
  rete.push(`${RADICE}/${codice}/acts`, { s: uid, k, v: JSON.stringify(p) });
}

// ---------------------------------------------------------------- disegno
function disegna() {
  app.innerHTML = '';
  if (!dentro) return disegnaIngresso();
  if (!v) {
    app.append(el('h1', {}, [document.createTextNode('Viandanti'), el('small', { testo: 'a Sud del Tigri' })]));
    app.append(el('div', { classe: 'foglio attesa', testo: `Sei nella stanza ${codice} come ${nome || 'Viandante'}. Aspetta che la partita cominci sulla TV.` }));
    return;
  }
  const io = v.g.findIndex((g) => g.uid === uid);
  if (io < 0) {
    app.append(el('div', { classe: 'foglio attesa', testo: 'La partita è cominciata senza di te: guarda la TV.' }));
    return;
  }
  const g = v.g[io];
  const col = COLORI[g.col % 4];
  const testa = el('div', { classe: 'testa' }, [el('div', { classe: 'col', style: `background:${col}` }), el('div', { classe: 'nome', testo: g.nome }), el('div', { classe: 'pv', testo: String(v.punti_ora?.[io] ?? 0) })]);
  app.append(testa);
  const risorse = el('div', { classe: 'risorse' }, [ris('argento', g.S), ris('provviste', g.P), el('span', { classe: 'ris', testo: `Influenza ${g.inf}` }),
    el('span', { classe: 'ris', testo: `Lavoratori: ${g.lav.g} verdi, ${g.lav.y} gialli, ${g.lav.b} blu` })]);
  app.append(el('div', { classe: 'foglio' }, [risorse, el('div', {}, g.dadi.filter((d) => d.dove === 's').map((d) => dado(d.v, col)))]));
  const schede = el('div', { classe: 'schede' });
  for (const [k, t] of [['gioca', 'Gioca'], ['pan', 'Panorama'], ['file', 'Carte'], ['altri', 'Altri']]) {
    schede.append(el('button', { classe: scheda === k ? 'su' : '', testo: t, tocca: () => { scheda = k; disegna(); } }));
  }
  app.append(schede);
  if (v.fine) {
    const f = el('div', { classe: 'foglio' }, [el('h2', { testo: 'Fine del viaggio' })]);
    for (const i of v.classifica || []) f.append(el('div', { classe: 'altro' }, [el('div', { classe: 'col', style: `background:${COLORI[v.g[i].col % 4]}` }), document.createTextNode(`${v.g[i].nome}: ${v.punti[i].tot} punti`)]));
    app.append(f);
  }
  if (scheda === 'gioca') disegnaGioca(io);
  else if (scheda === 'pan') disegnaPanorama(g);
  else if (scheda === 'file') disegnaFile();
  else disegnaAltri();
  if (grande) {
    app.append(el('div', { classe: 'grande', tocca: () => { grande = ''; disegna(); } }, [el('img', { src: imgCarta(grande) })]));
  }
}

function disegnaIngresso() {
  app.append(el('h1', {}, [document.createTextNode('Viandanti'), el('small', { testo: 'a Sud del Tigri' })]));
  const f = el('div', { classe: 'foglio' });
  f.append(el('h2', { testo: 'Entra nella carovana' }));
  f.append(el('div', { testo: 'Codice della stanza (lo vedi sulla TV)' }));
  const c = el('input', { value: codice, maxlength: '4', autocapitalize: 'characters' });
  c.addEventListener('input', () => { codice = c.value.toUpperCase(); });
  f.append(c);
  f.append(el('div', { testo: 'Il tuo nome' }));
  const n = el('input', { value: nome, maxlength: '16' });
  n.addEventListener('input', () => { nome = n.value; });
  f.append(n);
  f.append(el('button', { testo: 'Entra', tocca: () => { if (codice.length === 4) entra(); } }));
  if (errore) f.append(el('div', { classe: 'nota', testo: errore }));
  app.append(f);
}

function opzione(o, k, consigliata, attiva) {
  const figli = [];
  if (o.img) figli.push(el('img', { classe: 'ca', src: imgCarta(o.img) }));
  else if (o.tim) figli.push(el('img', { classe: 'ic', src: `img/tessere/${o.tim}.webp` }));
  else for (const t of (o.i || []).slice(0, 2)) if (ICONE[t]) figli.push(icona(ICONE[t]));
  figli.push(el('span', { testo: o.t }));
  return el('button', {
    classe: 'opz' + (consigliata ? ' consigliata' : ''),
    disabled: !attiva,
    tocca: () => { inviata = v.mani[uid].pend.nd; manda('scelta', { nd: v.mani[uid].pend.nd, n: k }); disegna(); },
  }, figli);
}

function disegnaGioca(io) {
  const f = el('div', { classe: 'foglio' });
  app.append(f);
  if (v.fine) { f.append(el('div', { testo: 'La partita è finita: guarda i punti sulla TV.' })); return; }
  const mia = v.mani[uid];
  const p = mia?.pend;
  if (v.att !== io || !p) {
    f.append(el('div', { classe: 'attesa', testo: `Tocca a ${v.g[v.att].nome}. Guarda la TV.` }));
    const ul = (v.log || []).slice(-4);
    for (const r of ul) f.append(el('div', { classe: 'nota', testo: r[2] }));
    return;
  }
  const attesa = inviata === p.nd;
  f.append(el('h2', { testo: p.titolo || (p.k === 'turno' ? 'Che cosa fai in questo turno?' : 'Scegli') }));
  if (attesa) f.append(el('div', { classe: 'nota', testo: 'Scelta inviata, un attimo...' }));
  if (p.carte) f.append(el('div', { classe: 'fila' }, p.carte.map((id) => el('img', { src: imgCarta(id), tocca: () => { grande = id; disegna(); } }))));
  else if (p.carta) f.append(el('div', { classe: 'fila' }, [el('img', { src: imgCarta(p.carta) })]));
  const cons = mia.consiglio ?? -1;
  if (p.k === 'turno') {
    const gruppi = [['dado', 'Piazza un dado'], ['lav', 'Manda un lavoratore'], ['riposo', 'Riposa']];
    for (const [m, t] of gruppi) {
      const lista = p.opz.map((o, k) => [o, k]).filter(([o]) => o.m === m);
      if (!lista.length) continue;
      f.append(el('div', { classe: 'gruppo', testo: t }));
      for (const [o, k] of lista) f.append(opzione(o, k, k === cons, !attesa));
    }
  } else {
    p.opz.forEach((o, k) => f.append(opzione(o, k, k === cons, !attesa)));
  }
  f.append(el('button', { testo: 'Consiglio', style: 'background:#21909f;margin-top:12px', tocca: () => manda('consiglio', {}) }));
}

function disegnaPanorama(g) {
  const f = el('div', { classe: 'foglio' });
  f.append(el('h2', { testo: 'Il tuo panorama' }));
  f.append(el('img', { classe: 'plancia', src: `img/plance/plancia_${g.plancia}.webp` }));
  const sez = (t, lista) => {
    if (!lista.length) return;
    f.append(el('div', { classe: 'gruppo', testo: t }));
    f.append(el('div', { classe: 'pan' }, lista.map((id) => el('img', { src: imgCarta(id), tocca: () => { grande = id; disegna(); } }))));
  };
  sez('Cielo', g.cielo.map((e) => e.k));
  sez('Ispirazioni', g.isp.map((e) => e.k));
  sez('Terra', g.terra.map((e) => e.k));
  sez('Acqua', g.acqua.map((e) => e.k));
  const ab = [...g.terra, ...g.acqua].filter((e) => e.ab).map((e) => e.ab).concat(['C', 'P'].map((k) => g.base[k]).filter(Boolean));
  sez('Abitanti', ab);
  if (g.car.length) {
    f.append(el('div', { classe: 'gruppo', testo: 'Migliorie della carovana' }));
    f.append(el('div', { classe: 'pan' }, g.car.map((t) => el('img', { src: `img/tessere/${t.t}${t.f ? '_retro' : ''}.webp` }))));
  }
  app.append(f);
}

function disegnaFile() {
  const f = el('div', { classe: 'foglio' });
  const nomi = { abitante: 'Abitanti', terra: 'Terra', acqua: 'Acqua', cielo: 'Cielo', ispirazione: 'Ispirazione' };
  for (const t of ['abitante', 'cielo', 'terra', 'acqua', 'ispirazione']) {
    f.append(el('div', { classe: 'gruppo', testo: nomi[t] }));
    f.append(el('div', { classe: 'fila' }, v.fila[t].map((s) => (s.k ? el('img', { src: imgCarta(s.k), tocca: () => { grande = s.k; disegna(); } }) : el('span')))));
  }
  app.append(f);
}

function disegnaAltri() {
  const f = el('div', { classe: 'foglio' });
  f.append(el('h2', { testo: 'Gli altri viandanti' }));
  v.g.forEach((g, i) => {
    f.append(el('div', { classe: 'altro' }, [el('div', { classe: 'col', style: `background:${COLORI[g.col % 4]}` }),
      el('span', { testo: `${g.nome}: ${v.punti_ora?.[i] ?? 0} punti, ${g.S} Argento, ${g.P} Provviste, Terra ${g.terra.length}, Acqua ${g.acqua.length}, Cielo ${g.cielo.length}` })]));
  });
  app.append(f);
}

disegna();
if (codice.length === 4 && nome) entra();
