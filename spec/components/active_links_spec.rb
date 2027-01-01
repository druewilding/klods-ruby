require "spec_helper"

RSpec.describe "active links" do
  include Klods::Builders

  %i[nav_link toc_link segmented_link bottom_nav_item].each do |name|
    it "tells screen readers which #{name} is the current one" do
      expect(public_send(name, {href: "/", active: true}, "A").to_s).to include('aria-current="page"')
      expect(public_send(name, {href: "#", active: true}, "A").to_s).to include('aria-current="page"')
      expect(public_send(name, {href: "#part", active: true}, "A").to_s).to include('aria-current="location"')
      expect(public_send(name, {"href" => "/", "active" => true}, "A").to_s).to include('aria-current="page"')
      expect(public_send(name, {href: "/", active: false}, "A").to_s).not_to include("aria-current")
    end

    it "keeps an aria-current of your own on #{name}" do
      html = public_send(name, {href: "/", active: true, "aria-current": "step"}, "A").to_s
      expect(html.scan(/aria-current="\w+"/)).to eq(['aria-current="step"'])
      expect(public_send(name, {href: "/", active: true, aria: {current: "step"}}, "A").to_s).to include('aria-current="step"')
    end
  end

  it "makes a segmented control of links" do
    html = segmented_nav({"aria-label": "Period"}, [segmented_link({href: "/w", active: true}, "Week"), segmented_link({href: "/m"}, "Month")]).to_s
    expect(html).to eq(
      '<nav aria-label="Period" class="klods-segmented">' \
      '<a aria-current="page" href="/w" class="klods-segmented__option klods-segmented__option--active">Week</a>' \
      '<a href="/m" class="klods-segmented__option">Month</a></nav>'
    )
  end
end
