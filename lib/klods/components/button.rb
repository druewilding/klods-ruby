module Klods
  module Components
    module Button
      # variant: "ghost-danger" is a ghost button with red text, for actions
      # like Reset that shouldn't shout. size: "small" | "large" makes the text
      # and padding smaller or larger (default: "medium"), as for icons.
      BUTTON_MODIFIERS = {
        variant: lambda do |v|
          if v.to_s == "ghost-danger"
            "klods-button--ghost klods-button--danger"
          elsif v && v.to_s != "default"
            "klods-button--#{v}"
          end
        end,
        size: lambda do |s|
          case s.to_s
          when "small" then "klods-button--sm"
          when "large" then "klods-button--lg"
          end
        end
      }.freeze

      def button(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        str_props = props.transform_keys(&:to_s)
        if str_props["href"]
          Core.build(tag: "a", base: "klods-button", modifiers: BUTTON_MODIFIERS, props: str_props, children: children)
        else
          str_props.delete("href")
          Core.build(
            tag: "button", base: "klods-button", modifiers: BUTTON_MODIFIERS,
            props: {"type" => "button"}.merge(str_props), children: children
          )
        end
      end

      def button_group(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-button-group", props: props, children: children)
      end
    end
  end
end
