require "spec_helper"

RSpec.describe "chat" do
  include Klods::Builders

  it "is a list of bubbles and notes" do
    html = chat({class: "x"}, [chat_note("Today"), chat_bubble({name: "Ari"}, "Define cake.")]).to_s
    expect(html).to eq(
      '<ol role="list" class="klods-chat x"><li class="klods-chat__note">Today</li><li class="klods-chat__line">' \
      '<div class="klods-chat__name">Ari</div><div class="klods-chat__bubble">Define cake.</div></li></ol>'
    )
  end

  it "says what you said is yours, to screen readers" do
    expect(chat_bubble({you: true}, "Hi").to_s).to eq(
      '<li class="klods-chat__line klods-chat__line--you"><div class="klods-sr-only">You</div><div class="klods-chat__bubble">Hi</div></li>'
    )
    expect(chat_bubble({you: true, name: "Mig", name_hidden: false}, "Hej").to_s).to include('<div class="klods-chat__name">Mig</div>')
    expect(chat_bubble({name: "The app", name_hidden: true}, "Hi").to_s).to include('<div class="klods-sr-only">The app</div>')
  end

  it "has a picture, a footer and a color" do
    html = chat_bubble({name: "Ari", avatar: "🦊", footer: "10:02", color: 3}, "Hi").to_s
    expect(html).to start_with('<li class="klods-chat__line klods-chat__line--tinted klods-chart-color-3">')
    expect(html).to include('<div class="klods-chat__avatar" aria-hidden="true">🦊</div>')
    expect(html).to end_with('<div class="klods-chat__footer">10:02</div></li>')
    expect(chat_bubble({avatar: "🦊"}, "Hi").to_s).to include('<div class="klods-chat__avatar">🦊</div>')
  end

  it "has dots for someone who's still typing" do
    expect(typing_dots.to_s).to start_with('<span class="klods-typing-dots"><span class="klods-sr-only">Typing…</span>')
    expect(typing_dots.to_s.scan("klods-typing-dots__dot").length).to eq(3)
    expect(typing_dots({label: "Skriver…", id: "t"}).to_s).to include('id="t"', "Skriver…")
  end
end
