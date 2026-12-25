require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  test "resetting the password signs out existing sessions" do
    user = users(:one)
    login user

    put password_url(user.password_reset_token), params: { password: "new password", password_confirmation: "new password" }

    assert_redirected_to new_session_url
    assert_empty user.sessions.reload
  end

  test "a mismatched confirmation keeps existing sessions" do
    user = users(:one)
    login user

    put password_url(user.password_reset_token), params: { password: "new password", password_confirmation: "other" }

    assert_equal 1, user.sessions.count
  end
end
