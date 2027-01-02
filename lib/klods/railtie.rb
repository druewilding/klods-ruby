require "klods/form_builder"

module Klods
  class Railtie < Rails::Railtie
    initializer "klods.include_helpers" do
      ActiveSupport.on_load(:action_view) do
        include Klods::Builders
        include Klods::RailsForms
        Klods::Node.prepend(Klods::RailsSafety)
        Klods::RawHtml.prepend(Klods::RailsSafety)
      end
    end
  end
end
