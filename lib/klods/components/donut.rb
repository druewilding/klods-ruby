require "cgi/escape"

module Klods
  module Components
    # One whole shared out into parts, as slices of a ring, biggest first. What
    # you put inside goes in the middle. Put a chart_list with the same items
    # beside it, in a chart_pair, so that it's in words too.
    #
    #   items = [{label: "Wool", value: 320, amount: "€320"}, {label: "Needles", value: 45, amount: "€45"}]
    #   chart_pair([
    #     donut({items: items}, stat({label: "Spent"}, "€365")),
    #     chart_list({items: items})
    #   ])
    #
    # label: describes the ring for screen readers, for when there's no list
    # beside it that says the same. An item's href: makes its slice a link, which
    # the list needs too, for anyone using a keyboard.
    module Donut
      def donut(props, children = nil, &block)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        items = Chart.strings(props.delete("items"))
        label = props.delete("label")
        extra_class = props.delete("class")
        slices = Ring.slices(items)

        # A long amount in a stat is written a little smaller, to fit
        long = Ring.amounts_in(children).any? { |amount| amount.length > 10 }
        cls = Core.merge_classes("klods-donut", long ? "klods-donut--long" : nil, extra_class)
        named = label.nil? ? {"aria-hidden" => "true"} : {"role" => "img", "aria-label" => label}
        Core.el("div", props.merge("class" => cls), [
          Core.el(
            "svg",
            {"viewBox" => "0 0 #{2 * Ring::CENTER} #{2 * Ring::CENTER}"}.merge(named).merge("class" => "klods-donut__ring"),
            slices.any? ? slices : Core.el("path", {"class" => "klods-donut__slice klods-donut__slice--empty", "d" => Ring.whole})
          ),
          children.nil? ? nil : Core.el("div", {"class" => "klods-donut__middle"}, children)
        ])
      end

      # The sums, kept apart so that views don't get these methods too
      module Ring
        # The ring is in a square of 200, and RADIUS is how far the middle of its
        # band is from the center. Gaps and slices are in parts of the whole. A
        # slice has at least LEAST_ROOM, gap and all, however little it is.
        CENTER = 100
        RADIUS = 84
        GAP = 0.004
        LEAST_ROOM = 0.006

        module_function

        # Clockwise from the top
        def point(turn)
          angle = turn * 2 * Math::PI
          [CENTER + RADIUS * Math.sin(angle), CENTER - RADIUS * Math.cos(angle)].map { |n| Chart.short(n, 3) }.join(" ")
        end

        def arc(to, long)
          "A #{RADIUS} #{RADIUS} 0 #{long ? 1 : 0} 1 #{point(to)}"
        end

        # An arc can't end where it started, so a whole ring is two halves
        def whole
          "M #{point(0)} #{arc(0.5, false)} #{arc(1, false)}"
        end

        # How much of the ring each slice gets. Tiny ones get enough to see and
        # point at, which the bigger ones make room for.
        def room_for(sizes)
          drawn = sizes.select(&:positive?)
          rooms = sizes.map { 0.0 }
          return rooms if drawn.empty?
          least = [LEAST_ROOM, 1.0 / drawn.length].min
          size_left = drawn.sum
          room_left = 1.0
          # Smallest first, so that what's left is shared out between bigger ones
          sizes.each_index.sort_by { |i| [sizes[i], i] }.each do |i|
            next if sizes[i].zero?
            rooms[i] = [least, room_left * sizes[i] / size_left].max
            room_left -= rooms[i]
            size_left -= sizes[i]
          end
          rooms
        end

        def slice_path(from, room)
          return whole if room == 1
          # With hundreds of slices, there's less room for gaps too
          length = [room - GAP, room / 3].max
          "M #{point(from)} #{arc(from + length, length > 0.5)}"
        end

        def slices(items)
          sizes = items.map { |item| (Chart.number?(item["value"]) && item["value"] > 0) ? item["value"].to_f : 0.0 }
          total = sizes.sum
          rooms = room_for(sizes)
          from = 0.0
          items.each_with_index.filter_map do |item, i|
            next if sizes[i].zero?
            rest = item.except("label", "value", "amount", "note", "href", "color", "class")
            href = item["href"]
            color = item["color"] || Chart.color_at(i)
            path = Core.el("path", (href ? {} : rest).merge(
              "class" => Core.merge_classes("klods-donut__slice", Chart.color_class(color), item["class"]),
              "d" => slice_path(from, rooms[i])
            ), Core.el("title", title(item, sizes[i] / total)))
            from += rooms[i]
            href ? Core.el("a", {"href" => href}.merge(rest).merge("tabindex" => "-1"), path) : path
          end
        end

        # What a slice says when you point at it, with its share, unless the
        # amount is one already
        def title(item, share)
          amount = item["amount"].nil? ? Chart.write(item["value"]) : item["amount"]
          words = "#{Chart.only_words(item["label"])}: #{Chart.only_words(amount)}"
          return Core.raw(words) if amount.to_s.include?("%")
          Core.raw("#{words} (#{(share < 0.01) ? "&lt;1%" : "#{(share * 100).round}%"})")
        end

        # The big amount of each stat in something, without its label. What came
        # from a block is HTML already, so there it's found in that.
        def amounts_in(child)
          case child
          when Array then child.flat_map { |one| amounts_in(one) }
          when RawHtml, String
            return [] unless child.is_a?(RawHtml) || Core.html?(child)
            child.to_s.scan(%r{class="klods-stat__value[^"]*">(.*?)</span></div>}m).map { |(html)| text_in(Core.raw(html)) }
          when Node
            return [text_in(child)] if Core.resolve_class(child.attrs["class"]).split.include?("klods-stat__value")
            child.children.flat_map { |one| amounts_in(one) }
          else []
          end
        end

        def text_in(child)
          case child
          when Array then child.map { |one| text_in(one) }.join
          when Node then text_in(child.children)
          when RawHtml then written(child.html)
          else Core.html?(child) ? written(child) : child.to_s
          end
        end

        # HTML as it's seen, as near as its length needs: &pound; is one letter
        def written(html)
          CGI.unescapeHTML(html.to_str.gsub(/<[^>]*>/, "")).gsub(/&\w+;/, "?").strip
        end
      end
      private_constant :Ring
    end
  end
end
