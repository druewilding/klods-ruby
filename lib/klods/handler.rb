require "json"

module Klods
  class << self
    # Whether builders write their JavaScript in the page, as in onclick="…".
    # Set it to false for a content security policy that blocks that. Then they
    # write attributes such as data-klods-click="close-dialog" instead, and the
    # page needs the script that listens for them, which is at script_path.
    attr_accessor :inline_js

    def script_path = File.join(script_folder, "klods-ruby.js")

    def script_folder = File.expand_path("javascript", __dir__)
  end
  self.inline_js = true

  # Something a builder does when it's clicked, typed in and so on. Give it to a
  # node as its "onclick", "oninput" or another of EVENTS, and Node writes it
  # inline or as a data attribute. Its JavaScript can use `this` and `event`.
  #
  # Each one is defined beside the builder that uses it. The script is made from
  # them all, so after changing one, run `ruby -Ilib -rklods -e Klods::Handler.write_script`.
  class Handler
    EVENTS = %w[click input keydown mouseenter mouseleave focusin focusout].freeze

    @all = {}

    class << self
      attr_reader :all

      def define(name, js) = all[name] = new(name, js)

      def write_script = File.write(Klods.script_path, script)

      def script
        actions = all.values.map { |one| "    #{JSON.generate(one.name)}: function (event) {#{one.js}}" }.join(",\n")
        <<~JS
          // What klods-ruby's builders do with Klods.inline_js = false, for pages with a content security policy that blocks
          // inline JavaScript. Made by Klods::Handler.write_script, so change it there.
          (function () {
            if (window.klodsRuby) return;
            window.klodsRuby = true;
            var actions = {
          #{actions}
            };
            #{JSON.generate(EVENTS)}.forEach(function (type) {
              // On the way down, as some things in a page keep their events to themselves
              document.addEventListener(type, function (event) {
                var found = [];
                for (var el = event.target; el && el.nodeType === 1; el = el.parentElement) {
                  var name = el.getAttribute("data-klods-" + type);
                  if (name !== null && Object.prototype.hasOwnProperty.call(actions, name)) found.push([el, actions[name]]);
                  // Everything that's entered or left has an event of its own
                  if (type === "mouseenter" || type === "mouseleave") break;
                }
                found.forEach(function (one) { one[1].call(one[0], event); });
              }, true);
            });
          })();
        JS
      end
    end

    attr_reader :name, :js

    def initialize(name, js, inline: js, data: {}, theirs: nil)
      @name = name
      @js = js
      @inline = inline
      @data = data
      @theirs = theirs
    end

    # For one that needs to know more. inline: is its JavaScript with that in
    # it, and data: has attributes for its js to find it in.
    def with(inline:, data:) = self.class.new(name, js, inline: inline, data: data)

    # Together with a handler of the caller's own, which inline: has in it.
    def beside(theirs, inline:) = self.class.new(name, js, inline: inline, data: @data, theirs: theirs)

    # What to write for it, when it's a node's onclick and so on
    def attributes(attribute)
      return {attribute => to_s} if Klods.inline_js
      {attribute => @theirs, "data-klods-#{attribute.delete_prefix("on")}" => name}.merge(@data).compact
    end

    def to_s = @inline
  end
end
