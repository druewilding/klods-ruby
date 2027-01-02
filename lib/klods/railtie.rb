require "klods/form_builder"

module Klods
  class Railtie < Rails::Railtie
    # So that the script can be in an importmap or a javascript_include_tag
    initializer "klods.assets" do |app|
      if app.config.respond_to?(:assets)
        app.config.assets.paths << Klods.script_folder
        # Only Sprockets has this list
        app.config.assets.precompile << "klods-ruby.js" if app.config.assets.precompile
      end
    end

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
