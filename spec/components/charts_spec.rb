require "spec_helper"
require "bigdecimal"
require "active_support/core_ext/string/output_safety"

RSpec.describe "charts" do
  include Klods::Builders

  def items(*values) = values.map.with_index { |value, i| {label: "L#{i}", value: value} }

  def words(html) = html.scan(/klods-chart__words[^>]*>([^<]*)</).flatten

  def amounts(html) = html.scan(/<text[^>]*>([^<]*)</).flatten

  def colors(html) = html.scan(/klods-chart-color-(\w+)/).flatten

  # [y, width, height] of each column
  def columns(html)
    html.scan(/<rect class="klods-column-chart[^>]* y="([^"]+)%" width="([^"]+)%" height="([^"]+)%"/).map { |found| found.map(&:to_f) }
  end

  describe "amounts up the side" do
    it "are round numbers" do
      expect(Klods::Chart.ticks_between(0, 1890, true)).to eq([0, 500, 1000, 1500])
      expect(Klods::Chart.ticks_between(-60, 150, true)).to eq([-50, 0, 50, 100, 150])
      expect(Klods::Chart.ticks_between(0, 0.3, false)).to eq([0, 0.1, 0.2, 0.3])
      expect(Klods::Chart.ticks_between(0, 1.1, false)).to eq([0, 0.5, 1])
      expect(Klods::Chart.ticks_between(0, 2, true)).to eq([0, 1, 2])
    end

    it "are written by format, which gets whole numbers without a .0" do
      html = column_chart({items: items(20.0), format: ->(n) { "€#{n}" }}).to_s
      expect(amounts(html)).to eq(%w[€0 €5 €10 €15 €20])
      expect(words(html)).to eq(["L0: €20"])
      expect(words(column_chart({items: items(BigDecimal("12.50"))}).to_s)).to eq(["L0: 12.5"])
    end

    it "are never written like 1.0e-05" do
      html = column_chart({items: items(0.00005)}).to_s
      expect(amounts(html)).to eq(%w[0 0.00001 0.00002 0.00003 0.00004 0.00005])
      expect(words(html)).to eq(["L0: 0.00005"])
      expect(Klods::Chart.write(-1.25e-7)).to eq("-0.000000125")
      expect(bar_list({items: items(0.00005)}).to_s).to include(">0.00005</span>")
    end

    it "keep the entities a Rails helper gives, without its tags" do
      format = ->(n) { "<b>&pound;#{n}</b>".html_safe }
      html = column_chart({items: [{label: "A & B", value: 1}], format: format}).to_s
      expect(words(html)).to eq(["A &amp; B: &pound;1"])
      expect(amounts(html)).to eq(["&pound;0", "&pound;1"])
      expect(words(column_chart({items: items(1), format: ->(n) { "<b>#{n}" }}).to_s)).to eq(["L0: &lt;b&gt;1"])
      expect(donut({items: [{label: "A", value: 1, amount: "&pound;1".html_safe}]}).to_s).to include("<title>A: &pound;1 (100%)</title>")
    end

    it "can be left out" do
      html = column_chart({items: items(20), axis: false}).to_s
      expect(html).not_to include("klods-chart__axis")
      expect(html.scan(/klods-chart__line[ "]/).length).to eq(1)
    end
  end

  describe "column_chart" do
    it "draws columns up from nothing and down from it" do
      html = column_chart({items: items(75, -25, 0, nil)}).to_s
      expect(columns(html)).to eq([[0, 76, 75], [75, 76, 25]])
      expect(html.scan("__column--below").length).to eq(1)
    end

    it "still shows a tiny amount, and copes with nothing" do
      expect(columns(column_chart({items: items(1e6, 1, Float::NAN)}).to_s).map(&:last)).to eq([100, 1.5])
      expect(column_chart({items: []}).to_s).not_to include("NaN")
      expect(column_chart({items: items(0, 0)}).to_s).not_to include("NaN")
    end

    it "makes room for max" do
      expect(columns(column_chart({max: 200, items: items(50)}).to_s)).to eq([[75, 76, 25]])
    end

    it "puts several side by side, with what they are" do
      html = column_chart({
        series: [{label: "In"}, {label: "Out", color: "rest"}],
        items: [{label: "May", value: [4, 2]}, {label: "Jun", value: [3, nil]}]
      }).to_s
      expect(columns(html).map { |column| column[1] }).to eq([35, 35, 35])
      expect(words(html)).to eq(["May: In 4, Out 2", "Jun: In 3"])
      expect(colors(html)).to eq(%w[1 rest 1 rest 1])
      expect(html).to include('<ul class="klods-chart__legend"><li><svg class="klods-chart__key"')
    end

    it "only has a legend for series with a label" do
      legends = lambda do |series|
        %i[column_chart line_chart].map do |chart|
          html = public_send(chart, {series: series, items: [{label: "May", value: [4, 2]}]}).to_s
          [html[%r{<ul class="klods-chart__legend">.*?</ul>}], words(html).first]
        end
      end
      [[], [{color: 2}, {color: "rest"}], [{label: ""}, {}]].each do |series|
        expect(legends.call(series)).to all eq([nil, "May: 4, 2"])
      end
      legends.call([{}, {label: "Out", color: "rest"}]).each do |list, said|
        expect(list.scan("<li>").length).to eq(1)
        expect(list).to include("klods-chart-color-rest", "Out</li>")
        expect(said).to eq("May: 4, Out 2")
      end
    end

    it "can have links, one that's shown, notes and colors" do
      html = column_chart({label: "Spending", id: "c", items: [
        {label: "Jan", name: "January", note: 2026, value: 3, amount: "€3", href: "/jan", current: true, "data-id": 1},
        {label: "Feb", value: 2, color: "danger"}
      ]}).to_s
      expect(html).to start_with('<div id="c" class="klods-chart klods-column-chart">')
      expect(html).to include('<ul class="klods-chart__items" aria-label="Spending">')
      expect(html).to include('<li><a href="/jan" data-id="1" class="klods-chart__item" aria-current="true">')
      expect(html).to include('<span class="klods-chart__note">2026</span>')
      expect(colors(html)).to eq(%w[1 danger])
      expect(words(html)).to eq(["January: €3", "Feb: 2"])
    end

    it "shortens names, but not numbers" do
      label = ->(text) { column_chart({items: [{label: text, value: 1}]}).to_s }
      expect(label.call("Jan")).to include('J<span class="klods-chart__rest">an</span>')
      expect(label.call("Søndag")).to include('S<span class="klods-chart__rest klods-chart__rest--medium">øndag</span>')
      expect(label.call("January")).to include("klods-chart__rest--long")
      expect(label.call(2026)).to include('<span class="klods-chart__name">2026</span>')
    end
  end

  describe "line_chart" do
    def paths(html) = html.scan(/<path class="klods-line-chart__line[^>]* d="([^"]*)"/).flatten

    it "draws a curve that never goes past the numbers, and names both ends" do
      html = line_chart({items: items(0, 10, 10)}).to_s
      expect(paths(html)).to eq(["M 16.67 100 C 27.78 66.67 38.89 0 50 0 C 61.11 0 72.22 0 83.33 0"])
      expect(html).to include('<div class="klods-chart__ends" aria-hidden="true"><span>L0</span><span>L2</span></div>')
      expect(html.scan("dot--shown").length).to eq(1)
    end

    it "goes straight up with steps, and has gaps" do
      expect(paths(line_chart({steps: true, items: items(0, 10)}).to_s)).to eq(["M 25 100 H 75 V 0"])
      expect(paths(line_chart({items: items(10, nil, 10)}).to_s)).to eq(["M 16.67 0 h 0 M 83.33 0 h 0"])
    end

    it "changes color below 0, without ids" do
      html = line_chart({below_zero: "danger", items: items(10, -10)}).to_s
      expect(html).to include('viewBox="-50 -50 200 101"', 'viewBox="-50 51 200 99"')
      expect(html).not_to include(" id=")
      expect(colors(html)).to eq(%w[1 danger 1 danger])
    end

    it "has dashed lines to compare with, and a start of its own" do
      html = line_chart({series: [{label: "Now"}, {label: "Usual", dashed: true}], items: [{label: "a", value: [1, 2]}, {label: "b", value: [2, 2]}]}).to_s
      expect(html.scan("klods-line-chart__line--dashed").length).to eq(2)
      expect(amounts(line_chart({min: 150, items: items(150, 183)}).to_s)).to eq(%w[150 160 170 180])
    end
  end

  describe "sparkline" do
    it "draws a tiny line with a dot at its end" do
      expect(sparkline({values: [0, 10], class: "x"}).to_s).to eq(
        '<svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true" class="klods-sparkline x">' \
        '<path class="klods-sparkline__line klods-chart-color-1" d="M 0 90 C 33.33 63.33 66.67 36.67 100 10"></path>' \
        '<path class="klods-sparkline__end klods-chart-color-1" d="M 100 10 h 0"></path></svg>'
      )
    end

    it "can be described, and cross 0" do
      html = sparkline({values: [5, nil, -5], label: "Going down", below_zero: "danger"}).to_s
      expect(html).to include('role="img" aria-label="Going down"', "klods-sparkline__zero", "klods-sparkline__end klods-chart-color-danger")
    end

    it "is empty without numbers" do
      expect(sparkline({values: [nil]}).to_s).to end_with('class="klods-sparkline"></svg>')
    end
  end
end
