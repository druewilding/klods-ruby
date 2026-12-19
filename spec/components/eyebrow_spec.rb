require "spec_helper"

RSpec.describe "eyebrow" do
  include Klods::Builders

  it "is a muted paragraph by default" do
    expect(eyebrow("Chapter 2").to_s).to eq('<p class="klods-eyebrow">Chapter 2</p>')
  end

  it "adds klods-eyebrow--accent for the accent variant" do
    expect(eyebrow({variant: "accent"}, "Cast on").to_s).to eq('<p class="klods-eyebrow klods-eyebrow--accent">Cast on</p>')
  end

  it "adds no class for the default variant" do
    expect(eyebrow({variant: "default"}, "Chapter 2").to_s).to eq('<p class="klods-eyebrow">Chapter 2</p>')
  end

  it "can be a heading, with the class on an h2" do
    expect(h2({class: "klods-eyebrow"}, "Techniques").to_s).to eq('<h2 class="klods-eyebrow">Techniques</h2>')
  end
end
