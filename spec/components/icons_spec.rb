require "spec_helper"

RSpec.describe "icons" do
  include Klods::Builders

  it "renders an icon span with inline SVG" do
    html = menu_icon.to_s
    expect(html).to include('class="klods-icon"')
    expect(html).to include("<svg")
    expect(html).to include('aria-hidden="true"')
  end

  it "renders a labeled icon with aria-label and role" do
    html = close_icon({label: "Close dialog"}).to_s
    expect(html).to include('aria-label="Close dialog"')
    expect(html).to include('role="img"')
    expect(html).not_to include("aria-hidden")
  end

  it "renders small size" do
    expect(search_icon({size: "small"}).to_s).to include('width="12"')
  end

  it "renders medium size by default" do
    expect(menu_icon.to_s).to include('width="20"')
  end

  it "renders large size" do
    expect(search_icon({size: "large"}).to_s).to include('width="32"')
  end

  it "renders all 27 icon builders without error" do
    icons = [
      branch_icon, branch_plus_icon, check_circle_icon, chev_down_icon,
      chev_left_icon, chev_right_icon, chev_up_icon, close_icon, copy_icon,
      danger_circle_icon, download_icon, edit_icon, external_link_icon,
      eye_icon, eye_off_icon, fetch_icon, folder_icon, info_circle_icon,
      home_icon, menu_icon, more_icon, plus_icon, search_icon, trash_icon, upload_icon, user_icon,
      warning_icon
    ]
    expect(icons.length).to eq(27)
    icons.each { |icon| expect(icon.to_s).to include("klods-icon") }
  end

  it "renders the branch, fetch, folder, download and upload icons as klods-js does" do
    # The HTML klods-js makes for each, so the two stay in step
    expected = {
      branch_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="4" cy="3.5" r="1.75"/><circle cx="4" cy="12.5" r="1.75"/><circle cx="11" cy="4.5" r="1.75"/><path d="M4 5.25v5.5"/><path d="M11 6.25c0 2.5-7 2-7 4.5"/></g></svg></span>',
      branch_plus_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="4" cy="3.5" r="1.75"/><circle cx="4" cy="12.5" r="1.75"/><circle cx="10.5" cy="4.5" r="1.75"/><path d="M4 5.25v5.5"/><path d="M10.5 6.25c0 2.5-6.5 2-6.5 4.5"/><path d="M12.5 9.5v5M10 12h5"/></g></svg></span>',
      download_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M8 2v8.5"/><path d="M4.75 7.25L8 10.5l3.25-3.25"/><path d="M2.5 10.5v3h11v-3"/></g></svg></span>',
      fetch_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M8 2v7.5" stroke-dasharray="1.6 1.6"/><path d="M5 8.5l3 3 3-3"/><path d="M3 14h10"/></g></svg></span>',
      folder_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M2 4.25c0-.55.45-1 1-1h3.25L7.75 5H13c.55 0 1 .45 1 1v6.75c0 .55-.45 1-1 1H3c-.55 0-1-.45-1-1z"/></g></svg></span>',
      upload_icon: '<span aria-hidden="true" class="klods-icon"><svg width="12" height="12" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><g stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M8 10.5V2"/><path d="M4.75 5.25L8 2l3.25 3.25"/><path d="M2.5 10.5v3h11v-3"/></g></svg></span>'
    }
    expected.each do |name, html|
      expect(send(name, {size: "small"}).to_s).to eq(html)
    end
  end
end
