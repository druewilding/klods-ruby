require "spec_helper"

RSpec.describe "copy_button" do
  include Klods::Builders

  it "copies some text with klods.js" do
    expect(copy_button({text: 'say "hi"', variant: "primary", size: "small"}, "Copy greeting").to_s).to eq(
      '<button type="button" data-copy-text="say &quot;hi&quot;" onclick="klods.copyText(this)" class="klods-button klods-button--primary klods-button--sm klods-copy-button">' \
      '<span class="klods-copy-button__label">Copy greeting</span>' \
      '<span class="klods-copy-button__copied" aria-hidden="true">Copied</span>' \
      '<span class="klods-copy-button__failed" aria-hidden="true">Couldn&#39;t copy</span></button>'
    )
  end

  it "copies from something on the page" do
    html = copy_button({from: "my-code"}).to_s
    expect(html).to include('data-copy-from="my-code"')
    expect(html).not_to include("data-copy-text")
    expect(html).to include(">Copy</span>")
    expect(html).to include("Selected, now copy it")
  end

  it "can be only an icon" do
    html = copy_button({text: "x", icon_only: true}).to_s
    expect(html).to include('aria-label="Copy"')
    expect(html).to include("klods-copy-button--icon")
    expect(html).to include("<svg")
    expect(html).to include('<span class="klods-sr-only">Copied</span>')
    expect(copy_button({text: "x", icon_only: true, "aria-label": "Copy command"}).to_s).to include('aria-label="Copy command"')
  end

  it "says it in other words" do
    html = copy_button({text: "x", copied_label: "Kopieret", failed_label: "Desværre"}, "Kopiér").to_s
    expect(html).to include(">Kopieret<", ">Desværre<", ">Kopiér<")
  end

  it "runs an onclick of your own first, and has none with nil" do
    html = copy_button({text: "x", onclick: "return mine()"}).to_s
    expect(html).to include('onclick="(function(event){return mine()}).call(this,event);klods.copyText(this)"')
    expect(copy_button({text: "x", onclick: nil}).to_s).not_to include("onclick")
  end
end
