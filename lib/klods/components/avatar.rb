module Klods
  module Components
    module Avatar
      AVATAR_SIZE_PX = {"small" => 12, "medium" => 20, "large" => 32}.freeze
      USER_SVG_INNER = '<circle cx="8" cy="6" r="2.5" stroke="currentColor" stroke-width="1.5"/>' \
        '<path stroke="currentColor" stroke-width="1.5" stroke-linecap="round" d="M2.5 14c0-2.8 2.5-5 5.5-5s5.5 2.2 5.5 5"/>'.freeze

      private_constant :AVATAR_SIZE_PX, :USER_SVG_INNER

      # A picture (src:), or an emoji, or the initials of name:, or an icon of a
      # person, whichever it has first. An emoji is for things rather than
      # people, and screen readers skip it unless there's a name. color: is a
      # soft background in one of the chart colors, for all but a picture.
      #
      #   avatar({src: "/photo.jpg", name: "Ada Lovelace"})
      #   avatar({emoji: "🧶", color: 2})
      def avatar(props = nil)
        props = (props || {}).transform_keys(&:to_s)
        src = props.delete("src")
        emoji = props.delete("emoji")
        name = props.delete("name")
        color = props.delete("color")
        size = (props.delete("size") || "medium").to_s
        extra_class = props.delete("class")

        has_src = !Core.empty?(src)
        has_emoji = !has_src && !Core.empty?(emoji)
        has_name = !Core.empty?(name)
        cls = Core.merge_classes(
          "klods-avatar",
          (size != "medium") ? "klods-avatar--#{size}" : nil,
          (has_name && !has_src && !has_emoji) ? "klods-avatar--initials" : nil,
          has_emoji ? "klods-avatar--emoji" : nil,
          color ? "klods-avatar--tinted" : nil,
          chart_color(color),
          extra_class
        )

        content = if has_src
          Core.el("img", {"src" => src, "alt" => name.to_s, "class" => "klods-avatar__img"})
        elsif has_emoji
          Core.el("span", {"aria-hidden" => "true"}, emoji)
        elsif has_name
          initials = name.strip.split(/\s+/).first(2).map { |w| w[0]&.upcase || "" }.join
          Core.el("span", {"aria-hidden" => "true"}, initials)
        else
          px = AVATAR_SIZE_PX[size] || 20
          svg = %(<svg width="#{px}" height="#{px}" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">#{USER_SVG_INNER}</svg>)
          Core.el("span", {"aria-hidden" => "true", "class" => "klods-icon"}, Core.raw(svg))
        end

        span_attrs = props.merge("class" => cls)
        if has_name && !has_src
          span_attrs["role"] = "img"
          span_attrs["aria-label"] = name
        end

        Core.el("span", span_attrs, content)
      end
    end
  end
end
