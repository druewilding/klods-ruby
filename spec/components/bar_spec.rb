require "spec_helper"
require "bigdecimal"

RSpec.describe "bars" do
  include Klods::Builders

  def widths(html) = html.scan(/bar__fill" width="([^"]+)"/).flatten

  it "draws a bar, with a mark" do
    expect(bar({value: 30, max: 50, color: 2, mark: 40, class: "x"}).to_s).to eq(
      '<svg aria-hidden="true" class="klods-bar klods-chart-color-2 x"><rect class="klods-bar__track" width="100%" height="100%"></rect>' \
      '<rect class="klods-bar__fill" width="60%" height="100%"></rect>' \
      '<rect class="klods-bar__mark" x="80%" y="-25%" width="2" height="150%"></rect></svg>'
    )
  end

  it "never goes off either end" do
    expect([-1, 0, 0.5, 2, nil, Float::NAN].map { |value| widths(bar({value: value}).to_s).first }).to eq(%w[0% 0% 50% 100% 0% 0%])
    expect(widths(bar({value: 1, max: 0}).to_s)).to eq(["0%"])
  end

  it "makes a list with a bar on each row, on the same scale" do
    html = bar_list({color: 4, items: [
      {label: "Wool", value: 320, amount: "€320", note: "4 payments", href: "/wool", "data-id": 1},
      {label: "Needles", value: 80, color: "danger", class: "mine", "data-id": 2}
    ]}).to_s
    expect(html).to start_with(
      '<ul class="klods-bar-list klods-chart-color-4"><li><a href="/wool" data-id="1" class="klods-bar-list__row">' \
      '<span class="klods-bar-list__label"><span class="klods-bar-list__name">Wool</span><span class="klods-bar-list__note">4 payments</span></span>' \
      '<span class="klods-bar-list__amount">€320</span>'
    )
    expect(html).to include('<li data-id="2" class="mine"><div class="klods-bar-list__row">')
    expect(html).to include('<span class="klods-bar-list__amount">80</span>')
    expect(widths(html)).to eq(%w[100% 25%])
  end

  it "makes room for a mark, or a max" do
    expect(widths(bar_list({items: [{label: "A", value: 50, mark: 100}]}).to_s)).to eq(["50%"])
    expect(widths(bar_list({max: 200, items: [{label: "A", value: 50}]}).to_s)).to eq(["25%"])
    expect(bar_list({items: []}).to_s).to eq('<ul class="klods-bar-list"></ul>')
  end

  it "writes amounts the way people do, and leaves what it's given alone" do
    items = [{label: "A", value: BigDecimal("320.00")}, {label: "B", value: 12.5}].each(&:freeze).freeze
    expect(bar_list({items: items}.freeze).to_s).to include(">320</span>", ">12.5</span>")
  end
end
