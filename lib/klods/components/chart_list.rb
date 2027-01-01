module Klods
  module Components
    module ChartList
      # What's in a chart, in words, with a spot of the same color beside each
      # one. Give it the same items: as the chart. Each has a label: and a
      # value:, and can have an amount: (the value in words), a note:, an href:
      # and a color: (default: the next of the theme's seven, then "rest").
      def chart_list(props)
        props = props.transform_keys(&:to_s)
        items = Chart.strings(props.delete("items"))
        extra_class = props.delete("class")

        rows = items.each_with_index.map do |item, i|
          label, value, amount, note, href = %w[label value amount note href].map { |key| item.delete(key) }
          color = item.delete("color") || Chart.color_at(i)
          item_class = item.delete("class")
          Core.el("li", (href ? {} : item).merge("class" => item_class),
            Core.el(href ? "a" : "div", (href ? {"href" => href}.merge(item) : {}).merge("class" => "klods-chart-list__row"), [
              Core.el("span", {"class" => Core.merge_classes("klods-chart-list__key", chart_color(color))}),
              Core.el("span", {"class" => "klods-chart-list__label"}, [
                Core.el("span", {"class" => "klods-chart-list__name"}, label),
                note.nil? ? nil : Core.el("span", {"class" => "klods-chart-list__note"}, note)
              ]),
              Core.el("span", {"class" => "klods-chart-list__amount"}, amount.nil? ? Chart.plain(value) : amount)
            ]))
        end
        Core.el("ul", props.merge("class" => Core.merge_classes("klods-chart-list", extra_class)), rows)
      end

      # A chart with its list beside it, or underneath when there's no room:
      # chart_pair([donut({items: items}), chart_list({items: items})])
      def chart_pair(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-chart-pair", props: props, children: children)
      end
    end
  end
end
