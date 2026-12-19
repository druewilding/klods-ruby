module Klods
  module Components
    # A thin rounded bar that shows how far along something is. It's the
    # browser's own <progress>, so screen readers say how far along it is. With
    # no value it's indeterminate, and a short bar slides along it instead.
    # max defaults to 1, as for <progress>. Give it a label, or a <label for>
    # pointing at its id. Children are only shown by browsers without
    # <progress>, so they can say the value in words.
    #
    #   progress({value: 4, max: 70, label: "Step 4 of 70"})
    #   progress({variant: "success", value: 1, label: "Uploaded"})
    #   progress({label: "Loading"})
    module Progress
      def progress(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        value = props.delete("value")
        max = props.delete("max")
        label = props.delete("label")
        variant = props.delete("variant")
        extra_class = props.delete("class")
        cls = Core.merge_classes(
          "klods-progress",
          (variant && variant.to_s != "default") ? "klods-progress--#{variant}" : nil,
          extra_class
        )
        Core.el("progress", props.merge("value" => value, "max" => max, "aria-label" => label, "class" => cls).compact, children)
      end
    end
  end
end
