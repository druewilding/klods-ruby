require "spec_helper"

RSpec.describe "badge" do
  include Klods::Builders

  it "renders with no args" do
    expect(badge.to_s).to eq('<span class="klods-badge"></span>')
  end

  it "renders with children only" do
    expect(badge("New").to_s).to eq('<span class="klods-badge">New</span>')
  end

  it "renders a variant modifier" do
    expect(badge({variant: "success"}, "Done").to_s).to eq('<span class="klods-badge klods-badge--success">Done</span>')
  end

  it "does not add modifier class for default variant" do
    expect(badge({variant: "default"}, "X").to_s).not_to include("klods-badge--default")
  end

  it "renders danger variant" do
    expect(badge({variant: "danger"}, "!").to_s).to include("klods-badge--danger")
  end

  it "renders warning variant" do
    expect(badge({variant: "warning"}, "Pending").to_s).to include("klods-badge--warning")
  end

  it "renders info variant" do
    expect(badge({variant: "info"}, "Note").to_s).to include("klods-badge--info")
  end

  it "renders an outline, along with a variant" do
    expect(badge({outline: true}, "main").to_s).to eq('<span class="klods-badge klods-badge--outline">main</span>')
    expect(badge({variant: "accent", outline: true}, "main").to_s)
      .to eq('<span class="klods-badge klods-badge--accent klods-badge--outline">main</span>')
  end

  it "truncates long text, along with a variant and an outline" do
    expect(badge({variant: "accent", outline: true, truncate: true}, "main").to_s)
      .to eq('<span class="klods-badge klods-badge--accent klods-badge--outline klods-badge--truncate">main</span>')
  end

  it "leaves out outline and truncate when they're false" do
    expect(badge({outline: false, truncate: false}, "main").to_s).to eq('<span class="klods-badge">main</span>')
  end
end
