module Klods
  module Components
    # A button that copies some text, and says "Copied" for a moment.
    #
    #   copy_button({text: "npm i klods-css"}, "Copy command")
    #   copy_button({from: "my-code"}, "Copy code")
    #
    # Give it the text: to copy, or from:, the id of something on the page to
    # copy the text of, like a code_block or a field. It can have everything a
    # button can, such as variant: and size:. icon_only: true shows an icon, and
    # a tick when it's copied, so set an aria-label to say what it copies.
    # copied_label: and failed_label: change what it says afterwards.
    #
    # The copying is done by klods.js, which comes with klods-css, so the page
    # needs that script. An onclick of your own runs first. With onclick: nil
    # it does nothing by itself: call klods-js's copyText(button) from a script
    # of your own instead.
    module CopyButton
      COPY = Handler.define("copy-text", "klods.copyText(this)")
      private_constant :COPY

      def copy_button(a = nil, b = nil, &block)
        props, children = Core.normalize_args(a, b)
        children = klods_capture(&block) if block
        props = props.transform_keys(&:to_s)
        text = props.delete("text")
        from = props.delete("from")
        icon_only = props.delete("icon_only")
        copied_label = props.delete("copied_label") || "Copied"
        failed_label = props.delete("failed_label") || (from.nil? ? "Couldn't copy" : "Selected, now copy it")
        extra_class = props.delete("class")
        onclick = if props.key?("onclick")
          theirs = props.delete("onclick")
          # In a function, so that a return in it doesn't skip the copying
          theirs ? COPY.beside(theirs, inline: "(function(event){#{theirs}}).call(this,event);#{COPY}") : nil
        else
          COPY
        end

        attrs = (icon_only ? {"aria-label" => "Copy"} : {}).merge(props).merge(
          "data-copy-text" => text,
          "data-copy-from" => from,
          "class" => Core.merge_classes("klods-copy-button", icon_only ? "klods-copy-button--icon" : nil, extra_class),
          "onclick" => onclick
        )
        button(attrs, [
          Core.el("span", {"class" => "klods-copy-button__label"}, children || (icon_only ? copy_icon : "Copy")),
          # Not part of the button's name, as copyText says them
          Core.el(
            "span",
            {"class" => "klods-copy-button__copied", "aria-hidden" => "true"},
            icon_only ? Core.el("span", {"class" => "klods-sr-only"}, copied_label) : copied_label
          ),
          Core.el("span", {"class" => "klods-copy-button__failed", "aria-hidden" => "true"}, failed_label)
        ])
      end
    end
  end
end
