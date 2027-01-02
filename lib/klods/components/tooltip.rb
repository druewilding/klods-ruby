module Klods
  module Components
    module Tooltip
      # Tags the keyboard can reach by itself
      FOCUSABLE_TAGS = %w[a button input select textarea summary].freeze

      # These mirror showTooltip and hideTooltip in klods-js. _kh (klods hide) is
      # stored on the tip to cancel pending hides.
      SHOW = Handler.define("show-tooltip", "var t=this.querySelector('[role=tooltip]');if(t){clearTimeout(t._kh);t.setAttribute('data-open','')}")
      HIDE = Handler.define("hide-tooltip", "var t=this.querySelector('[role=tooltip]');if(t){t._kh=setTimeout(()=>t.removeAttribute('data-open'),80)}")
      HIDE_WHEN_LEFT = Handler.define("hide-tooltip-when-left", "if(!this.contains(event.relatedTarget)){var t=this.querySelector('[role=tooltip]');if(t)t.removeAttribute('data-open')}")

      private_constant :FOCUSABLE_TAGS, :SHOW, :HIDE, :HIDE_WHEN_LEFT

      # A tip for whatever it's around, on hover and with the keyboard. Around
      # plain text, the wrapper can be reached with Tab.
      def tooltip(props, children)
        props = props.transform_keys(&:to_s)
        tip = props.delete("tip")
        position = props.delete("position") || "above"
        extra_class = props.delete("class")

        id = _next_tooltip_id
        tip_node = Core.el(
          "span",
          {"id" => id, "role" => "tooltip", "class" => "klods-tooltip__tip klods-tooltip__tip--#{position}"},
          tip
        )

        # The description belongs on what gets the focus. That's the control, if
        # it's a klods piece. In HTML from elsewhere it can't be added, so there
        # it stays on the wrapper.
        reachable = _reachable?(children)
        described = children.is_a?(Node) && FOCUSABLE_TAGS.include?(children.tag)
        if described
          ids = [children.attrs["aria-describedby"], id].compact.join(" ")
          children = Node.new(children.tag, children.attrs.merge("aria-describedby" => ids), children.children)
        end

        cls = Core.class_names("klods-tooltip", Core.resolve_class(extra_class))
        attrs = props.merge(
          "class" => cls.empty? ? nil : cls,
          "aria-describedby" => described ? nil : id,
          "tabindex" => props.fetch("tabindex") { reachable ? nil : "0" },
          "onmouseenter" => SHOW,
          "onmouseleave" => HIDE,
          "onfocusin" => SHOW,
          "onfocusout" => HIDE_WHEN_LEFT
        ).compact

        Core.el("span", attrs, [children, tip_node])
      end

      private

      def _reachable?(child)
        case child
        when Array then child.any? { |one| _reachable?(one) }
        when Node then FOCUSABLE_TAGS.include?(child.tag) || _reachable?(child.children)
        when RawHtml, String
          (child.is_a?(RawHtml) || Core.html?(child)) && child.to_s.match?(/<(?:#{FOCUSABLE_TAGS.join("|")})\b/i)
        else false
        end
      end

      def _next_tooltip_id
        Thread.current[:klods_tooltip_counter] = (Thread.current[:klods_tooltip_counter] || 0) + 1
        "klods-tip-#{Thread.current[:klods_tooltip_counter]}"
      end
    end
  end
end
