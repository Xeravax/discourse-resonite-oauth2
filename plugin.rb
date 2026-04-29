# frozen_string_literal: true

# name: discourse-resonite-oauth2
# about: Discourse login with Resonite accounts (OpenID Connect on account.resonite.com).
# version: 1.0.0
# authors: Disconite (forked from discourse-oauth2-basic by Robin Ward)
# url: https://wiki.resonite.com/OAuth

enabled_site_setting :resonite_oauth2_enabled

require_relative "lib/omniauth/strategies/resonite_oauth2"
require_relative "lib/resonite_oauth2_faraday_formatter"
require_relative "lib/resonite_oauth2_authenticator"

register_site_setting_area("resonite_oauth2")
register_admin_config_login_route("resonite_oauth2")

DiscoursePluginRegistry.define_filtered_register :resonite_oauth2_additional_json_paths

DiscoursePluginRegistry.define_filtered_register :resonite_oauth2_required_json_paths

# Example:
# DiscoursePluginRegistry.register_resonite_oauth2_required_json_path({
#   path: "extra:data.is_allowed_user",
#   required_value: true,
#   error_message: I18n.t("auth.user_not_allowed")
# }, self)

auth_provider title_setting: "resonite_oauth2_button_title",
               authenticator: ResoniteOauth2Authenticator.new

require_relative "lib/validators/resonite_oauth2/resonite_oauth2_fetch_user_details_validator"
