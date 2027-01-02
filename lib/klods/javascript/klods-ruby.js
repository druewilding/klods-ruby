// What klods-ruby's builders do with Klods.inline_js = false, for pages with a content security policy that blocks
// inline JavaScript. Made by Klods::Handler.write_script, so change it there.
(function () {
  if (window.klodsRuby) return;
  window.klodsRuby = true;
  var actions = {
    "toggle-sidebar": function (event) {klods.toggleSidebar(this)},
    "copy-text": function (event) {klods.copyText(this)},
    "show-hex": function (event) {var h=this.closest('.klods-input--color').querySelector('.klods-color-hex');if(h)h.value=this.value;},
    "use-hex": function (event) {if(/^#[0-9a-fA-F]{6}$/.test(this.value)){var c=this.closest('.klods-input--color').querySelector('[type=color]');if(c)c.value=this.value}},
    "close-dialog": function (event) {this.closest('dialog').close()},
    "open-next-dialog": function (event) {this.nextElementSibling.showModal()},
    "activate-tab": function (event) {var c=this.closest('.klods-tabs');c.querySelectorAll('[role=tab]').forEach(t=>{var a=t===this;t.setAttribute('aria-selected',a);t.classList.toggle('klods-tabs__tab--active',a);a?t.removeAttribute('tabindex'):t.setAttribute('tabindex','-1')});c.querySelectorAll(':scope>.klods-tabs__panel').forEach(p=>{p.hidden=p.id!==this.getAttribute('aria-controls')})},
    "show-toast": function (event) {(function(message,cls,duration){function isModal(d){try{return d.open&&d.matches(':modal')}catch(e){return false}}function topDialog(){var open=[...document.querySelectorAll('dialog')].filter(isModal);if(open.length<2)return open[0];return open.filter(d=>{var b=d.getBoundingClientRect();return d.contains(document.elementFromPoint(b.left+b.width/2,b.top+b.height/2))}).pop()||open.pop()}function region(){var d=topDialog();var r=[...document.querySelectorAll('.klods-toast-region')].find(r=>d?r.parentElement===d:!r.closest('dialog'));if(r)return r;r=document.createElement('div');r.className='klods-toast-region';r.setAttribute('aria-live','polite');r.setAttribute('aria-atomic','false');r.setAttribute('role','region');r.setAttribute('aria-label','Notifications');(d||document.body).appendChild(r);if(d)moveOutAfter(d,r);return r}function moveOutAfter(d,r){var o=new MutationObserver(()=>{if(r.isConnected&&isModal(d))return;o.disconnect();r.remove();var left=[...r.childNodes];if(!left.length)return;region().append(...left);left.forEach(t=>t.klodsRestart&&t.klodsRestart())});o.observe(document,{subtree:true,childList:true,attributes:true,attributeFilter:['open']})}function dismiss(){toast.setAttribute('data-dismissing','');var f=setTimeout(()=>toast.remove(),200);toast.addEventListener('animationend',()=>{clearTimeout(f);toast.remove()},{once:true})}var place=region();var toast=document.createElement('div');toast.className=cls;toast.setAttribute('role','status');var body=document.createElement('span');body.className='klods-toast__body';body.textContent=message;var close=document.createElement('button');close.type='button';close.className='klods-toast__close';close.setAttribute('aria-label','Dismiss');close.onclick=dismiss;toast.append(body,close);place.appendChild(toast);if(duration<=0)return;var timer,pointed=false,focused=false;function wait(){clearTimeout(timer);if(!pointed&&!focused)timer=setTimeout(dismiss,duration)}toast.addEventListener('pointerenter',()=>{pointed=true;wait()});toast.addEventListener('pointerleave',()=>{pointed=false;wait()});toast.addEventListener('focusin',()=>{focused=true;wait()});toast.addEventListener('focusout',()=>{focused=false;wait()});toast.klodsRestart=()=>{pointed=focused=false;wait()};wait()})(...JSON.parse(this.getAttribute('data-klods-toast')))},
    "dismiss-toast": function (event) {var e=this.closest('.klods-toast');if(e){e.setAttribute('data-dismissing','');var f=setTimeout(function(){e.remove()},200);e.addEventListener('animationend',function(){clearTimeout(f);e.remove()},{once:true})}},
    "clear-toasts": function (event) {document.querySelectorAll('.klods-toast-region').forEach(function(r){r.replaceChildren();r.remove()})},
    "toolbar-keys": function (event) {var b=getComputedStyle(this).direction==='rtl'?'ArrowRight':'ArrowLeft',f=b==='ArrowLeft'?'ArrowRight':'ArrowLeft',s=[...this.querySelectorAll('button:not(:disabled)')],i=s.indexOf(document.activeElement);if(i<0)return;var n={[b]:i-1,[f]:i+1,Home:0,End:s.length-1}[event.key];if(n===undefined)return;event.preventDefault();var t=s[(n+s.length)%s.length];this.querySelectorAll('button').forEach(x=>x.tabIndex=x===t?0:-1);t.focus()},
    "show-tooltip": function (event) {var t=this.querySelector('[role=tooltip]');if(t){clearTimeout(t._kh);t.setAttribute('data-open','')}},
    "hide-tooltip": function (event) {var t=this.querySelector('[role=tooltip]');if(t){t._kh=setTimeout(()=>t.removeAttribute('data-open'),80)}},
    "hide-tooltip-when-left": function (event) {if(!this.contains(event.relatedTarget)){var t=this.querySelector('[role=tooltip]');if(t)t.removeAttribute('data-open')}}
  };
  ["click","input","keydown","mouseenter","mouseleave","focusin","focusout"].forEach(function (type) {
    // On the way down, as some things in a page keep their events to themselves
    document.addEventListener(type, function (event) {
      var found = [];
      for (var el = event.target; el && el.nodeType === 1; el = el.parentElement) {
        var name = el.getAttribute("data-klods-" + type);
        if (name !== null && Object.prototype.hasOwnProperty.call(actions, name)) found.push([el, actions[name]]);
        // Everything that's entered or left has an event of its own
        if (type === "mouseenter" || type === "mouseleave") break;
      }
      found.forEach(function (one) { one[1].call(one[0], event); });
    }, true);
  });
})();
