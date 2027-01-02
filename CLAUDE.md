# klods-ruby — CLAUDE.md

## What this is

Ruby builder API for [klods](https://www.druewilding.com/klods/) — a CSS+JS component library. Every Ruby method maps 1-to-1 with a TypeScript counterpart in klods-js: `camelCase` → `snake_case`, identical HTML output.

The golden rule of klods: **CSS + JS + docs must all stay in sync.** If you add a modifier prop here, it must already exist in klods-css. Don't invent new props.

## Architecture

### Core types

- **`Klods::Node`** (`lib/klods/node.rb`) — the only output type. Has `tag`, `attrs` (String-keyed hash), `children` (Array). Serialises to HTML via `to_s`. Void tags (br, img, input, etc.) never have children. Attributes that are `false` or `nil` are left out, and `true` is written without a value, except for a `value` that a form sends (buttons, options, checkboxes, radios and hidden inputs), where `true` and `false` are written as words. klods-js doesn't do that, as a `value` is a string there. Non-string children are HTML-escaped; `RawHtml` children are emitted verbatim.
- **`Klods::RawHtml`** (`lib/klods/node.rb`) — wraps a pre-escaped HTML string so it bypasses child escaping. Created via `Core.raw(str)`.

### Core utilities (`lib/klods/core.rb`)

- **`Core.normalize_args(a, b)`** — the universal arg splitter. If `a` is a Hash or nil → `[props, b]`. Otherwise → `[{}, a]`. All builder methods call this first.
- **`Core.build(...)`** — BEM factory. Takes `tag:`, `base:` CSS class, `modifiers:` hash, `props:`, `children:`. Modifiers are either a string (added when prop is truthy) or a lambda `(v) { class_or_nil }`. Everything not matched by a modifier is passed through as an HTML attribute.
- **`Core.el(tag, a, b)`** — thin wrapper for plain HTML elements with no BEM class. Uses `normalize_args`.
- **`Klods::Handler`** (`lib/klods/handler.rb`) — the JavaScript that a builder has in its `onclick` and so on. Define each one beside its builder, with `Handler.define(name, js)`, and never write a handler as a plain string: `Node` writes it inline, or as `data-klods-click="name"` with `Klods.inline_js = false`, for strict content security policies. `lib/klods/javascript/klods-ruby.js` has them all, so run `ruby -Ilib -rklods -e Klods::Handler.write_script` after changing one. A spec checks that it's up to date.
- **`Core.raw(str)`** — creates a `RawHtml` node. Use for pre-rendered HTML you don't want escaped.
- **`Core.slug_id(prefix, text)`** — generates a stable CSS-friendly `id` from a prefix and text string. Used by `field` and `tabs` for auto-generated ids.

### Module structure

```
lib/klods/
  builders.rb        # Aggregates all modules; defines klods_capture (private)
  core.rb            # Core utilities
  node.rb            # Node + RawHtml
  handler.rb         # Handler: the builders' JavaScript, inline or in the script
  javascript/        # klods-ruby.js, made by Handler.write_script
  html.rb            # Raw HTML tag shortcuts (p, div, h1–h6, a, span, ...)
  layout.rb          # page, header, sidebar, content, footer, stack, cluster, ...
  utilities.rb       # push, fill, numeric
  chart.rb           # The sums and the frame the charts share (not builders)
  icons.rb           # All 27 icon builders
  rails_forms.rb     # RailsForms module (lets Rails' form builders work beside klods' helpers)
  rails_safety.rb    # RailsSafety module (prepended on Node and RawHtml in Rails)
  railtie.rb         # Includes Builders into ActionView::Base, prepends RailsSafety
  components/
    alert.rb  avatar.rb  badge.rb  bar.rb  bottom_nav.rb  box.rb
    breadcrumb.rb  button.rb  card.rb  chart_color.rb  chart_list.rb
    chat.rb  code.rb  column_chart.rb  copy_button.rb  details.rb  dl.rb
    donut.rb  empty_state.rb  eyebrow.rb  form.rb  input_stack.rb
    line_chart.rb  link.rb  list.rb  menu.rb  modal.rb  nav.rb
    pagination.rb  progress.rb  prose.rb  segmented.rb  sparkline.rb
    spinner.rb  stat.rb  status.rb  status_bar.rb  table.rb  tabs.rb
    toast.rb  toc.rb  toolbar.rb  tooltip.rb
```

Views get every method in the builder modules, so helpers for the sums go in `Klods::Chart`, or a private module like `Donut::Ring`, not beside the builders.

`Klods::Builders` includes all the modules and is the single include point for consumers.

### Builder method signature

Every builder that accepts children uses this exact pattern:

```ruby
def method_name(a = nil, b = nil, &block)
  props, children = Core.normalize_args(a, b)
  children = klods_capture(&block) if block
  Core.build(tag: ..., base: ..., props: props, children: children)
end
```

`klods_capture` (private, in `builders.rb`) uses ActionView's `capture` to collect HAML/ERB block output as HTML and returns `[Core.raw(html)]`. If the block wrote nothing but returned klods pieces, as in `td { numeric("5") }`, it returns those instead, as `capture` itself only keeps strings. It returns `nil` outside Rails (so `children` falls back to whatever was passed as an arg).

**Block takes precedence over explicit children** — if both are passed, the block wins.

### Methods that deviate from the standard pattern

- **`field(props, &block)`** — block yields the auto-generated `id`; the block must return a Node (an `input`, `select`, etc.). Do NOT add `klods_capture` here.
- **`tabs(a, b)`** — NO block support. Introspects children as `Node` objects to extract `data-tab-label` attributes and build the tab list. Raw HTML from `capture` would break this.
- **`tooltip(props, children)`** — positional signature; no block. Introspects its children to put `aria-describedby` on a control, or `tabindex="0"` on the wrapper when there isn't one.
- **`alert`** — the same as `alert_box`, which isn't in klods-js. Rails views have an `alert` of their own, for flash messages.
- **`breadcrumbs(crumbs, attrs)`** — positional signature; no block.
- **`toast_trigger`**, **`clear_toasts_trigger`** — fixed widget structure; no block needed.
- **`modal_close`** — leaf button; no children concept.
- **`toolbar(a, b, &block)`** — introspects its children as `Node` objects to find the buttons, and gives all but the first usable one `tabindex="-1"`, as klods-js does. With a block that writes its output the children are raw HTML, so every button stays a Tab stop until the arrow keys are used. Its arrow keys are a handler, `onkeydown` (klods-js adds them in JS), the only difference from klods-js's HTML.
- **`toolbar_button(props)`** — leaf; takes `icon`, `label`, `count` and `count_label`. It raises for `menu:`, which needs klods-js (`showMenu`).
- **`bar`**, **`bar_list`**, **`chart_list`**, **`column_chart`**, **`line_chart`**, **`sparkline`** — one props hash, with the data in `items:` (or `values:`); no children.
- **`donut(props, children, &block)`** — looks for a long amount in a `stat` among its children, to write it smaller. With a block that writes its output it finds it in the HTML instead.
- **`copy_button`**, **`bottom_nav_more`** — klods-js wires these in JS. Here they have a handler that calls `klods.js`, which comes with klods-css. `onclick: nil` leaves it out.
- **`toast_trigger`** — its handler is a copy of klods-js's `showToast`, so change them together.
- **`typing_dots(props)`**, **`switch_button(props)`** — no children.
- **`spinner(props)`**, **`menu_separator(props)`** — leaf elements; no children.
- **`input`**, **`checkbox`**, **`radio`**, **`radio_group`**, **`switch_input`**, **`segmented`** — form leaf elements.
- **`sidebar_toggle`**, **`text`** — layout leaf elements.
- **`push`**, **`fill`** — have `&block` in case someone wants to put content inside, but are normally used as spacers with no children.

### Rails integration

The Railtie does four things at boot:
1. `include Klods::Builders` into `ActionView::Base` — all builders are available in every view and helper.
2. `include Klods::RailsForms` — `select`, `checkbox` and `textarea` hide Rails helpers that its form builders call, so this hands those calls back to Rails.
3. `prepend(Klods::RailsSafety)` on `Klods::Node` and `Klods::RawHtml` — `to_s` returns an `html_safe` string so HAML and ERB never double-escape the output.
4. Adds `lib/klods/javascript` to the asset paths, so that apps can use `klods-ruby.js`.

### Why `klods_capture` works in HAML

HAML 6 with `haml-rails` sets `disable_capture: true`, which makes the block generator write directly to `@output_buffer` rather than to a Temple local buffer. ActionView's `OutputBuffer#capture` temporarily swaps `@raw_buffer` to a new string, lets the HAML block write into it, then restores — the captured content is returned. Multiple nested `= method do ... end` calls nest safely because each `capture` push/pops `@raw_buffer` in an `ensure` block.

## HAML usage rules

In HAML 6, `=` output lines must be a **single Ruby expression**. Multi-line array literals fail because HAML inserts a semicolon after the opening `[`.

Two valid patterns:

**Block syntax** (preferred for nesting):
```haml
= stack({ gap: 4 }) do
  = prose do
    = h1({ id: "welcome" }, "Welcome")
    = p("Text here.")
  = cluster({ gap: 2 }) do
    = button({ variant: "primary" }, "Save")
    = button("Cancel")
```

**Variable assignment** (for one-liners you want to reuse):
```haml
- actions = cluster({ gap: 2 }, [button({ variant: "primary" }, "Save"), button("Cancel")])
= stack({ gap: 4 }) do
  = prose do
    = h1("Title")
  = actions
```

For `= method do` with inline content that isn't a block call:
```haml
= p do
  = "Edit "
  = inline_code("config/routes.rb")
  = " to add routes."
```

`content_for` with a value (not block form) for sidebar:
```haml
- content_for :sidebar, toc([toc_item(toc_link({ href: "#intro" }, "Introduction"))])
```

## Spec organisation

```
spec/
  spec_helper.rb          # RSpec config; resets tooltip counter before each test
  core_spec.rb            # Core utilities
  node_spec.rb            # Node serialisation, escaping, void tags
  block_capture_spec.rb   # Block syntax with FakeCapture stub (simulates ActionView)
  components/             # One file per component
```

The `FakeCapture` stub in `block_capture_spec.rb` defines `capture(&block) = block.call.to_s` — this works because in plain-Ruby tests (no ActionView) the blocks return the last Node directly rather than writing to a buffer.

Run tests: `bundle exec rspec`
Check style: `bundle exec standardrb`
Auto-fix style: `bundle exec standardrb --fix`

## Releasing

Releases use [Release Please](https://github.com/googleapis/release-please), and only happen when Drue chooses. Commits must follow [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` → minor bump
- `fix:` → patch bump
- `docs:` / `chore:` / `ci:` → no release

Merging a commit doesn't open a release PR. Drue runs **Release please** by hand (`release-please.yml`, which calls the shared one in [druewilding/workflows](https://github.com/druewilding/workflows)), and it opens a PR that bumps `lib/klods/version.rb` and updates `CHANGELOG.md`. Merging that PR makes the release (tagged like `klods-ruby/v1.9.0`), and the release starts **Release** (`release.yml`), which builds the gem from the tag and pushes it to RubyGems. To publish a release again, run Release by hand with its tag.

Don't edit `CHANGELOG.md` or `version.rb` by hand.

## What NOT to do

- Don't add modifier props that don't exist in klods-css — the CSS classes won't be there.
- Don't add `klods_capture` to `field` — it already uses `&block` to receive the input builder.
- Don't add `klods_capture` to `tabs` — it introspects children as `Node` objects.
- Don't use `Core.raw` on user-provided strings that haven't been sanitised — it bypasses escaping.
- Don't use `with_output_buffer` instead of `@output_buffer.capture` — the Rails 7.2 implementation uses the latter.
