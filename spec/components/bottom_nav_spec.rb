require "spec_helper"

RSpec.describe "bottom_nav" do
  include Klods::Builders

  it "is named, and has links with an icon above their words" do
    html = bottom_nav({class: "x"}, bottom_nav_item({href: "/", icon: "I", active: true}, "Home")).to_s
    expect(html).to eq(
      '<nav aria-label="Main pages" class="klods-bottom-nav x">' \
      '<a aria-current="page" href="/" class="klods-bottom-nav__item klods-bottom-nav__item--active">' \
      '<span class="klods-bottom-nav__icon">I</span><span class="klods-bottom-nav__label">Home</span></a></nav>'
    )
  end

  it "has a button when there's no href" do
    expect(bottom_nav_item("Find").to_s).to eq(
      '<button type="button" class="klods-bottom-nav__item"><span class="klods-bottom-nav__label">Find</span></button>'
    )
  end

  it "has a More button that opens the sidebar with klods.js" do
    html = bottom_nav_more.to_s
    expect(html).to start_with('<button type="button" aria-label="More pages" aria-expanded="false" onclick="klods.toggleSidebar(this)" class="klods-bottom-nav__item">')
    expect(html).to include("<svg")
    expect(html).to include(">More</span>")
  end

  it "says so when the page you're on is only in the sidebar" do
    html = bottom_nav_more({active: true}, "Mere").to_s
    expect(html).to include('aria-current="true"')
    expect(html).to include("klods-bottom-nav__item--active")
    expect(html).not_to include("aria-label")
  end

  it "leaves the opening to you with an onclick of your own, or none" do
    expect(bottom_nav_more({onclick: "mine()"}).to_s).to include('onclick="mine()"')
    expect(bottom_nav_more({onclick: "mine()"}).to_s).not_to include("aria-expanded")
    expect(bottom_nav_more({onclick: nil}).to_s).to include('aria-expanded="false"')
    expect(bottom_nav_more({onclick: nil}).to_s).not_to include("onclick")
  end
end
