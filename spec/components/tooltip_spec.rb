require "spec_helper"

RSpec.describe "tooltip" do
  include Klods::Builders

  it "renders tooltip wrapper with tip content" do
    node = tooltip({tip: "More info"}, span("hover me"))
    html = node.to_s
    expect(html).to include("klods-tooltip")
    expect(html).to include('role="tooltip"')
    expect(html).to include("More info")
    expect(html).to include("hover me")
  end

  it "applies position modifier to the tip span" do
    node = tooltip({tip: "Below", position: "below"}, span("*"))
    expect(node.to_s).to include("klods-tooltip__tip--below")
  end

  it "defaults to above position" do
    node = tooltip({tip: "Hi"}, span("x"))
    expect(node.to_s).to include("klods-tooltip__tip--above")
  end

  it "links wrapper to tip via aria-describedby" do
    node = tooltip({tip: "Info"}, span("?"))
    html = node.to_s
    tip_id = html.match(/id="(klods-tip-[^"]+)"/)&.captures&.first
    expect(tip_id).not_to be_nil
    expect(html).to include(%(aria-describedby="#{tip_id}"))
  end

  it "describes the control itself, which the keyboard can reach already" do
    html = tooltip({tip: "Info"}, button({"aria-describedby": "help"}, "Save")).to_s
    expect(html).to start_with('<span class="klods-tooltip" onmouseenter=')
    expect(html).to include('<button type="button" aria-describedby="help klods-tip-1" class="klods-button">Save</button>')
    expect(html.scan("aria-describedby").length).to eq(1)
    expect(html).not_to include("tabindex")
  end

  it "lets the keyboard reach anything else" do
    ["?", span("?"), Klods::Core.raw("<b>?</b>"), [strong("a"), "<button>"]].each do |text|
      expect(tooltip({tip: "Info"}, text).to_s).to match(/\A<span class="klods-tooltip" aria-describedby="klods-tip-\d+" tabindex="0"/)
    end
    expect(tooltip({tip: "Info", tabindex: "-1"}, "?").to_s).to include('tabindex="-1"')
  end

  it "doesn't add a second stop for a control further in, or in HTML" do
    [span(button("Save")), ["Or ", button("Save")], Klods::Core.raw('<a href="/">Home</a>')].each do |inside|
      expect(tooltip({tip: "Info"}, inside).to_s).not_to include("tabindex")
    end
  end

  it "generates unique ids across multiple tooltips" do
    t1 = tooltip({tip: "A"}, span("1"))
    t2 = tooltip({tip: "B"}, span("2"))
    id1 = t1.to_s.match(/id="(klods-tip-[^"]+)"/)&.captures&.first
    id2 = t2.to_s.match(/id="(klods-tip-[^"]+)"/)&.captures&.first
    expect(id1).not_to eq(id2)
  end

  it "wires mouseenter and mouseleave to show and hide the tip" do
    html = tooltip({tip: "Info"}, span("?")).to_s
    expect(html).to include("onmouseenter=")
    expect(html).to include("onmouseleave=")
    expect(html).to include("data-open")
    expect(html).to include("querySelector('[role=tooltip]')")
  end

  it "wires focusin and focusout for keyboard accessibility" do
    html = tooltip({tip: "Info"}, span("?")).to_s
    expect(html).to include("onfocusin=")
    expect(html).to include("onfocusout=")
  end

  it "hides with a delay on mouseleave" do
    html = tooltip({tip: "Info"}, span("?")).to_s
    expect(html).to include("setTimeout")
  end
end
