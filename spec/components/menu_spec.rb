require "spec_helper"

RSpec.describe "menu" do
  include Klods::Builders

  it "renders items, shortcuts, separators and submenus, matching klods-js" do
    html = menu([
      menu_item({shortcut: "⌘X"}, "Cut"),
      menu_item({shortcut: "⌘V", disabled: true}, "Paste"),
      menu_separator,
      menu_item({submenu: true, class: "x"}, "Share")
    ]).to_s
    expect(html).to eq(
      '<div role="menu" class="klods-menu">' \
      '<button type="button" role="menuitem" class="klods-menu__item"><span class="klods-menu__label">Cut</span><span class="klods-menu__shortcut">⌘X</span></button>' \
      '<button type="button" role="menuitem" disabled class="klods-menu__item"><span class="klods-menu__label">Paste</span><span class="klods-menu__shortcut">⌘V</span></button>' \
      '<div role="separator" class="klods-menu__separator"></div>' \
      '<button type="button" role="menuitem" aria-haspopup="menu" aria-expanded="false" class="klods-menu__item x"><span class="klods-menu__label">Share</span><span class="klods-menu__arrow" aria-hidden="true">›</span></button>' \
      "</div>"
    )
  end

  it "keeps a separator's attributes where klods-js puts them" do
    expect(menu_separator({class: "x", id: "s"}).to_s)
      .to eq('<div role="separator" class="klods-menu__separator x" id="s"></div>')
  end

  it "takes a menu's props" do
    expect(menu({"aria-label": "File"}, []).to_s).to eq('<div role="menu" aria-label="File" class="klods-menu"></div>')
  end
end
