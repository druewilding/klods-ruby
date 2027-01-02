require "spec_helper"

RSpec.describe "list + list_item" do
  include Klods::Builders

  it "has a quieter second line for a note" do
    expect(list_item({note: "4 balls"}, "Wool").to_s).to eq(
      '<li class="klods-list__item"><span class="klods-list__content">Wool<span class="klods-list__note">4 balls</span></span></li>'
    )
    expect(list_item({note: "4 balls", href: "/wool"}, "Wool").to_s).to include('<a href="/wool" class="klods-list__link"><span class="klods-list__content">')
  end

  it "renders a basic list" do
    node = list([list_item("One"), list_item("Two")])
    expect(node.to_s).to eq(
      '<ul class="klods-list">' \
      '<li class="klods-list__item">One</li>' \
      '<li class="klods-list__item">Two</li>' \
      "</ul>"
    )
  end

  it "renders list with flush modifier" do
    expect(list({flush: true}).to_s).to include("klods-list--flush")
  end

  it "renders list_item with href as a link row" do
    node = list_item({href: "/page"}, "Go")
    expect(node.to_s).to eq(
      '<li class="klods-list__item klods-list__item--link">' \
      '<a href="/page" class="klods-list__link">Go</a>' \
      "</li>"
    )
  end

  it "puts other attributes on the link, when there is one" do
    props = {id: "wool", class: "x", data: {turbo_frame: "_top"}}
    expect(list_item(props.merge(href: "/wool"), "Wool").to_s).to eq(
      '<li class="klods-list__item klods-list__item--link x">' \
      '<a href="/wool" class="klods-list__link" id="wool" data-turbo-frame="_top">Wool</a></li>'
    )
    expect(list_item(props, "Wool").to_s).to eq('<li id="wool" data-turbo-frame="_top" class="klods-list__item x">Wool</li>')
  end

  it "renders list_item with lead slot" do
    node = list_item({lead: badge("!")}, "Content")
    html = node.to_s
    expect(html).to include("klods-list__lead")
    expect(html).to include("klods-list__content")
  end

  it "renders list_item with trail slot" do
    node = list_item({trail: badge("→")}, "Content")
    html = node.to_s
    expect(html).to include("klods-list__content")
    expect(html).to include("klods-list__trail")
  end

  it "renders list_item with lead, content, and trail" do
    node = list_item({lead: badge("!"), trail: badge("→")}, "Middle")
    html = node.to_s
    expect(html).to include("klods-list__lead")
    expect(html).to include("klods-list__content")
    expect(html).to include("klods-list__trail")
  end

  it "renders a linked list_item with lead slot" do
    node = list_item({href: "/x", lead: badge("!")}, "Link")
    html = node.to_s
    expect(html).to include("klods-list__item--link")
    expect(html).to include("klods-list__lead")
    expect(html).to include("klods-list__link")
  end
end
