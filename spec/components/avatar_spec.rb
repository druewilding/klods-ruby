require "spec_helper"

RSpec.describe "avatar" do
  include Klods::Builders

  it "shows a picture first, then an emoji, then initials" do
    all = {src: "/ada.jpg", emoji: "🧶", name: "Ada Lovelace"}
    expect(avatar(all).to_s).to eq('<span class="klods-avatar"><img src="/ada.jpg" alt="Ada Lovelace" class="klods-avatar__img" /></span>')
    expect(avatar(all.except(:src)).to_s).to eq(
      '<span class="klods-avatar klods-avatar--emoji" role="img" aria-label="Ada Lovelace"><span aria-hidden="true">🧶</span></span>'
    )
    expect(avatar({name: "Ada Lovelace", size: "large"}).to_s).to eq(
      '<span class="klods-avatar klods-avatar--large klods-avatar--initials" role="img" aria-label="Ada Lovelace"><span aria-hidden="true">AL</span></span>'
    )
    expect(avatar.to_s).to include("<svg")
  end

  it "skips what's empty, such as a missing picture's address" do
    expect(avatar({src: "", emoji: "", name: "Ada"}).to_s).to include("klods-avatar--initials")
    expect(avatar({name: ""}).to_s).to include("<svg")
  end

  it "can have a chart color behind it" do
    expect(avatar({emoji: "🧶", color: 2}).to_s).to eq(
      '<span class="klods-avatar klods-avatar--emoji klods-avatar--tinted klods-chart-color-2"><span aria-hidden="true">🧶</span></span>'
    )
  end
end
