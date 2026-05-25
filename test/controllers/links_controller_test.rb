require "test_helper"

class LinksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @link = Link.create!(original_url: "https://www.google.com", short_code: "g00gl3")
  end

  test "should get new" do
    get new_link_url
    assert_response :success
    assert_select "form", count: 1 # Ensures the generation form is rendered
  end

  test "should create link and redirect to custom resource path" do
    # Ensure original_url is not too short so the test can run and won't fail
    original_url = "https://g.page/long-url" 

    assert_difference("Link.count", 1) do
      post links_url, params: { link: { original_url: original_url } }
    end

    new_link = Link.find_by!(original_url: original_url)
    assert_not_nil new_link.short_code

    # Asserts redirect to /links/:short_code, NOT /links/:id
    assert_redirected_to link_path(new_link.short_code)
    assert_equal "Short link created successfully", flash[:notice]
  end

  test "should not create link with invalid parameters" do
    assert_no_difference("Link.count") do
      post links_url, params: { link: { original_url: "" } } # Blank URL fails model validations
    end

    # Asserts that the form re-renders with the modern 422 Unprocessable Entity status
    assert_response :unprocessable_entity
    assert_select "form", count: 1
  end

  test "should show link confirmation page using short_code parameter" do
    # Hits the custom path /links/g00gl3
    get link_url(@link.short_code)
    
    assert_response :success
    assert_match @link.original_url, response.body
    assert_match @link.short_code, response.body
  end

  test "should redirect to new page when link confirmation is not found" do
    get link_url("missing")

    assert_redirected_to new_link_url
    assert_equal "Link not found", flash[:alert]
  end
end