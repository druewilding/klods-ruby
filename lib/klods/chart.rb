module Klods
  # What the charts share. The builders are in components/.
  module Chart
    # How far down a number is, out of 100. flat is where it is when there's
    # nothing to compare it with.
    Scale = Struct.new(:lowest, :highest) do
      def down(value, flat = 100.0)
        return flat if highest == lowest
        100.0 * (highest - value) / (highest - lowest)
      end
    end

    # The most gaps there can be between the amounts up the side
    GAPS = 5
    # Sums of fractions are never quite right: 0.3 / 0.1 is a little under 3
    NEARLY = 1e-9

    module_function

    def color_class(color)
      color.nil? ? nil : "klods-chart-color-#{color}"
    end

    # The color for the thing at this place in a chart, from 0. After seven,
    # they're all "rest".
    def color_at(place)
      (place < 7) ? place + 1 : "rest"
    end

    def number?(value)
      value.is_a?(Numeric) && value.real? && value.finite?
    end

    # A number the way people write it: 320, not 320.0 or 0.32e3. Anything else
    # is left as it is.
    def plain(value)
      return value unless number?(value)
      return value.to_i if value == value.to_i
      value.to_f
    end

    # A number in words, never like 5.0e-05. Anything else is left as it is.
    def write(value)
      return value unless number?(value)
      text = plain(value).to_s
      tiny = text.match(/\A(-?)(\d)\.(\d+)e-(\d+)\z/)
      return text unless tiny
      digits = (tiny[2] + tiny[3]).sub(/0+\z/, "")
      "#{tiny[1]}0.#{"0" * (tiny[4].to_i - 1)}#{digits}"
    end

    # Something as HTML with only words in it, for where tags wouldn't work.
    # What a Rails helper gives can have entities in it, like &pound;, which are
    # kept as they are.
    def only_words(value)
      return Core.escape_html(value.to_s) unless Core.html?(value)
      value.to_str.gsub(/<[^>]*>/, "").gsub("<", "&lt;").gsub(">", "&gt;")
    end

    # A number for an SVG, without a long tail
    def short(number, places = 2)
      plain(number.to_f.round(places))
    end

    def percent(number)
      "#{short(number)}%"
    end

    def values_of(value)
      value.is_a?(Array) ? value : [value]
    end

    # The place of the last one that has a number
    def last_number(values)
      values.rindex { |value| number?(value) }
    end

    def strings(items)
      (items || []).map { |item| item.transform_keys(&:to_s) }
    end

    def scale_for(values, min: nil, max: nil)
      min = (min || 0).to_f
      max = (max || 0).to_f
      numbers = values.select { |value| number?(value) }.map(&:to_f)
      # Without a max, nothing needs room above the numbers but 0 itself
      Scale.new([min, *numbers].min, [max.zero? ? min : max, *numbers].max)
    end

    # The round numbers to mark up the side of a chart, such as 0, 2000 and 4000
    def ticks_between(lowest, highest, whole_numbers)
      return [plain(lowest)] if highest == lowest
      size = (highest - lowest).to_f / GAPS
      tens = 10.0**Math.log10(size).floor
      step = [1, 2, 5, 10].map { |times| times * tens }.find { |one| one >= size * (1 - NEARLY) } || 10 * tens
      # There's no such thing as half a cat
      step = [1, step].max if whole_numbers
      first = (lowest / step - NEARLY).ceil
      last = (highest / step + NEARLY).floor
      (first..last).map { |i| plain(Kernel.format("%.11e", i * step).to_f) }
    end

    # A curve through some points that never goes higher or lower than the ones
    # on either side of it
    def curve(points)
      changes = points.each_cons(2).map { |(_, from), (_, to)| to - from }
      # Level where the line turns, and gentle everywhere else
      slopes = points.each_index.map do |i|
        before = (i > 0) ? changes[i - 1] : nil
        after = changes[i]
        next before || after || 0 if before.nil? || after.nil?
        (before * after > 0) ? 2 * before * after / (before + after) : 0
      end
      points.each_with_index.map do |(x, y), i|
        next "M #{short(x)} #{short(y)}" if i == 0
        from_x, from_y = points[i - 1]
        third = (x - from_x) / 3.0
        numbers = [from_x + third, from_y + slopes[i - 1] / 3.0, x - third, y - slopes[i] / 3.0, x, y]
        "C #{numbers.map { |number| short(number) }.join(" ")}"
      end.join(" ")
    end

    # Level until the next point, and then straight up or down to it
    def stepped(points)
      points.each_with_index.map { |(x, y), i| (i == 0) ? "M #{short(x)} #{short(y)}" : "H #{short(x)} V #{short(y)}" }.join(" ")
    end

    # A line through some points, in pieces where there are gaps (nil). One
    # point on its own is a dot.
    def line_path(points, steps: false)
      points.chunk { |point| point ? true : nil }.map do |_, piece|
        drawn = steps ? stepped(piece) : curve(piece)
        piece.one? ? "#{drawn} h 0" : drawn
      end.join(" ")
    end

    # Draws something in one color above a height, and in another below it. Each
    # is in a small <svg> that cuts it off there, which needs no ids.
    def split_at(height, above, below)
      # Past the edges, or the round ends of a line would be cut off too
      part = lambda do |y, tall, child|
        Core.el("svg", {
          "x" => -50, "y" => y, "width" => 200, "height" => tall,
          "viewBox" => "-50 #{y} 200 #{tall}", "preserveAspectRatio" => "none"
        }, child)
      end
      cut = short(height)
      [part.call(-50, short(cut + 50), above), part.call(cut, short(150 - cut), below)]
    end

    # How many numbers there are for each item: the most that any has, or one
    # for each of the series
    def count_of(items, series)
      [1, series&.length || 0, *items.map { |item| values_of(item["value"]).length }].max
    end

    # The color of one of the series, when there's more than one
    def series_color(series, place)
      series&.dig(place, "color") || color_at(place)
    end

    # A dot for an item at this height, in the middle of its box
    def dot(height, color, kind = nil)
      Core.el("circle", {
        "class" => Core.merge_classes("klods-line-chart__dot", kind, color_class(color)),
        "cx" => "50%", "cy" => percent(height), "r" => 5
      })
    end

    # The name of something, with all but its first letter in a piece of its
    # own, which goes when there's no room. How much room that is depends on the
    # longest name in the chart, so that they all shorten together.
    def shortening(label, longest)
      text = label.to_s
      # Only for words: "2" isn't short for 2026
      return label unless text.match?(/\A[\p{L}\p{M}]{2,}\z/)
      kind = if longest > 6
        "klods-chart__rest--long"
      elsif longest > 4
        "klods-chart__rest--medium"
      end
      [text[0], Core.el("span", {"class" => Core.merge_classes("klods-chart__rest", kind)}, text[1..])]
    end

    # What something says when you point at it, which screen readers read too
    def words_for(item, series, format)
      amount = item["amount"]
      amount = if amount.nil?
        values_of(item["value"]).each_with_index.filter_map { |one, i|
          [series&.dig(i, "label"), format.call(plain(one))].map { |words| only_words(words) }.reject(&:empty?).join(" ") if number?(one)
        }.join(", ")
      else
        only_words(amount)
      end
      name = item["name"].nil? ? item["label"] : item["name"]
      Core.raw([only_words(name), amount].reject(&:empty?).join(": "))
    end

    # A chart with its amounts up the side, its items side by side, and what
    # they're called underneath.
    #
    # props: has the chart's own label, format and axis, and the attributes for
    # the whole of it. behind: is drawn behind the items, in a box that's 100 by
    # 100. shapes: draws an item, in a box of its own, and swatch: shows the
    # color of one of the series. only_ends: names only the first and last item,
    # for when there are too many.
    def frame(base:, props:, items:, series:, scale:, shapes:, swatch:, behind: nil, only_ends: false)
      label = props.delete("label")
      format = props.delete("format") || ->(number) { write(number) }
      axis = props.delete("axis") != false
      extra_class = props.delete("class")

      numbers = items.flat_map { |item| values_of(item["value"]) }.select { |value| number?(value) }
      ticks = axis ? ticks_between(scale.lowest, scale.highest, numbers.all? { |one| one == one.to_i }) : []
      line = lambda do |value, kind = nil|
        Core.el("path", {"class" => Core.merge_classes("klods-chart__line", kind), "d" => "M 0 #{short(scale.down(value))} H 100"})
      end

      longest = items.map { |item| item["label"].to_s.length }.max || 0
      rows = items.each_with_index.map do |item, i|
        frame_item(item, i, count: items.length, longest: longest, named: !only_ends,
          words: words_for(item, series, format), shapes: shapes.call(item, i))
      end

      # Only for those that say what they are
      legend = (series || []).each_with_index.filter_map do |one, i|
        next if Core.empty?(one["label"])
        Core.el("li", [Core.el("svg", {"class" => "klods-chart__key", "aria-hidden" => "true"}, swatch.call(i)), one["label"]])
      end

      Core.el("div", props.merge("class" => Core.merge_classes(base, extra_class)), [
        legend.any? ? Core.el("ul", {"class" => "klods-chart__legend"}, legend) : nil,
        axis ? frame_axis(ticks, scale, format) : nil,
        Core.el("div", {"class" => "klods-chart__plot"}, [
          Core.el("svg", {
            "class" => "klods-chart__lines", "viewBox" => "0 0 100 100",
            "preserveAspectRatio" => "none", "aria-hidden" => "true"
          }, [
            ticks.reject(&:zero?).map { |tick| line.call(tick) },
            0.between?(scale.lowest, scale.highest) ? line.call(0, "klods-chart__line--zero") : nil,
            behind
          ]),
          Core.el("ul", {"class" => "klods-chart__items", "aria-label" => label}, rows),
          only_ends ? frame_ends(items) : nil
        ])
      ])
    end

    def frame_axis(ticks, scale, format)
      amounts = ticks.map { |tick| Core.raw(only_words(format.call(tick))) }
      Core.el("div", {"class" => "klods-chart__axis", "aria-hidden" => "true"}, [
        # As wide as the longest amount, thanks to these, which aren't shown
        amounts.map { |amount| Core.el("span", amount) },
        Core.el("svg", ticks.zip(amounts).map { |tick, amount|
          Core.el("text", {"x" => "100%", "y" => percent(scale.down(tick)), "dy" => "0.35em"}, amount)
        })
      ])
    end

    def frame_item(item, place, count:, longest:, named:, words:, shapes:)
      label, note, href, current, extra_class = item.values_at("label", "note", "href", "current", "class")
      rest = item.except("label", "name", "value", "amount", "color", "note", "href", "current", "class")
      # What you point at says it above the chart, where there's room for it
      across = (place + 0.5) / count
      side = if across < 1 / 3.0
        "klods-chart__words--start"
      elsif across > 2 / 3.0
        "klods-chart__words--end"
      end

      Core.el("li", (href ? {} : rest).merge("class" => extra_class),
        Core.el(href ? "a" : "div", (href ? {"href" => href}.merge(rest) : {}).merge(
          "class" => "klods-chart__item", "aria-current" => current ? "true" : nil
        ), [
          Core.el("svg", {"class" => "klods-chart__shapes", "aria-hidden" => "true"}, shapes),
          Core.el("span", {"class" => Core.merge_classes("klods-chart__words", side)}, words),
          if named && !(label.nil? && note.nil?)
            Core.el("span", {"class" => "klods-chart__label", "aria-hidden" => "true"}, [
              label.nil? ? nil : Core.el("span", {"class" => "klods-chart__name"}, shortening(label, longest)),
              note.nil? ? nil : Core.el("span", {"class" => "klods-chart__note"}, note)
            ])
          end
        ]))
    end

    def frame_ends(items)
      ends = (items.length > 1) ? [items.first, items.last] : items
      return if ends.all? { |item| item["label"].nil? }
      Core.el("div", {"class" => "klods-chart__ends", "aria-hidden" => "true"},
        ends.map { |item| Core.el("span", item["label"].to_s) })
    end
  end
end
