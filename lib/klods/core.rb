module Klods
  module Core
    module_function

    def raw(html)
      RawHtml.new(html)
    end

    def resolve_class(input)
      case input
      when nil then ""
      when String then input.strip
      when Array then input.flatten.filter_map { |c| resolve_class(c) unless resolve_class(c).empty? }.join(" ")
      when Hash then input.filter_map { |k, v| k.to_s if v }.join(" ")
      else input.to_s.strip
      end
    end

    def merge_classes(*inputs)
      inputs.map { |c| resolve_class(c) }.reject(&:empty?).join(" ")
    end

    def class_names(*parts)
      parts.flatten.compact.map(&:to_s).reject(&:empty?).join(" ")
    end

    # Splits (props_or_children, children?) into [props_hash, children].
    # A Hash first arg is props; anything else (string, array, Node, nil) is children.
    def normalize_args(a = nil, b = nil)
      if a.is_a?(Hash) || a.nil?
        [a || {}, b]
      else
        [{}, a]
      end
    end

    def el(tag, a = nil, b = nil)
      props, children = normalize_args(a, b)
      Node.new(tag, props, children)
    end

    # Whether it's HTML that Rails knows is safe, such as what link_to gives
    def html?(child)
      child.is_a?(String) && child.respond_to?(:html_safe?) && child.html_safe?
    end

    def escape_html(str)
      str.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;").gsub('"', "&quot;").gsub("'", "&#39;")
    end

    # Whether there's nothing to show, as with note: nil or name: ""
    def empty?(child)
      case child
      when nil, true, false, "" then true
      when Array then child.all? { |one| empty?(one) }
      else false
      end
    end

    # Whether it's a klods piece, or an array with at least one and otherwise only
    # text. So not what other code happens to return, such as the records that
    # each gives back.
    def pieces?(child)
      return child.is_a?(Node) || child.is_a?(RawHtml) unless child.is_a?(Array)
      all = child.flatten.compact
      all.any? { |one| pieces?(one) } && all.all? { |one| pieces?(one) || one.is_a?(String) }
    end

    # What active: adds to a link besides its class, so that screen readers say
    # it's the current one: "location" for a section of the page, and "page"
    # for anything else. An aria-current of your own wins.
    def with_aria_current(props)
      props = props.transform_keys(&:to_s)
      return props unless props["active"]
      section = props["href"].to_s.match?(/\A#./)
      {"aria-current" => section ? "location" : "page"}.merge(props)
    end

    # BEM builder factory — resolves modifier props into BEM classes, passes
    # everything else through as HTML attributes.
    def build(tag:, base:, modifiers: {}, props: {}, children: nil)
      props = props.dup

      resolved_children = if children.nil?
        props.delete(:children) || props.delete("children")
      else
        props.delete(:children)
        props.delete("children")
        children
      end

      mod_classes = []
      passthrough = {}

      props.each do |key, value|
        sym = key.is_a?(Symbol) ? key : key.to_s.to_sym
        mod = modifiers[sym] || modifiers[key.to_s]
        if mod
          if mod.respond_to?(:call)
            cls = mod.call(value)
            mod_classes << cls if cls
          elsif value
            mod_classes << mod
          end
        else
          passthrough[key] = value
        end
      end

      user_class = passthrough.delete(:class) || passthrough.delete("class")
      final_class = merge_classes(base, *mod_classes, user_class)

      attrs = passthrough
      attrs["class"] = final_class unless final_class.empty?

      Node.new(tag, attrs, resolved_children)
    end

    # An id made from a label. It keeps the letters of every language, which an id
    # can have, so that "Ærø" and "Årø" don't share one.
    def slug_id(prefix, text)
      safe = text.to_s
      slug = safe.downcase.gsub(/[^\p{L}\p{M}\p{N}]+/, "-").gsub(/^-|-$/, "")
      return "#{prefix}-#{slug}" unless slug.empty?

      h = 5381
      # In the same pieces as JavaScript, for the same id as in klods-js
      safe.encode("UTF-16LE").unpack("v*").each { |unit| h = ((h << 5) + h + unit) & 0xffffffff }
      "#{prefix}-#{h.to_s(36)}"
    end
  end
end
