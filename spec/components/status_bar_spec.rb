require "spec_helper"

RSpec.describe "status_bar" do
  include Klods::Builders

  it "renders items, as buttons when asked, matching klods-js" do
    html = status_bar({class: "x"}, [
      status_bar_item({icon: "I", button: true, grow: true, title: "T"}, "Pulled"),
      status_bar_item("Ln 12")
    ]).to_s
    expect(html).to eq(
      '<div class="klods-status-bar x">' \
      '<button type="button" title="T" class="klods-status-bar__item klods-status-bar__item--button klods-status-bar__item--grow">' \
      '<span class="klods-status-bar__icon">I</span><span class="klods-status-bar__text">Pulled</span></button>' \
      '<span class="klods-status-bar__item"><span class="klods-status-bar__text">Ln 12</span></span></div>'
    )
  end

  it "puts a spinner before the text" do
    expect(status_bar_item({icon: spinner}, "Pushing…").to_s)
      .to include('<span class="klods-status-bar__icon"><span aria-hidden="true" class="klods-spinner"></span></span>')
  end

  it "escapes the text" do
    expect(status_bar_item("<b>").to_s).to include("&lt;b&gt;")
  end
end
