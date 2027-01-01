module Klods
  module Components
    # One big number, such as a total or a balance, with a small label above it.
    # variant: is a status color, so say what it means in words or with a sign
    # too.
    #
    #   stat({label: "Left to spend"}, "€320")
    module Stat
      def stat(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        label = props.delete("label")
        variant = props.delete("variant")
        extra_class = props.delete("class")
        color = (variant && variant.to_s != "default") ? "klods-text-#{variant}" : nil

        Core.el("div", props.merge("class" => Core.merge_classes("klods-stat", extra_class)), [
          label.nil? ? nil : Core.el("span", {"class" => "klods-stat__label"}, label),
          Core.el("span", {"class" => Core.merge_classes("klods-stat__value", color)}, children)
        ])
      end
    end
  end
end
