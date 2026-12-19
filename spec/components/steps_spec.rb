require "spec_helper"

RSpec.describe "steps" do
  include Klods::Builders

  it "is an ordered list" do
    expect(steps([step("Cast on")]).to_s)
      .to eq('<ol class="klods-list klods-list--steps"><li class="klods-list__item"><span class="klods-list__content">Cast on</span></li></ol>')
  end

  it "can be flush" do
    expect(steps({flush: true}).to_s).to eq('<ol class="klods-list klods-list--steps klods-list--flush"></ol>')
  end
end

RSpec.describe "step" do
  include Klods::Builders

  it "says it's done to screen readers" do
    expect(step({done: true}, "Cast on").to_s)
      .to eq('<li class="klods-list__item klods-list__item--done"><span class="klods-list__content">Cast on</span><span class="klods-sr-only"> (done)</span></li>')
  end

  it "takes another word for done" do
    expect(step({done: true, done_label: "færdig"}, "Slå op").to_s).to include('<span class="klods-sr-only"> (færdig)</span>')
  end

  it "marks the current step with aria-current" do
    expect(step({current: true}, "Knit").to_s)
      .to eq('<li aria-current="step" class="klods-list__item klods-list__item--current"><span class="klods-list__content">Knit</span></li>')
  end

  it "is a link with an href, with aria-current on the link" do
    expect(step({href: "#knit", done: true, current: true}, "Knit").to_s)
      .to eq('<li class="klods-list__item klods-list__item--link klods-list__item--done klods-list__item--current"><a href="#knit" class="klods-list__link" aria-current="step"><span class="klods-list__content">Knit</span><span class="klods-sr-only"> (done)</span></a></li>')
  end

  it "is a button with an onclick" do
    expect(step({onclick: "jump(4)"}, "Bind off").to_s)
      .to eq('<li class="klods-list__item klods-list__item--link"><button type="button" class="klods-list__link" onclick="jump(4)"><span class="klods-list__content">Bind off</span></button></li>')
  end
end
