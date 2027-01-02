module Klods
  module Components
    module List
      def list(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(
          tag: "ul", base: "klods-list",
          modifiers: {flush: "klods-list--flush"},
          props: props, children: children
        )
      end

      # lead: and trail: go at the start and the end, note: is a quieter second
      # line under the item's own text, and href: makes the whole row a link. Then
      # other attributes go on the link, and only the class on the <li>.
      def list_item(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)

        lead = props.delete("lead")
        trail = props.delete("trail")
        note = props.delete("note")
        href = props.delete("href")
        extra_class = props.delete("class")

        li_cls = Core.class_names(
          "klods-list__item",
          href ? "klods-list__item--link" : nil,
          Core.resolve_class(extra_class)
        )

        has_slots = !lead.nil? || !trail.nil? || !note.nil?

        build_slots = lambda do
          parts = []
          parts << Core.el("span", {"class" => "klods-list__lead"}, lead) if lead
          parts << Core.el("span", {"class" => "klods-list__content"}, [
            children,
            note.nil? ? nil : Core.el("span", {"class" => "klods-list__note"}, note)
          ])
          parts << Core.el("span", {"class" => "klods-list__trail"}, trail) if trail
          parts
        end

        if href
          link_content = has_slots ? build_slots.call : children
          return Core.el("li", {"class" => li_cls},
            Core.el("a", {"href" => href, "class" => "klods-list__link"}.merge(props), link_content))
        end

        Core.el("li", props.merge("class" => li_cls), has_slots ? build_slots.call : children)
      end

      # A numbered list of steps, for checklists, tutorials and setting things
      # up. Fill it with steps.
      def steps(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(
          tag: "ol", base: "klods-list klods-list--steps",
          modifiers: {flush: "klods-list--flush"},
          props: props, children: children
        )
      end

      # One step in steps. done: true ticks it off, and current: true marks the
      # step you're on, with aria-current="step"; a step can be both. With an
      # href it's a link, and with an onclick it's a button, say to jump to
      # that step. Screen readers hear "done" after a done step, as the tick is
      # only seen: done_label says it in another language.
      #
      #   steps([
      #     step({done: true}, "Cast on"),
      #     step({current: true}, "Knit 20 rows"),
      #     step("Cast off")
      #   ])
      def step(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        done = props.delete("done")
        current = props.delete("current")
        href = props.delete("href")
        done_label = props.delete("done_label") || "done"
        extra_class = props.delete("class")
        action = !href.nil? || props.key?("onclick")

        li_class = Core.merge_classes(
          "klods-list__item",
          action ? "klods-list__item--link" : nil,
          done ? "klods-list__item--done" : nil,
          current ? "klods-list__item--current" : nil,
          extra_class
        )
        content = [
          Core.el("span", {"class" => "klods-list__content"}, children),
          done ? Core.el("span", {"class" => "klods-sr-only"}, " (#{done_label})") : nil
        ]
        aria_current = current ? "step" : nil

        unless href.nil?
          link_attrs = {"href" => href, "class" => "klods-list__link", "aria-current" => aria_current}.merge(props).compact
          return Core.el("li", {"class" => li_class}, Core.el("a", link_attrs, content))
        end
        if action
          button_attrs = {"type" => "button", "class" => "klods-list__link", "aria-current" => aria_current}.merge(props).compact
          return Core.el("li", {"class" => li_class}, Core.el("button", button_attrs, content))
        end
        Core.el("li", {"aria-current" => aria_current}.merge(props).merge("class" => li_class).compact, content)
      end
    end
  end
end
