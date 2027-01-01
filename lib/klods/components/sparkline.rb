module Klods
  module Components
    # A tiny line that shows which way something is going, to go beside an
    # amount: sparkline({values: [3, 5, 4]}). 0 always has its place, so that a
    # small change doesn't look like a big one, and has a faint line when it's
    # crossed.
    #
    # values: are evenly spaced, with nil for gaps. label: describes the line for
    # screen readers, for when the words beside it don't say what matters.
    # color:, below_zero: and min: are as for line_chart.
    module Sparkline
      # Above and below, so that the line isn't cut off
      SPARKLINE_SPACE = 10
      # How far below 0 the color changes, so that a line resting on 0 isn't in
      # two colors. It's more than on a big chart, as this one isn't as high.
      SPARKLINE_JUST_BELOW = 5
      private_constant :SPARKLINE_SPACE, :SPARKLINE_JUST_BELOW

      def sparkline(props)
        props = props.transform_keys(&:to_s)
        values = props.delete("values") || []
        label = props.delete("label")
        color = props.delete("color") || 1
        below_zero = props.delete("below_zero")
        scale = Chart.scale_for(values, min: props.delete("min"))
        extra_class = props.delete("class")

        height = ->(value) { SPARKLINE_SPACE + scale.down(value.to_f, 50.0) * (100 - 2 * SPARKLINE_SPACE) / 100 }
        points = values.each_with_index.map do |value, i|
          [(values.length == 1) ? 50.0 : 100.0 * i / (values.length - 1), height.call(value)] if Chart.number?(value)
        end
        line = Chart.line_path(points)
        draw = ->(own_color) { Core.el("path", {"class" => Core.merge_classes("klods-sparkline__line", chart_color(own_color)), "d" => line}) }

        last = Chart.last_number(values)
        below = below_zero && scale.lowest < 0
        drawing = if last
          [
            if scale.lowest < 0 && scale.highest > 0
              Core.el("path", {"class" => "klods-sparkline__zero", "d" => "M 0 #{Chart.short(height.call(0))} H 100"})
            end,
            # When 0 is above the drawing, all of the line is below it
            if below && scale.highest >= 0
              Chart.split_at(Chart.short(height.call(0) + SPARKLINE_JUST_BELOW), draw.call(color), draw.call(below_zero))
            else
              draw.call(below ? below_zero : color)
            end,
            # A line without a length, as its round ends stay round when it's stretched
            Core.el("path", {
              "class" => Core.merge_classes("klods-sparkline__end", chart_color((below && values[last] < 0) ? below_zero : color)),
              "d" => "M #{points[last].map { |n| Chart.short(n) }.join(" ")} h 0"
            })
          ]
        end

        named = label.nil? ? {"aria-hidden" => "true"} : {"role" => "img", "aria-label" => label}
        attrs = {"viewBox" => "0 0 100 100", "preserveAspectRatio" => "none"}.merge(named).merge(props)
          .merge("class" => Core.merge_classes("klods-sparkline", extra_class))
        Core.el("svg", attrs, drawing)
      end
    end
  end
end
