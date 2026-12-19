require "spec_helper"

RSpec.describe "spinner" do
  include Klods::Builders

  it "renders a spinner hidden from screen readers" do
    expect(spinner.to_s).to eq('<span aria-hidden="true" class="klods-spinner"></span>')
  end

  it "names it with label, matching klods-js" do
    expect(spinner({label: "Loading", class: "x", id: "s"}).to_s)
      .to eq('<span id="s" aria-label="Loading" role="img" class="klods-spinner x"></span>')
  end

  it "goes beside text" do
    expect(p([spinner, " Loading the files…"]).to_s)
      .to eq('<p><span aria-hidden="true" class="klods-spinner"></span> Loading the files…</p>')
  end
end
