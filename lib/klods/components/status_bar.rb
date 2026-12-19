module Klods
  module Components
    # A strip along the bottom of an app, with status_bar_items in a row:
    # what's happening, and short facts such as the branch or the line you're on.
    #
    #   status_bar([
    #     status_bar_item({icon: check_circle_icon({size: "small"}), grow: true}, "Pulled 3 commits"),
    #     status_bar_item({icon: branch_icon({size: "small"})}, "main"),
    #     status_bar_item("Ln 12, Col 4")
    #   ])
    module StatusBar
      def status_bar(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        extra_class = props.delete("class")
        cls = Core.class_names("klods-status-bar", Core.resolve_class(extra_class))
        Core.el("div", props.merge("class" => cls), children)
      end

      # A bit of text in a status bar, with an icon (or a spinner) before it if
      # you like. Text that doesn't fit ends in an ellipsis, so put the whole of
      # it in title too. With button: true it's a button, and grow: true gives
      # it the room that's left, so the items after it go to the end.
      def status_bar_item(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        icon = props.delete("icon")
        is_button = props.delete("button")
        grow = props.delete("grow")
        extra_class = props.delete("class")
        cls = Core.class_names(
          "klods-status-bar__item",
          is_button ? "klods-status-bar__item--button" : nil,
          grow ? "klods-status-bar__item--grow" : nil,
          Core.resolve_class(extra_class)
        )
        attrs = (is_button ? {"type" => "button"} : {}).merge(props).merge("class" => cls)
        Core.el(is_button ? "button" : "span", attrs, [
          icon.nil? ? nil : Core.el("span", {"class" => "klods-status-bar__icon"}, icon),
          Core.el("span", {"class" => "klods-status-bar__text"}, children)
        ])
      end
    end
  end
end
