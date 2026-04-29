# frozen_string_literal: true

describe "Resonite OAuth2 overrides email", type: :request do
  fab!(:initial_email) { "initial@example.com" }
  fab!(:new_email) { "new@example.com" }
  fab!(:user) { Fabricate(:user, email: initial_email) }
  fab!(:uac) do
    UserAssociatedAccount.create!(user: user, provider_name: "resonite_oauth2", provider_uid: "12345")
  end

  before do
    SiteSetting.resonite_oauth2_enabled = true
    SiteSetting.resonite_oauth2_callback_user_id_path = "uid"
    SiteSetting.resonite_oauth2_fetch_user_details = false
    SiteSetting.resonite_oauth2_email_verified = true

    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:resonite_oauth2] = OmniAuth::AuthHash.new(
      provider: "resonite_oauth2",
      uid: "12345",
      info: OmniAuth::AuthHash::InfoHash.new(email: new_email),
      extra: {
        raw_info: OmniAuth::AuthHash.new(email_verified: true),
      },
      credentials: OmniAuth::AuthHash.new,
    )
  end

  it "doesn't update email by default" do
    expect(user.reload.email).to eq(initial_email)

    get "/auth/resonite_oauth2/callback"
    expect(response.status).to eq(302)
    expect(session[:current_user_id]).to eq(user.id)

    expect(user.reload.email).to eq(initial_email)
  end

  it "updates user email if enabled" do
    SiteSetting.resonite_oauth2_overrides_email = true

    get "/auth/resonite_oauth2/callback"
    expect(response.status).to eq(302)
    expect(session[:current_user_id]).to eq(user.id)

    expect(user.reload.email).to eq(new_email)
  end
end
