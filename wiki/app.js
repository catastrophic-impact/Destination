(function(){
var W=window.WIKI,S=W.site,M=W.mods,$=function(i){return document.getElementById(i)};
function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;")}
function genv(path){var pc=false;if(path.indexOf("pct:")==0){pc=true;path=path.slice(4)}var o=W;path.split(".").forEach(function(k){o=o&&o[k]});if(o===undefined||o===null)return "?";if(typeof o=="number"){if(pc)o=o*100;o=parseFloat(o.toPrecision(6))}return o}
function inl(s){return esc(s).replace(/\{\{([a-z_.:]+)\}\}/g,function(m,p){return esc(genv(p))}).replace(/\*\*(.+?)\*\*/g,"<b>$1</b>").replace(/`(.+?)`/g,"<code>$1</code>")}
function bg(m){return "linear-gradient(135deg,hsl("+m.hue+",45%,38%),hsl("+(m.hue+40)+",50%,22%))"}
// tags come from the feature manifest (mods/luanti_fixes/features.json): Free / Locked, anything not in it is always on
var FEAT={};((W.features||{}).features||[]).forEach(function(f){FEAT[f.id]=f});
// Mod tile icons: our own item textures where a mod has a fitting one, otherwise simple original line icons (24x24, drawn for this project).
var TEX={dungeoneer:"dungeoneer_key_3",medieval_weapons:"medieval_great_sword_iron",tameful:"tameful_lead",mobcrate:"crate_full"};
var SVG={
 bees:'<path d="M12 3l7 4v8l-7 4-7-4V7z"/><path d="M5.5 10h13M5.5 14h13"/>',
 conflictresolution:'<path d="M5 4l7 7v9"/><path d="M19 4l-7 7"/><path d="M8.5 16.5L12 20l3.5-3.5"/>',
 effects:'<path d="M12 3l2 7 7 2-7 2-2 7-2-7-7-2 7-2z"/>',
 hq:'<path d="M4 11l8-7 8 7v9H4z"/><path d="M10 20v-6h4v6"/>',
 identifiable:'<circle cx="10.5" cy="10.5" r="6"/><path d="M15 15l6 6"/>',
 immersive_survival:'<path d="M12 3c3 4 6 6 6 10a6 6 0 0 1-12 0c0-4 3-6 6-10z"/><path d="M12 14v5"/>',
 legendary:'<path d="M13 2L5 14h6l-1 8 8-12h-6z"/>',
 luanti_fixes:'<path d="M14.5 5a4.5 4.5 0 0 0-3.4 6.2L4 18.3 5.7 20l7.1-7.1A4.5 4.5 0 0 0 19 9l-3 2-2-2 2-3z"/>',
 multiversatile:'<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 12.5l9 5 9-5"/><path d="M3 17l9 5 9-5"/>',
 nosleep:'<path d="M19 14.5A7.5 7.5 0 1 1 9.5 5a6 6 0 0 0 9.5 9.5z"/><path d="M4 4l16 16"/>',
 redalert:'<rect x="6" y="6" width="12" height="15" rx="2"/><path d="M10 3h4v3h-4z"/><path d="M12.5 10l-2 3.5h3l-2 3.5"/>',
 peaceandquiet:'<path d="M4 9v6h4l5 4V5L8 9z"/><path d="M16.5 9.5a3.5 3.5 0 0 1 0 5"/>',
 populations:'<circle cx="9" cy="8" r="3"/><path d="M3 20c0-4 3-6 6-6s6 2 6 6"/><circle cx="17" cy="9" r="2.5"/><path d="M16 14c3 0 5 2 5 6"/>',
 skindependence:'<path d="M8.5 4L3 8l3 3 2-1.2V20h8V9.8l2 1.2 3-3-5.5-4a3.5 3.5 0 0 1-7 0z"/>',
 spawnmanager:'<path d="M4 7h16M4 12h16M4 17h16"/><circle cx="9" cy="7" r="2" fill="#fff"/><circle cx="15" cy="12" r="2" fill="#fff"/><circle cx="8" cy="17" r="2" fill="#fff"/>',
 uikit:'<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 9h18M9 9v11"/>',
 wavematrix:'<path d="M4 10v4M8 6v12M12 9v6M16 4v16M20 9v6"/>'
};
function logoTag(m){
 if(TEX[m.id])return '<img class="pix" src="img/items/'+TEX[m.id]+'.png" alt="">';
 if(SVG[m.id])return '<svg viewBox="0 0 24 24" aria-hidden="true">'+SVG[m.id]+'</svg>';
 return esc(m.icon||"?")}
M.forEach(function(m){var f=FEAT[m.id];m.tags=[f?(f.type=="locked"?"Locked":"Free"):"Always on"];m.feature=f||null});
function find(id){return M.filter(function(m){return m.id==id})[0]}
function slug(s){return s.toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"")}
document.title=S.project+" Wiki";
W.pages.sort(function(a,b){var o=["start","launcher","reference","credits"];return o.indexOf(a.id)-o.indexOf(b.id)});
$("brand").textContent=S.project;
$("foot1").textContent=S.project+" "+S.version+" · "+S.base+" · "+S.engine;
$("foot2").textContent="Built from the game and the mod data files.";
var app=$("app");

function shot(img,cap,cls){
  // Shows the picture when the file exists; otherwise the placeholder stays (the build check lists missing ones).
  var id="sh"+Math.random().toString(36).slice(2,8);
  var im=new Image();im.onload=function(){var e=$(id);if(e){if(cls=="natural")e.style.aspectRatio=im.naturalWidth+"/"+im.naturalHeight;e.style.backgroundImage="url('"+img+"')";e.classList.remove("pending");e.dataset.src=img;e.textContent="";}};
  im.src=img;
  return '<div class="shot pending '+(cls||"")+'" id="'+id+'" data-cap="'+esc(cap||"")+'">'+(cap?'':'')+'SCREENSHOT PENDING</div>';
}
function block(b){
  if(b.p)return "<p>"+inl(b.p)+"</p>";
  if(b.h)return "<h3>"+esc(b.h)+"</h3>";
  if(b.ul)return "<ul>"+b.ul.map(function(x){return "<li>"+inl(x)+"</li>"}).join("")+"</ul>";
  if(b.note)return '<div class="note">'+inl(b.note)+"</div>";
  if(b.table)return '<div class="tbl"><table><tr>'+b.table.head.map(function(h){return "<th>"+esc(h)+"</th>"}).join("")+"</tr>"+b.table.rows.map(function(r){return "<tr>"+r.map(function(c){return "<td>"+inl(c)+"</td>"}).join("")+"</tr>"}).join("")+"</table></div>";
  if(b.cmds)return '<div class="tbl"><table><tr><th>Command</th><th>What it does</th></tr>'+b.cmds.map(function(r){return "<tr><td><code>"+esc(r[0])+"</code></td><td>"+inl(r[1])+"</td></tr>"}).join("")+"</table></div>";
  if(b.settings)return '<div class="tbl"><table><tr><th>Setting</th><th>Default</th><th>What it does</th></tr>'+b.settings.map(function(r){return "<tr><td><code>"+esc(r[0])+"</code></td><td>"+esc(r[1])+"</td><td>"+inl(r[2])+"</td></tr>"}).join("")+"</table></div>";
  if(b.cards)return '<div class="tgrid">'+b.cards.map(function(c){return '<div class="tcard">'+shot(c.img,c.title)+"<h3>"+esc(c.title)+"</h3><p>"+inl(c.text)+"</p></div>"}).join("")+"</div>";
  if(b.gencmd){var c=((W.gen||{}).commands||{})[b.gencmd];
    if(!c)return '<div class="note">Command /'+esc(b.gencmd)+' is not in the game dump.</div>';
    return '<div class="cmdcard"><div><code>/'+esc(b.gencmd)+" "+esc(c.params||"")+"</code></div><p>"+esc(c.desc||"")+"</p>"+(c.privs&&c.privs.length?'<p class="priv">Needs: '+c.privs.map(esc).join(", ")+"</p>":"")+"</div>"}
  if(b.items)return '<div class="igrid">'+b.items.map(function(id){var it=((W.gen||{}).items||{})[id];if(!it)return "";
    var tex=it.texture?"img/items/"+esc(it.texture):"";
    return '<div class="item"><div class="iicon">'+(tex?'<img src="'+tex+'" alt="" onerror="this.remove()">':"")+'</div><div><b>'+esc(it.desc||id)+'</b><small>'+esc(id)+"</small>"+(it.tool&&it.tool.damage?"<small>Damage "+esc(JSON.stringify(it.tool.damage).replace(/[{}"]/g,""))+"</small>":"")+"</div></div>"}).join("")+"</div>";
  if(b.hqmods){var H=((W.gen||{}).hq||{}).shortcuts||[];return '<div class="tbl"><table><tr><th>Button</th><th>Opens</th></tr>'+H.map(function(h){return "<tr><td>"+esc(h.name)+"</td><td>"+(h.command?"<code>/"+esc(h.command)+"</code>":"its own screen")+"</td></tr>"}).join("")+"</table></div>"}
  if(b.markdown)return md(W[b.markdown]||"");
  if(b.refcommands)return ref("rc",["Command","What it does","Needs","Mod"],refCommands());
  if(b.refsettings)return ref("rs",["Setting","Default","Mod"],refSettings());
  if(b.refitems)return ref("ri",["Item","Id","Mod"],refItems());
  if(b.gentable){var gt=b.gentable,rows=genv(gt.path);if(!Array.isArray(rows))return "";
    return '<div class="tbl"><table><tr>'+gt.cols.map(function(c){return "<th>"+esc(c[1])+"</th>"}).join("")+"</tr>"+rows.map(function(r){return "<tr>"+gt.cols.map(function(c){var v=r[c[0]];return "<td>"+esc(v===undefined?"":v)+"</td>"}).join("")+"</tr>"}).join("")+"</table></div>"}
  if(b.mwcards)return mwcards();
  if(b.foods)return foods();
  if(b.petstats)return petstats();
  if(b.gensettings){var T=((W.gen||{})[b.gensettings]||{}).settings;if(!T)return "";
    return '<div class="tbl"><table><tr><th>Setting</th><th>Default</th><th>What it does</th></tr>'+Object.keys(T).sort().filter(function(k){return T[k]===null||typeof T[k]!="object"?T[k]!==null:false}).map(function(k){var v=T[k];if(b.fmt&&b.fmt[k]=="pct")v=Math.round(v*100)+"%";return "<tr><td><code>"+esc(k)+"</code></td><td>"+(v===true?"on":v===false?"off":v===""?"empty":esc(v))+"</td><td>"+inl((b.desc||{})[k]||"")+"</td></tr>"}).join("")+"</table></div>"}
  if(b.gods)return gods();
  if(b.godtypes)return godtypes();
  if(b.shots)return '<div class="gal">'+b.shots.map(function(s){return "<figure>"+shot(s.img,s.cap,"natural")+"<figcaption>"+esc(s.cap||"")+"</figcaption></figure>"}).join("")+"</div>";
  return "";
}
function modName(id){var m=find(id);return m?m.name:id}
function refCommands(){var C=((W.gen||{}).commands)||{};return Object.keys(C).sort().map(function(k){var c=C[k];return ["<code>/"+esc(k)+(c.params?" "+esc(c.params):"")+"</code>",esc(c.desc||""),c.privs&&c.privs.length?esc(c.privs.join(", ")):"",'<a href="#/mod/'+c.mod+'/commands">'+esc(modName(c.mod))+"</a>",k+" "+(c.desc||"")+" "+c.mod]})}
function refSettings(){var G=W.gen||{},out=[];Object.keys(G).sort().forEach(function(m){var T=G[m]&&G[m].settings;if(!T||!find(m))return;Object.keys(T).sort().forEach(function(k){var v=T[k];if(v!==null&&typeof v=="object")return;out.push(["<code>"+esc(k)+"</code>",v===true?"on":v===false?"off":v===""?"empty":esc(v),'<a href="#/mod/'+m+'/settings">'+esc(modName(m))+"</a>",k+" "+m])})});return out}
function refItems(){var I=((W.gen||{}).items)||{};return Object.keys(I).sort().filter(function(k){return I[k].desc}).map(function(k){var it=I[k];return ['<span class="ricon">'+(it.texture?'<img src="img/items/'+esc(it.texture)+'" alt="" onerror="this.remove()">':"")+"</span>"+esc((it.desc||k).split("\n")[0]),"<code>"+esc(k)+"</code>",'<a href="#/mod/'+it.mod+'">'+esc(modName(it.mod))+"</a>",k+" "+it.desc]})}
function ref(id,head,rows){return '<div class="reftool"><input class="reffilter" data-t="'+id+'" placeholder="Filter..." autocomplete="off"></div><div class="tbl"><table id="'+id+'"><tr>'+head.map(function(h){return "<th>"+h+"</th>"}).join("")+"</tr>"+rows.map(function(r){return '<tr data-s="'+esc(r[r.length-1].toLowerCase())+'">'+r.slice(0,-1).map(function(c){return "<td>"+c+"</td>"}).join("")+"</tr>"}).join("")+"</table></div>"}
document.addEventListener("input",function(e){var f=e.target;if(!f.classList||!f.classList.contains("reffilter"))return;var t=f.value.trim().toLowerCase();document.querySelectorAll("#"+f.dataset.t+" tr[data-s]").forEach(function(r){r.hidden=t&&r.dataset.s.indexOf(t)<0})});
function md(src){var out=[],lines=src.split("\n"),mode="",buf="";
  function il(t){return esc(t).replace(/\*\*(.+?)\*\*/g,"<b>$1</b>").replace(/`(.+?)`/g,"<code>$1</code>").replace(/\[(.+?)\]\((.+?)\)/g,'$1 <small class="url">($2)</small>')}
  function flush(){if(mode=="p")out.push("<p>"+il(buf)+"</p>");else if(mode=="li")out.push("<li>"+il(buf)+"</li>");buf="";if(mode=="p")mode=""}
  function closeUl(){flush();if(mode=="li"){out.push("</ul>");mode=""}}
  lines.forEach(function(l){
    if(/^# /.test(l)){closeUl();return}
    if(/^##+ /.test(l)){closeUl();out.push("<h3>"+il(l.replace(/^#+ /,""))+"</h3>");return}
    if(/^\s*- /.test(l)){if(mode=="p")flush();if(mode=="li")flush();else{out.push("<ul>");}mode="li";buf=l.replace(/^\s*- /,"");return}
    if(!l.trim()){closeUl();return}
    if(mode=="li"||mode=="p"){buf+=" "+l.trim();return}
    mode="p";buf=l.trim()});
  closeUl();return out.join("")}
function prop(p,names){
  var n=function(x){return (names&&names[x])||x.split("_").map(function(w){return w.charAt(0).toUpperCase()+w.slice(1)}).join(" ")};
  if(p[0]=="ench")return n(p[1]);
  if(p[1]=="lightning")return "On hit: Lightning";
  return (p[0]=="hit"?"On hit: ":p[0]=="hurt"?"When hit: ":"Worn: ")+n(p[1]);
}
var CLASSES=[["armor","Armor"],["shield","Shield"],["melee","Melee"],["ranged","Ranged"],["tool","Tools"]];
function mwcards(){
  var I=(W.gen||{}).items||{},TYPES=["saber","rapier","dagger","spear","pike","battle_axe","mace","halberd","great_sword"],SETS=["stone","copper","gold","iron","diamond","netherite"];
  var label=function(t){return t.split("_").map(function(w){return w.charAt(0).toUpperCase()+w.slice(1)}).join(" ")};
  return '<div class="wgrid">'+TYPES.map(function(t){
    var base=I["medieval_weapons:mw_"+t+"_stone"];if(!base)return "";
    var blurb=(base.desc||"").split("\n")[1]||"";
    var cells=SETS.map(function(st){var it=I["medieval_weapons:mw_"+t+"_"+st];if(!it)return "";
      return '<div class="wset"><img src="img/items/'+esc(it.texture)+'" alt="" onerror="this.remove()"><b>'+(it.tool&&it.tool.damage?it.tool.damage.fleshy:"")+"</b><small>"+st+"</small></div>"}).join("");
    return '<div class="wcard"><h3>'+label(t)+"</h3><p>"+esc(blurb)+'</p><div class="wrow">'+cells+'</div><div class="wmeta"><span>Attack interval <b>'+base.tool.interval.toFixed(2)+" s</b></span><span>Reach <b>"+(base.range||4)+"</b></span></div></div>"}).join("")+"</div>";
}
function animals(){var A=((W.gen||{}).tameful||{}).animals||{};return Object.keys(A).map(function(k){return [k,A[k]]}).sort(function(a,b){return a[1].name<b[1].name?-1:1})}
function foods(){return '<div class="tbl"><table><tr><th>Animal</th><th>Foods</th></tr>'+animals().map(function(a){return "<tr><td>"+esc(a[1].name)+"</td><td>"+a[1].foods.map(esc).join(", ")+"</td></tr>"}).join("")+"</table></div>"}
function petstats(){return '<div class="tbl"><table><tr><th>Animal</th><th>Health</th><th>Attack</th><th>Armor</th><th>Crit</th><th>Speed</th><th>Jump</th></tr>'+animals().map(function(a){var s=a[1].stats;return "<tr><td>"+esc(a[1].name)+"</td><td>"+s.hp+"</td><td>"+s.attack+" ("+esc(s.weapon)+" sword)</td><td>"+esc(s.armor)+" ("+s.armor_points+")</td><td>"+s.crit+"%</td><td>"+s.speed+"</td><td>"+(s.jump=="fly"?"flies":s.jump)+"</td></tr>"}).join("")+"</table></div>"}
function gods(){
  var L=(W.gen||{}).legendary;if(!L)return '<div class="note">Run the build with --dump to add the gods.</div>';
  var h='<div class="chips" id="godchips"><button class="chip on" data-gc="all">All</button>'+CLASSES.map(function(c){return '<button class="chip" data-gc="'+c[0]+'">'+c[1]+"</button>"}).join("")+'</div><div class="godgrid" id="godgrid">';
  L.order.forEach(function(id){var t=L.themes[id];
    h+='<div class="god" data-god="'+id+'"><h3>'+esc(t.name)+'</h3><p class="dom">'+esc(t.desc)+"</p>"+CLASSES.map(function(c){var l=t[c[0]];
      return l?'<div class="grow" data-gc="'+c[0]+'"><span>'+c[1]+"</span><div>"+l.map(function(p){return '<em class="pill k-'+(p[0])+'">'+esc(prop(p,L.effect_names))+"</em>"}).join("")+"</div></div>":""}).join("")+"</div>"});
  return h+"</div>";
}
function godtypes(){
  var G=W.gen||{},T=G.dungeon_types,L=G.legendary;if(!T||!L)return "";
  var ids=Object.keys(T).sort();
  return '<div class="tbl"><table><tr><th>Dungeon</th><th>Favoured gods</th></tr>'+ids.map(function(id){return "<tr><td>"+esc(T[id].name)+"</td><td>"+(T[id].gods||[]).map(function(g){return esc(L.themes[g]?L.themes[g].name:g)}).join(", ")+"</td></tr>"}).join("")+"</table></div>";
}
document.addEventListener("click",function(e){var b=e.target.closest&&e.target.closest("[data-gc]");if(!b||!b.classList.contains("chip"))return;
  var c=b.dataset.gc;document.querySelectorAll("#godchips .chip").forEach(function(x){x.classList.toggle("on",x==b)});
  document.querySelectorAll("#godgrid .god").forEach(function(g){var any=false;g.querySelectorAll(".grow").forEach(function(r){var show=c=="all"||r.dataset.gc==c;r.hidden=!show;if(show)any=true});g.hidden=!any});
});
function modPage(m){
  var p=m.page,logo=logoTag(m);
  var h='<div class="mhead"><div class="wrap"><div class="crumbs"><a href="#/">Home</a> / <a href="#/mods">Mods</a> / '+esc(m.name)+'</div>'+
   '<div class="mtitle"><div class="mlogo" style="background:'+bg(m)+'">'+logo+'</div><div><h1>'+esc(m.name)+'</h1><p>'+esc(m.summary)+"</p></div></div>";
  h+='<div class="meta">'+m.tags.map(function(t){return '<span class="tag">'+esc(t)+"</span>"}).join("")+(p&&p.requires?'<span><b>Requires</b> '+esc(p.requires)+"</span>":"")+(p&&p.install?'<span><b>Install on</b> '+esc(p.install)+"</span>":"")+(m.feature?'<span><b>Feature</b> '+(m.feature.type=="locked"?"Locked: chosen when the world is created":"Free: switch it on or off in the launcher's world settings")+"</span>":"")+(p&&p.modid?'<span><b>Mod ID</b> '+esc(p.modid)+"</span>":"")+"</div></div></div>";
  var list='<nav class="side modlist"><h4>Mods</h4>'+M.map(function(x){return '<a href="#/mod/'+x.id+'" class="'+(x.id==m.id?"on":"")+'">'+esc(x.name)+"</a>"}).join("")+"</nav>";
  if(!p){return h+'<div class="wrap layout">'+list+'<article class="stub"><h2>Page coming soon</h2><p>This mod\'s page is being written. '+esc(m.summary)+"</p></article><div></div></div>"}
  var toc='<nav class="side" id="toc"><h4>On this page</h4>'+p.sections.map(function(s){return '<a href="#/mod/'+m.id+'/'+s.id+'" data-s="'+s.id+'">'+esc(s.title)+"</a>"}).join("")+"</nav>";
  var art="<article>"+(p.intro?'<p class="lead2">'+inl(p.intro)+"</p>":"")+p.sections.map(function(s){return '<section id="'+s.id+'"><h2>'+esc(s.title)+"</h2>"+s.blocks.map(block).join("")+"</section>"}).join("")+"</article>";
  return h+'<div class="wrap layout">'+list+art+toc+"</div>";
}
function homeStats(){var G=W.gen||{},tiers=Object.keys(G.items||{}).filter(function(k){return /^dungeoneer:key_\d+$/.test(k)}).length;
  var st=[[M.length,"mods"]];if(tiers)st.push([tiers,"dungeon tiers"]);if(G.dungeon_types)st.push([Object.keys(G.dungeon_types).length,"dungeon types"]);if(G.legendary)st.push([G.legendary.order.length,"legendary gods"]);return st}
function news(){var c=(W.changes||[]).slice(-6).reverse();return c.map(function(x){var m=x.match(/^(\d{4}-\d\d-\d\d):\s*(.*)$/);return m?"<li><b>"+esc(m[1])+"</b> "+esc(m[2].length>150?m[2].slice(0,147)+"...":m[2])+"</li>":"<li>"+esc(x)+"</li>"}).join("")}
function staticPage(p){
  var list='<nav class="side modlist"><h4>Pages</h4>'+W.pages.map(function(x){return '<a href="#/page/'+x.id+'" class="'+(x.id==p.id?"on":"")+'">'+esc(x.title)+"</a>"}).join("")+"</nav>";
  var toc='<nav class="side" id="toc"><h4>On this page</h4>'+p.sections.map(function(s){return '<a href="#/page/'+p.id+"/"+s.id+'" data-s="'+s.id+'">'+esc(s.title)+"</a>"}).join("")+"</nav>";
  var art="<article>"+(p.intro?'<p class="lead2">'+inl(p.intro)+"</p>":"")+p.sections.map(function(s){return '<section id="'+s.id+'"><h2>'+esc(s.title)+"</h2>"+s.blocks.map(block).join("")+"</section>"}).join("")+"</article>";
  return '<div class="mhead"><div class="wrap"><div class="crumbs"><a href="#/">Home</a> / '+esc(p.title)+'</div><div class="mtitle"><div><h1>'+esc(p.title)+"</h1></div></div></div></div>"+'<div class="wrap layout">'+list+art+toc+"</div>";
}
function home(){
  var groups=["All"].concat(Array.from(new Set(M.map(function(m){return m.group}))));
  var h='<div class="hero"><div class="wrap"><h1>'+esc(S.project)+'</h1><p class="lead">'+esc(S.tagline)+'</p><a class="btn primary" href="#/start">Getting started</a><a class="btn ghost" href="#/mods">Browse mods</a></div></div><div class="wrap">'+
  '<div class="stats">'+homeStats().map(function(s){return '<div class="stat"><b>'+s[0]+"</b><span>"+s[1]+"</span></div>"}).join("")+"</div>"+
  '<section class="s"><h2>Featured</h2><p class="sub">The biggest additions.</p><div class="featured">'+M.filter(function(m){return m.featured}).map(function(m){return '<a class="fcard" href="#/mod/'+m.id+'">'+shot(m.page&&m.page.hero?m.page.hero.img:"img/shots/"+m.id+"/hero.jpg",m.name)+'<div class="body"><h3>'+esc(m.name)+"</h3><p>"+esc(m.summary)+"</p></div></a>"}).join("")+"</div></section>"+
  '<section class="s" id="mods"><h2>All mods</h2><p class="sub">One page each, with settings, commands, items and screenshots.</p><div class="chips" id="chips"></div><div class="grid" id="grid"></div></section>'+
  '<section class="s" id="start"><h2>Getting started</h2><p class="sub">From download to your first world.</p><div class="two"><div class="box"><h3>Quick start</h3><ol><li><b>Open the launcher</b> and install the game on the Games tab.</li><li><b>Create a world</b> on the Play tab and choose its features (Free ones can change later, Locked ones are fixed at creation).</li><li><b>Press Play.</b></li></ol><p><a href="#/page/start">The full guide</a></p></div><div class="box"><h3>What is new</h3><ul>'+news()+'</ul></div></div></section></section></div>';
  return {html:h,after:function(){
    var cur="All";
    function draw(){
      $("chips").innerHTML=groups.map(function(g){return '<button class="chip'+(g==cur?" on":"")+'" data-g="'+g+'">'+g+"</button>"}).join("");
      $("grid").innerHTML=M.filter(function(m){return cur=="All"||m.group==cur}).map(function(m){
        return '<a class="card" href="#/mod/'+m.id+'"><div class="ico" style="background:'+bg(m)+'">'+logoTag(m)+'</div><div><h3>'+esc(m.name)+"</h3><p>"+esc(m.summary)+"</p>"+m.tags.map(function(t){return '<span class="tag">'+esc(t)+"</span>"}).join("")+"</div></a>"}).join("");
    }
    $("chips").addEventListener("click",function(e){if(e.target.dataset.g){cur=e.target.dataset.g;draw()}});
    draw();
  }};
}
function route(){
  var parts=(location.hash||"#/").replace(/^#\/?/,"").split("/"),jump=null;
  window.scrollTo(0,0);
  if(parts[0]=="mod"&&find(parts[1])){
    app.innerHTML=modPage(find(parts[1]));jump=parts[2];
    var m=find(parts[1]);document.title=m.name+" · "+S.project+" Wiki";
    if(jump)setTimeout(function(){var e=$(jump);if(e)e.scrollIntoView()},50);
    var secs=Array.from(document.querySelectorAll("article section"));
    window.onscroll=function(){var cur=null;secs.forEach(function(s){if(s.getBoundingClientRect().top<140)cur=s.id});document.querySelectorAll("#toc a").forEach(function(a){a.classList.toggle("on",a.dataset.s==cur)})};
  }else if(parts[0]=="page"&&W.pages.filter(function(x){return x.id==parts[1]})[0]){
    var pg=W.pages.filter(function(x){return x.id==parts[1]})[0];app.innerHTML=staticPage(pg);document.title=pg.title+" · "+S.project+" Wiki";jump=parts[2];
    if(jump)setTimeout(function(){var e=$(jump);if(e)e.scrollIntoView()},50);
    var secs2=Array.from(document.querySelectorAll("article section"));
    window.onscroll=function(){var cur=null;secs2.forEach(function(s){if(s.getBoundingClientRect().top<140)cur=s.id});document.querySelectorAll("#toc a").forEach(function(a){a.classList.toggle("on",a.dataset.s==cur)})};
  }else{
    var hm=home();app.innerHTML=hm.html;hm.after();document.title=S.project+" Wiki";window.onscroll=null;
    if(parts[0]=="mods"||parts[0]=="start")setTimeout(function(){var e=$(parts[0]);if(e)e.scrollIntoView()},50);
  }
}
window.addEventListener("hashchange",route);route();
// lightbox
var lb=$("lightbox");
document.addEventListener("click",function(e){var s=e.target.closest&&e.target.closest(".shot");if(s&&s.dataset.src){lb.querySelector("img").src=s.dataset.src;lb.querySelector("p").textContent=s.dataset.cap||"";lb.hidden=false;e.preventDefault()}else if(!lb.hidden)lb.hidden=true});
document.addEventListener("keydown",function(e){if(e.key=="Escape")lb.hidden=true;if(e.key=="/"&&document.activeElement.tagName!="INPUT"){e.preventDefault();$("q").focus()}});
// search: mod names, summaries, section titles, commands, settings and items
var q=$("q"),res=document.createElement("div");res.id="results";res.hidden=true;q.parentNode.appendChild(res);
q.addEventListener("input",function(){
  var t=q.value.trim().toLowerCase();if(t.length<2){res.hidden=true;return}
  var out=[];
  M.forEach(function(m){
    if((m.name+" "+m.summary).toLowerCase().indexOf(t)>=0)out.push('<a href="#/mod/'+m.id+'">'+esc(m.name)+"<small>"+esc(m.group)+"</small></a>");
    if(m.page)m.page.sections.forEach(function(s){if(s.title.toLowerCase().indexOf(t)>=0)out.push('<a href="#/mod/'+m.id+"/"+s.id+'">'+esc(s.title)+"<small>"+esc(m.name)+"</small></a>")});
  });
  var G=W.gen||{};
  Object.keys(G.commands||{}).forEach(function(k){var c=G.commands[k];if((k+" "+(c.desc||"")).toLowerCase().indexOf(t)>=0)out.push('<a href="#/mod/'+c.mod+'/commands">/'+esc(k)+"<small>command, "+esc(modName(c.mod))+"</small></a>")});
  Object.keys(G).forEach(function(m){var T=G[m]&&G[m].settings;if(!T||!find(m))return;Object.keys(T).forEach(function(k){if(k.toLowerCase().indexOf(t)>=0)out.push('<a href="#/mod/'+m+'/settings">'+esc(k)+"<small>setting, "+esc(modName(m))+"</small></a>")})});
  Object.keys(G.items||{}).forEach(function(k){var it=G.items[k];if(((it.desc||"").split("\n")[0]+" "+k).toLowerCase().indexOf(t)>=0&&it.desc)out.push('<a href="#/mod/'+it.mod+'">'+esc(it.desc.split("\n")[0])+"<small>item, "+esc(modName(it.mod))+"</small></a>")});
  res.innerHTML=out.slice(0,12).join("")||'<a>No results</a>';res.hidden=false;
});
document.addEventListener("click",function(e){if(!res.contains(e.target)&&e.target!=q)res.hidden=true});
res.addEventListener("click",function(){res.hidden=true;q.value=""});
})();
