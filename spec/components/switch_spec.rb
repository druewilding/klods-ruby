require "spec_helper"

RSpec.describe "switches" do
  include Klods::Builders

  it "has a switch that saves itself, as a submit button" do
    html = switch_button({label: "Weekly email", name: "weekly", value: "0", checked: true, reverse: true}).to_s
    expect(html).to eq(
      '<button type="submit" role="switch" aria-checked="true" name="weekly" value="0" class="klods-switch klods-switch--reverse">' \
      '<span class="klods-switch__track"></span><span class="klods-switch__label">Weekly email</span></button>'
    )
    expect(switch_button({label: "Weekly email"}).to_s).to include('aria-checked="false"')
  end

  it "sends false when that's what pressing it changes the setting to" do
    expect(switch_button({label: "A", name: "a", value: false, checked: true}).to_s).to include('name="a" value="false"')
    expect(switch_button({label: "A", name: "a", value: true}).to_s).to include('name="a" value="true"')
    expect(switch_input({label: "A", name: "a", value: false}).to_s).to include('name="a" value="false"')
  end

  it "describes a switch with its note, rather than making it part of its name" do
    words = '<span class="klods-switch__track"></span><span class="klods-switch__label">' \
      '<span id="klods-switch-weekly-email-label">Weekly email</span>' \
      '<span id="klods-switch-weekly-email-note" class="klods-switch__note">On Mondays</span></span>'
    aria = 'aria-labelledby="klods-switch-weekly-email-label" aria-describedby="klods-switch-weekly-email-note"'
    props = {label: "Weekly email", note: "On Mondays"}
    expect(switch_input(props).to_s).to eq(
      %(<label class="klods-switch"><input type="checkbox" class="klods-switch__input" role="switch" #{aria} />#{words}</label>)
    )
    expect(switch_button(props).to_s).to eq(
      %(<button type="submit" role="switch" aria-checked="false" #{aria} class="klods-switch">#{words}</button>)
    )
    expect(switch_button(props.merge(id: "w")).to_s).to include('aria-describedby="w-note"')
  end

  it "has no second line for an empty note" do
    [nil, "", [], [nil, ""]].each do |note|
      expect(switch_input({label: "A", note: note}).to_s).to eq(switch_input({label: "A"}).to_s)
    end
  end

  it "keeps the note's description when it's in a field with help" do
    html = field({label: "Email", help: "Once a week"}) { switch_input({label: "Weekly", note: "On Mondays"}) }.to_s
    expect(html).to include('aria-describedby="klods-switch-weekly-note klods-field-email-help"')
  end
end
