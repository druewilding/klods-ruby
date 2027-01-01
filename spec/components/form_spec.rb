require "spec_helper"

RSpec.describe "form components" do
  include Klods::Builders

  it "groups options in a select" do
    html = select(optgroup({label: "Nordic"}, [option("Denmark"), option("Norway")])).to_s
    expect(html).to include('<optgroup label="Nordic"><option>Denmark</option><option>Norway</option></optgroup>')
  end

  describe "form" do
    it "renders a klods-form element" do
      expect(form.to_s).to include("klods-form")
      expect(form.to_s).to start_with("<form")
    end
  end

  describe "field" do
    it "renders label and input" do
      node = field({label: "Email", required: true}) { |id| input(id: id, type: "email") }
      html = node.to_s
      expect(html).to include("klods-field")
      expect(html).to include("klods-label--required")
      expect(html).to include('type="email"')
      expect(html).to include("<label")
    end

    it "wires aria-invalid and aria-describedby when error is present" do
      node = field({label: "Name", error: "Required"}) { |id| input(id: id, type: "text") }
      html = node.to_s
      expect(html).to include('aria-invalid="true"')
      expect(html).to include("aria-describedby")
      expect(html).to include("klods-field--invalid")
      expect(html).to include("klods-error")
    end

    it "renders help text when provided" do
      node = field({label: "Bio", help: "Max 200 chars"}) { |id| textarea(id: id) }
      expect(node.to_s).to include("klods-help")
      expect(node.to_s).to include("Max 200 chars")
    end

    it "uses an id of your own for the label, the control and the help text" do
      html = field({label: "Email", id: "billing-email", help: "For receipts."}) { |id| input(id: id) }.to_s
      expect(html).to include('for="billing-email"', '<input id="billing-email"', 'aria-describedby="billing-email-help"', '<p id="billing-email-help"')
      expect(html).not_to include("klods-field-email")
    end

    it "links label for to input id" do
      node = field({label: "Username"}) { |id| input(id: id) }
      html = node.to_s
      id_match = html.match(/id="([^"]+)"/)&.captures&.first
      expect(html).to include(%(for="#{id_match}"))
    end
  end

  describe "input" do
    it "renders a text input" do
      expect(input(type: "text").to_s).to include('type="text"')
      expect(input(type: "text").to_s).to include("klods-input")
    end

    it "renders a range input with output" do
      html = input(type: "range", value: "30").to_s
      expect(html).to include("klods-input--range")
      expect(html).to include("<output")
      expect(html).to include("30")
    end

    it "renders a color input with a hex text field" do
      html = input(type: "color", value: "#ff0000").to_s
      expect(html).to include("klods-input--color")
      expect(html).to include('type="color"')
      expect(html).to include('class="klods-color-hex"')
      expect(html).to include('value="#ff0000"')
      expect(html).not_to include("<output")
    end

    it "wires inline oninput handlers so picker and hex field stay in sync" do
      html = input(type: "color", value: "#ff0000").to_s
      expect(html).to include("klods-color-hex")
      expect(html).to include("closest('.klods-input--color')")
    end

    it "appends a user-provided oninput to the color picker handler" do
      html = input(type: "color", value: "#ff0000", oninput: "myHandler()").to_s
      expect(html).to include("myHandler()")
      expect(html).to include("klods-color-hex")
    end
  end

  describe "select" do
    it "wraps select in a klods-select-wrapper div" do
      html = select([option({value: "a"}, "A")]).to_s
      expect(html).to include("klods-select-wrapper")
      expect(html).to include("klods-select")
      expect(html).to start_with("<div")
    end
  end

  describe "checkbox" do
    it "renders a label wrapping a checkbox input" do
      html = checkbox({label: "Accept", name: "accept", value: "1"}).to_s
      expect(html).to include('type="checkbox"')
      expect(html).to include("klods-checkbox")
      expect(html).to include("Accept")
    end

    it "renders checked state" do
      expect(checkbox({label: "On", checked: true}).to_s).to include(" checked")
    end
  end

  describe "radio" do
    it "renders a label wrapping a radio input" do
      html = radio({label: "Option A", name: "choice", value: "a"}).to_s
      expect(html).to include('type="radio"')
      expect(html).to include("klods-radio")
    end
  end

  describe "radio_group" do
    it "renders a group with legend" do
      node = radio_group({legend: "Colour"}, [radio({label: "Red", name: "colour"})])
      html = node.to_s
      expect(html).to include('role="group"')
      expect(html).to include("aria-labelledby")
      expect(html).to include("Colour")
    end
  end

  describe "switch_input" do
    it "renders switch with track and label spans" do
      html = switch_input({label: "Enabled", name: "enabled"}).to_s
      expect(html).to include("klods-switch")
      expect(html).to include('role="switch"')
      expect(html).to include("klods-switch__track")
      expect(html).to include("klods-switch__label")
    end

    it "renders reverse modifier" do
      expect(switch_input({label: "X", reverse: true}).to_s).to include("klods-switch--reverse")
    end
  end
end
