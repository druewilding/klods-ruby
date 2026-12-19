require "spec_helper"

RSpec.describe "toolbar" do
  include Klods::Builders

  # klods-js adds its key handling in JS, so its HTML has no onkeydown
  def without_keys(html) = html.sub(/ onkeydown="[^"]*"/, "")

  it "renders groups of buttons with one stop for Tab, matching klods-js" do
    html = toolbar({"aria-label": "Repo", class: "x"}, [
      toolbar_group(toolbar_button({icon: "I", label: "Open", title: "Open a folder"})),
      toolbar_group([
        toolbar_button({icon: "I", label: "Pull", disabled: true}),
        toolbar_button({icon: "I", label: "Push", count: 120, count_label: "120 to push", class: "y"}),
        toolbar_button({icon: "I", label: "Fetch", count: 3})
      ])
    ]).to_s
    expect(without_keys(html)).to eq(
      '<div role="toolbar" aria-label="Repo" class="klods-toolbar x"><div class="klods-toolbar__group">' \
      '<button type="button" title="Open a folder" class="klods-button klods-button--ghost klods-toolbar__button"><span class="klods-toolbar__icon">I</span><span class="klods-toolbar__label">Open</span></button>' \
      '</div><div class="klods-toolbar__group">' \
      '<button type="button" disabled class="klods-button klods-button--ghost klods-toolbar__button" tabindex="-1"><span class="klods-toolbar__icon">I</span><span class="klods-toolbar__label">Pull</span></button>' \
      '<button type="button" class="klods-button klods-button--ghost klods-toolbar__button y" tabindex="-1"><span class="klods-toolbar__icon">I<span class="klods-toolbar__count" aria-hidden="true">99+</span></span><span class="klods-toolbar__label">Push</span><span class="klods-sr-only"> (120 to push)</span></button>' \
      '<button type="button" class="klods-button klods-button--ghost klods-toolbar__button" tabindex="-1"><span class="klods-toolbar__icon">I<span class="klods-toolbar__count" aria-hidden="true">3</span></span><span class="klods-toolbar__label">Fetch</span><span class="klods-sr-only"> (3)</span></button>' \
      "</div></div>"
    )
  end

  it "starts at the first button that can be used, and leaves a tabindex you set alone" do
    html = toolbar([
      toolbar_button({icon: "I", label: "A", disabled: true}),
      toolbar_button({icon: "I", label: "B", tabindex: 0}),
      toolbar_button({icon: "I", label: "C"})
    ]).to_s
    expect(html).to include('<button type="button" disabled class="klods-button klods-button--ghost klods-toolbar__button" tabindex="-1">')
    expect(html).to include('<button type="button" tabindex="0" class="klods-button klods-button--ghost klods-toolbar__button">')
    expect(html).to include('<button type="button" class="klods-button klods-button--ghost klods-toolbar__button"><span class="klods-toolbar__icon">I</span><span class="klods-toolbar__label">C</span>')
  end

  it "moves between its buttons with the arrow keys, after your own onkeydown" do
    html = toolbar({onkeydown: "log(event)"}, []).to_s
    expect(html).to match(/onkeydown="log\(event\);var b=getComputedStyle\(this\)/)
  end

  it "shows no count for 0" do
    expect(toolbar_button({icon: "I", label: "Push", count: 0}).to_s).not_to include("klods-toolbar__count")
  end

  it "doesn't take a menu, which needs klods-js" do
    expect { toolbar_button({icon: "I", label: "Pull", menu: []}) }.to raise_error(ArgumentError, /klods-js/)
  end
end
