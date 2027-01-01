require "spec_helper"

RSpec.describe "pagination" do
  include Klods::Builders

  it "links to the pages before and after" do
    expect(pagination({previous: "?page=1", next: "?page=3"}, "Page 2 of 5").to_s).to eq(
      '<nav aria-label="Pages" class="klods-pagination">' \
      '<a rel="prev" href="?page=1" class="klods-button klods-button--sm klods-pagination__previous">Previous</a>' \
      '<span class="klods-pagination__current">Page 2 of 5</span>' \
      '<a rel="next" href="?page=3" class="klods-button klods-button--sm klods-pagination__next">Next</a></nav>'
    )
  end

  it "leaves out a link there's no page for" do
    expect(pagination({previous: nil, next: ""}).to_s).to eq('<nav aria-label="Pages" class="klods-pagination"></nav>')
  end

  it "has a button, not a link to nowhere, when the href is nil" do
    html = '<button type="button" id="n" class="klods-button klods-button--sm klods-pagination__next">Next</button>'
    expect(pagination({next: {href: nil, id: "n"}}).to_s).to include(html)
    expect(button({href: nil}, "Go").to_s).to eq('<button type="button" class="klods-button">Go</button>')
  end

  it "takes attributes and other words" do
    html = pagination({previous: {href: "/older", rel: "next", class: "x"}, previous_label: "Older", next: {id: "n"}, next_label: "Newer", "aria-label": "Months"}).to_s
    expect(html).to start_with('<nav aria-label="Months"')
    expect(html).to include('<a rel="next" href="/older" class="klods-button klods-button--sm klods-pagination__previous x">Older</a>')
    expect(html).to include('<button type="button" id="n" class="klods-button klods-button--sm klods-pagination__next">Newer</button>')
  end
end
