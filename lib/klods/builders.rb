module Klods
  module Builders
    include Klods::Html
    include Klods::Layout
    include Klods::Utilities
    include Klods::Components::Alert
    include Klods::Components::Avatar
    include Klods::Components::Badge
    include Klods::Components::Bar
    include Klods::Components::BottomNav
    include Klods::Components::Box
    include Klods::Components::Breadcrumb
    include Klods::Components::Button
    include Klods::Components::Card
    include Klods::Components::ChartColor
    include Klods::Components::ChartList
    include Klods::Components::Chat
    include Klods::Components::Code
    include Klods::Components::ColumnChart
    include Klods::Components::CopyButton
    include Klods::Components::Details
    include Klods::Components::Dl
    include Klods::Components::Donut
    include Klods::Components::EmptyState
    include Klods::Components::Eyebrow
    include Klods::Components::Form
    include Klods::Components::InputStack
    include Klods::Components::LineChart
    include Klods::Components::Link
    include Klods::Components::List
    include Klods::Components::Menu
    include Klods::Components::Modal
    include Klods::Components::Nav
    include Klods::Components::Pagination
    include Klods::Components::Progress
    include Klods::Components::Prose
    include Klods::Components::Segmented
    include Klods::Components::Sparkline
    include Klods::Components::Spinner
    include Klods::Components::Stat
    include Klods::Components::Status
    include Klods::Components::StatusBar
    include Klods::Components::Table
    include Klods::Components::Tabs
    include Klods::Components::Toast
    include Klods::Components::Toc
    include Klods::Components::Toolbar
    include Klods::Components::Tooltip
    include Klods::Icons

    def el(tag, a = nil, b = nil)
      Core.el(tag, a, b)
    end

    def raw(html)
      Core.raw(html)
    end

    private

    # What a HAML/ERB block puts inside a builder, as an array of children: the
    # HTML it wrote or, if it wrote nothing, the klods pieces it returned, as in
    # td { numeric("5") }. Relies on ActionView's `capture` helper, which loses
    # anything returned that isn't a string. Gives nil outside a Rails view, so
    # the caller falls back to its regular children argument.
    def klods_capture(&block)
      return nil unless block
      return nil unless respond_to?(:capture)
      returned = nil
      html = capture { returned = block.call }.to_s
      return [returned].flatten if html.empty? && Core.pieces?(returned)
      [Core.raw(html)]
    end
  end
end
