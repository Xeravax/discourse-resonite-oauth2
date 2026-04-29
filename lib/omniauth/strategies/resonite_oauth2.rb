# frozen_string_literal: true

class OmniAuth::Strategies::ResoniteOauth2 < ::OmniAuth::Strategies::OAuth2
  option :name, "resonite_oauth2"

  # OpenIddict returns `sub` inside the signed `id_token` JWT when `openid` is requested.
  def self.decode_id_token_sub(access_token)
    params = access_token.respond_to?(:params) ? access_token.params : nil
    return nil unless params

    raw = params["id_token"] || params[:id_token]
    return nil unless raw.is_a?(String)

    segment = raw.split(".")[1]
    return nil if segment.blank?

    padlen = (4 - (segment.length % 4)) % 4
    decoded = Base64.urlsafe_decode64(segment + ("=" * padlen))
    claims = JSON.parse(decoded)
    claims["sub"]
  rescue ArgumentError, JSON::ParserError
    nil
  end

  uid do
    path = SiteSetting.resonite_oauth2_callback_user_id_path
    if path.blank?
      nil
    elsif path == "id_token.sub"
      OmniAuth::Strategies::ResoniteOauth2.decode_id_token_sub(access_token)
    elsif (segments = path.split(".")).present?
      recurse(access_token, segments)
    end
  end

  info do
    if paths = SiteSetting.resonite_oauth2_callback_user_info_paths.split("|")
      result = Hash.new
      paths.each do |p|
        segments = p.split(":")
        if segments.length == 2
          key = segments.first
          path = [*segments.last.split(".")]
          result[key] = recurse(access_token, path)
        end
      end
      result
    end
  end

  def callback_url
    Discourse.base_url_no_prefix + script_name + callback_path
  end

  def recurse(obj, keys)
    return nil if !obj
    k = keys.shift
    result = obj.respond_to?(k) ? obj.send(k) : obj[k]
    keys.empty? ? result : recurse(result, keys)
  end
end
