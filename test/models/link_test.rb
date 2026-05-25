require "test_helper"

class LinkTest < ActiveSupport::TestCase
  # Callbacks & Data Cleaning
  test "should clean url and add https scheme if missing" do
    link = Link.new(original_url: "   google.com/test   ")
    link.valid?
    assert_equal "https://google.com/test", link.original_url
  end

  test "should generate 6-character short code on creation" do
    link = Link.create!(original_url: "https://www.google.com/some-very-long-url-to-pass-checks")
    assert_not_nil link.short_code
    assert_equal 6, link.short_code.length
  end

  # Presence & Length Validations
  test "should be valid with a long, proper url" do
    link = Link.new(original_url: "https://www.google.com/a-long-destination-url")
    assert link.valid?
  end

  test "should be invalid without an original url" do
    link = Link.new(original_url: nil)
    assert_not link.valid?
    assert_includes link.errors[:original_url], "can't be blank"
  end

  test "should reject urls that are too long" do
    long_url = "https://example.com/" + ("a" * 2030) # 20 characters + 2030 characters
    link = Link.new(original_url: long_url)

    assert_not link.valid?
    assert_includes link.errors.details[:original_url].map { |e| e[:error] }, :too_long
  end

  # Custom Format & Business Logic Validations
  test "should reject invalid url formats" do
    link = Link.new(original_url: "not-a-real-url")
    assert_not link.valid?
    assert_includes link.errors[:original_url], "must be a valid URL"
  end

  test "should reject urls that are already too short to optimize" do
    link = Link.new(original_url: "https://short.com") 
    assert_not link.valid?
    assert_includes link.errors[:base], "Original URL is already too short to be optimized further"
  end
end