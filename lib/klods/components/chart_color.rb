module Klods
  module Components
    # The color something in a chart is drawn in: one of the theme's seven, 1 to
    # 7, "rest" for everything else together, or a status color ("success",
    # "warning", "danger" or "info") when it means something, like being over
    # budget. Say what it means in words too.
    module ChartColor
      # The class for a chart color, for pieces of your own:
      # box({class: chart_color(2)}) sets --klods-chart-color.
      def chart_color(color)
        Chart.color_class(color)
      end
    end
  end
end
