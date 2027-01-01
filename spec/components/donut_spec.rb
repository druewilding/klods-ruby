require "spec_helper"

RSpec.describe "donut" do
  include Klods::Builders

  def titles(html) = html.scan(%r{<title>([^<]*)</title>}).flatten

  def items(*values) = values.map.with_index { |value, i| {label: "L#{i}", value: value} }

  it "draws a slice for each, with its share" do
    html = donut({items: items(3, 1, 0, nil, -2), class: "x"}, stat("4")).to_s
    expect(html).to eq(
      '<div class="klods-donut x"><svg viewBox="0 0 200 200" aria-hidden="true" class="klods-donut__ring">' \
      '<path class="klods-donut__slice klods-chart-color-1" d="M 100 16 A 84 84 0 1 1 16.027 102.111"><title>L0: 3 (75%)</title></path>' \
      '<path class="klods-donut__slice klods-chart-color-2" d="M 16 100 A 84 84 0 0 1 97.889 16.027"><title>L1: 1 (25%)</title></path>' \
      '</svg><div class="klods-donut__middle"><div class="klods-stat"><span class="klods-stat__value">4</span></div></div></div>'
    )
  end

  it "draws a whole ring for only one, and a faint one for nothing" do
    whole = 'd="M 100 16 A 84 84 0 0 1 100 184 A 84 84 0 0 1 100 16"'
    expect(donut({items: items(5)}).to_s).to include(whole)
    expect(donut({items: items(0)}).to_s).to include(%(<path class="klods-donut__slice klods-donut__slice--empty" #{whole}></path>))
    expect(donut({items: []}).to_s).to include("klods-donut__slice--empty")
  end

  it "has slices that are links, for people who point" do
    html = donut({label: "Spending", items: [{label: "Wool", value: 1, href: "/wool", "data-id": 1}, {label: "Tea", value: 1, amount: "50%"}]}).to_s
    expect(html).to include('role="img" aria-label="Spending"')
    expect(html).to include('<a href="/wool" data-id="1" tabindex="-1"><path class="klods-donut__slice klods-chart-color-1"')
    expect(titles(html)).to eq(["Wool: 1 (50%)", "Tea: 50%"])
  end

  it "says when a share is tiny, and still draws it" do
    html = donut({items: items(10_000, 1)}).to_s
    expect(titles(html)).to eq(["L0: 10000 (100%)", "L1: 1 (&lt;1%)"])
    expect(html).not_to include("NaN")
  end

  it "writes a long amount in the middle smaller, but not for a long label" do
    expect(donut({items: items(1)}, stat({label: "A very long label"}, "€12")).to_s).not_to include("klods-donut--long")
    expect(donut({items: items(1)}, stat(["€1,234", numeric(",567.00")])).to_s).to include("klods-donut--long")
  end

  it "finds the amount in a block's HTML too" do
    long = '<div class="klods-stat"><span class="klods-stat__value"><span class="klods-numeric">€1,234,567</span>.00</span></div>'
    short = '<div class="klods-stat"><span class="klods-stat__label">A very long label</span><span class="klods-stat__value">&lt;&amp;&gt;</span></div>'
    expect(donut({items: items(1)}, raw(long)).to_s).to include("klods-donut--long")
    expect(donut({items: items(1)}, raw(short)).to_s).not_to include("klods-donut--long")
  end

  it "has a list of the same, in the same colors" do
    html = chart_pair([chart_list({items: [{label: "Wool", value: 3.0, note: "x", href: "/wool"}, {label: "Tea", value: 1, amount: "€1", color: "rest"}]})]).to_s
    expect(html).to eq(
      '<div class="klods-chart-pair"><ul class="klods-chart-list"><li><a href="/wool" class="klods-chart-list__row">' \
      '<span class="klods-chart-list__key klods-chart-color-1"></span><span class="klods-chart-list__label">' \
      '<span class="klods-chart-list__name">Wool</span><span class="klods-chart-list__note">x</span></span><span class="klods-chart-list__amount">3</span></a></li>' \
      '<li><div class="klods-chart-list__row"><span class="klods-chart-list__key klods-chart-color-rest"></span><span class="klods-chart-list__label">' \
      '<span class="klods-chart-list__name">Tea</span></span><span class="klods-chart-list__amount">€1</span></div></li></ul></div>'
    )
  end

  it "has a class for each chart color" do
    expect(chart_color(2)).to eq("klods-chart-color-2")
    expect(chart_color(:rest)).to eq("klods-chart-color-rest")
    expect(chart_color(nil)).to be_nil
  end
end
