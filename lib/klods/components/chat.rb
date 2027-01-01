module Klods
  module Components
    # A conversation: a list of chat_bubbles, with a chat_note between them
    # where something else happens.
    #
    #   chat([
    #     chat_bubble({you: true}, "Is there any cake left?"),
    #     chat_bubble({name: "Ari"}, "Define cake.")
    #   ])
    module Chat
      def chat(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        # Safari doesn't treat a list without bullets as a list, unless it's told to
        Core.build(
          tag: "ol", base: "klods-chat",
          props: {"role" => "list"}.merge(props.transform_keys(&:to_s)), children: children
        )
      end

      # Something said in a chat. Any other klods pieces can go in it too.
      #
      # you: true is something you said, on the other side, in the accent color.
      # name: is who said it, above the bubble. With you:, only screen readers
      # get it, and it's "You" unless you give another word for it. To choose
      # who sees it, set name_hidden:. avatar: is a picture of them, footer: a
      # quieter line under the bubble, and color: a soft background in one of
      # the chart colors, to tell a few people apart.
      def chat_bubble(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        you = props.delete("you")
        name = props.delete("name")
        name = "You" if name.nil? && you
        name_hidden = props.delete("name_hidden")
        name_hidden = you if name_hidden.nil?
        avatar = props.delete("avatar")
        footer = props.delete("footer")
        color = props.delete("color")
        named = !Core.empty?(name)

        cls = Core.merge_classes(
          "klods-chat__line",
          you ? "klods-chat__line--you" : nil,
          color ? "klods-chat__line--tinted" : nil,
          chart_color(color),
          props.delete("class")
        )
        name_class = name_hidden ? "klods-sr-only" : "klods-chat__name"
        Core.el("li", props.merge("class" => cls), [
          named ? Core.el("div", {"class" => name_class}, name) : nil,
          unless Core.empty?(avatar)
            Core.el("div", {"class" => "klods-chat__avatar", "aria-hidden" => named ? "true" : nil}, avatar)
          end,
          Core.el("div", {"class" => "klods-chat__bubble"}, children),
          Core.empty?(footer) ? nil : Core.el("div", {"class" => "klods-chat__footer"}, footer)
        ])
      end

      # A quiet line in the middle of a chat, such as a date, or someone joining.
      def chat_note(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "li", base: "klods-chat__note", props: props, children: children)
      end

      # Three dots, for a chat_bubble from someone who's still typing. label: is
      # what screen readers say.
      def typing_dots(props = nil)
        props = (props || {}).transform_keys(&:to_s)
        label = props.delete("label") || "Typing…"
        dot = {"class" => "klods-typing-dots__dot", "aria-hidden" => "true"}
        Core.build(tag: "span", base: "klods-typing-dots", props: props, children: [
          Core.el("span", {"class" => "klods-sr-only"}, label),
          *Array.new(3) { Core.el("span", dot) }
        ])
      end
    end
  end
end
