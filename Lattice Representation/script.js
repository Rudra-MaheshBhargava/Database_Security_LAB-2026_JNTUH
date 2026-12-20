const byId = id => document.getElementById(id);
const count = byId('count'), people = byId('people'), table = byId('permissions');
const svg = byId('svg'), plot = byId('plot'), zoom = byId('zoom');
const labels = ['No access', 'Read only', 'Write only', 'Read + Write'];
const colors = ['#52637d', '#00765c', '#a34f09', '#4f46e5'];
// Bit 1 grants read, bit 2 grants write.
const rights = new Map([['manager',3], ['reviewer',1], ['contributor',2]]);
const examples = [['Mahesh','Manager'], ['Asha','Reviewer'], ['Ravi','Contributor'], ['Neha','Guest']];
let nodes = [], selected = 1, width = 0;

// Keep input rows when the member count shrinks, so re-expanding restores edits.
const members = Array.from({length: 9}, (_, i) => {
  count.add(new Option(i+1, i+1));
  const id = 'U0' + (i+1);
  const row = document.createElement('div');
  row.className = 'row';
  row.innerHTML = `<span>${id}</span><input aria-label="${id} name" placeholder="Name" maxlength="30">
    <input aria-label="${id} position" placeholder="Position" maxlength="30">`;
  people.append(row);
  const [, name, role] = row.children;
  [name.value, role.value] = examples[i] || ['', ''];
  name.oninput = () => inspect(selected);
  role.oninput = permissions;
  return {id, row, name, role,
    get key() { return role.value.trim().toLowerCase() },
    get access() { return rights.get(this.key) || 0 }
  };
});

function permissions() {
  table.replaceChildren();
  const roles = new Map(members.slice(0, +count.value).map(m => [m.key, m.role.value.trim()]));
  for (const [key, role] of roles) {
    const row = table.insertRow();
    row.insertCell().textContent = role || 'Unassigned';
    for (const bit of [1, 2]) {
      const box = document.createElement('input');
      box.type = 'checkbox';
      box.disabled = !key;
      box.checked = Boolean(rights.get(key) & bit);
      box.setAttribute('aria-label', (role || 'Unassigned') + (bit === 1 ? ' read' : ' write'));
      box.onchange = () => {
        rights.set(key, (rights.get(key) || 0) ^ bit);
        refresh();
      };
      row.insertCell().append(box);
    }
  }
  refresh();
}

// The empty group has no access. Other groups share only common rights.
function shared(group) {
  return group.length ? group.reduce((mask, m) => mask & m.access, 3) : 0;
}

function refresh() {
  for (const node of nodes) {
    const access = shared(node.group);
    node.el.style.color = colors[access];
    node.label.textContent = labels[access];
  }
  inspect(selected);
}

function inspect(index) {
  nodes[selected]?.el.classList.remove('active');
  selected = index;
  const node = nodes[index];
  node.el.classList.add('active');
  const lines = node.group.map(m =>
    `${m.id} · ${m.name.value.trim() || 'Unnamed'} — ${m.role.value.trim() || 'Unassigned'} (${labels[m.access]})`);
  byId('details').textContent = 'Shared access · ' + node.label.textContent + '\n' +
    (lines.join('\n') || '∅ Empty set');
}

function add(parent, tag, attrs, text = '') {
  const el = document.createElementNS(svg.namespaceURI, tag);
  for (const [key, value] of Object.entries(attrs)) el.setAttribute(key, value);
  el.textContent = text;
  parent.append(el);
  return el;
}

// Each bit identifies a member. Removing one set bit moves down one level.
function layout(users) {
  const groups = users.reduce((sets, user) =>
    sets.concat(sets.map(set => [...set, user])), [[]]);
  const rows = Array.from({length: users.length + 1}, () => []);
  const items = groups.map((group, mask) => {
    const node = {group, mask};
    rows[group.length].push(node);
    return node;
  });
  const span = Math.max(480, ...rows.map((row,k) => row.length * Math.max(126, 36+30*k)));
  rows.forEach((row,k) => row.forEach((node,j) => {
    node.x = span * (j + 0.5) / row.length;
    node.y = 44 + (users.length-k)*110;
  }));
  return {items, span};
}

function draw() {
  const n = +count.value;
  members.forEach((m,i) => m.row.hidden = i >= n);
  const result = layout(members.slice(0,n));
  nodes = result.items;
  width = result.span;
  if (selected >= nodes.length) selected = 1;
  byId('stats').textContent = nodes.length + ' nodes · ' + (n+1) + ' levels';
  svg.replaceChildren();
  svg.setAttribute('viewBox', '0 0 ' + width + ' ' + (88+110*n));
  for (const {mask,x,y} of nodes) {
    for (let bit = 1; bit <= mask; bit *= 2) {
      if (!(mask & bit)) continue;
      const below = nodes[mask ^ bit];
      add(svg, 'line', {x1:x, y1:y+26, x2:below.x, y2:below.y-26});
    }
  }
  for (const node of nodes) {
    const {mask, group, x, y} = node;
    const w = Math.max(112, 24+30*group.length);
    const g = node.el = add(svg, 'g', {transform:`translate(${x} ${y})`, tabindex:0, role:'button'});
    add(g, 'rect', {x:-w/2, y:-26, width:w, height:52, rx:11});
    add(g, 'text', {y:-5}, group.map(m => m.id).join(' ') || '∅');
    node.label = add(g, 'text', {y:15});
    g.onclick = () => inspect(mask);
    g.onkeydown = event => {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        inspect(mask);
      }
    };
  }
  permissions();
  zoom.value = n <= 4 ? 100 : 70;
  scale();
  plot.scrollLeft = (svg.clientWidth - plot.clientWidth)/2;
  plot.scrollTop = 0;
}

function scale() {
  const center = (plot.scrollLeft + plot.clientWidth/2) / (svg.clientWidth || 1);
  svg.style.width = Math.max(plot.clientWidth, width*zoom.value/100) + 'px';
  plot.scrollLeft = center*svg.clientWidth - plot.clientWidth/2;
}

console.assert(layout(members.slice(0,3)).items.length === 8 &&
  shared([{access:3},{access:1}]) === 1 && shared([{access:1},{access:2}]) === 0);
count.value = '3';
count.onchange = draw;
zoom.oninput = window.onresize = scale;
draw();
