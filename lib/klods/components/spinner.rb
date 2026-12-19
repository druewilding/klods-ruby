module Klods
  module Components
    # A ring that turns while something is happening. It takes the color and
    # size of the text around it. Without a label it's hidden from screen
    # readers, so put text beside it that says what's happening.
    #
    #   p([spinner, " Loading the files…"])
    #   spinner({label: "Loading"})
    module Spinner
      def spinner(props = nil)
        props = (props || {}).transform_keys(&:to_s)
        label = props.delete("label")
        extra_class = props.delete("class")
        aria = label ? {"aria-label" => label.to_s, "role" => "img"} : {"aria-hidden" => "true"}
        cls = Core.class_names("klods-spinner", Core.resolve_class(extra_class))
        Core.el("span", props.merge(aria).merge("class" => cls))
      end
    end
  end
end
