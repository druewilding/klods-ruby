require "spec_helper"

RSpec.describe "button" do
  include Klods::Builders

  it "defaults to type=button" do
    expect(button("Click").to_s).to include('type="button"')
  end

  it "renders with no args" do
    expect(button.to_s).to include("klods-button")
  end

  it "allows type override" do
    expect(button({type: "submit"}, "Go").to_s).to include('type="submit"')
  end

  it "renders primary variant" do
    expect(button({variant: "primary"}, "OK").to_s).to include("klods-button--primary")
  end

  it "renders danger variant" do
    expect(button({variant: "danger"}, "Delete").to_s).to include("klods-button--danger")
  end

  it "renders ghost variant" do
    expect(button({variant: "ghost"}, "Cancel").to_s).to include("klods-button--ghost")
  end

  it "does not add modifier for default variant" do
    expect(button({variant: "default"}, "OK").to_s).not_to include("klods-button--default")
  end

  it "renders as <a> when href is given" do
    html = button({href: "/path"}, "Go").to_s
    expect(html).to start_with("<a ")
    expect(html).to include('href="/path"')
    expect(html).to include("klods-button")
    expect(html).not_to include('type="button"')
  end

  it "renders as <a> with variant when href is given" do
    html = button({href: "/path", variant: "primary"}, "Go").to_s
    expect(html).to start_with("<a ")
    expect(html).to include("klods-button--primary")
  end

  it "renders button_group" do
    node = button_group([button("A"), button("B")])
    expect(node.to_s).to include("klods-button-group")
  end
end

RSpec.describe "button sizes and ghost danger" do
  include Klods::Builders

  it "adds klods-button--sm for small" do
    expect(button({size: "small"}, "Resume").to_s).to eq('<button type="button" class="klods-button klods-button--sm">Resume</button>')
  end

  it "adds klods-button--lg for large, alongside the variant" do
    expect(button({variant: "primary", size: "large"}, "Next").to_s)
      .to eq('<button type="button" class="klods-button klods-button--primary klods-button--lg">Next</button>')
  end

  it "adds no class for medium, the default" do
    expect(button({size: "medium"}, "Save").to_s).to eq('<button type="button" class="klods-button">Save</button>')
  end

  it "sizes a link button too" do
    expect(button({href: "#", size: "small"}, "More").to_s).to eq('<a href="#" class="klods-button klods-button--sm">More</a>')
  end

  it "adds both the ghost and danger classes for ghost-danger" do
    expect(button({variant: "ghost-danger"}, "Reset").to_s)
      .to eq('<button type="button" class="klods-button klods-button--ghost klods-button--danger">Reset</button>')
  end

  it "works with a size and as a link" do
    expect(button({href: "#", variant: "ghost-danger", size: "small"}, "Delete").to_s)
      .to eq('<a href="#" class="klods-button klods-button--ghost klods-button--danger klods-button--sm">Delete</a>')
  end
end
