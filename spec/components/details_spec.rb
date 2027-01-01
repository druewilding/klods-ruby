require "spec_helper"

RSpec.describe "details" do
  include Klods::Builders

  it "starts open with the browser's own attribute" do
    expect(details({open: true}, summary("More")).to_s).to eq('<details open class="klods-details"><summary>More</summary></details>')
  end

  it "has quieter kinds" do
    expect(details({variant: "button"}, "x").to_s).to eq('<details class="klods-details klods-details--button">x</details>')
    expect(details({variant: :plain}, "x").to_s).to include("klods-details--plain")
    expect(details({variant: "default"}, "x").to_s).to eq('<details class="klods-details">x</details>')
  end
end
