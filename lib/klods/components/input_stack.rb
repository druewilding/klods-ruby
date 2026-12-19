module Klods
  module Components
    # Inputs, selects and textareas one above another in one frame, with a
    # line between them, like a commit's subject and description. The frame
    # shows the focus, as for one input. Give it an aria-label that names them
    # all, and each control its own.
    #
    #   input_stack({"aria-label": "Commit message"}, [
    #     input({placeholder: "Subject", "aria-label": "Subject"}),
    #     textarea({rows: 3, "aria-label": "Description"})
    #   ])
    module InputStack
      def input_stack(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        extra_class = props.delete("class")
        cls = Core.class_names("klods-input-stack", Core.resolve_class(extra_class))
        Core.el("div", {"role" => "group"}.merge(props).merge("class" => cls), children)
      end
    end
  end
end
