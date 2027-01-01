require "spec_helper"

RSpec.describe "stat and numeric" do
  include Klods::Builders

  it "puts a small label above a big number" do
    expect(stat({label: "Left", variant: "danger", id: "s", class: "x"}, "€3").to_s).to eq(
      '<div id="s" class="klods-stat x"><span class="klods-stat__label">Left</span>' \
      '<span class="klods-stat__value klods-text-danger">€3</span></div>'
    )
    expect(stat("€3").to_s).to eq('<div class="klods-stat"><span class="klods-stat__value">€3</span></div>')
  end

  it "lines numbers up, in a status color if you like" do
    expect(numeric("12").to_s).to eq('<span class="klods-numeric">12</span>')
    expect(numeric({variant: "success"}, "+12").to_s).to eq('<span class="klods-numeric klods-text-success">+12</span>')
    expect(numeric({variant: "default"}, "12").to_s).to eq('<span class="klods-numeric">12</span>')
  end

  it "lines up numbers in tables" do
    expect(th({numeric: true}, "Amount").to_s).to eq('<th class="klods-numeric">Amount</th>')
    expect(td({numeric: true, class: "x"}, "12").to_s).to eq('<td class="klods-numeric x">12</td>')
    expect(td("12").to_s).to eq("<td>12</td>")
  end
end
