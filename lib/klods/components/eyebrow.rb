module Klods
  module Components
    # A small, bold, uppercase label: above a title, or as a heading inside a
    # section of a page. It's a <p>; for a heading, put the class on one, as in
    # h2({class: "klods-eyebrow"}, "Techniques").
    #
    #   eyebrow("Chapter 2")
    #   eyebrow({variant: "accent"}, "Cast on")
    module Eyebrow
      def eyebrow(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(
          tag: "p", base: "klods-eyebrow",
          modifiers: {variant: ->(v) { (v && v.to_s != "default") ? "klods-eyebrow--#{v}" : nil }},
          props: props, children: children
        )
      end
    end
  end
end
