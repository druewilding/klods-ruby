require "spec_helper"

RSpec.describe "progress" do
  include Klods::Builders

  it "renders a progress element with no value, so it's indeterminate" do
    expect(progress.to_s).to eq('<progress class="klods-progress"></progress>')
  end

  it "sets value, max and the label" do
    expect(progress({value: 4, max: 70, label: "Step 4 of 70"}).to_s)
      .to eq('<progress value="4" max="70" aria-label="Step 4 of 70" class="klods-progress"></progress>')
  end

  it "keeps a value of 0" do
    expect(progress({value: 0}).to_s).to eq('<progress value="0" class="klods-progress"></progress>')
  end

  it "adds the variant's class, except for default" do
    expect(progress({variant: "success", value: 1}).to_s)
      .to eq('<progress value="1" class="klods-progress klods-progress--success"></progress>')
    expect(progress({variant: "default"}).to_s).to eq('<progress class="klods-progress"></progress>')
  end

  it "keeps extra classes, attributes and fallback text" do
    expect(progress({class: "x", id: "p", value: 0.4}, "40%").to_s)
      .to eq('<progress id="p" value="0.4" class="klods-progress x">40%</progress>')
  end
end
