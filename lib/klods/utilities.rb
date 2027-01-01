module Klods
  module Utilities
    def push(a = nil, b = nil, &block)
      props, children = Core.normalize_args(a, b)
      children = klods_capture(&block) if block
      Core.build(tag: "span", base: "klods-push", props: props, children: children)
    end

    def fill(a = nil, b = nil, &block)
      props, children = Core.normalize_args(a, b)
      children = klods_capture(&block) if block
      Core.build(tag: "div", base: "klods-fill", props: props, children: children)
    end

    # An amount or another number: on one line, with digits of equal width, so
    # that numbers under each other line up. In a table, use
    # td({numeric: true}). variant: is a status color, so say what it means in
    # words or with a sign too, like "+€40.00".
    def numeric(a = nil, b = nil, &block)
      props, children = Core.normalize_args(a, b)
      children = klods_capture(&block) if block
      Core.build(
        tag: "span", base: "klods-numeric",
        modifiers: {variant: ->(v) { (v && v.to_s != "default") ? "klods-text-#{v}" : nil }},
        props: props, children: children
      )
    end
  end
end
