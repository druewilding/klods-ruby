module Klods
  module Components
    # A few main pages along the bottom of a phone, within reach of a thumb. CSS
    # only shows it on narrow screens. Put it in page, after everything else, and
    # fill it with up to five bottom_nav_items, or four and a bottom_nav_more.
    #
    #   bottom_nav([
    #     bottom_nav_item({href: "/", icon: home_icon, active: true}, "Home"),
    #     bottom_nav_item({href: "/projects", icon: folder_icon}, "Projects"),
    #     bottom_nav_more
    #   ])
    module BottomNav
      TOGGLE_SIDEBAR = Handler.define("toggle-sidebar", "klods.toggleSidebar(this)")
      private_constant :TOGGLE_SIDEBAR

      def bottom_nav(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        cls = Core.merge_classes("klods-bottom-nav", props.delete("class"))
        Core.el("nav", {"aria-label" => "Main pages"}.merge(props).merge("class" => cls), children)
      end

      # A link with an icon above a word or two. Without an href, it's a button.
      # active: true marks the page you're on, for screen readers too.
      def bottom_nav_item(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = Core.with_aria_current(props)
        icon = props.delete("icon")
        active = props.delete("active")
        cls = Core.merge_classes(
          "klods-bottom-nav__item",
          active ? "klods-bottom-nav__item--active" : nil,
          props.delete("class")
        )
        link = !props["href"].nil?
        Core.el(link ? "a" : "button", (link ? {} : {"type" => "button"}).merge(props).merge("class" => cls), [
          icon.nil? ? nil : Core.el("span", {"class" => "klods-bottom-nav__icon"}, icon),
          Core.el("span", {"class" => "klods-bottom-nav__label"}, children)
        ])
      end

      # The last thing in bottom_nav: a button that opens the sidebar, for all
      # the other pages. Make it active: when the page you're on is only in
      # there. For another language, set the text and the aria-label, and start
      # the label with the same word.
      #
      # The opening is done by klods.js, which comes with klods-css, so the page
      # needs that script. With onclick: nil it does nothing by itself: call
      # klods-js's toggleSidebar(button) from a script of your own instead. Either keeps its aria-expanded up to date.
      def bottom_nav_more(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        bottom_nav_item(
          {
            "icon" => more_icon,
            "aria-label" => children.nil? ? "More pages" : nil,
            # The page itself is in the sidebar, so this is only the way to it
            "aria-current" => props["active"] ? "true" : nil,
            "aria-expanded" => props["onclick"] ? nil : "false",
            "onclick" => TOGGLE_SIDEBAR
          }.merge(props),
          children || "More"
        )
      end
    end
  end
end
