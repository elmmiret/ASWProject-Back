require "test_helper"

class CommunitiesControllerTest < ActionDispatch::IntegrationTest
  fixtures :users, :communities

  setup do
    @user = users(:one)
    sign_in @user
    @community = communities(:valid)
  end

  test "should get index" do
    get communities_url
    assert_response :success
  end

  test "should get show" do
    get community_url(@community)
    assert_response :success
  end

  test "should get new" do
    get new_community_url
    assert_response :success
  end

  test "should create community when signed in" do
    assert_difference("Community.count") do
      post communities_url, params: {
        community: {
          name: "NewUniqueName",
          title: "A New Community Title"
        }
      }
    end
    assert_redirected_to communities_path
  end
end
