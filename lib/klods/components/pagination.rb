module Klods
  module Components
    # Links to the parts of a long list before and after this one, with where
    # you are between them. With more than one on a page, give each an
    # aria-label.
    #
    #   pagination({previous: "?page=1", next: "?page=3"}, "Page 2 of 5")
    #
    # Leave previous: out on the first page, and next: on the last. Each is an
    # address, or a hash of attributes, such as {href: "?page=1", id: "older"}.
    # Without an href, it's a button. previous_label: and next_label: change
    # their words.
    module Pagination
      def pagination(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        before = props.delete("previous")
        after = props.delete("next")
        before_label = props.delete("previous_label") || "Previous"
        after_label = props.delete("next_label") || "Next"
        extra_class = props.delete("class")

        step = lambda do |to, side, rel, words|
          next if Core.empty?(to)
          attrs = to.is_a?(Hash) ? to.transform_keys(&:to_s) : {"href" => to}
          cls = Core.merge_classes("klods-pagination__#{side}", attrs.delete("class"))
          button({"size" => "small", "rel" => attrs["href"] ? rel : nil}.merge(attrs).merge("class" => cls), words)
        end

        attrs = {"aria-label" => "Pages"}.merge(props)
          .merge("class" => Core.merge_classes("klods-pagination", extra_class))
        Core.el("nav", attrs, [
          step.call(before, "previous", "prev", before_label),
          children.nil? ? nil : Core.el("span", {"class" => "klods-pagination__current"}, children),
          step.call(after, "next", "next", after_label)
        ])
      end
    end
  end
end
