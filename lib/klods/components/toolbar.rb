module Klods
  module Components
    # A row of toolbar_buttons, in toolbar_groups. Give it an aria-label, such
    # as "Actions". It's one stop for Tab, and ← and → move between its
    # buttons, with Home and End for the first and last.
    #
    #   toolbar({"aria-label": "Repository"}, [
    #     toolbar_group(toolbar_button({icon: folder_icon, label: "Open"})),
    #     toolbar_group([
    #       toolbar_button({icon: download_icon, label: "Pull", count: 3, count_label: "3 to pull"}),
    #       toolbar_button({icon: upload_icon, label: "Push"})
    #     ])
    #   ])
    #
    # klods-js's menu: option (a ▾ beside the button) isn't here, as its menu
    # needs JS to open in the right place and to run its items.
    module Toolbar
      # The keys, as klods-js's toolbar does them. Moving also makes the button
      # it moves to the toolbar's one stop for Tab.
      KEYS = Handler.define(
        "toolbar-keys",
        "var b=getComputedStyle(this).direction==='rtl'?'ArrowRight':'ArrowLeft'," \
        "f=b==='ArrowLeft'?'ArrowRight':'ArrowLeft'," \
        "s=[...this.querySelectorAll('button:not(:disabled)')]," \
        "i=s.indexOf(document.activeElement);" \
        "if(i<0)return;" \
        "var n={[b]:i-1,[f]:i+1,Home:0,End:s.length-1}[event.key];" \
        "if(n===undefined)return;" \
        "event.preventDefault();" \
        "var t=s[(n+s.length)%s.length];" \
        "this.querySelectorAll('button').forEach(x=>x.tabIndex=x===t?0:-1);" \
        "t.focus()"
      )
      private_constant :KEYS

      # With children passed as arguments, only the first button that can be
      # used starts as a stop for Tab. Block children are already HTML, so
      # there every button starts as one, until the arrow keys are used.
      def toolbar(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        extra_class = props.delete("class")
        theirs = props.delete("onkeydown")

        buttons = toolbar_buttons_in(children).reject { |node| node.attrs.key?("tabindex") }
        first = buttons.find { |node| !node.attrs["disabled"] }
        buttons.each { |node| node.attrs["tabindex"] = -1 unless node.equal?(first) }

        attrs = {"role" => "toolbar"}.merge(props).merge(
          "onkeydown" => theirs ? KEYS.beside(theirs, inline: "#{theirs};#{KEYS}") : KEYS,
          "class" => Core.class_names("klods-toolbar", Core.resolve_class(extra_class))
        )
        Core.el("div", attrs, children)
      end

      # Buttons that go together, with a line between it and the group before.
      def toolbar_group(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-toolbar__group", props: props, children: children)
      end

      # An icon button with a short label under it. Put a longer description
      # in title if it needs one. A count shows in the icon's corner, like how
      # many commits there are to push: over 99 shows as "99+", and 0 shows
      # nothing. Say what it counts with count_label, like "3 to push", for
      # screen readers.
      def toolbar_button(props)
        props = props.transform_keys(&:to_s)
        if props.key?("menu")
          raise ArgumentError, "toolbar_button's menu: needs klods-js, so klods-ruby doesn't have it"
        end
        icon = props.delete("icon")
        label = props.delete("label")
        count = props.delete("count") || 0
        count_label = props.delete("count_label")
        extra_class = props.delete("class")
        shown = (count > 99) ? "99+" : count

        button(
          {"variant" => "ghost"}.merge(props).merge(
            "class" => Core.class_names("klods-toolbar__button", Core.resolve_class(extra_class))
          ),
          [
            Core.el("span", {"class" => "klods-toolbar__icon"}, [
              icon,
              (count > 0) ? Core.el("span", {"class" => "klods-toolbar__count", "aria-hidden" => "true"}, shown) : nil
            ]),
            Core.el("span", {"class" => "klods-toolbar__label"}, label),
            (count > 0) ? Core.el("span", {"class" => "klods-sr-only"}, " (#{count_label || count})") : nil
          ]
        )
      end

      private

      # The buttons among a toolbar's children, as they're built
      def toolbar_buttons_in(children)
        case children
        when Array then children.flat_map { |child| toolbar_buttons_in(child) }
        when Node then (children.tag == "button") ? [children] : toolbar_buttons_in(children.children)
        else []
        end
      end
    end
  end
end
