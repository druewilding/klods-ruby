require "spec_helper"
require "active_support/core_ext/string/output_safety"

RSpec.describe "empty_state" do
  include Klods::Builders

  it "has a picture, a heading, words and actions" do
    html = empty_state({picture: "🧶", heading: "No projects yet", actions: button("Add"), size: "small", class: "x"}, "What first?").to_s
    expect(html).to eq(
      '<div class="klods-empty-state klods-empty-state--small x"><div class="klods-empty-state__picture">' \
      '<span class="klods-empty-state__emoji" aria-hidden="true">🧶</span></div><div class="klods-empty-state__body">' \
      '<div class="klods-empty-state__heading">No projects yet</div><div class="klods-empty-state__text">What first?</div>' \
      '<div class="klods-empty-state__actions"><button type="button" class="klods-button">Add</button></div></div></div>'
    )
  end

  it "leaves out what it isn't given" do
    expect(empty_state("Nothing here").to_s).to eq(
      '<div class="klods-empty-state"><div class="klods-empty-state__body"><div class="klods-empty-state__text">Nothing here</div></div></div>'
    )
  end

  it "only treats plain text as an emoji" do
    [search_icon, raw("<svg></svg>"), "<svg></svg>".html_safe].each do |picture|
      html = empty_state({picture: picture}).to_s
      expect(html).to include("<svg")
      expect(html).not_to include("klods-empty-state__emoji")
    end
    expect(empty_state({picture: "<svg>"}).to_s).to include("&lt;svg&gt;")
  end
end
