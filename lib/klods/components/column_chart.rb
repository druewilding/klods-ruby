module Klods
  module Components
    # Columns side by side, up from nothing or down from it, with amounts up the
    # side. Pointing at one says how much it is, and so do screen readers.
    #
    #   column_chart({
    #     label: "Spending",
    #     format: ->(n) { "€#{n}" },
    #     items: [
    #       {label: "Nov", name: "November", value: 280, href: "/november"},
    #       {label: "Dec", name: "December", value: 410, href: "/december", current: true}
    #     ]
    #   })
    #
    # An item can also have an amount: (the value in words), a note: under its
    # label, and a color: of its own. For more than one column each, give every
    # value: as a list, with nil for gaps, and say what they are in series:, as
    # [{label: "In"}, {label: "Out", color: "rest"}].
    #
    # color: is for every column without its own. axis: false leaves out the
    # amounts up the side, and max: makes room for at least that much, so that
    # charts beside each other can be on the same scale.
    module ColumnChart
      # In parts of 100: the space beside an item's columns, the gap between two
      # of them (less when there are many), and the least height one has, so that
      # a tiny amount can still be seen
      COLUMN_SPACE = 12
      COLUMN_GAP = 6
      SHORTEST_COLUMN = 1.5
      private_constant :COLUMN_SPACE, :COLUMN_GAP, :SHORTEST_COLUMN

      def column_chart(props)
        props = props.transform_keys(&:to_s)
        items = Chart.strings(props.delete("items"))
        series = props.delete("series")&.then { |given| Chart.strings(given) }
        color = props.delete("color") || 1
        scale = Chart.scale_for(items.flat_map { |item| Chart.values_of(item["value"]) }, max: props.delete("max"))
        zero = scale.down(0)
        # The same for every item, so that one without all of its numbers still lines up
        count = Chart.count_of(items, series)
        room = 100.0 - 2 * COLUMN_SPACE
        gap = [COLUMN_GAP, room / (3 * count)].min
        width = (room - gap * (count - 1)) / count
        color_of = ->(place) { (count > 1) ? Chart.series_color(series, place) : series&.dig(0, "color") || color }

        shapes = lambda do |item, _place|
          Chart.values_of(item["value"]).each_with_index.map do |value, i|
            next if !Chart.number?(value) || value.zero?
            height = [(scale.down(value.to_f) - zero).abs, SHORTEST_COLUMN].max
            Core.el("rect", {
              "class" => Core.merge_classes(
                "klods-column-chart__column",
                value.negative? ? "klods-column-chart__column--below" : nil,
                chart_color(item["color"] || color_of.call(i))
              ),
              "x" => Chart.percent(COLUMN_SPACE + i * (width + gap)),
              "y" => Chart.percent(value.negative? ? zero : zero - height),
              "width" => Chart.percent(width),
              "height" => Chart.percent(height)
            })
          end
        end
        swatch = lambda do |place|
          Core.el("rect", {
            "class" => Core.merge_classes("klods-chart__swatch", chart_color(color_of.call(place))),
            "width" => "100%", "height" => "100%"
          })
        end

        Chart.frame(
          base: "klods-chart klods-column-chart", props: props, items: items, series: series,
          scale: scale, shapes: shapes, swatch: swatch
        )
      end
    end
  end
end
