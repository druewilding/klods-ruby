module Klods
  module Components
    # What a page or a card says when there's nothing in it, or nothing left to
    # do.
    #
    #   empty_state(
    #     {picture: "🧶", heading: "No projects yet", actions: button("Add a project")},
    #     "What will you make first?"
    #   )
    #
    # picture: is an emoji, which screen readers skip, or an icon, an image or an
    # SVG of your own. Use an h2 as the heading: if it should be a real one.
    # size: "small" has the picture beside the words, for a smaller part of a
    # page.
    module EmptyState
      def empty_state(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        picture = props.delete("picture")
        heading = props.delete("heading")
        actions = props.delete("actions")
        size = props.delete("size")
        extra_class = props.delete("class")

        part = lambda do |name, content|
          content.nil? ? nil : Core.el("div", {"class" => "klods-empty-state__#{name}"}, content)
        end
        if picture.respond_to?(:html_safe?) && picture.html_safe?
          # HTML from a Rails helper, like image_tag
          picture = Core.raw(picture)
        elsif picture.is_a?(String)
          picture = Core.el("span", {"class" => "klods-empty-state__emoji", "aria-hidden" => "true"}, picture)
        end

        cls = Core.merge_classes(
          "klods-empty-state",
          (size.to_s == "small") ? "klods-empty-state--small" : nil,
          extra_class
        )
        Core.el("div", props.merge("class" => cls), [
          part.call("picture", picture),
          Core.el("div", {"class" => "klods-empty-state__body"}, [
            part.call("heading", heading),
            part.call("text", children),
            part.call("actions", actions)
          ])
        ])
      end
    end
  end
end
