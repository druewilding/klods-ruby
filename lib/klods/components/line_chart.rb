module Klods
  module Components
    # A line through some numbers, with amounts up the side. The curve never goes
    # past the numbers. Pointing at the chart says how much there was, and so do
    # screen readers. Only the first and last labels are shown.
    #
    #   line_chart({
    #     label: "Balance",
    #     format: ->(n) { "€#{n}" },
    #     below_zero: "danger",
    #     items: [{label: "1 May", value: 320}, {label: "2 May", value: -40}, {label: "3 May", value: 95}]
    #   })
    #
    # items:, series:, color:, format:, axis: and max: are as for column_chart,
    # and one of the series can be dashed: true, for something to compare with.
    # below_zero: is another color for a single line where it's below 0. steps:
    # true goes straight up or down at each item, for a total that grows. min:
    # is where the chart starts, for numbers that are never near 0.
    module LineChart
      # How far below the line for 0 the color changes, so that a line resting on
      # it isn't in two colors
      LINE_JUST_BELOW = 1
      private_constant :LINE_JUST_BELOW

      def line_chart(props)
        props = props.transform_keys(&:to_s)
        items = Chart.strings(props.delete("items"))
        series = props.delete("series")&.then { |given| Chart.strings(given) }
        color = props.delete("color") || 1
        below_zero = props.delete("below_zero")
        steps = props.delete("steps")
        scale = Chart.scale_for(
          items.flat_map { |item| Chart.values_of(item["value"]) },
          min: props.delete("min"), max: props.delete("max")
        )
        count = Chart.count_of(items, series)
        dashed = ->(place) { series&.dig(place, "dashed") }
        color_of = lambda do |place, value = 0|
          next Chart.series_color(series, place) if count > 1
          (below_zero && value < 0) ? below_zero : series&.dig(0, "color") || color
        end
        path_class = lambda do |place, own_color|
          Core.merge_classes(
            "klods-line-chart__line",
            dashed.call(place) ? "klods-line-chart__line--dashed" : nil,
            chart_color(own_color)
          )
        end

        lines = Array.new(count) do |place|
          numbers = items.map { |item| Chart.values_of(item["value"])[place] }
          points = numbers.each_with_index.map do |one, i|
            [100.0 * (i + 0.5) / items.length, scale.down(one.to_f)] if Chart.number?(one)
          end
          last = dashed.call(place) ? nil : Chart.last_number(numbers)
          # The last one has a dot, and so does one with nothing on either side, which has no line
          dotted = numbers.each_index.map do |i|
            i == last || [(i > 0) ? numbers[i - 1] : nil, numbers[i + 1]].none? { |one| Chart.number?(one) }
          end
          {d: Chart.line_path(points, steps: steps), dotted: dotted}
        end
        draw = ->(place, own_color) { Core.el("path", {"class" => path_class.call(place, own_color), "d" => lines[place][:d]}) }

        # When 0 is above the chart, all of the line is below it
        behind = if count == 1 && below_zero && scale.lowest < 0 && scale.highest >= 0
          Chart.split_at(Chart.short(scale.down(0) + LINE_JUST_BELOW), draw.call(0, color_of.call(0)), draw.call(0, below_zero))
        else
          # The first line is on top
          lines.each_index.map { |i| lines[i][:d].empty? ? nil : draw.call(i, color_of.call(i, scale.highest)) }.reverse
        end
        shapes = lambda do |item, i|
          Chart.values_of(item["value"]).each_with_index.map do |one, place|
            next unless Chart.number?(one)
            shown = lines[place][:dotted][i] ? "klods-line-chart__dot--shown" : nil
            Chart.dot(scale.down(one.to_f), color_of.call(place, one), shown)
          end
        end
        swatch = lambda do |place|
          Core.el("line", {"class" => path_class.call(place, color_of.call(place)), "x1" => "0", "x2" => "100%", "y1" => "50%", "y2" => "50%"})
        end

        Chart.frame(
          base: "klods-chart klods-line-chart", props: props, items: items, series: series,
          scale: scale, shapes: shapes, swatch: swatch, behind: behind, only_ends: true
        )
      end
    end
  end
end
