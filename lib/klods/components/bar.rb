module Klods
  module Components
    module Bar
      # A bar that shows how big something is, in any of the chart colors. It's
      # only for show, and hidden from screen readers, so say the amount in words
      # beside it. For how far along something is, use progress. For a whole bar
      # chart, use bar_list.
      #
      #   bar({value: 30, max: 50, color: 2, mark: 40})
      #
      # max: fills the whole bar (default: 1), and mark: draws a line across it,
      # for what's usual or a limit.
      def bar(props)
        props = props.transform_keys(&:to_s)
        value = props.delete("value")
        max = props.delete("max") || 1
        color = props.delete("color")
        mark = props.delete("mark")
        extra_class = props.delete("class")

        # Never off either end
        along = lambda do |number|
          next "0%" unless Chart.number?(number) && max > 0
          Chart.percent((number.to_f / max).clamp(0, 1) * 100)
        end
        attrs = {"aria-hidden" => "true"}.merge(props)
          .merge("class" => Core.merge_classes("klods-bar", chart_color(color), extra_class))
        Core.el("svg", attrs, [
          Core.el("rect", {"class" => "klods-bar__track", "width" => "100%", "height" => "100%"}),
          Core.el("rect", {"class" => "klods-bar__fill", "width" => along.call(value), "height" => "100%"}),
          unless mark.nil?
            Core.el("rect", {"class" => "klods-bar__mark", "x" => along.call(mark), "y" => "-25%", "width" => "2", "height" => "150%"})
          end
        ])
      end

      # A bar chart that's also a list, with a name, an amount and a bar on each
      # row, all on the same scale. Say what it's about with a heading or an
      # aria-label.
      #
      #   bar_list({items: [
      #     {label: "Wool", value: 320, amount: "€320", note: "4 payments", href: "/wool"},
      #     {label: "Needles", value: 45, amount: "€45", color: "danger", mark: 30}
      #   ]})
      #
      # The largest value or mark fills a whole bar, unless there's a max:. Use
      # the total to show each one's share of it. color: is for every bar that
      # doesn't have its own.
      def bar_list(props)
        props = props.transform_keys(&:to_s)
        items = Chart.strings(props.delete("items"))
        max = props.delete("max")
        color = props.delete("color")
        extra_class = props.delete("class")
        # One that isn't a number is only missing its own bar
        max ||= items.flat_map { |item| item.values_at("value", "mark") }.select { |one| Chart.number?(one) }.push(0).max

        rows = items.map do |item|
          label, value, amount, note, href = %w[label value amount note href].map { |key| item.delete(key) }
          own_color = item.delete("color")
          mark = item.delete("mark")
          item_class = item.delete("class")
          Core.el("li", (href ? {} : item).merge("class" => item_class),
            Core.el(href ? "a" : "div", (href ? {"href" => href}.merge(item) : {}).merge("class" => "klods-bar-list__row"), [
              Core.el("span", {"class" => "klods-bar-list__label"}, [
                Core.el("span", {"class" => "klods-bar-list__name"}, label),
                note.nil? ? nil : Core.el("span", {"class" => "klods-bar-list__note"}, note)
              ]),
              Core.el("span", {"class" => "klods-bar-list__amount"}, amount.nil? ? Chart.write(value) : amount),
              bar({value: value, max: max, color: own_color, mark: mark})
            ]))
        end
        cls = Core.merge_classes("klods-bar-list", chart_color(color), extra_class)
        Core.el("ul", props.merge("class" => cls), rows)
      end
    end
  end
end
