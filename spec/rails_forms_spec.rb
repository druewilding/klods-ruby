require "spec_helper"
require "action_view"

RSpec.describe Klods::RailsForms do
  let(:view) do
    Class.new(ActionView::Base) do
      include Klods::Builders
      include Klods::RailsForms
    end.new(ActionView::LookupContext.new([]), {}, nil)
  end
  let(:form) { ActionView::Helpers::FormBuilder.new(:cat, nil, view, {}) }

  it "leaves Rails' own form builder working" do
    expect(form.select(:name, [["Mog", "mog"]])).to eq('<select name="cat[name]" id="cat_name"><option value="mog">Mog</option></select>')
    expect(form.check_box(:fluffy)).to include('type="checkbox" value="1" name="cat[fluffy]"')
    expect(form.text_area(:about)).to include('<textarea name="cat[about]"')
  end

  it "works without a name for the form" do
    form = ActionView::Helpers::FormBuilder.new(nil, nil, view, {})
    expect(form.select(:name, ["Mog"])).to include('<select name="name"')
    expect(form.check_box(:fluffy)).to include('name="fluffy"')
  end

  it "still gives klods' own otherwise" do
    plain = Class.new { include Klods::Builders }.new
    [
      [:select, {name: "cat"}, [plain.option("Mog")]], [:select, [plain.option("Mog")]], [:select],
      [:checkbox, {label: "Fluffy", name: "fluffy"}], [:textarea, {name: "about"}, "Hi"], [:textarea, "Hi"]
    ].each do |call|
      expect(view.public_send(*call).to_s).to eq(plain.public_send(*call).to_s)
    end
  end
end
