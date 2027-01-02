require "json"

module Klods
  module Components
    module Toast
      # Shows a toast, as klods-js's showToast does: (message, class, duration).
      # It goes by itself once there's been time to read it, but not while it's
      # being pointed at or has focus, and then the whole wait starts again.
      #
      # Nothing outside an open modal dialog can be on top of it, or be clicked.
      # So while one is open, toasts go in a region inside the one on top, and
      # any that are left when it closes move back out to the page.
      SHOW_TOAST_JS = <<~JS.lines.map(&:strip).join.freeze
        function(message,cls,duration){
        function isModal(d){try{return d.open&&d.matches(':modal')}catch(e){return false}}
        function topDialog(){
        var open=[...document.querySelectorAll('dialog')].filter(isModal);
        if(open.length<2)return open[0];
        return open.filter(d=>{
        var b=d.getBoundingClientRect();
        return d.contains(document.elementFromPoint(b.left+b.width/2,b.top+b.height/2))
        }).pop()||open.pop()
        }
        function region(){
        var d=topDialog();
        var r=[...document.querySelectorAll('.klods-toast-region')].find(r=>d?r.parentElement===d:!r.closest('dialog'));
        if(r)return r;
        r=document.createElement('div');
        r.className='klods-toast-region';
        r.setAttribute('aria-live','polite');
        r.setAttribute('aria-atomic','false');
        r.setAttribute('role','region');
        r.setAttribute('aria-label','Notifications');
        (d||document.body).appendChild(r);
        if(d)moveOutAfter(d,r);
        return r
        }
        function moveOutAfter(d,r){
        var o=new MutationObserver(()=>{
        if(r.isConnected&&isModal(d))return;
        o.disconnect();
        r.remove();
        var left=[...r.childNodes];
        if(!left.length)return;
        region().append(...left);
        left.forEach(t=>t.klodsRestart&&t.klodsRestart())
        });
        o.observe(document,{subtree:true,childList:true,attributes:true,attributeFilter:['open']})
        }
        function dismiss(){
        toast.setAttribute('data-dismissing','');
        var f=setTimeout(()=>toast.remove(),200);
        toast.addEventListener('animationend',()=>{clearTimeout(f);toast.remove()},{once:true})
        }
        var place=region();
        var toast=document.createElement('div');
        toast.className=cls;
        toast.setAttribute('role','status');
        var body=document.createElement('span');
        body.className='klods-toast__body';
        body.textContent=message;
        var close=document.createElement('button');
        close.type='button';
        close.className='klods-toast__close';
        close.setAttribute('aria-label','Dismiss');
        close.onclick=dismiss;
        toast.append(body,close);
        place.appendChild(toast);
        if(duration<=0)return;
        var timer,pointed=false,focused=false;
        function wait(){clearTimeout(timer);if(!pointed&&!focused)timer=setTimeout(dismiss,duration)}
        toast.addEventListener('pointerenter',()=>{pointed=true;wait()});
        toast.addEventListener('pointerleave',()=>{pointed=false;wait()});
        toast.addEventListener('focusin',()=>{focused=true;wait()});
        toast.addEventListener('focusout',()=>{focused=false;wait()});
        toast.klodsRestart=()=>{pointed=focused=false;wait()};
        wait()
        }
      JS
      SHOW = Handler.define("show-toast", "(#{SHOW_TOAST_JS})(...JSON.parse(this.getAttribute('data-klods-toast')))")
      DISMISS = Handler.define("dismiss-toast", "var e=this.closest('.klods-toast');if(e){e.setAttribute('data-dismissing','');var f=setTimeout(function(){e.remove()},200);e.addEventListener('animationend',function(){clearTimeout(f);e.remove()},{once:true})}")
      # Emptied too, or a dialog's toasts would be moved out to the page
      CLEAR = Handler.define("clear-toasts", "document.querySelectorAll('.klods-toast-region').forEach(function(r){r.replaceChildren();r.remove()})")
      private_constant :SHOW_TOAST_JS, :SHOW, :DISMISS, :CLEAR

      # Renders the live region container. Mount this once in your layout;
      # individual toasts are appended inside it (via JS on the client, or
      # server-rendered for SSR pre-populated notifications).
      def toast_region(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        attrs = {
          "class" => "klods-toast-region",
          "aria-live" => "polite",
          "aria-atomic" => "false",
          "role" => "region",
          "aria-label" => "Notifications"
        }.merge(props.transform_keys(&:to_s))
        Core.el("div", attrs, children)
      end

      def toast(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        variant = props.delete("variant")
        extra_class = props.delete("class")
        cls = Core.class_names(
          "klods-toast",
          (variant && variant.to_s != "default") ? "klods-toast--#{variant}" : nil,
          Core.resolve_class(extra_class)
        )
        attrs = props.merge("role" => "status", "class" => cls.empty? ? nil : cls).compact
        body = Core.el("span", {"class" => "klods-toast__body"}, children)
        close_btn = Core.el("button", {"type" => "button", "class" => "klods-toast__close", "aria-label" => "Dismiss", "onclick" => DISMISS})
        Core.el("div", attrs, [body, close_btn])
      end

      # Renders a button that dynamically creates and shows a toast on click.
      # message: the toast body text (string). toast_variant: toast style.
      # duration: how long it stays, in ms (0 = until it's dismissed). It's long
      # enough to read the message when left out, and at least 5 seconds.
      def toast_trigger(a = nil, b = nil)
        props, children = Core.normalize_args(a, b)
        props = props.transform_keys(&:to_s)
        message = props.delete("message")
        message = (message.nil? ? children : message).to_s
        variant = props.delete("toast_variant") || "default"
        duration = props.delete("duration")&.to_i || [5000, 4000 + message.length * 50].max
        toast_class = (variant.to_s == "default") ? "klods-toast" : "klods-toast klods-toast--#{variant}"
        args = JSON.generate([message, toast_class, duration])
        onclick = SHOW.with(inline: "(#{SHOW_TOAST_JS})(#{args[1..-2]})", data: {"data-klods-toast" => args})

        Core.build(tag: "button", base: "klods-button",
          modifiers: {variant: ->(v) { (v && v.to_s != "default") ? "klods-button--#{v}" : nil }},
          props: props.merge("type" => "button", "onclick" => onclick),
          children: children)
      end

      # Renders a button that removes all visible toasts on click.
      def clear_toasts_trigger(a = nil, b = nil)
        props, children = Core.normalize_args(a, b)
        Core.build(tag: "button", base: "klods-button",
          modifiers: {variant: ->(v) { (v && v.to_s != "default") ? "klods-button--#{v}" : nil }},
          props: props.transform_keys(&:to_s).merge("type" => "button", "onclick" => CLEAR),
          children: children)
      end
    end
  end
end
