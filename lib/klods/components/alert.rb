module Klods
  module Components
    module Alert
      # In a Rails view, use alert_box, as alert is Rails' own helper there, for
      # flash messages.
      def alert(a = nil, b = nil, &block)
        alert_box(a, b, &block)
      end

      def alert_box(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        merged = {"role" => "alert"}.merge(props.transform_keys(&:to_s))
        Core.build(
          tag: "div", base: "klods-alert",
          modifiers: {
            variant: ->(v) { (v && v.to_s != "default") ? "klods-alert--#{v}" : nil }
          },
          props: merged, children: children
        )
      end
    end
  end
end
