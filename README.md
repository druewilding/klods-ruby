# klods-ruby

> Ruby builder API for [klods](https://github.com/druewilding/klods) — same components, same call shapes, same HTML output.

`klods-ruby` lets you use klods in any Ruby project (Rails, Sinatra, plain Ruby) without touching JavaScript. Every builder maps 1-to-1 with its TypeScript counterpart: `camelCase` becomes `snake_case`, everything else stays the same.

📖 **[klods docs →](https://www.druewilding.com/klods/)**

## Installation

```sh
gem install klods-ruby
```

Or add to your `Gemfile`:

```ruby
gem "klods-ruby"
```

It needs Ruby 3.1 or newer.

You still need the CSS. Grab it from a CDN:

```html
<link rel="stylesheet" href="https://unpkg.com/klods-css/dist/klods.min.css" />
```

Or install via npm and serve it yourself:

```sh
npm install klods-css
```

The playful theme uses Comic Neue, which comes with klods-css in `dist/fonts`. If you copy `klods.css` into your app (into `app/assets/stylesheets`, say), copy the `fonts` folder next to it too, or playful falls back to Comic Sans or the system's own font.

## Quick start

### Plain Ruby

```ruby
require "klods"
include Klods::Builders

puts card([
  card_title("Hello"),
  card_body("Snap blocks together like lego.")
])
```

### Rails (HAML)

Add `gem "haml-rails"` to your Gemfile. The Railtie wires all builders into every view automatically.

In HAML, builders accept a `do` block whose indented content becomes the children — the component hierarchy mirrors the indentation:

```haml
- content_for :title, "Home"
- content_for :sidebar, toc([toc_item(toc_link({ href: "#intro" }, "Introduction")), toc_item(toc_link({ href: "#usage" }, "Usage"))])

= stack({ gap: 6 }) do
  = prose do
    = h1({ id: "intro" }, "Welcome")
    = lead("Build pages with Ruby.")
  = card do
    = card_title("Getting started")
    = card_body do
      = p do
        = "Install the gem, then "
        = inline_code("bundle exec rails server")
        = "."
```

**One rule**: `=` output lines must always be a single Ruby expression — no multi-line arrays. Use `do` blocks for nesting, and `- var =` for any intermediate values you want to name:

```haml
- edit_path = inline_code("app/views/welcome/index.html.haml")
= prose do
  = h1("Welcome")
  = p do
    = "Edit "
    = edit_path
    = " to change this page."
```

Blocks and the array API are interchangeable — use whichever fits the situation:

```haml
- actions = cluster({ gap: 2 }, [button({ variant: "primary" }, "Save"), button("Cancel")])
= stack({ gap: 4 }) do
  = prose do
    = h1("Title")
  = actions
```

### Rails (ERB)

Add to an initializer or `application.rb` — the Railtie wires everything up automatically:

```erb
<%= page({sidebar: true}, [
  header([
    span("My App"),
    push,
    nav_link({href: "/", active: true}, "Home"),
    nav_link({href: "/about"}, "About")
  ]),
  sidebar([
    toc([
      toc_item(toc_link({href: "#intro"}, "Introduction")),
      toc_item(toc_link({href: "#usage"}, "Usage"))
    ])
  ]),
  content(
    card([
      card_title("Welcome"),
      card_body("Build pages with Ruby.")
    ])
  ),
  footer("© 2026")
]) %>
```

All builders return `Klods::Node`, which Rails treats as HTML-safe — no `html_safe` calls needed.

## Call shapes

Every builder accepts three forms — use the shortest that fits:

```ruby
badge                                    # no args
badge("Done")                            # children only
badge({variant: "success"}, "Done")      # props + children
```

## Components

### Layout

```ruby
page({sidebar: true, sticky_header: true}, [...])
header("My App")
sidebar([...])
content({narrow: true}, [...])
footer("© 2026")
section([...])
stack({gap: 4}, [...])
cluster({gap: 2}, [...])
row([...])
grid({cols: 3, gap: 4}, [...])
center([...])
spread([...])
push                     # flex spacer — pushes siblings to end of row
fill([...])              # grows to fill available space
sidebar_toggle           # hamburger button for mobile sidebar
```

### Components

```ruby
card([card_title("Title"), card_body("Body"), card_footer("Footer")])
card({elevated: true}, [...])
card({clickable: true}, [card_title(card_link({href: "/scarf"}, "Scarf")), card_body("...")])   # click anywhere on it

eyebrow("Chapter 2")                           # a small uppercase label above a title
eyebrow({variant: "accent"}, "Cast on")
h2({class: "klods-eyebrow"}, "Techniques")     # or as a heading

badge                          # span.klods-badge
badge({variant: "success"}, "Done")
badge({variant: "danger"}, "!")
badge({variant: "accent"}, "New")
badge({variant: "accent", outline: true}, "main")                      # a ring and text, instead of solid
badge({outline: true, style: "--klods-badge-color: #0e7490"}, "main")  # in any color
badge({truncate: true, title: branch}, branch)                         # one line, long text ending in "…"

status("Offline")                               # span.klods-status: a dot beside text
status({variant: "success"}, "Online")
status({variant: "success", pulse: true, role: "status"}, "Your turn")

p([spinner, " Loading the files…"])   # a turning ring, in the text's color and size
spinner({label: "Loading"})            # on its own, named for screen readers

progress({value: 4, max: 70, label: "Step 4 of 70"})   # the browser's own <progress>, as a thin bar
progress({variant: "success", value: 1, label: "Uploaded"})
progress({label: "Loading"})                           # no value: a short bar slides along it

segmented({name: "theme", label: "Theme", value: "auto",   # radio buttons drawn as one pill
           options: [{label: "Auto", value: "auto"}, {label: "Light", value: "light"}, {label: "Dark", value: "dark"}]})
segmented({name: "view", "aria-labelledby": "view-label", options: ["Day", "Week", "Month"]})

alert("Something went wrong.")
alert({variant: "info"}, "FYI")
alert({variant: "success"}, "Saved.")
alert({variant: "warning"}, "Check this.")
alert({variant: "danger"}, "Error!")

button("Click me")
button({variant: "primary"}, "Save")
button({variant: "danger"}, "Delete")
button({variant: "ghost"}, "Cancel")
button({variant: "ghost-danger"}, "Reset")   # red text, for actions that shouldn't shout
button({size: "small"}, "Resume")             # size: "small" | "medium" | "large"
button({type: "submit"}, "Submit")

box("Content in a box")

prose([h1("Heading"), p("Paragraph text.")])
muted("Secondary text")
lead("A lead paragraph.")
text_center([...])
```

### Navigation

```ruby
nav([nav_list([
  nav_link({href: "/", active: true}, "Home"),
  nav_link({href: "/about"}, "About")
])])

nav({collapse: true}, [...])  # collapsible with hamburger toggle
nav_toggle                    # renders the hamburger button

toc([
  toc_item(toc_link({href: "#section"}, "Section")),
  toc_item(toc_link({href: "#sub"}, "Sub"), toc({sub: true}, [...]))
])

button_group([button("A"), button("B")])
```

### Forms

`field` takes a block that receives the `id` for the control. It's made from the label, so when two fields on a page have the same label, give one an `id` of its own (`field({label: "Email", id: "billing-email"})`), or both labels belong to the first:

```ruby
form([
  field({label: "Email", required: true}) { |id|
    input(id: id, type: "email", placeholder: "you@example.com")
  },
  field({label: "Message", help: "Max 500 characters"}) { |id|
    textarea(id: id)
  },
  field({label: "Plan", error: "Please choose a plan"}) { |id|
    select(id: id, [
      option({value: ""}, "Choose…"),
      option({value: "free"}, "Free"),
      option({value: "pro"}, "Pro")
    ])
  },
  checkbox({label: "I agree to the terms", name: "terms", value: "1"}),
  radio_group({legend: "Colour"}, [
    radio({label: "Red", name: "colour", value: "red"}),
    radio({label: "Blue", name: "colour", value: "blue"})
  ]),
  switch_input({label: "Enable notifications", name: "notify"}),
  button({type: "submit", variant: "primary"}, "Submit")
])
```

`field` automatically:
- Generates an `id` from the label when none is provided
- Wires `for` on the label and `id` on the input
- Adds `aria-describedby` pointing to the help or error text
- Adds `aria-invalid="true"` on the input when an error is present

`input_stack` puts inputs, selects and textareas one above another in one frame, like a commit's subject and description. Give it an `aria-label`, and each control its own:

```ruby
input_stack({"aria-label": "Commit message"}, [
  input({placeholder: "Subject", "aria-label": "Subject"}),
  textarea({rows: 3, placeholder: "Description (optional)", "aria-label": "Description"})
])
```

### Rails forms with `Klods::FormBuilder`

In a Rails app, use `Klods::FormBuilder` to get fully wired klods form fields from a single call — label, input, error message, help text, and all aria attributes generated automatically.

Set it as the default once in `config/application.rb`:

```ruby
config.action_view.default_form_builder = "Klods::FormBuilder"
```

Or specify it per form:

```haml
= form_with model: @user, builder: Klods::FormBuilder do |f|
```

Then use `f.klods_field`, `f.klods_textarea`, `f.klods_select`, and `f.klods_submit` in your views:

```haml
= form_with model: resource, as: resource_name, url: registration_path(resource_name) do |f|
  = stack({ gap: 4 }) do
    = f.klods_field :email, label: "Email", type: :email, autocomplete: "email"
    = f.klods_field :password, label: "Password", type: :password, required: true
    = f.klods_select :role, [["Admin", "admin"], ["User", "user"]], label: "Role"
    = f.klods_textarea :bio, label: "Bio", help: "Tell us about yourself"
    = f.klods_submit "Sign up"
```

**`f.klods_field`** — for `<input>` elements. `type:` accepts `:text` (default), `:email`, `:password`, `:tel`, `:url`, `:number`, `:date`, `:time`, `:search`.

**`f.klods_textarea`** — renders a `<textarea>` with `klods-textarea` class.

**`f.klods_select`** — renders a `<select>` with `klods-select` class, wrapped in a `klods-select-wrapper` div. Pass choices as the second positional argument (array of `["Label", value]` pairs or plain values).

All three share the same keyword options:

| Option      | Default                  | Description                               |
| ----------- | ------------------------ | ----------------------------------------- |
| `label:`    | humanized attribute name | Label text                                |
| `help:`     | —                        | Help text shown below the input           |
| `required:` | `false`                  | Adds `klods-label--required` to the label |

Validation errors are read from `object.errors` automatically — no need to pass them manually. When errors are present, the field gets `klods-field--invalid`, the error message is shown with `klods-error`, and `aria-invalid="true"` is set on the input.

### Interactive

```ruby
# Modal — open/close is wired by client JS
modal([
  modal_panel([
    modal_header([modal_title("Confirm"), modal_close]),
    modal_body("Are you sure?"),
    # An open modal focuses its first control, usually the ×, unless another has autofocus
    modal_actions([button({autofocus: true}, "Cancel"), button({variant: "danger"}, "Delete")])
  ])
])

# Tabs
tabs([
  tab_panel({label: "Account"}, [...]),
  tab_panel({label: "Security"}, [...])
])

# Disclosure
details([summary("Show more"), p("Hidden content.")])

# Tooltip
tooltip({tip: "Click to copy", position: "above"}, button("Copy"))

# Toast region — render once in your layout; toast() for SSR pre-filled notifications
toast_region
toast({variant: "success"}, "Changes saved.")
```

### Toolbars, menus and status bars

```ruby
# Toolbar — one stop for Tab; ← → Home and End move between its buttons
toolbar({"aria-label": "Repository"}, [
  toolbar_group(toolbar_button({icon: folder_icon, label: "Open", title: "Open a folder"})),
  toolbar_group([
    toolbar_button({icon: download_icon, label: "Pull", count: 3, count_label: "3 to pull"}),
    toolbar_button({icon: upload_icon, label: "Push", disabled: true})
  ])
])

# Menu — sits in the page like any block
menu([
  menu_item({shortcut: "⌘C"}, "Copy"),
  menu_item({shortcut: "⌘V", disabled: true}, "Paste"),
  menu_separator,
  menu_item({submenu: true}, "Share")
])

# Status bar — grow: true pushes the items after it to the end
status_bar([
  status_bar_item({icon: spinner, grow: true, title: "Pushing main to origin…"}, "Pushing main to origin…"),
  status_bar_item({icon: branch_icon({size: "small"})}, "main"),
  status_bar_item({button: true}, "Ln 12, Col 4")
])
```

klods-js's `showMenu()`, which opens a menu at a right-click or under a button, and `toolbarButton`'s `menu` option need JS, so klods-ruby doesn't have them.

### Data display

```ruby
# Breadcrumbs
breadcrumbs([
  crumb({href: "/"}, "Home"),
  crumb({href: "/products"}, "Products"),
  crumb("Widget")
])

# Description list
dl([
  dt("Name"), dd("Drue Wilding"),
  dt("Role"), dd("Developer")
])
dl({inline: true}, [...])

# Table
table_wrap(
  table({striped: true}, [
    thead(tr([th("Name"), th("Role")])),
    tbody([
      tr([td("Drue"), td("Developer")])
    ])
  ])
)

# List
list([
  list_item("Plain item"),
  list_item({href: "/page"}, "Link item"),
  list_item({lead: badge("!"), trail: chev_right_icon}, "With slots")
])

# Steps — a numbered list with done and current steps
steps([
  step({done: true}, "Cast on"),
  step({current: true}, "Knit 20 rows"),
  step({href: "#cast-off"}, "Cast off")   # or onclick:, to jump to it
])

# Avatar
avatar({src: "/photo.jpg", name: "Drue Wilding"})
avatar({name: "Drue Wilding"})    # falls back to initials DW
avatar                            # falls back to user icon
```

### Code

```ruby
code_block("npm install klods-ruby")
inline_code("Klods::Node")
kbd("Ctrl+S")
samp("output text")
```

### Icons

All 25 icons from klods-js, in `snake_case`:

```ruby
branch_icon       branch_plus_icon  check_circle_icon
chev_down_icon    chev_left_icon    chev_right_icon    chev_up_icon
close_icon        copy_icon         danger_circle_icon download_icon
edit_icon         external_link_icon eye_icon          eye_off_icon
fetch_icon        folder_icon       info_circle_icon   menu_icon
plus_icon         search_icon       trash_icon         upload_icon
user_icon         warning_icon
```

Each accepts optional props:

```ruby
search_icon({size: "large", label: "Search"})
# size: "small" | "medium" | "large" (default: "medium")
# label: accessible text — omit for decorative use
```

### HTML tag shortcuts

For raw HTML elements with no BEM class:

```ruby
p("Paragraph")
span("Inline")
div({class: "wrapper"}, [...])
ul([li("a"), li("b")])
a({href: "/path"}, "Link")
h1("Heading")              # h1 through h6
strong("Bold")   em("Italic")
code("snippet")  pre(code("block"))
img({src: "/logo.png", alt: "Logo"})
br    hr
```

Tags that share a name with a klods component (`nav`, `button`, `form`, `table`, etc.) are intentionally omitted — use the klods component or `el("tag", ...)` for the unstyled version.

### Escape hatch

```ruby
el("time", {datetime: "2026-01-01"}, "1 January 2026")
raw("<strong>Pre-escaped HTML</strong>")
```

## Themes

Apply a theme with a `data-theme` attribute on any ancestor element:

```html
<html data-theme="dark">
<div data-theme="playful">...</div>
<div data-theme="brutalist">...</div>
```

## Development

You'll need the Ruby version in [`.ruby-version`](.ruby-version). CI runs the linter and tests on Ruby 3.3 and 4.1.

```sh
bundle install
bundle exec rspec          # run tests
bundle exec standardrb     # check style
bundle exec standardrb --fix  # auto-fix style
```

## Releasing

Releases are made with [Release Please](https://github.com/googleapis/release-please), when you choose:

1. Commit with [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`, `chore:`)
2. When you're ready to release, run **Release please** by hand (Actions → Release please → Run workflow). It opens a Release PR bumping `version.rb` and updating `CHANGELOG.md`
3. Merging that PR makes the release, which starts **Release**, which publishes the gem to RubyGems. To publish a release again, run Release by hand with its tag

### First-time setup

Two secrets are needed in the repo settings:

| Secret                 | Where to get it                                                                                              |
| ---------------------- | ------------------------------------------------------------------------------------------------------------ |
| `RELEASE_PLEASE_TOKEN` | GitHub → Settings → Developer settings → Personal access tokens (needs `contents` and `pull-requests` write) |
| `RUBYGEMS_API_KEY`     | rubygems.org → Account → API keys                                                                            |

## License

MIT
