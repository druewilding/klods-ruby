require "spec_helper"

RSpec.describe "input_stack" do
  include Klods::Builders

  it "renders a group around its controls, matching klods-js" do
    html = input_stack({"aria-label": "Commit message"}, [
      input({placeholder: "Subject", "aria-label": "Subject"}),
      textarea({rows: 3})
    ]).to_s
    expect(html).to start_with('<div role="group" aria-label="Commit message" class="klods-input-stack">')
    expect(html).to include('<textarea rows="3" class="klods-textarea"></textarea></div>')
  end

  it "takes a role and classes of its own" do
    expect(input_stack({class: "x", role: "none"}, "a").to_s)
      .to eq('<div role="none" class="klods-input-stack x">a</div>')
  end

  it "takes children without props" do
    expect(input_stack("a").to_s).to eq('<div role="group" class="klods-input-stack">a</div>')
  end
end
