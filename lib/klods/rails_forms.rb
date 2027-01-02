module Klods
  # In a view, klods' select, checkbox and textarea hide the Rails helpers with
  # the same names, which Rails' form builders call for f.select, f.checkbox and
  # f.textarea (and f.check_box and f.text_area). So this hands those calls to
  # Rails. Theirs start with the names of an object and a method, or nil and a
  # method, and klods' never have text followed by something else.
  module RailsForms
    {select: "FormOptionsHelper", checkbox: "FormHelper", textarea: "FormHelper"}.each do |name, helper|
      define_method(name) do |*args, &block|
        rails = ActionView::Helpers.const_get(helper)
        for_rails = args.length > 2 || (args.length == 2 && [String, Symbol].any? { |type| args.first.is_a?(type) })
        # Before Rails 8, two of them only had their older names
        return super(*args, &block) unless for_rails && rails.method_defined?(name)
        rails.instance_method(name).bind_call(self, *args, &block)
      end
    end
  end
end
