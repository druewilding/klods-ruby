module Klods
  module Components
    # A list of actions: menu_items, with menu_separators between groups. It
    # sits in the page like any block. klods-js's showMenu, which opens one at
    # a right-click or under a button, has no Ruby version, as it needs JS.
    #
    #   menu([
    #     menu_item({shortcut: "⌘C"}, "Copy"),
    #     menu_item({shortcut: "⌘V", disabled: true}, "Paste"),
    #     menu_separator,
    #     menu_item({submenu: true}, "Share")
    #   ])
    module Menu
      def menu(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        Core.build(tag: "div", base: "klods-menu", props: {"role" => "menu"}.merge(props.transform_keys(&:to_s)), children: children)
      end

      # One action in a menu. A shortcut, like "⌘C", only shows beside the
      # label: you set up the shortcut yourself. submenu: true shows an arrow,
      # for an item that opens a menu of its own. Pass disabled: true for one
      # that can't be used now.
      def menu_item(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        shortcut = props.delete("shortcut")
        submenu = props.delete("submenu")
        extra_class = props.delete("class")
        attrs = {
          "type" => "button",
          "role" => "menuitem",
          "aria-haspopup" => submenu ? "menu" : nil,
          "aria-expanded" => submenu ? "false" : nil
        }.merge(props).merge("class" => Core.class_names("klods-menu__item", Core.resolve_class(extra_class)))
        Core.el("button", attrs.compact, [
          Core.el("span", {"class" => "klods-menu__label"}, children),
          shortcut ? Core.el("span", {"class" => "klods-menu__shortcut"}, shortcut) : nil,
          submenu ? Core.el("span", {"class" => "klods-menu__arrow", "aria-hidden" => "true"}, "›") : nil
        ])
      end

      # A line between groups of items.
      def menu_separator(props = nil)
        props = (props || {}).transform_keys(&:to_s)
        attrs = {"role" => "separator"}.merge(props)
        attrs["class"] = Core.class_names("klods-menu__separator", Core.resolve_class(props["class"]))
        Core.el("div", attrs)
      end
    end
  end
end
