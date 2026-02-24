require "application_system_test_case"

class SniffsTest < ApplicationSystemTestCase
  setup do
    @sniff = sniffs(:one)
  end

  test "visiting the index" do
    visit sniffs_url
    assert_selector "h1", text: "Sniffs"
  end

  test "should create sniff" do
    visit sniffs_url
    click_on "New sniff"

    fill_in "Count", with: @sniff.count
    click_on "Create Sniff"

    assert_text "Sniff was successfully created"
    click_on "Back"
  end

  test "should update Sniff" do
    visit sniff_url(@sniff)
    click_on "Edit this sniff", match: :first

    fill_in "Count", with: @sniff.count
    click_on "Update Sniff"

    assert_text "Sniff was successfully updated"
    click_on "Back"
  end

  test "should destroy Sniff" do
    visit sniff_url(@sniff)
    click_on "Destroy this sniff", match: :first

    assert_text "Sniff was successfully destroyed"
  end
end
