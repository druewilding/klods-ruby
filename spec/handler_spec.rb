require "spec_helper"

RSpec.describe Klods::Handler do
  include Klods::Builders

  def without_inline_js
    Klods.inline_js = false
    yield.to_s
  ensure
    Klods.inline_js = true
  end

  it "writes JavaScript in the page unless told otherwise" do
    expect(Klods.inline_js).to be(true)
    expect(modal_close.to_s).to include(%(onclick="this.closest('dialog').close()"))
    expect(modal_close.to_s).not_to include("data-klods")
  end

  it "has a script that's up to date" do
    expect(File.read(Klods.script_path)).to eq(described_class.script),
      "Run `ruby -Ilib -rklods -e Klods::Handler.write_script`"
  end

  it "writes data attributes instead, each for something in the script" do
    html = without_inline_js do
      div([
        modal_trigger("Open"), modal_dismiss("Close"), modal_close, tabs([tab_panel({label: "A"}, "a")]), toast("Hi"),
        toast_trigger({message: "Hi"}, "Show"), clear_toasts_trigger("Clear"), copy_button({text: "a"}), bottom_nav_more,
        toolbar([toolbar_button({icon: "i", label: "Push"})]), tooltip({tip: "Tip"}, "?"), input({type: "color"})
      ])
    end
    expect(html).not_to match(/ on[a-z]+=/)
    used = html.scan(/ data-klods-(?!toast)(\w+)="([^"]*)"/)
    expect(used.map(&:first) - described_class::EVENTS).to be_empty
    expect(used.map(&:last).uniq).to match_array(described_class.all.keys)
  end

  it "has what a toast says in an attribute" do
    html = without_inline_js { toast_trigger({message: %("Hi" & bye), toast_variant: "info", duration: 0}, "Show") }
    expect(html).to include('data-klods-click="show-toast"')
    expect(html).to include('data-klods-toast="[&quot;\\&quot;Hi\\&quot; &amp; bye&quot;,&quot;klods-toast klods-toast--info&quot;,0]"')
  end

  it "steps aside for an onclick of your own, or none" do
    [{onclick: "mine()"}, {onclick: nil}].each do |props|
      [modal_close(props), modal_trigger(props, "Open"), bottom_nav_more(props)].each do |node|
        expect(without_inline_js { node }).not_to include("data-klods")
      end
    end
  end

  it "keeps one of your own beside klods' where both run" do
    html = without_inline_js { div([copy_button({text: "a", onclick: "mine()"}), toolbar({onkeydown: "mine()"}, []), input({type: "color", oninput: "mine()"})]) }
    expect(html).to include('onclick="mine()" data-klods-click="copy-text"')
    expect(html).to include('onkeydown="mine()" data-klods-keydown="toolbar-keys"')
    expect(html).to include('oninput="mine()" data-klods-input="show-hex"')
  end
end
