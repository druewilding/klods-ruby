module Klods
  module Components
    module Card
      # clickable: true makes clicking anywhere on the card follow the
      # card_link in its title.
      def card(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(
          tag: "div", base: "klods-card",
          modifiers: {elevated: "klods-card--elevated", clickable: "klods-card--clickable"},
          props: props, children: children
        )
      end

      def card_title(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "h3", base: "klods-card__title", props: props, children: children)
      end

      def card_body(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-card__body", props: props, children: children)
      end

      def card_footer(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-card__footer", props: props, children: children)
      end

      # The link that a clickable card follows when it's clicked anywhere. Put
      # it in the card's title: with an href it's a link, and without one it's
      # a button, for an onclick. Other buttons and links in the card still
      # work.
      #
      #   card({clickable: true}, [card_title(card_link({href: "/scarf"}, "Scarf")), card_body("Two colors, in stripes.")])
      def card_link(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        if props.key?("href")
          Core.build(tag: "a", base: "klods-card__link", props: props, children: children)
        else
          # type="button" so it never submits a form
          Core.build(tag: "button", base: "klods-card__link", props: {"type" => "button"}.merge(props), children: children)
        end
      end
    end
  end
end
