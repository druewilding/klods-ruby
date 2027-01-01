module Klods
  module Components
    module Details
      # open: true starts it open. There are two quieter kinds, with no frame:
      # variant: "button" makes the summary look like a small button, for "See
      # the rest", and "plain" makes it only a few words, in the color of a link.
      def details(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(
          tag: "details", base: "klods-details",
          modifiers: {variant: ->(v) { (v && v.to_s != "default") ? "klods-details--#{v}" : nil }},
          props: props, children: children
        )
      end

      def summary(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.el("summary", props, children)
      end
    end
  end
end
